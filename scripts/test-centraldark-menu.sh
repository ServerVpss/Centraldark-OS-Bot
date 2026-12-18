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
assert all(x in s for x in ("DIA A DIA","COMPILAÇÃO E SERVIDOR","AÇÕES CRÍTICAS E DIAGNÓSTICO","PEND: leitura"))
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
echo "PASS: 12 opções, largura 45, NO_COLOR, pacote determinístico 3/3."

# Teste de integração PTY: copia isolada com sondas e inventário simulados.
# O renderizador, a seleção, os dois submenus e a restauração são o código real.
python3 - "$script" "$tmp" <<'PYTEST'
import os,pathlib,pty,fcntl,termios,struct,select,time,signal,re,sys,json,subprocess
source=pathlib.Path(sys.argv[1]).read_text()
root=pathlib.Path(sys.argv[2])/"pty"
root.mkdir()
nodes=("host","story","build","git","ci","osv","docker","image","ghcr","compose","panel","account","inventory")
snap={"at":"2026-12-17T22:24:23+00:00","head":"584ad2b3cf7e","seconds":1,"nodes":{k:{"state":"OK","detail":"Prova simulada de um ponto independente. O estado foi medido para esta revisão e precisa permanecer visível na subtela."} for k in nodes}}
snap["nodes"]["osv"]={"state":"FALHOU","detail":"OSV-Scanner: failure | check 42"}
snap["nodes"]["ci"]={"state":"PENDENTE","detail":"All required checks pass: ausente"}
snap["nodes"]["image"]={"state":"PENDENTE","detail":"Imagem da revisão pendente."}
inv={"schema":"centraldarkbot.inventory.v1","encontrado":{"packages":{"git":"1","bun":None},"tracked_files":[{}],"artifacts":[],"checks":[],"webhook_saved":True}}
a=source.index("def collect():")
b=source.index("def states(",a)
fixture=source[:a]+"def collect():\n return "+repr(snap)+"\n"+source[b:]
a=fixture.index("\ninventariar() {")+1
b=fixture.index("\nplano_instalacao() {",a)
fixture=fixture[:a]+"inventariar() {\n  printf '%s\\n' '"+json.dumps(inv)+"' > \"$BASE/inventario.json\"\n}\n"+fixture[b:]
# Em caso de reorganização futura, não substituir código alheio: somente o inventário.
assert "def report_sections" in fixture and "sinais() {" in fixture
p=root/"fixture.sh";p.write_text(fixture)
env=dict(os.environ,CENTRALDARK_BOT_ROOT=str(root),TERM="xterm-256color",COLORTERM="truecolor")
for k in ("NO_COLOR","CD_NO_ANIMATION","COLUMNS","LINES"):env.pop(k,None)
pid,fd=pty.fork()
if pid==0:
 fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack("HHHH",42,80,0,0))
 os.execve("/bin/bash",["bash",str(p)],env)
data=b"";start=time.monotonic();stage=0;done=False
plain=lambda b:re.sub(rb"\x1b\[[0-?]*[ -/]*[@-~]",b"",b).decode("utf-8","replace")
try:
 while time.monotonic()-start<20:
  if select.select([fd],[],[],.2)[0]:
   try:chunk=os.read(fd,65536)
   except OSError:break
   if not chunk:break
   data+=chunk
  frame=plain(data.split(b"\x1b[H")[-1])
  if stage==0 and "PAINEL DE CONTROLE" in frame and "BLOQ: OSV" in frame:
   os.write(fd,b"8\r");stage=1
  elif stage==1 and "INVENTÁRIO DO SISTEMA" in frame and "[Enter] Voltar ao painel" in frame:
   assert frame.count("INVENTÁRIO DO SISTEMA")==1 and "AÇÃO RECOMENDADA" in frame
   os.write(fd,b"\r");stage=2
  elif stage==2 and "PAINEL DE CONTROLE" in frame and "BLOQ: OSV" in frame:
   os.write(fd,b"11\r");stage=3
  elif stage==3 and "DIAGNÓSTICO DE RISCOS" in frame and "[Enter] Voltar ao painel" in frame:
   assert frame.count("DIAGNÓSTICO DE RISCOS")==1 and "BLOQUEIO ATIVO" in frame and "AÇÃO RECOMENDADA" in frame
   os.write(fd,b"\x1b[B");stage=4
  elif stage==4 and "2–" in frame and "DIAGNÓSTICO DE RISCOS" in frame:
   os.write(fd,b"\r");stage=5
  elif stage==5 and "PAINEL DE CONTROLE" in frame:
   os.write(fd,b"0\r");stage=6
  got,status=os.waitpid(pid,os.WNOHANG)
  if got:done=True;break
 if not done:
  got,status=os.waitpid(pid,os.WNOHANG);done=bool(got)
 assert done and os.waitstatus_to_exitcode(status)==0 and stage==6,(stage,plain(data[-1800:]))
 assert data.count(b"\x1b[?1049h")==data.count(b"\x1b[?1049l")>=5
 outside=re.sub(rb"\x1b\[\?1049h.*?\x1b\[\?1049l",b"",data,flags=re.S)
 assert not re.search(r"Escolha: (8|11)\r?\n",plain(outside))
 print("PASS: PTY 80x42, opção 8, opção 11, rolagem, retorno único e restauração da tela.")
finally:
 if not done:
  try:os.kill(pid,signal.SIGTERM);os.waitpid(pid,0)
  except ProcessLookupError:pass
 os.close(fd)
# Inventário que falha não reaproveita dados anteriores como prova da leitura.
bad=root/"failure.sh";bad.write_text(fixture.replace("inventariar() {\n  printf","inventariar() {\n  return 9\n  printf",1))
env["NO_COLOR"]="1"
r=subprocess.run(["bash",str(bad),"--status"],env=env,capture_output=True,text=True,timeout=10)
assert r.returncode==9 and "Inventário não atualizado" in r.stdout and "Pacotes encontrados:" not in r.stdout
print("PASS: inventário com falha permanece pendente e preserva o código de saída.")
PYTEST
