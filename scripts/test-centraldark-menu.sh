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
assert [int(v) for v in re.findall(r"\[\s*(\d+)\s*\]",s)]==[1,2,3,4,5,6,7,8,9,10,11,0]
assert all(x in s for x in ("DIA A DIA E PREPARAÇÃO","PUBLICAÇÃO E SERVIDOR","ADMINISTRAÇÃO E DIAGNÓSTICO","PEND: leitura"))
PYTEST

# Testa reutilizacao e contraprovas sem acessar Docker ou producao.
python3 - "$script" <<'PYTEST'
import pathlib,subprocess,sys
s=pathlib.Path(sys.argv[1]).read_text()
fn=s[s.index("servico_atual_comprovado() {"):s.index("\ndeploy() {")]
deploy=s[s.index("deploy() {"):s.index("\ntudo() {")]
common=r'''
REGISTRO=ghcr.io/test/image
PROD=fixture
head_atual() { echo revision; }
tag_atual() { echo ghcr.io/test/image:sha-revision; }
docker() {
 case "$*" in
  *"image inspect"* ) printf 'sha256:%064d\n' 0 ;;
  *".Image"* ) if [[ "$CASE" == image ]]; then printf 'sha256:%064d\n' 1; else printf 'sha256:%064d\n' 0; fi ;;
  *".State.Running"* ) echo true ;;
  *"org.opencontainers.image.revision"* ) echo revision ;;
  *".Mounts"* ) if [[ "$CASE" == volume ]]; then echo wrong; else echo centraldarkbot_centraldarkbot_openbot-data; fi ;;
  *"exec fixture test"* ) [[ "$CASE" != socket ]] ;;
  *"exec fixture openbot status"* ) [[ "$CASE" != status ]] ;;
  * ) return 1 ;;
 esac
}
'''
for case in ("ok","image","volume","socket","status"):
 r=subprocess.run(["bash","-c",common+fn+"\nservico_atual_comprovado"],env={"PATH":"/usr/bin:/bin","CASE":case},capture_output=True)
 assert (r.returncode==0)==(case=="ok"),(case,r.returncode)
 print("PASS: servico_atual_"+case)
guards=r'''
main_publicada() { :; }
compose_pronto() { :; }
painel_marco() { :; }
confirmar() { echo UNEXPECTED_CONFIRM; return 1; }
publicar_imagem() { echo UNEXPECTED_PUBLISH; return 1; }
curl() { echo UNEXPECTED_WEBHOOK; return 1; }
'''
r=subprocess.run(["bash","-c",common+guards+fn+"\n"+deploy+"\ndeploy"],env={"PATH":"/usr/bin:/bin","CASE":"ok"},capture_output=True,text=True)
assert r.returncode==0 and "Deploy reutilizado" in r.stdout and "UNEXPECTED_" not in r.stdout,(r.returncode,r.stdout)
print("PASS: deploy_reutilizado_sem_publicacao_ou_webhook")
PYTEST

# Gates precisam consultar todas as paginas antes de aceitar o ultimo check.
python3 - "$script" "$tmp" <<'PYTEST'
import hashlib,os,pathlib,subprocess,sys
s=pathlib.Path(sys.argv[1]).read_text()
fn=s[s.index("gates_snapshot() {"):s.index("\nmostrar_gates() {")]
root=pathlib.Path(sys.argv[2])/"gates-pages";root.mkdir()
gh=root/"gh";gh.write_text('''#!/usr/bin/env python3
import json,sys
page=2 if "page=2" in sys.argv[-1] else 1
checks=[{"name":"unrelated","id":i} for i in range(100)] if page==1 else [
 {"name":"All required checks pass","id":101,"app":{"slug":"github-actions"},"conclusion":"success"},
 {"name":"OSV-Scanner","id":102,"app":{"slug":"github-actions"},"conclusion":"success"}]
print(json.dumps({"total_count":102,"check_runs":checks}))
''');gh.chmod(0o755)
env={**os.environ,"PATH":str(root)+":"+os.environ["PATH"]}
r=subprocess.run(["bash","-c","REPO=fixture\n"+fn+"\ngates_snapshot abc"],env=env,capture_output=True,text=True)
assert r.returncode==0 and "All required checks pass: success" in r.stdout and "OSV-Scanner: success" in r.stdout,(r.returncode,r.stdout,r.stderr)
print("PASS: gates_em_duas_paginas")
PYTEST

# Publicacao Web: executa a funcao real com Cloudflare e rede simuladas.
python3 - "$script" "$tmp" <<'PYTEST'
import os,pathlib,subprocess,sys
s=pathlib.Path(sys.argv[1]).read_text()
fn=s[s.index("publicar_web() ("):s.index("\n# Reutiliza somente")]
root=pathlib.Path(sys.argv[2])/"web-publisher";root.mkdir()
(root/"apps/web/public").mkdir(parents=True)
(root/"apps/web/public/_redirects").write_text("/ /app 302\n")
(root/"dist").mkdir()
mock=r'''
BASE="$PWD"; DEV="$PWD"
main_publicada() { :; }
gates() { :; }
arvore_atual() { echo same; }
head_atual() { printf '%040d\n' 0; }
falha() { echo "FALHA $*"; return 1; }
executar_etapa() {
 mkdir -p apps/web/dist/app-assets/assets
 cp apps/web/public/_redirects apps/web/dist/_redirects
 printf 'js' > apps/web/dist/app-assets/assets/app-one.js
 printf 'css' > apps/web/dist/app-assets/assets/app-two.css
 printf '<script src="/app-assets/assets/app-one.js"></script><link href="/app-assets/assets/app-two.css">' > apps/web/dist/app.html
}
cloudflare() {
 case "$*" in
  "deploy "*) : ;;
  "workers versions create "*) echo 'Worker Version ID: bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb' ;;
  "workers deployments create "*) echo '{}' ;;
  "workers deployments list "*) printf '{"deployments":[{"versions":[{"version_id":"bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb","percentage":100}]}]}' ;;
  *) return 1 ;;
 esac
}
curl() {
 case "$*" in
  *app-one.js*) printf 'js' ;;
  *app-two.css*) printf 'css' ;;
  *' -o '*) cp "$DEV/apps/web/dist/app.html" "${@: -1}" ;;
  *) return 1 ;;
 esac
}
'''
r=subprocess.run(["bash","-c",mock+fn+"\npublicar_web"],cwd=root,capture_output=True,text=True,timeout=20)
assert r.returncode==0,(r.returncode,r.stdout,r.stderr)
assert (root/"dist/.centraldark-web-publicada").exists()
assert not (root/".web-deploy-pendente").exists()
print("PASS: publicar_web_fluxo_simulado")
PYTEST

# A opcao 7 Web nao pode iniciar Docker, API ou webhook.
python3 - "$script" "$tmp" <<'PYTEST'
import hashlib,os,pathlib,subprocess,sys
s=pathlib.Path(sys.argv[1]).read_text()
fn=s[s.index("tudo() {"):s.index("\ntem_dev() {")]
root=pathlib.Path(sys.argv[2])/"web-flow";(root/"dist").mkdir(parents=True)
(root/"dist"/".centraldark-web-publicada").write_text("a"*40+" "+"b"*8+"-"+"b"*4+"-"+"b"*4+"-"+"b"*4+"-"+"b"*12+" "+"a"*40+" "+hashlib.sha256(b"/ /app 302\n").hexdigest()+"\n")
mock=r'''
confirmar() { :; }
painel_marco() { :; }
salvar_main() { :; }
git() { [[ "$1" == show ]] && printf '/ /app 302\n'; }
plano_delta_web() { echo "$CASE"; }
publicar_web() { echo PUBLICAR_WEB; }
empacotar() { echo PACOTE; }
deploy() { echo UNEXPECTED_DOCKER; return 1; }
preparar() { echo UNEXPECTED_BUILD; return 1; }
cloudflare() { printf '{"deployments":[{"versions":[{"version_id":"bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb","percentage":100}]}]}'; }
falha() { echo "FALHA"; return 1; }
'''
for case in ("WEB","SEM_MUDANCA_WEB","REVALIDAR"):
 r=subprocess.run(["bash","-c",mock+fn+"\ntudo"],cwd=root,env={**os.environ,"CASE":case},capture_output=True,text=True)
 assert "UNEXPECTED_" not in r.stdout,(case,r.stdout)
 assert ("PUBLICAR_WEB" in r.stdout)==(case=="WEB"),(case,r.stdout)
 assert (r.returncode==0)==(case!="REVALIDAR"),(case,r.returncode,r.stdout)
 print("PASS: tudo_"+case)
PYTEST

# Classificador conservador: arquivos compartilhados nunca viram Web-only.
python3 - "$script" <<'PYTEST'
import os,pathlib,subprocess,sys
s=pathlib.Path(sys.argv[1]).read_text()
fn=s[s.index("plano_delta_web() {"):s.index("\n# Reutiliza somente")]
mock=r'''
git() {
 case "$1" in
  cat-file) [[ "$CASE" != unknown ]] ;;
  merge-base) [[ "$CASE" != divergent ]] ;;
  status) [[ "$CASE" == dirty ]] && echo ' M apps/web/main.tsx' || : ;;
  diff) case "$CASE" in web) printf 'apps/web/main.tsx\n';; menu) printf 'scripts/centraldark-menu.sh\n';; shared) printf 'packages/ui/button.tsx\n';; empty) :;; esac ;;
  *) return 1 ;;
 esac
}
'''
for case,expected in (("web","WEB"),("menu","SEM_MUDANCA_WEB"),("empty","SEM_MUDANCA_WEB"),("shared","REVALIDAR"),("unknown","DESCONHECIDO"),("dirty","DESCONHECIDO"),("divergent","DESCONHECIDO")):
 r=subprocess.run(["bash","-c",mock+fn+"\nplano_delta_web base"],env={**os.environ,"CASE":case},capture_output=True,text=True)
 assert r.stdout.strip()==expected and (r.returncode!=0)==(case in ("unknown","dirty","divergent")),(case,r.returncode,r.stdout)
 print("PASS: plano_delta_"+case)
PYTEST

# Testa as funções reais de publicação e conferência, com Docker e rede simulados.
python3 - "$script" "$tmp" <<'PYTEST'
import hashlib,os,pathlib,pty,select,subprocess,sys
source=pathlib.Path(sys.argv[1]).read_text()
def extract(start,end):
 return source[source.index(start):source.index(end,source.index(start))]
verify=extract("verificar_manifesto_imagem() {","\npublicar_imagem() {")
publish=extract("publicar_imagem() {","\ncompose_pronto() {")
root=pathlib.Path(sys.argv[2])/"ghcr-contract";root.mkdir()
def run(name,body,expected):
 master,slave=pty.openpty()
 proc=subprocess.Popen(["bash","-c",body],cwd=root,stdin=slave,stdout=slave,stderr=slave,start_new_session=True)
 os.close(slave);out=b""
 while True:
  if select.select([master],[],[],1)[0]:
   try: out+=os.read(master,65536)
   except OSError: break
  if proc.poll() is not None:
   try:
    while select.select([master],[],[],0)[0]:out+=os.read(master,65536)
   except OSError:pass
   break
 rc=proc.wait(timeout=10);os.close(master)
 assert rc!=0 and expected.encode() in out,(name,rc,out)
 if os.environ.get("CD_EVIDENCE_DIR"):
  pathlib.Path(os.environ["CD_EVIDENCE_DIR"],name+".txt").write_bytes(out)
 print("PASS:",name,"exit",rc,"captura_sha256",hashlib.sha256(out).hexdigest())
common="""
REGISTRO=ghcr.io/test/image
painel_marco() { echo "MARCO $*"; }
main_publicada() { :; }
gates() { :; }
criar_imagem() { :; }
testar_imagem() { :; }
tag_atual() { echo ghcr.io/test/image:tag; }
falha() { echo "FALHOU $*"; return 1; }
"""
denied=common+"""
docker() {
 case "$*" in
  "image inspect --format"* ) echo sha256:local ;;
  "push "* ) echo 'denied: fixture'; return 1 ;;
  * ) echo "CHAMADA INESPERADA"; return 99 ;;
 esac
}
"""+publish+"\npublicar_imagem\n"
run("publicacao_recusada",denied,"FALHOU")
index="a"*64;remote="b"*64;local="c"*64
mismatch=common+"""
docker() {
 case "$*" in
  *"imagetools inspect --format"* ) printf '{"digest":"sha256:%s"}\\n' '"""+index+"""' ;;
  *"imagetools inspect --raw"* ) printf '{"manifests":[{"digest":"sha256:%s","platform":{"os":"linux","architecture":"amd64"}}]}\\n' '"""+remote+"""' ;;
  *"image inspect --platform"* ) echo 'sha256:"""+local+"""' ;;
  * ) echo "CHAMADA INESPERADA"; return 99 ;;
 esac
}
"""+verify+"\nverificar_manifesto_imagem ghcr.io/test/image:tag || { echo 'MANIFESTO DIVERGENTE REJEITADO'; exit 1; }\n"
run("manifesto_divergente",mismatch,"MANIFESTO DIVERGENTE REJEITADO")

# Executa as funções reais do compositor, sem abrir terminal nem iniciar worker.
code=source.split("<<'PYEXEC'\n",1)[1].split("\nPYEXEC",1)[0].split("proc=None;event_r=",1)[0]
old=sys.argv;sys.argv=["test",str(root),str(root),"fixture","5"]
try:
 ns={};exec(compile(code,"painel_execucao","exec"),ns)
 for e in ("5 START 1","5 DONE 1","5 START 2","5 DONE 2","5 START 3","5 DONE 3","5 START 4"): ns["event"](e)
 ns["measured"]("abcdefabcdef: Pushing 25 MB / 100 MB")
 assert ns["metric"][1]==25
 ns["add"]("abcdefabcdef: Pushing 25 MB / 100 MB")
 ns["add"]("abcdefabcdef: Pushing 50 MB / 100 MB")
 assert len(ns["recent"])==1
 ns["final"]=1
 frame=ns["frame"](0,100,30)
 assert "FALHOU" in frame and "em curso" not in frame and ns["percent"]()==70
 print("PASS: transferencia 25/100, camada unica e falha no ultimo marco")
finally:sys.argv=old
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
# Cancelamento antes de publicar, usando o painel e a função reais.
(root/"dev").mkdir(exist_ok=True)
(root/"dev"/"package.json").write_text("{}")
(root/"dev"/".git").mkdir(exist_ok=True)
env.pop("NO_COLOR",None)
pid,fd=pty.fork()
if pid==0:
 fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack("HHHH",42,100,0,0))
 os.execve("/bin/bash",["bash",str(p)],env)
data=b"";stage=0;done=False;start=time.monotonic()
try:
 while time.monotonic()-start<25:
  if select.select([fd],[],[],.2)[0]:
   try:data+=os.read(fd,65536)
   except OSError:break
  frame=plain(data.split(b"\x1b[H")[-1])
  if stage==0 and "PAINEL DE CONTROLE" in frame:
   os.write(fd,b"5\r");stage=1
  elif stage==1 and b"Publicar imagem no GHCR" in data and b"[s/N]" in data:
   os.write(fd,b"n\r");stage=2
  elif stage==2 and "FALHOU" in frame and "Enter: voltar ao painel" in frame:
   os.write(fd,b"\r");stage=3
  elif stage==3 and "PAINEL DE CONTROLE" in frame:
   os.write(fd,b"0\r");stage=4
  got,status=os.waitpid(pid,os.WNOHANG)
  if got:done=True;break
 if not done:
  got,status=os.waitpid(pid,os.WNOHANG);done=bool(got)
 assert done and stage==4 and os.waitstatus_to_exitcode(status)==0,(stage,plain(data[-2500:]))
 assert data.count(b"\x1b[?1049h")==data.count(b"\x1b[?1049l")
 if os.environ.get("CD_EVIDENCE_DIR"):
  pathlib.Path(os.environ["CD_EVIDENCE_DIR"],"opcao5-cancelamento.txt").write_bytes(data)
 import hashlib
 print("PASS: opção 5, confirmação recusada, retorno e terminal restaurado; captura_sha256",hashlib.sha256(data).hexdigest())
finally:
 if not done:
  try:os.kill(pid,signal.SIGTERM);os.waitpid(pid,0)
  except ProcessLookupError:pass
 os.close(fd)
# Opção 9: credencial ausente e recusa de configuração, sem tocar o Docker real.
env["DOCKER_CONFIG"]=str(root/"docker-config-inexistente")
pid,fd=pty.fork()
if pid==0:
 fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack("HHHH",42,100,0,0))
 os.execve("/bin/bash",["bash",str(p)],env)
data=b"";stage=0;done=False;start=time.monotonic()
try:
 while time.monotonic()-start<25:
  if select.select([fd],[],[],.2)[0]:
   try:data+=os.read(fd,65536)
   except OSError:break
  frame=plain(data.split(b"\x1b[H")[-1])
  if stage==0 and "PAINEL DE CONTROLE" in frame:
   os.write(fd,b"9\r");stage=1
  elif stage==1 and b"Configurar GHCR?" in data and b"[s/N]" in data:
   os.write(fd,b"n\r");stage=2
  elif stage==2 and "FALHOU" in frame and "Enter: voltar ao painel" in frame:
   os.write(fd,b"\r");stage=3
  elif stage==3 and "PAINEL DE CONTROLE" in frame:
   os.write(fd,b"0\r");stage=4
  got,status=os.waitpid(pid,os.WNOHANG)
  if got:done=True;break
 if not done:
  got,status=os.waitpid(pid,os.WNOHANG);done=bool(got)
 assert done and stage==4 and os.waitstatus_to_exitcode(status)==0,(stage,plain(data[-2500:]))
 assert data.count(b"\x1b[?1049h")==data.count(b"\x1b[?1049l")
 if os.environ.get("CD_EVIDENCE_DIR"):
  pathlib.Path(os.environ["CD_EVIDENCE_DIR"],"opcao9-sem-credencial.txt").write_bytes(data)
 print("PASS: opção 9, credencial ausente, retorno e terminal restaurado; captura_sha256",hashlib.sha256(data).hexdigest())
finally:
 if not done:
  try:os.kill(pid,signal.SIGTERM);os.waitpid(pid,0)
  except ProcessLookupError:pass
 os.close(fd)
# Entrada oculta pelo painel real. Docker simulado recusa sem gravar o segredo.
tools=root/"tools";tools.mkdir(exist_ok=True)
(tools/"gh").write_text("#!/bin/sh\nexit 1\n")
(tools/"docker").write_text("#!/bin/sh\nIFS= read -r value\n[ \"$value\" = fixture_password_123 ] || exit 2\necho 'fixture login recusado'\nexit 1\n")
for x in (tools/"gh",tools/"docker"):x.chmod(0o755)
pid,fd=pty.fork()
if pid==0:
 fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack("HHHH",42,100,0,0))
 os.execve("/bin/bash",["bash",str(p)],env)
data=b"";stage=0;done=False;start=time.monotonic()
try:
 while time.monotonic()-start<25:
  if select.select([fd],[],[],.2)[0]:
   try:data+=os.read(fd,65536)
   except OSError:break
  frame=plain(data.split(b"\x1b[H")[-1])
  if stage==0 and "PAINEL DE CONTROLE" in frame:os.write(fd,b"9\r");stage=1
  elif stage==1 and b"Configurar GHCR?" in data:os.write(fd,b"s\r");stage=2
  elif stage==2 and b"Usuario GitHub:" in data:os.write(fd,b"fixture-user\r");stage=3
  elif stage==3 and b"entrada oculta" in data:os.write(fd,b"fixture_password_123\r");stage=4
  elif stage==4 and "FALHOU" in frame and "Enter: voltar ao painel" in frame:os.write(fd,b"\r");stage=5
  elif stage==5 and "PAINEL DE CONTROLE" in frame:os.write(fd,b"0\r");stage=6
  got,status=os.waitpid(pid,os.WNOHANG)
  if got:done=True;break
 if not done:
  got,status=os.waitpid(pid,os.WNOHANG);done=bool(got)
 assert done and stage==6 and os.waitstatus_to_exitcode(status)==0,(stage,plain(data[-2500:]))
 assert b"fixture_password_123" not in data and b"fixture login recusado" in data
 assert data.count(b"\x1b[?1049h")==data.count(b"\x1b[?1049l")
 if os.environ.get("CD_EVIDENCE_DIR"):pathlib.Path(os.environ["CD_EVIDENCE_DIR"],"opcao9-entrada-oculta.txt").write_bytes(data)
 print("PASS: opção 9, entrada oculta completa, retorno e terminal; captura_sha256",hashlib.sha256(data).hexdigest())
finally:
 if not done:
  try:os.kill(pid,signal.SIGTERM);os.waitpid(pid,0)
  except ProcessLookupError:pass
 os.close(fd)
# Ctrl+C durante consulta externa fictícia da opção 5, sem rede ou Docker.
(tools/"git").write_text("""#!/bin/sh
case "$*" in
 'remote get-url origin') echo https://github.com/servervpss/centraldark-os-bot.git ;;
 'branch --show-current') echo main ;;
 'status --porcelain') : ;;
 'rev-parse HEAD') echo 1111111111111111111111111111111111111111 ;;
 'ls-remote origin refs/heads/main') printf '1111111111111111111111111111111111111111\\trefs/heads/main\\n' ;;
 *) exit 2 ;;
esac
""")
(tools/"gh").write_text("#!/bin/sh\necho $$ > \"$CENTRALDARK_BOT_ROOT/fake-gh.pid\"\nexec sleep 60\n")
for x in (tools/"git",tools/"gh"):x.chmod(0o755)
pid,fd=pty.fork()
if pid==0:
 fcntl.ioctl(0,termios.TIOCSWINSZ,struct.pack("HHHH",42,100,0,0))
 os.execve("/bin/bash",["bash",str(p)],env)
data=b"";stage=0;done=False;start=time.monotonic()
try:
 while time.monotonic()-start<25:
  if select.select([fd],[],[],.2)[0]:
   try:data+=os.read(fd,65536)
   except OSError:break
  frame=plain(data.split(b"\x1b[H")[-1])
  if stage==0 and "PAINEL DE CONTROLE" in frame:os.write(fd,b"5\r");stage=1
  elif stage==1 and b"Publicar imagem no GHCR" in data and b"[s/N]" in data:os.write(fd,b"s\r");stage=2
  elif stage==2 and (root/"fake-gh.pid").exists():os.write(fd,b"\x03");stage=3
  elif stage==3 and "PAINEL DE CONTROLE" in frame and data.count(b"\x1b[?1049l")>=2:os.write(fd,b"0\r");stage=4
  got,status=os.waitpid(pid,os.WNOHANG)
  if got:done=True;break
 if not done:
  got,status=os.waitpid(pid,os.WNOHANG);done=bool(got)
 assert done and stage==4 and os.waitstatus_to_exitcode(status)==0,(stage,plain(data[-2500:]))
 assert data.count(b"\x1b[?1049h")==data.count(b"\x1b[?1049l")
 assert "100% |" not in plain(data)
 assert "Código: 130" in plain(data)
 external=int((root/"fake-gh.pid").read_text())
 try:os.kill(external,0)
 except ProcessLookupError:pass
 else:raise AssertionError("processo externo fictício sobreviveu")
 import fcntl
 with (root/".menu.lock").open("w") as lock:fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
 if os.environ.get("CD_EVIDENCE_DIR"):pathlib.Path(os.environ["CD_EVIDENCE_DIR"],"opcao5-ctrl-c.txt").write_bytes(data)
 print("PASS: Ctrl+C opção 5, processo encerrado, trava liberada e terminal; captura_sha256",hashlib.sha256(data).hexdigest())
finally:
 if not done:
  try:os.kill(pid,signal.SIGTERM);os.waitpid(pid,0)
  except ProcessLookupError:pass
 os.close(fd)
PYTEST

# Não usa a trava do menu real: a segunda instância deve recusar a trava isolada.
python3 - "$script" "$tmp" <<'PYTEST'
import fcntl,hashlib,os,pathlib,subprocess,sys
root=pathlib.Path(sys.argv[2])/"lock-test";root.mkdir()
with (root/".menu.lock").open("w") as lock:
 fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
 env=dict(os.environ,CENTRALDARK_BOT_ROOT=str(root),NO_COLOR="1")
 r=subprocess.run(["bash",sys.argv[1]],input="",text=True,capture_output=True,env=env,timeout=10)
 output=r.stdout+r.stderr
 assert r.returncode!=0 and "Outro menu está aberto" in output
print("PASS: trava ocupada exit",r.returncode,"captura_sha256",hashlib.sha256(output.encode()).hexdigest())
PYTEST

# Testa a entrada oculta da função real com gh e docker fictícios em PTY.
python3 - "$script" "$tmp" <<'PYTEST'
import hashlib,os,pathlib,pty,select,subprocess,sys,time
s=pathlib.Path(sys.argv[1]).read_text()
def section(a,b):return s[s.index(a):s.index(b,s.index(a))]
interaction=section("painel_interagir() {","\npainel_execucao() {")
login=section("login_ghcr() {","\nconfigurar_compose() {")
shell="""
gh() { return 1; }
docker() { IFS= read -r secret; [[ "$secret" == fixture_password_123 ]] && echo 'Login Succeeded'; }
""" + interaction + "\n" + login + "\nlogin_ghcr\n"
master,slave=pty.openpty()
proc=subprocess.Popen(["bash","-c",shell],stdin=slave,stdout=slave,stderr=slave,start_new_session=True)
os.close(slave);out=b"";stage=0;deadline=time.monotonic()+10
try:
 while time.monotonic()<deadline:
  if select.select([master],[],[],.2)[0]:
   try:out+=os.read(master,65536)
   except OSError:break
  if stage==0 and b"Usuario GitHub:" in out:os.write(master,b"fixture-user\n");stage=1
  if stage==1 and b"entrada oculta" in out:os.write(master,b"fixture_password_123\n");stage=2
  if proc.poll() is not None:break
 rc=proc.wait(timeout=3)
 assert rc==0 and stage==2 and b"Login Succeeded" in out and b"fixture_password_123" not in out,(rc,stage,out)
 if os.environ.get("CD_EVIDENCE_DIR"):
  pathlib.Path(os.environ["CD_EVIDENCE_DIR"],"entrada-oculta.txt").write_bytes(out)
 print("PASS: entrada oculta login real em PTY, exit",rc,"captura_sha256",hashlib.sha256(out).hexdigest())
finally:
 if proc.poll() is None:proc.terminate();proc.wait()
 os.close(master)
PYTEST
