#!/usr/bin/env bash
# Contract test: no network, installs, git writes or containers.
set -euo pipefail
script="${1:-$(dirname "$0")/centraldark-menu.sh}"
script=$(realpath "$script")
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export CENTRALDARK_BOT_ROOT="$tmp/fresh" NO_COLOR=1 COLUMNS=45
bash -n "$script"
bash "$script" --menu > "$tmp/menu.txt"
test ! -e "$CENTRALDARK_BOT_ROOT"
python3 - "$tmp/menu.txt" <<'PYTEST'
import pathlib,re,sys
s=pathlib.Path(sys.argv[1]).read_text()
assert "\x1b[" not in s
assert all(len(line)<=45 for line in s.splitlines())
assert all(re.search(r"\[\s*"+str(i)+r"\s*\]",s) for i in range(12))
assert [int(v) for v in re.findall(r"\[\s*(\d+)\s*\]",s)]==[1,2,3,8,4,6,9,10,5,7,11,0]
assert all(x in s for x in ("DIA A DIA","BUILD E SERVIDOR","ACOES CRITICAS E DIAGNOSTICO","PEND: leitura"))
PYTEST
bash "$script" --package
pack="$CENTRALDARK_BOT_ROOT/centraldark-os-bot-install.tar.gz"
first=$(sha256sum "$pack")
bash "$script" --package
[[ $(sha256sum "$pack") == "$first" ]]
python3 - "$pack" "$script" <<'PYTEST'
import hashlib,json,pathlib,sys,tarfile
data=pathlib.Path(sys.argv[2]).read_bytes()
with tarfile.open(sys.argv[1]) as t:
 assert set(t.getnames())=={"menu.sh","manifest.json","README.md"}
 assert t.extractfile("menu.sh").read()==data
 m=json.load(t.extractfile("manifest.json"))
 assert m["menu_sha256"]==hashlib.sha256(data).hexdigest()
 assert m["secrets_included"] is False and m["data_included"] is False
 assert m["status"].startswith("CANDIDATE_")
PYTEST
bash "$script" --test-signals
echo "PASS: 12 opcoes, largura 45, NO_COLOR, pacote deterministico 3/3."
