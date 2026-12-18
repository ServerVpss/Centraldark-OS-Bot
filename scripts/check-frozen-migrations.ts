import { execFileSync } from "node:child_process";
import { readdirSync, readFileSync } from "node:fs";
import { join } from "node:path";
import { frozenMigrationProblems, MIGRATIONS_DIR } from "./frozen-migrations";

function git(...args: string[]): string {
  return execFileSync("git", args, { encoding: "utf8", stdio: ["ignore", "pipe", "pipe"], maxBuffer: 64 << 20 });
}

// The fork has no releases yet. Keep the last inherited release pinned to its original commit.
const INHERITED_RELEASE = {
  remote: "https://github.com/openbot-hub/openbot.git",
  tag: "v0.90.0",
  commit: "6716a8bd5660619d45dc6192c56b4102296e7962",
};

function inheritedReleaseTag(): string {
  const ref = `refs/tags/${INHERITED_RELEASE.tag}`;
  try {
    git("rev-parse", "--verify", "--quiet", `${ref}^{commit}`);
  } catch {
    git("fetch", "--quiet", "--no-tags", "--depth=1", INHERITED_RELEASE.remote, `${ref}:${ref}`);
  }
  if (git("rev-parse", "--verify", `${ref}^{commit}`).trim() !== INHERITED_RELEASE.commit) {
    throw new Error(`Inherited release ${INHERITED_RELEASE.tag} does not match its pinned commit.`);
  }
  return INHERITED_RELEASE.tag;
}

function newestReleaseTag(): string {
  let tags: string;
  try {
    tags = git("ls-remote", "--tags", "--refs", "--sort=-v:refname", "origin", "v*");
  } catch {
    tags = git("tag", "--list", "--sort=-v:refname", "v*");
    const newest = /(?:^|\/)(v\d+\.\d+\.\d+)$/m.exec(tags)?.[1];
    if (!newest) throw new Error("No v* release tag on origin or in this checkout.");
    if (newest === INHERITED_RELEASE.tag) return inheritedReleaseTag();
    return newest;
  }
  const newest = /(?:^|\/)(v\d+\.\d+\.\d+)$/m.exec(tags)?.[1];
  return newest ?? inheritedReleaseTag();
}

const tagFlag = process.argv.indexOf("--tag");
const tag = tagFlag === -1 ? newestReleaseTag() : (process.argv[tagFlag + 1] ?? "");
try {
  git("rev-parse", "--verify", "--quiet", `refs/tags/${tag}^{commit}`);
} catch {
  git("fetch", "--quiet", "--no-tags", "--depth=1", "origin", `refs/tags/${tag}:refs/tags/${tag}`);
}

const releasedFiles = new Map<string, string>();
for (const path of git("ls-tree", "--name-only", tag, "--", `${MIGRATIONS_DIR}/`).split("\n").filter(Boolean)) {
  releasedFiles.set(path.slice(MIGRATIONS_DIR.length + 1), git("show", `${tag}:${path}`));
}
const current = new Map(
  readdirSync(MIGRATIONS_DIR).map((file) => [file, readFileSync(join(MIGRATIONS_DIR, file), "utf8")]),
);

const problems = frozenMigrationProblems(current, { tag, files: releasedFiles });
if (problems.length > 0) {
  process.stderr.write(
    [
      `These migrations break the frozen-migration rules (compared with ${tag}):`,
      ...problems.map((problem) => `- ${MIGRATIONS_DIR}/${problem}`),
      "",
      "See src/backend/AGENTS.md#frozen-migrations.",
      "",
    ].join("\n"),
  );
  process.exit(1);
}
const scope =
  releasedFiles.size > 0 ? `${releasedFiles.size} released files unchanged` : "no frozen files in the tag yet";
process.stdout.write(`Migrations are frozen: ${tag}, ${scope}.\n`);
