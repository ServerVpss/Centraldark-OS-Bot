import { defineMessages } from "../../message";

export const messages = defineMessages("startup", {
  "startup.failedTitle": "{productName} couldn’t start",
  "startup.failedBody":
    "{message}\n\nYour local data was not reset or overwritten. See the troubleshooting guide for recovery steps.",
  "startup.damagedDataBody":
    "The {productName} data on this computer is damaged, and {productName} cannot open it. Your local data was not reset or overwritten.\n\nDo not delete the {productName} data folder. Make a copy of it before you try again. If {productName} does not open after several tries, it shows a recovery window. There you can export the diagnostics and send the file with your report.",
  "startup.archiveChangedTitle": "{productName} files were changed",
  "startup.archiveChangedBody":
    "Another program changed the {productName} file app.asar. {productName} runs now, but it will not open after you quit it.\n\nTo repair {productName}, install it again. Your local data stays.",
  "startup.archiveChangedDownload": "Download {productName}",
  "startup.filesDamagedBody":
    "Some {productName} files are damaged or missing.\n\nTo repair {productName}, install it again. Your local data stays.",
  "startup.newerDataUpdatingTitle": "Updating {productName}",
  "startup.newerDataUpdatingBody":
    "A newer version of {productName} saved your data. {productName} installs the latest version and then opens again.\n\nYour local data was not reset or overwritten.",
  "startup.newerDataTitle": "Install the latest {productName}",
  "startup.newerDataBody":
    "A newer version of {productName} saved your data, and this version ({version}) cannot open it. Install the latest version to open your data.\n\nYour local data was not reset or overwritten.",
  "startup.newerDataDownload": "Download {productName}",
  "startup.newerDataGuide": "Open guide",
  "startup.newerDataQuit": "Quit",
  "startup.newerDataLoopTitle": "The latest {productName} did not open",
  "startup.newerDataLoopBody":
    "A newer version of {productName} saved your data, and this version ({version}) cannot open it. {productName} {loopVersion} stopped before it opened several times in a row, so it is not installed again.\n\nInstall a version newer than {loopVersion} when one is available. To get help, open the guide.\n\nYour local data was not reset or overwritten.",
  "startup.newerDataReleases": "Show releases",
  "startup.windowBlockedTitle": "{productName} couldn’t open its window",
  "startup.windowBlockedBody":
    "Security software on this computer probably stopped the {productName} window. Install the latest version of {productName}, then start it again. If {productName} still does not open, add {productName}.exe as a trusted application in your security software. Smart App Control in Windows Security has no setting for this.\n\nYour local data was not reset or overwritten.",
  "startup.windowBlockedUpdatingBody":
    "Security software on this computer probably stopped the {productName} window. {productName} installs the latest version and then opens again.\n\nYour local data was not reset or overwritten.",
  "startup.recoveryWindowTitle": "{productName} recovery",
  "startup.recoveryTitle": "{productName} did not open",
  "startup.recoveryBody": {
    one: "{productName} {version} stopped before it opened, {count} time in a row. Your local data was not reset or overwritten.",
    other:
      "{productName} {version} stopped before it opened, {count} times in a row. Your local data was not reset or overwritten.",
  },
  "startup.recoveryHint":
    "Try again, or install the last version that opened. To get help, export the diagnostics and send the file with your report.",
  "startup.recoveryHintLatest":
    "{productName} found no earlier version that can open your data. Try again, or install the latest version. To get help, export the diagnostics and send the file with your report.",
  "startup.recoveryHintDamagedData":
    "The {productName} data on this computer is damaged. Another version of {productName} cannot open it. Do not delete the data folder: open it and make a copy. Then export the diagnostics and send the file with your report.",
  "startup.recoveryRetry": "Try again",
  "startup.recoveryPreviousVersion": "Download previous version",
  "startup.recoveryLatestVersion": "Download latest version",
  "startup.recoveryExportDiagnostics": "Export diagnostics",
  "startup.recoveryOpenDataFolder": "Open data folder",
  "startup.recoveryQuit": "Quit",
  "startup.recoveryDiagnosticsSaved": "The diagnostics file is saved.",
  "startup.recoveryActionFailed": "{productName} could not do this action.",
  "startup.databaseCheckTitle": "Checking the database",
  "startup.databaseCheckBody":
    "{productName} checks your data before it opens. With a large database, this can take a few minutes.",
});
