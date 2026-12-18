#!/usr/bin/env bash
# CentralDark-OS-Bot: menu local dos comandos oficiais do projeto.
# Fonte: package.json e docker/Dockerfile do fork; release.yml (teste de imagem).
# Escopo: /srv/centraldarkbot/dev e registro proprio. Nao modifica o painel ao abrir.
set -uo pipefail

MENU_ORIGEM=$(readlink -f "${BASH_SOURCE[0]}") || exit 1
BASE="${CENTRALDARK_BOT_ROOT:-/srv/centraldarkbot}"
DEV="$BASE/dev"
REGISTRO=ghcr.io/servervpss/centraldark-os-bot
REPO=ServerVpss/Centraldark-OS-Bot
PROD=centraldarkbot_centraldarkbot-openbot-1
DEV_REFERENCIA=584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a
NODE_VERSAO=24.24.0
NODE_SHA=e18f625c59096773a08eabc889e41a9b44a265478ca3ad36441b66f8216dde17
BUN_VERSAO=1.4.2
BUN_ZIP_SHA=36368faef7527875d5ffa52e53cd48021741f2a83eb6208a8dd64068d422a913
DOCKER_VERSAO=5:29.10.1-1~ubuntu.24.04~noble
COMPOSE_VERSAO=5.8.0-1~ubuntu.24.04~noble
BUILDX_VERSAO=0.39.1-1~ubuntu.24.04~noble
CONTAINERD_VERSAO=2.4.2-4~ubuntu.24.04~noble
PAINEL_IMAGEM=easypanel/easypanel@sha256:f4c3c4f2900404cd78590c707e2d8e3a6ce8880da3b5dccd58fece8438012ad9
PACOTES_BASE=(ca-certificates curl git gh python3 xz-utils build-essential util-linux ncurses-bin jq libnss3 libgbm1 libgtk-3-0t64 libgl1 libdrm2)
export PATH="$BASE/tools/node-v24.24.0-linux-x64/bin:$BASE/tools:$PATH"

[[ "$BASE" == /* && "$BASE" != / ]] || exit 1
if [[ -d "$DEV" ]]; then cd "$DEV" || exit 1; fi

# Tema herdado do CentralDark-Core/install.sh @ cf9bd4e206642.
# Blob 1d57df0fb4fa84eb7ac0f9a5ce21aaf3be4c22fc.
if [[ -z "${NO_COLOR:-}" ]] && { [[ "${CD_FORCE_COLOR:-0}" == 1 ]] || [[ -t 1 ]]; }; then
  AIO_RED_BG=$'\033[41m'; AIO_WHITE=$'\033[1;37m'
  AIO_CYAN=$'\033[1;36m'; AIO_GREEN=$'\033[1;32m'
  AIO_RED=$'\033[1;31m'; AIO_YELLOW=$'\033[1;33m'; C_RST=$'\033[0m'
else
  AIO_RED_BG=''; AIO_WHITE=''; AIO_CYAN=''; AIO_GREEN=''
  AIO_RED=''; AIO_YELLOW=''; C_RST=''
fi
aio_detect_width() {
  local cols="${COLUMNS:-}"
  if [[ -t 1 ]]; then cols=$(tput cols 2>/dev/null || printf '%s' "$cols"); fi
  [[ "$cols" =~ ^[0-9]{1,4}$ ]] || cols=64
  (( cols > 6 )) && cols=$((cols-4))
  (( cols > 78 )) && cols=78
  (( cols < 16 )) && cols=16
  AIO_WIDTH=$cols
}

aio_bar_red() {
  local text="◉ $1 ◉" pad right
  pad=$(( (AIO_WIDTH - ${#text}) / 2 ))
  (( pad < 0 )) && pad=0
  right=$(( AIO_WIDTH - pad - ${#text} ))
  (( right < 0 )) && right=0
  printf '%s%s%*s%s%*s%s\n' "$AIO_RED_BG" "$AIO_WHITE" "$pad" '' "$text" "$right" '' "$C_RST"
}
aio_sep() {
  local i
  printf '%s' "$AIO_CYAN"
  for ((i=0;i<AIO_WIDTH;i++)); do printf '━'; done
  printf '%s\n' "$C_RST"
}
aio_menu_row() {
  local linha primeiro=1 largura=$((AIO_WIDTH-11))
  (( largura < 10 )) && largura=10
  while IFS= read -r linha; do
    if (( primeiro )); then
      printf '  %s[%2s ]%s %s•%s %s%s%s\n' "$AIO_WHITE" "$1" "$C_RST" "$AIO_YELLOW" "$C_RST" "$AIO_WHITE" "$linha" "$C_RST"
      primeiro=0
    else
      printf '          %s%s%s\n' "$AIO_WHITE" "$linha" "$C_RST"
    fi
  done < <(printf '%s\n' "$2" | fold -s -w "$largura")
}

painel_linha() {
  local estado="$1" titulo="$2" valor="$3" cor="$AIO_WHITE"
  case "$estado" in
    OK) cor="$AIO_GREEN" ;;
    PENDENTE|ATENCAO) cor="$AIO_YELLOW" ;;
    FALHOU) cor="$AIO_RED" ;;
  esac
  printf '  %s%-8s%s %s\n' "$cor" "$estado" "$C_RST" "$titulo"
  printf '%s\n' "$valor" | fold -s -w "$((AIO_WIDTH-5))" | sed 's/^/    /'
}

# Logs completos ficam privados; a tela usa um relogio independente do builder.
executar_etapa() {
  local titulo="$1" inicio=$SECONDS log rc
  shift
  aio_detect_width
  (umask 077; mkdir -p "$BASE/logs") || return 1
  log=$(mktemp "$BASE/logs/etapa-XXXXXXXX.log") || return 1
  painel_evento "LOG|$titulo|$log" || return 1
  printf '\n%s▶ %s%s\n' "$AIO_CYAN" "$titulo" "$C_RST"
  "$@" 2>&1 | python3 -u -c '
import os,re,selectors,shutil,sys,time
path,width=sys.argv[1],int(sys.argv[2])
tty=sys.stdout.isatty()
color=tty and not os.getenv("NO_COLOR")
animate=color and os.getenv("CD_NO_ANIMATION","0")!="1"
ansi=re.compile(r"\x1b\[[0-?]*[ -/]*[@-~]|\x1b\][^\x07\x1b]*(?:\x07|\x1b\\)")
sensitive=re.compile(r"token|password|authorization|secret|credential|api[_ -]?key|private[_ -]?key|bearer|cookie|https?://",re.I)
marcos=re.compile(r"built in|building\s+target|building embedded|packaging\s+platform|^[#]\d+ .*?(?:DONE|ERROR|CACHED)|error:|ERR!|failed|warning:|building (?:storybook|preview|manager)|transforming|modules transformed|build completed|installing|resolving|download",re.I)
spinner=tuple("\u2737\u2736\u273b\u273d\u2736\u2737")
start=time.monotonic()
last_frame=last_line=-100.0
last_output=start
drawn=False
pending=b""
discard=False
ratio=None
def ink(s,rgb):
 return "\x1b[38;2;"+rgb+"m"+s+"\x1b[0m" if color else s
def clear():
 global drawn
 if drawn:
  sys.stdout.write("\r\x1b[2K")
  drawn=False
def render(now):
 global drawn,last_frame
 elapsed=max(0,int(now-start))
 age=max(0,int(now-last_output))
 limit=max(16,min(width,shutil.get_terminal_size((width,24)).columns-1 if tty else width))
 # The moving cell means activity, not a measured completion percentage.
 size=max(4,min(24,limit-27))
 if ratio is not None:
  percent=ratio
  filled=size*percent//100
  bar=ink("\u2588"*filled,"234;179;8")+ink("\u2591"*(size-filled),"99;104;115")
  suffix=f"{percent}% fase"
 else:
  pos=int((now-start)*12)%size
  bar=ink("\u2591"*pos,"99;104;115")+ink("\u2588","255;222;135")+ink("\u2591"*(size-pos-1),"99;104;115")
  suffix="em curso"
 clock=f"{elapsed//60:02d}:{elapsed%60:02d}"
 if animate and limit>=26:
  prefix=spinner[int((now-start)/.1)%len(spinner)]
  clear()
  sys.stdout.write(ink(prefix,"234;179;8")+" ["+bar+"] "+clock+" "+suffix)
  sys.stdout.flush()
  drawn=True
 else:
  if now-last_frame<5.0:
   return
  clear()
  msg=f"Em andamento | {clock} | log {age}s" if ratio is None else f"Em andamento | {clock} | {ratio}% fase"
  print(msg[:limit],flush=True)
 last_frame=now
def line_event(raw,now):
 global last_line,ratio
 line=ansi.sub("",raw.decode("utf-8","replace")).strip()
 if not line or any(ord(c)<32 or 127<=ord(c)<160 for c in line) or sensitive.search(line):
  return
 match=re.search(r"\blabel=.{1,120}?\s+progress=(\d{1,3})%(?:\s|$)",line)
 if match and 0<=int(match[1])<=100:
  ratio=int(match[1])
 elif marcos.search(line):
  ratio=None
 if match or marcos.search(line) or now-last_line>=12:
  clear()
  print("  "+line[:max(10,width-5)],flush=True)
  last_line=now
def feed(chunk,now):
 global pending,discard
 # Keep the raw log intact; never display fragments of oversized lines.
 parts=re.split(rb"[\r\n]",chunk)
 for i,part in enumerate(parts):
  if not discard:
   pending+=part
   if len(pending)>8192:
    pending=b""
    discard=True
  if i<len(parts)-1:
   if not discard:
    line_event(pending,now)
   pending=b""
   discard=False
with open(path,"wb") as log, selectors.DefaultSelector() as poll:
 poll.register(sys.stdin.fileno(),selectors.EVENT_READ)
 try:
  render(start)
  while True:
   ready=poll.select(.10 if animate else .5)
   now=time.monotonic()
   if ready:
    chunk=os.read(sys.stdin.fileno(),65536)
    if not chunk:
     if pending and not discard:
      line_event(pending,now)
     break
    log.write(chunk)
    log.flush()
    last_output=now
    feed(chunk,now)
   if now-last_frame>=(.10 if animate else 5.0) or (animate and not drawn):
    render(now)
 finally:
  clear()
  sys.stdout.flush()
' "$log" "$AIO_WIDTH"
  local codes=("${PIPESTATUS[@]}")
  rc="${codes[0]}"
  [[ "${codes[1]:-1}" == 0 ]] || rc=1
  python3 -c 'import json,sys,pathlib,datetime; p=pathlib.Path(sys.argv[1]); p.with_suffix(".json").write_text(json.dumps({"stage":sys.argv[2],"exit":int(sys.argv[3]),"seconds":int(sys.argv[4]),"observed_at":datetime.datetime.now(datetime.timezone.utc).isoformat(),"log":p.name},ensure_ascii=False)+"\n")' "$log" "$titulo" "$rc" "$((SECONDS-inicio))"
  chmod 600 "$log" "${log%.log}.json" 2>/dev/null || true
  if (( rc == 0 )); then painel_linha OK "$titulo" "$((SECONDS-inicio)) s | log: ${log##*/}"
  else painel_linha FALHOU "$titulo" "exit $rc | log: $log"; fi
  painel_evento "LOG_END|$titulo|$rc" || return 1
  return "$rc"
}

falha() { printf '\n%s[!]%s %s\n' "$AIO_RED" "$C_RST" "$*" >&2; return 1; }
confirmar() { local r; painel_interagir read -r -p "$1 [s/N] " r && [[ "$r" == s || "$r" == S ]]; }
repo_correto() {
  local url
  url=$(git remote get-url origin) || return 1
  case "${url,,}" in
    https://github.com/servervpss/centraldark-os-bot|https://github.com/servervpss/centraldark-os-bot.git|git@github.com:servervpss/centraldark-os-bot.git|ssh://git@github.com/servervpss/centraldark-os-bot.git) ;;
    *) falha "O origin nao corresponde ao fork."; return 1 ;;
  esac
  [[ $(git branch --show-current) == main ]] || falha "Abra a branch main antes de publicar."
}
head_atual() { git rev-parse HEAD; }
tag_atual() { printf '%s:sha-%s\n' "$REGISTRO" "$(head_atual)"; }
versao() { bun -p 'require("./package.json").version'; }
appimage() { printf 'dist/CentralDark-%s-x86_64.AppImage\n' "$(versao)"; }
arvore_atual() (
  indice=$(mktemp) || exit 1
  rm -f "$indice"
  trap 'rm -f "$indice" "$indice.lock"' EXIT
  export GIT_INDEX_FILE="$indice"
  git read-tree HEAD && git add -A && git write-tree
)
main_publicada() {
  repo_correto || return
  [[ -z $(git status --porcelain) ]] || { falha "Existem alteracoes sem commit."; return 1; }
  local remoto
  remoto=$(git ls-remote origin refs/heads/main) || return
  [[ "${remoto%%[[:space:]]*}" == "$(head_atual)" ]] || falha "O commit local ainda nao e a MAIN do GitHub."
}
# Fonte unica: installFingerprint e postinstall do proprio sistema.
CD_DEPENDENCY_JS='import { installFingerprint, assertSupportedBunVersion } from "./scripts/prepare-dev-environment.ts";
import { readFileSync, existsSync } from "node:fs";
try {
  assertSupportedBunVersion(process.versions.bun);
  const fingerprint = installFingerprint(process.cwd());
  if (process.env.CD_DEPENDENCY_CHECK === "1") {
    const manifest = JSON.parse(readFileSync("package.json","utf8"));
    const expected = manifest.workspaces?.catalog?.vite;
    const installed = JSON.parse(readFileSync("node_modules/vite/package.json","utf8")).version;
    const exact = /^\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?$/;
    if (!exact.test(expected || "") || !exact.test(installed || "")) throw new Error("version");
    if (expected !== installed) {
      console.log("Vite instalado: " + installed + " | esperado: " + expected);
      process.exit(1);
    }
    if (readFileSync("node_modules/.openbot-install-stamp","utf8").trim() !== fingerprint ||
        !existsSync("node_modules/.bin/storybook") || !existsSync("node_modules/.bin/electron-builder")) {
      console.log("Recibo nativo das dependencias desatualizado ou incompleto.");
      process.exit(1);
    }
  }
  console.log(fingerprint);
} catch {
  console.log("Dependencias nativas ainda nao comprovadas.");
  process.exit(1);
}'
dependencias_fingerprint() {
  CD_DEPENDENCY_CHECK=0 bun -e "$CD_DEPENDENCY_JS"
}
dependencias_prova() {
  CD_DEPENDENCY_CHECK=1 bun -e "$CD_DEPENDENCY_JS"
}
sincronizar_dependencias() {
  local antes depois atual owner
  aio_detect_width
  if atual=$(dependencias_prova); then
    painel_linha OK "Dependencias" "Recibo nativo atual; sem reinstalacao."
    return 0
  fi
  painel_linha PENDENTE "Dependencias" "$atual"
  antes=$(dependencias_fingerprint) || return 1
  owner=$(stat -c %U "$DEV") || return 1
  # Manter o mesmo usuario da copia DEV para nao criar permissoes mistas.
  if [[ $(id -u) == 0 && "$owner" != root ]]; then
    [[ -d "$BASE/dev-home" && $(stat -c %U "$BASE/dev-home") == "$owner" ]] ||
      { falha "HOME do proprietario DEV ainda nao confirmado."; return 1; }
    executar_etapa "Dependencias do lockfile" runuser -u "$owner" -- env HOME="$BASE/dev-home" PATH="$PATH" bun install --frozen-lockfile || return 1
  else
    executar_etapa "Dependencias do lockfile" bun install --frozen-lockfile || return 1
  fi
  depois=$(dependencias_prova) || { falha "$depois"; return 1; }
  [[ "$antes" == "$depois" ]] || { falha "Lockfile ou manifesto mudou durante a instalacao."; return 1; }
  painel_linha OK "Dependencias" "Lockfile e recibo nativo conferidos."
}
preparo_valido() {
  local a h d extra arquivo atual
  [[ -f dist/.centraldark-preparo ]] || return 1
  read -r a h d extra < dist/.centraldark-preparo || return 1
  [[ "$d" =~ ^[0-9a-f]{64}$ && -z "$extra" ]] || return 1
  atual=$(dependencias_prova) || return 1
  [[ "$d" == "$atual" ]] || return 1
  arquivo=$(appimage) || return 1
  [[ -x "$arquivo" && "$a" == "$(arvore_atual)" ]] || return 1
  [[ "$h" == "$(sha256sum "$arquivo" | cut -d" " -f1)" ]]
}
visualizar() {
  painel_marco 1 START 1
  if curl -fsS --max-time 3 -o /dev/null http://127.0.0.1:6006/index.json; then
    painel_marco 1 REUSE
    echo "Storybook ja esta aberto na porta 6006. Use o encaminhamento de portas do VS Code."
  else
    painel_marco 1 DONE 1
    painel_marco 1 START 2
    sincronizar_dependencias || return 1
    painel_marco 1 DONE 2
    painel_marco 1 START 3
    bun run storybook --no-open || return $?
    if [[ "${CD_EXEC_WORKER:-0}" == 1 ]]; then curl -fsS --max-time 3 -o /dev/null http://127.0.0.1:6006/index.json || return 1; fi
    painel_marco 1 DONE 3
  fi
}
# Compositor único para execução e interação; consultas conservam suas subtelas.
painel_evento() {
  if [[ "${CD_EXEC_WORKER:-0}" == 1 ]]; then printf '%s\n' "$*" >&"$CD_EXEC_EVENT_FD"; else return 0; fi
}
painel_marco() { painel_evento "$*"; }
painel_interagir() {
  if [[ "${CD_EXEC_WORKER:-0}" != 1 || "${CD_EXEC_INTERACAO:-0}" == 1 ]]; then "$@"; return $?; fi
  local painel_ack painel_rc
  local CD_EXEC_INTERACAO=1
  painel_evento PAUSE || return 1
  IFS= builtin read -r -u "$CD_EXEC_ACK_FD" painel_ack || return 1
  [[ "$painel_ack" == ok ]] || return 1
  "$@"; painel_rc=$?
  painel_evento RESUME || return 1
  IFS= builtin read -r -u "$CD_EXEC_ACK_FD" painel_ack || return 1
  [[ "$painel_ack" == ok ]] || return 1
  return "$painel_rc"
}
painel_execucao() {
  local opcao="$1"
  if [[ -t 0 && -t 1 && "${TERM:-dumb}" != dumb ]] && command -v python3 >/dev/null; then
    python3 - "$BASE" "$DEV" "$MENU_ORIGEM" "$opcao" <<'PYEXEC'
import collections,colorsys,fcntl,os,pathlib,pty,re,selectors,signal,struct,subprocess,sys,termios,textwrap,time,tty,unicodedata,urllib.request
base,dev,menu=map(pathlib.Path,sys.argv[1:4]);menu=menu.resolve();option=int(sys.argv[4])
plans={
 1:("Ver Storybook",("Verificar servidor","Preparar dependências","Iniciar / acompanhar"),(20,30,50)),
 2:("Gerar aplicativo",("Sincronizar dependências","Compilar Storybook","Gerar aplicativo Linux","Verificar AppImage"),(15,35,35,15)),
 3:("Salvar MAIN",("Consultar origem","Registrar alterações","Enviar / confirmar MAIN"),(25,35,40)),
 4:("Empacotar Docker",("Validar MAIN e AppImage","Empacotar Docker","Conferir imagem"),(15,70,15)),
 5:("Publicar GHCR",("CI e OSV","Preparar imagem","Testar imagem","Publicar e verificar"),(20,25,25,30)),
 6:("Atualizar EasyPanel",("Validar integração e volume","Publicar imagem","Promover tag","Confirmar serviço"),(20,35,20,25)),
  7:("Atualizar TUDO",("Salvar MAIN","Identificar mudanças","Preparar componentes","Publicar e atualizar","Inventário e pacote"),(15,10,25,40,10)),
 9:("Configurar acessos",("GHCR","URL EasyPanel","Compose"),(35,35,30)),
 10:("Instalação incremental",("Plano e menu","Dependências APT","Docker e ferramentas","Repositório e dependências","Painel e integração","Inventário e pacote"),(10,15,20,20,25,10))}
label,names,weights=plans[option]
E="\x1b[";R=E+"0m";color=not os.getenv("NO_COLOR");motion=os.getenv("CD_NO_ANIMATION","0")!="1"
ansi=re.compile(r"\x1b\[[0-?]*[ -/]*[@-~]|\x1b\][^\x07\x1b]*(?:\x07|\x1b\\)")
sensitive=re.compile(r"token|password|authorization|secret|credential|api[_ -]?key|private[_ -]?key|bearer|cookie|https?://|(?:gh[pousr]_|github_pat_|sk-)[A-Za-z0-9_-]{12,}|/api/compose/deploy/",re.I)
subnames=("Compilar bundle","Dependências nativas","Download Electron","Extrair Electron","Empacotar AppImage")
subweights=(10,5,5,5,10)
sub=[None]*5;extracted=False;done=set();active=0;reuse=False;final=None
start=time.monotonic();wall_start=time.time();recent=collections.deque(maxlen=160)
detail="Iniciando verificação";engine="Sem medição parcial";metric=None
build_seen=set();build_done=set();layers=set();packages=set();log_path=None;log_title="";logs={}
native=False;manual=False;auto_pause=False
def clean(raw):
 line=ansi.sub("",raw.decode("utf-8","replace") if isinstance(raw,bytes) else raw).strip()
 if not line or sensitive.search(line) or any(ord(c)<32 or 127<=ord(c)<160 for c in line):return ""
 return line
def add(line):
 if not line:return
 layer=re.match(r"^([0-9a-f]{12,64}):\s",line,re.I)
 if layer:
  prefix=layer[1]+":"
  for i in range(len(recent)-1,-1,-1):
   if recent[i].startswith(prefix):
    recent[i]=line;return
 if not recent or recent[-1]!=line:recent.append(line)
def fresh(p):
 try:return p.is_file() and p.stat().st_mtime>=int(wall_start)
 except OSError:return False
def reset_metric():
 global engine,metric
 engine="Sem medição parcial";metric=None
 build_seen.clear();build_done.clear();layers.clear();packages.clear()
def measured(line,source=""):
 global engine,metric,extracted
 if not line:return
 low=line.lower()
 m=re.match(r"^#(\d+)\s+(.*)",line)
 if m:
  ident=m[1];build_seen.add(ident)
  if re.match(r"^(DONE|CACHED)\b",m[2]):build_done.add(ident)
  engine=f"BuildKit: {len(build_done)}/{len(build_seen)} marcos observados (total final desconhecido)"
  b=re.search(r"(\d+(?:\.\d+)?)\s*([kMGT]?i?B)\s*/\s*(\d+(?:\.\d+)?)\s*([kMGT]?i?B)",line,re.I)
  if b:
   def unit(x):
    n=" KMGT".index(x[0].upper()) if len(x)>1 and x[0].upper() in "KMGT" else 0
    return (1024 if "i" in x.lower() else 1000)**n
   total=float(b[3])*unit(b[4]);cur=float(b[1])*unit(b[2])
   if total>0 and 0<=cur<=total:metric=(f"BuildKit #{ident}: transferência",int(100*cur/total),b[0])
 elif re.search(r"\b(Pushed|Layer already exists)\s*$",line,re.I):
  layers.add(line.split(":",1)[0]);engine=f"GHCR: {len(layers)} camadas observadas concluídas (total não declarado)"
 elif (g:=re.search(r"^([0-9a-f]{12,64}):.*?(\d+(?:\.\d+)?)\s*([kMGT]?i?B)\s*/\s*(\d+(?:\.\d+)?)\s*([kMGT]?i?B)",line,re.I)):
  def layer_unit(u):
   n=" KMGT".index(u[0].upper()) if len(u)>1 and u[0].upper() in "KMGT" else 0
   return (1024 if "i" in u.lower() else 1000)**n
  cur=float(g[2])*layer_unit(g[3]);total=float(g[4])*layer_unit(g[5])
  if total>0 and 0<=cur<=total:metric=("GHCR camada "+g[1],int(100*cur/total),g[2]+" "+g[3]+" / "+g[4]+" "+g[5])
 elif re.search(r"\bdigest:\s*sha256:[0-9a-f]{64}\b",line,re.I):
  engine="GHCR: digest emitido; aguardando verificação do manifesto"
 elif low.startswith("setting up "):
  packages.add(line.split(" (",1)[0]);engine=f"APT: {len(packages)} pacotes configurados observados"
 elif "completed successfully" in low and "storybook" in low:engine="Storybook: conclusão informada pelo builder"
 g=re.search(r"(Counting objects|Compressing objects|Receiving objects|Resolving deltas|Writing objects):\s*(\d{1,3})%\s*\((\d+)/(\d+)\)",line,re.I)
 if g and int(g[4])>0 and int(g[3])<=int(g[4]) and int(g[2])<=100:metric=("Git: "+g[1],int(g[2]),g[3]+"/"+g[4])
 elif (g:=re.search(r"\bprogress:\s*\[\s*(\d{1,3})%\]",line,re.I)) and int(g[1])<=100:metric=("APT: progresso informado",int(g[1]),"")
 elif (g:=re.search(r"\blabel=(\S+)\s+progress=(\d{1,3})%(?:\s|$)",line,re.I)) and int(g[2])<=100:metric=(g[1],int(g[2]),"percentual do motor")
 elif (g:=re.search(r"\[\s*(\d+)/(\d+)\s*\]",line)) and ("resolving" in low or "installing" in low) and int(g[2])>0 and int(g[1])<=int(g[2]):metric=("Dependências: itens informados",100*int(g[1])//int(g[2]),g[1]+"/"+g[2])
 if source=="Aplicativo Linux":
  if re.search(r"\bpackaging\s+platform=linux\b",low):sub[0]=100
  if "completed installing native dependencies" in low:sub[1]=100
  g=re.search(r"\blabel=electron\s+progress=(\d{1,3})%",low)
  if g and int(g[1])<=100:sub[2]=max(sub[2] or 0,int(g[1]))
  if "downloaded electron zip extracted successfully" in low:extracted=True
  if extracted and fresh(dev/"dist/linux-unpacked/openbot"):sub[3]=100
  if re.search(r"\bbuilding\s+target=appimage\b",low):sub[4]=max(0,sub[4] or 0)
def scan_logs():
 for path,x in list(logs.items()):
  try:
   with path.open("rb") as f:
    f.seek(x["offset"]);chunk=f.read(262144);x["offset"]=f.tell()
   if not chunk:continue
   parts=re.split(rb"[\r\n]",chunk)
   for i,part in enumerate(parts):
    if not x["drop"]:
     x["tail"]+=part
     if len(x["tail"])>8192:x["tail"]=b"";x["drop"]=True
    if i<len(parts)-1:
     if not x["drop"]:
      line=clean(x["tail"]);add(line)
      if path==log_path:measured(line,x["title"])
     x["tail"]=b"";x["drop"]=False
  except OSError:pass
 if extracted and fresh(dev/"dist/linux-unpacked/openbot"):sub[3]=100
def event(line):
 global active,detail,engine,metric,reuse,log_path,log_title
 if line.startswith("LOG|"):
  _,name,raw=line.split("|",2);p=pathlib.Path(raw)
  try:
   if p.is_symlink() or p.resolve().parent!=(base/"logs").resolve() or not re.fullmatch(r"etapa-[A-Za-z0-9]+\.log",p.name) or not fresh(p):return
  except OSError:return
  scan_logs();log_path=p;log_title=name;logs.setdefault(p,{"title":name,"offset":0,"tail":b"","drop":False});reset_metric();return
 if line.startswith("LOG_END|"):
  scan_logs();log_title="";return
 m=re.fullmatch(r"([0-9]+) (START|DONE|REUSE)(?: ([0-9]+))?",line)
 if not m:return
 oid,kind,n=int(m[1]),m[2],int(m[3] or 0)
 if oid not in plans:return
 if oid!=option:
  if n and 1<=n<=len(plans[oid][1]):detail=f"{plans[oid][0]}: {plans[oid][1][n-1]}"+(" — concluída" if kind=="DONE" else "")
  elif kind=="REUSE":detail=f"{plans[oid][0]}: recibo reutilizado"
  return
 if kind=="REUSE":
  reuse=True;done.update(range(1,len(names)+1));active=0;detail="Recibo existente conferido; sem repetir trabalho.";return
 if not 1<=n<=len(names):return
 if kind=="START" and n==len(done)+1:
  active=n;detail=names[n-1];reset_metric()
 elif kind=="DONE" and n==active:
  done.add(n);active=0;detail=names[n-1]+" — concluída";metric=None
  if option==2 and n==3:sub[0]=sub[4]=100
def cellwidth(s):
 return sum(0 if unicodedata.combining(c) else 2 if unicodedata.east_asian_width(c) in ("W","F") else 1 for c in s)
def clip(s,w):
 out="";used=0
 for c in str(s):
  n=cellwidth(c)
  if used+n>w:break
  out+=c;used+=n
 return out
def pad(s,w):
 s=clip(s,w);return s+" "*max(0,w-cellwidth(s))
def ink(s,rgb):
 return E+"38;2;"+rgb+"m"+s+R if color else s
green="74;222;128"; gold="251;191;36"; cyan="56;189;248"; grey="150;156;165"; red="248;113;113"
def title(s,w):
 s=pad(s.center(w),w)
 return E+"41m"+E+"1;37m"+s+R if color else s
def rail(w,t):
 if not color:return "━"*w
 return "".join(ink("━",";".join(str(round(v*255)) for v in colorsys.hsv_to_rgb((i/max(1,w)+t*.10)%1,.75,1))) for i in range(w))
def bar(p,w,shade):
 n=int(w*max(0,min(100,p))/100)
 return ink("█"*n,shade)+ink("░"*(w-n),"91;94;102")
def percent():
 p=sum(weights[n-1] for n in done)
 if option==2 and active==3:p+=sum(w*(v or 0)/100 for w,v in zip(subweights,sub))
 if final==0 and len(done)==len(names):return 100
 if len(done)==len(names):return 100-weights[-1]
 return min(100-weights[-1],int(p))
def paths(w):
 rows=["CAMINHOS / ARTEFATOS"]
 items=[("Menu",menu),("Projeto",dev),("Log",log_path),("Lockfile",dev/"bun.lock")]
 if option in (1,2,4,5,6,7,10):items += [("Stamp",dev/"node_modules/.openbot-install-stamp"),("Storybook",dev/"storybook-static"),("Linux",dev/"dist/linux-unpacked"),("AppImage",next(iter(sorted((dev/"dist").glob("CentralDark-*-x86_64.AppImage"))),dev/"dist"))]
 if option in (4,5,6,7,9,10):items += [("Compose",dev/"docker/compose.yaml"),("Dockerfile",dev/"docker/Dockerfile")]
 if option in (7,10):items += [("Pacote",base/"centraldark-os-bot-install.tar.gz")]
 for key,path in items:rows.extend(textwrap.wrap(key+": "+(str(path) if path else "sem log nesta etapa"),max(1,w),break_long_words=True,break_on_hyphens=False))
 return rows
def frame(now,cols,lines):
 w=max(1,min(cols-1,124));h=max(1,lines-1);elapsed=int(now-start);p=percent()
 status="APROVADO" if final==0 and len(done)==len(names) else "FALHOU" if final is not None else "EM ANDAMENTO"
 shade=green if status=="APROVADO" else red if final is not None else gold
 spinner="✷✶✻✽"[int(now*10)%4] if motion else ">"
 rows=[title("⊙ CentralDark-OS-Bot ⊙",w),rail(w,now if motion else 0),ink(pad(f"OPÇÃO {option} · {label.upper()} | {status}",w),shade)]
 rows += [pad(f"Progresso ponderado: {p}% | {elapsed//60:02d}:{elapsed%60:02d} | {len(done)}/{len(names)} marcos",w),bar(p,w,shade)]
 if h>=15:
  for n,name in enumerate(names,1):
   complete=n in done and (n!=len(names) or final==0)
   lab="concluído" if complete else "FALHOU" if final is not None and final!=0 and active==n else "em curso" if active==n else "aguarda saída" if n in done else "aguardando"
   sym="✓" if complete else "✗" if final is not None and final!=0 and active==n else spinner if active==n else "○";c=green if complete else shade if active==n else grey
   if w>=72:rows.append(ink(pad(f"{sym} {n}. {name}",36),c)+bar(100 if complete else 0,w-52,c)+" "+ink(pad(lab,15),c))
   else:rows.append(ink(pad(f"{sym} {n}. {name} · {lab}",w),c))
 if option==2 and h>=27:
  rows.append(ink(pad("DETALHES LINUX · marcos do builder",w),cyan))
  for name,v in zip(subnames,sub):
   lab="sem medição" if v is None else f"{v}%"
   if w>=62:rows.append(ink(pad(name,25),grey)+bar(v or 0,w-42,green if v==100 else gold)+" "+pad(lab,16))
   else:rows.append(pad(name+": "+lab,w))
 rows.append(ink(pad(engine,w),cyan))
 if metric:
  name,v,extra=metric;rows.extend([pad(f"{name}: {v}% {extra}",w),bar(v,w,gold)])
 rows.append(ink(pad("SAÍDA DO PROCESSO · últimos eventos",w),cyan))
 footer=[ink(pad(detail,w),shade),rail(w,now if motion else 0),title("⊙ Feito por CentralDark ⊙",w),pad("Enter: voltar ao painel" if final is not None else "Ctrl+C: interromper | Ctrl+T: interação nativa sem captura",w)]
 budget=max(0,h-len(rows)-len(footer))
 if w>=100 and budget>=6:
  left=int(w*.60);right=w-left-3;ps=paths(right);tail=list(recent)[-budget:]
  for i in range(budget):rows.append(pad(tail[i] if i<len(tail) else "",left)+ink(" │ ",cyan)+ink(pad(ps[i] if i<len(ps) else "",right),grey))
 else:
  n=max(0,budget-1);tail=list(recent)[-n:] if n else []
  rows.extend(pad(x,w) for x in tail);rows.extend(" "*w for _ in range(n-len(tail)))
  if budget:rows.append(ink(pad("Log: "+(str(log_path) if log_path else "sem arquivo nesta etapa"),w),grey))
 if len(rows)+len(footer)>h:rows=rows[:max(0,h-len(footer))]
 return E+"H"+"\r\n".join(E+"2K"+x for x in (rows+footer)[-h:])+E+"J"
def stop_child(proc):
 if proc is None or proc.poll() is not None:return
 for sig,timeout in ((signal.SIGINT,4),(signal.SIGTERM,2),(signal.SIGKILL,2)):
  try:os.killpg(proc.pid,sig)
  except ProcessLookupError:break
  try:proc.wait(timeout=timeout);break
  except subprocess.TimeoutExpired:continue
def interrupted(*_):raise KeyboardInterrupt
proc=None;event_r=event_w=ack_r=ack_w=master=slave=tfd=None
old_tty=None;entered=False;rc=1;last_frame=""
buffers={"event":b"","output":b""};overflow=False
def write(s):
 data=s.encode("utf-8") if isinstance(s,str) else s
 while data:data=data[os.write(tfd,data):]
def set_native(v):
 global native,last_frame,overflow
 if v==native:return
 native=v;buffers["output"]=b"";overflow=False
 if native:
  dim=os.get_terminal_size(tfd);w=max(1,dim.columns-1)
  write(R+E+"?25h"+E+"2J"+E+"H"+title("⊙ CentralDark-OS-Bot ⊙",w)+"\r\nInteração nativa protegida · sem captura desta entrada\r\n")
  for line in list(recent)[-max(0,min(6,dim.lines-5)):]:write(clip(line,w)+"\r\n")
 else:write(R+E+"?25l"+E+"2J");last_frame=""
def output(chunk):
 global overflow
 if native:write(chunk);return
 parts=re.split(rb"[\r\n]",chunk)
 for i,part in enumerate(parts):
  if not overflow:
   buffers["output"]+=part
   if len(buffers["output"])>8192:buffers["output"]=b"";overflow=True
  if i<len(parts)-1:
   if not overflow:
    line=clean(buffers["output"])
    if not log_title or re.match(r"^(?:OK\b|PENDENTE\b|FALHOU\b|APROVADO:|\[!\]|▶)",line):add(line)
    if not log_title:measured(line)
   buffers["output"]=b"";overflow=False
def drain():
 while True:
  try:chunk=os.read(master,65536)
  except (BlockingIOError,OSError):return
  if not chunk:return
  output(chunk)
signal.signal(signal.SIGTERM,interrupted);signal.signal(signal.SIGHUP,interrupted)
try:
 tfd=os.open("/dev/tty",os.O_RDWR);old_tty=termios.tcgetattr(tfd)
 master,slave=pty.openpty();termios.tcsetattr(slave,termios.TCSANOW,old_tty)
 fcntl.ioctl(slave,termios.TIOCSWINSZ,fcntl.ioctl(tfd,termios.TIOCGWINSZ,b"\0"*8))
 event_r,event_w=os.pipe();ack_r,ack_w=os.pipe()
 env=dict(os.environ,CD_EXEC_WORKER="1",CD_EXEC_OPTION=str(option),CD_EXEC_EVENT_FD=str(event_w),CD_EXEC_ACK_FD=str(ack_r),NO_COLOR="1",CD_NO_ANIMATION="1",CENTRALDARK_BOT_ROOT=str(base))
 proc=subprocess.Popen(["bash",str(menu),"--painel-worker"],stdin=slave,stdout=slave,stderr=slave,env=env,start_new_session=True,preexec_fn=lambda:fcntl.ioctl(0,termios.TIOCSCTTY,0),pass_fds=(event_w,ack_r,9))
 for fd in (slave,event_w,ack_r):os.close(fd)
 slave=event_w=ack_r=None
 os.set_blocking(master,False);tty.setraw(tfd);write(E+"?1049h"+E+"?25l"+E+"2J");entered=True
 exit_seen=None;last_scan=0;last_dim=None;last_health=0
 with selectors.DefaultSelector() as poll:
  poll.register(event_r,selectors.EVENT_READ,"event");poll.register(master,selectors.EVENT_READ,"output");poll.register(tfd,selectors.EVENT_READ,"input")
  while True:
   for key,_ in poll.select(.12 if motion else .3):
    k=key.data
    try:chunk=os.read(key.fd,65536)
    except BlockingIOError:continue
    except OSError:chunk=b""
    if not chunk:
     if k=="input":raise KeyboardInterrupt
     poll.unregister(key.fileobj);continue
    if k=="output":output(chunk)
    elif k=="event":
     data=buffers["event"]+chunk;parts=data.split(b"\n");buffers["event"]=parts.pop()[-8192:]
     for raw in parts:
      line=raw.decode("utf-8","replace")
      if line=="PAUSE":
       drain();auto_pause=True;set_native(True);os.write(ack_w,b"ok\n")
      elif line=="RESUME":
       drain();auto_pause=False;manual=False;set_native(False);os.write(ack_w,b"ok\n")
      else:event(line)
    elif k=="input":
     if b"\x14" in chunk and not auto_pause:
      manual=not manual;set_native(manual);chunk=chunk.replace(b"\x14",b"")
     if native:
      if chunk:os.write(master,chunk)
     elif b"\x03" in chunk or b"\x04" in chunk:raise KeyboardInterrupt
   now=time.monotonic()
   dim=os.get_terminal_size(tfd)
   if dim!=last_dim:
    try:fcntl.ioctl(master,termios.TIOCSWINSZ,struct.pack("HHHH",dim.lines,dim.columns,0,0))
    except OSError:pass
    last_dim=dim
   if not native:
    if option==1 and active==3 and now-last_health>=3:
     last_health=now
     try:
      with urllib.request.urlopen("http://127.0.0.1:6006/index.json",timeout=.25) as resp:
       if resp.status==200:engine="Storybook: HTTP 200 — serviço ativo; Ctrl+C encerra esta execução"
     except (OSError,ValueError):pass
    if now-last_scan>=.35:scan_logs();last_scan=now
    current=frame(now,dim.columns,dim.lines)
    if current!=last_frame:write(current);last_frame=current
   if proc.poll() is not None:
    if exit_seen is None:exit_seen=now
    if not any(k.data!="input" for k in poll.get_map().values()) or now-exit_seen>1.5:break
  drain()
 rc=proc.wait();set_native(False);scan_logs()
 if rc==0 and len(done)!=len(names):rc=1;detail="Saída 0 sem todos os marcos; confira a opção 11."
 elif rc==0:
  detail="Recibo reutilizado; sem repetir trabalho." if reuse else "Todos os marcos e saída 0 confirmados."
  if option==9:detail="Configuração concluída; publicação ainda requer prova."
  if option==10:detail="Instalação base concluída; primeira implantação ainda requer prova."
 else:detail=f"Etapa interrompida — exit {rc}; confira o destino antes de repetir."
 final=rc;dim=os.get_terminal_size(tfd);write(frame(time.monotonic(),dim.columns,dim.lines))
 while True:
  b=os.read(tfd,1)
  if b in (b"\r",b"\n",b"\x03",b"\x04",b""):break
except KeyboardInterrupt:
 rc=130;stop_child(proc)
except Exception as exc:
 rc=1;stop_child(proc)
 if entered:write(R+E+"?25h"+E+"2J"+E+"H"+"Falha no acompanhamento: "+type(exc).__name__+"\r\n")
finally:
 stop_child(proc)
 if entered:
  try:write(R+E+"?25h"+E+"?1049l")
  except OSError:pass
 if old_tty is not None:
  try:termios.tcsetattr(tfd,termios.TCSANOW,old_tty)
  except OSError:pass
 for fd in (event_r,event_w,ack_r,ack_w,master,slave,tfd):
  if fd is not None:
   try:os.close(fd)
   except OSError:pass
sys.exit(rc if 0<=rc<=255 else 1)
PYEXEC
  else
    executar_opcao "$opcao"
  fi
}

preparar() {
  repo_correto || return
  if preparo_valido && { [[ "${CD_EXEC_WORKER:-0}" != 1 ]] || [[ -s storybook-static/index.html ]]; }; then
    painel_marco 2 REUSE
    echo "Preparacao ja aprovada para os arquivos atuais."
    return 0
  fi
  local antes depois arquivo inicio h deps final_deps
  painel_marco 2 START 1
  sincronizar_dependencias || return 1
  deps=$(dependencias_prova) || return 1
  painel_marco 2 DONE 1
  antes=$(arvore_atual) || return
  inicio=$(date +%s)
  git diff --check HEAD || return
  painel_marco 2 START 2
  executar_etapa "Storybook" env OPENBOT_STORYBOOK_CHECK=true bun run build-storybook || return
  if [[ "${CD_EXEC_WORKER:-0}" == 1 ]]; then
    [[ -s storybook-static/index.html && $(stat -c %Y storybook-static/index.html) -ge "$inicio" ]] || { falha "Saida Storybook nova nao confirmada."; return 1; }
  fi
  painel_marco 2 DONE 2
  painel_marco 2 START 3
  executar_etapa "Aplicativo Linux" bun run dist:linux || return
  arquivo=$(appimage) || return
  [[ -x "$arquivo" && $(stat -c %Y "$arquivo") -ge "$inicio" ]] || { falha "AppImage novo nao confirmado."; return 1; }
  painel_marco 2 DONE 3
  painel_marco 2 START 4
  final_deps=$(dependencias_prova) || return 1
  [[ "$deps" == "$final_deps" ]] || { falha "Dependencias mudaram durante a compilacao."; return 1; }
  depois=$(arvore_atual) || return
  [[ "$antes" == "$depois" ]] || { falha "O codigo mudou durante a compilacao; confira antes de publicar."; return 1; }
  h=$(sha256sum "$arquivo" | cut -d' ' -f1) || return 1
  git check-ignore -q dist/.centraldark-preparo || { falha "Pasta de artefatos nao esta ignorada pelo Git."; return 1; }
  printf '%s %s %s\n' "$depois" "$h" "$deps" > dist/.centraldark-preparo || return 1
  if [[ "${CD_EXEC_WORKER:-0}" == 1 ]]; then preparo_valido || return 1; fi
  painel_marco 2 DONE 4
  echo "APROVADO: Storybook e AppImage."
}
revisar_alteracoes_main() {
  git status --short || return 1
  confirmar "Todos os arquivos acima foram aprovados, e o Hermes encerrou a edicao?"
}
salvar_main() {
  painel_marco 3 START 1
  repo_correto || return
  git fetch --progress origin main || return
  git merge-base --is-ancestor FETCH_HEAD HEAD || { falha "MAIN remota mudou; reconciliar sem sobrescrever."; return 1; }
  painel_marco 3 DONE 1
  painel_marco 3 START 2
  if [[ -n $(git status --porcelain) ]]; then
    painel_interagir revisar_alteracoes_main || return 1
    local mensagem antes
    antes=$(arvore_atual) || return
    painel_interagir read -r -p "Mensagem do commit [Atualizacao CentralDark]: " mensagem || return
    git add -A && git diff --cached --check || return
    [[ "$(git write-tree)" == "$antes" && "$(arvore_atual)" == "$antes" ]] || { falha "Os arquivos mudaram durante a preparacao."; return 1; }
    # Mantem hooks, verificacoes e regras do GitHub. Nunca usa --force ou --no-verify.
    painel_interagir git commit -m "${mensagem:-Atualizacao CentralDark}" || return
  fi
  [[ -z $(git status --porcelain) ]] || { falha "Ainda existem alteracoes locais."; return 1; }
  painel_marco 3 DONE 2
  painel_marco 3 START 3
  if [[ "$(head_atual)" != "$(git rev-parse FETCH_HEAD)" ]]; then
    git push --progress origin main || return
  fi
  main_publicada || return
  painel_marco 3 DONE 3
  echo "APROVADO: MAIN publicada em $(head_atual)."
}
criar_imagem() (
  painel_marco 4 START 1
  main_publicada || exit 1
  preparo_valido || preparar || exit 1
  main_publicada || exit 1
  local ref arquivo h sha v ctx
  ref=$(tag_atual); arquivo=$(appimage); sha=$(head_atual); v=$(versao)
  h=$(sha256sum "$arquivo" | cut -d' ' -f1) || exit 1
  if [[ $(docker image inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}} {{index .Config.Labels "io.centraldark.appimage.sha256"}}' "$ref" 2>/dev/null) == "$sha $h" ]]; then
    painel_marco 4 REUSE
    echo "Imagem ja criada para este commit."; exit 0
  fi
  painel_marco 4 DONE 1
  painel_marco 4 START 2
  ctx=$(mktemp -d) || exit 1
  trap 'rm -f "$ctx/OpenBot.AppImage"; rmdir "$ctx"' EXIT
  cp "$arquivo" "$ctx/OpenBot.AppImage" &&
  executar_etapa "Imagem Docker" docker build --progress=plain -f docker/Dockerfile --build-arg "VERSION=$v" --build-arg "REVISION=$sha" \
    --label "org.opencontainers.image.source=https://github.com/$REPO" \
    --label "io.centraldark.appimage.sha256=$h" -t "$ref" "$ctx" || exit 1
  painel_marco 4 DONE 2
  painel_marco 4 START 3
  [[ $(docker image inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$ref") == "$sha" ]] || exit 1
  painel_marco 4 DONE 3
  echo "APROVADO: imagem $ref."
)
gates_snapshot() {
  local sha="$1"
  python3 - "$REPO" "$sha" <<'PYGATES'
import json,subprocess,sys
repo,sha=sys.argv[1:];checks=[];page=1
try:
 while True:
  r=subprocess.run(["gh","api",f"repos/{repo}/commits/{sha}/check-runs?per_page=100&page={page}"],capture_output=True,text=True,timeout=30)
  if r.returncode:sys.exit(3)
  d=json.loads(r.stdout);batch=d["check_runs"];checks.extend(batch)
  if len(checks)>=d["total_count"]:break
  if not batch or page>=20:sys.exit(3)
  page+=1
except (OSError,ValueError,KeyError,subprocess.TimeoutExpired):sys.exit(3)
estados=[]
for nome in ("All required checks pass","OSV-Scanner"):
 cs=[c for c in checks if c.get("name")==nome and c.get("app",{}).get("slug")=="github-actions"]
 c=max(cs,key=lambda x:x["id"]) if cs else {}
 e=c.get("conclusion") or c.get("status") or "ausente"
 estados.append(e)
 label="OK" if e=="success" else "PENDENTE" if e in ("ausente","queued","in_progress","requested","waiting","pending") else "FALHOU"
 print(f"{label:8} {nome}: {e}")
if all(e=="success" for e in estados): sys.exit(0)
if any(e not in ("success","ausente","queued","in_progress","requested","waiting","pending") for e in estados): sys.exit(1)
sys.exit(2)
PYGATES
}
mostrar_gates() {
  local linha
  while IFS= read -r linha; do
    case "$linha" in
      OK*) printf '  %s%s%s\n' "$AIO_GREEN" "$linha" "$C_RST" ;;
      PENDENTE*) printf '  %s%s%s\n' "$AIO_YELLOW" "$linha" "$C_RST" ;;
      FALHOU*) printf '  %s%s%s\n' "$AIO_RED" "$linha" "$C_RST" ;;
      *) printf '  %s\n' "$linha" ;;
    esac
  done <<< "$1"
}
gates() {
  local sha resposta rc ultima="" runs remoto pedido=0
  local limite=$((SECONDS+1800))
  sha=$(head_atual) || return 1
  printf '%s\n' "Verificacoes GitHub | commit: ${sha:0:12}"
  while (( SECONDS <= limite )); do
    resposta=$(gates_snapshot "$sha"); rc=$?
    if [[ "$resposta" != "$ultima" ]]; then mostrar_gates "$resposta"; ultima="$resposta"; fi
    if (( rc == 0 )); then main_publicada; return $?; fi
    if (( rc == 1 )); then
      printf '%s\n' "Falha real. Consulte Actions do commit: $sha"
      return 1
    fi
    if (( rc == 3 )); then falha "Consulta GitHub nao confirmada."; return 1; fi
    if [[ "$resposta" == *"OSV-Scanner: ausente"* ]] && (( pedido == 0 )); then
      runs=$(timeout 30 gh api "repos/$REPO/actions/workflows/vulnerability-scan.yml/runs?head_sha=$sha&per_page=10" --jq '.total_count') || return 1
      if [[ "$runs" == 0 ]]; then
        main_publicada || return 1
        echo "OSV nao iniciou para este commit. Solicitando o workflow oficial."
        gh workflow run vulnerability-scan.yml --repo "$REPO" --ref main || return 1
      fi
      pedido=1
    fi
    # Nao recompila, nao repete disparos nem promove enquanto as provas faltam.
    sleep 20
  done
  falha "CI ainda pendente apos o limite de 30 minutos. Opcao 7 retoma sem repetir o build validado."
}

testar_imagem() (
  local ref id cid nome estado v pronto=0
  ref=$(tag_atual); v=$(versao)
  id=$(docker image inspect --format '{{.Id}}' "$ref") || exit 1
  if [[ -f dist/.centraldark-imagem-testada && $(cat dist/.centraldark-imagem-testada) == "$id" ]]; then
    echo "Teste de inicializacao ja aprovado."; exit 0
  fi
  nome="centraldarkbot-teste-$$"
  cid=$(docker run --detach --name "$nome" --shm-size 1g --security-opt seccomp=docker/seccomp.json --security-opt no-new-privileges:true "$ref") || exit 1
  # Somente este teste temporario; nao monta dados nem portas de producao.
  trap 'docker stop --time 60 "$cid" >/dev/null 2>&1 || true; docker rm -v "$cid" >/dev/null 2>&1 || true' EXIT
  for ((i=0;i<120;i++)); do
    if docker exec "$cid" test -S /run/openbot/control.sock 2>/dev/null; then
      estado=$(docker exec "$cid" openbot status 2>/dev/null) || estado=
      if { grep -Fxq "OpenBot $v" <<<"$estado" || grep -Fxq "CentralDark $v" <<<"$estado"; } &&
        grep -Fxq "Account: signed out. Sign in with: openbot login" <<<"$estado"; then pronto=1; break; fi
    fi
    [[ $(docker inspect --format '{{.State.Running}}' "$cid" 2>/dev/null) == true ]] || break
    sleep 1
  done
  [[ "$pronto" == 1 ]] || { falha "A imagem nao iniciou conforme o teste oficial."; exit 1; }
  docker stop --time 60 "$cid" >/dev/null && [[ $(docker inspect --format '{{.State.ExitCode}}' "$cid") == 0 ]] || exit 1
  docker rm -v "$cid" >/dev/null || exit 1
  trap - EXIT
  printf '%s\n' "$id" > dist/.centraldark-imagem-testada
  echo "APROVADO: imagem iniciou e encerrou. Teste removido."
)
verificar_manifesto_imagem() {
  local ref="$1" digest plataforma local_plataforma
  digest=$(docker buildx imagetools inspect --format '{{json .Manifest}}' "$ref" 2>/dev/null |
    python3 -c 'import json,sys; print(json.load(sys.stdin).get("digest",""))') || return 1
  [[ "$digest" =~ ^sha256:[0-9a-f]{64}$ ]] || return 1
  plataforma=$(docker buildx imagetools inspect --raw "$ref" 2>/dev/null |
    python3 -c 'import json,sys; d=json.load(sys.stdin); a=[x["digest"] for x in d.get("manifests",[]) if x.get("platform",{}).get("os")=="linux" and x.get("platform",{}).get("architecture")=="amd64"]; sys.exit(1) if len(a)!=1 else print(a[0])') || return 1
  local_plataforma=$(docker image inspect --platform linux/amd64 --format '{{.Id}}' "$ref" 2>/dev/null) || return 1
  [[ "$plataforma" =~ ^sha256:[0-9a-f]{64}$ && "$local_plataforma" == "$plataforma" ]] || return 1
  docker image inspect --format '{{json .RepoDigests}}' "$ref" |
    python3 -c 'import json,sys; sys.exit(0 if sys.argv[1] in json.load(sys.stdin) else 1)' "$REGISTRO@$digest" || return 1
  printf 'Digest remoto confirmado: %s | linux/amd64: %s\n' "$digest" "$plataforma"
}
publicar_imagem() {
  painel_marco 5 START 1
  main_publicada || return
  gates || return 1
  painel_marco 5 DONE 1
  painel_marco 5 START 2
  criar_imagem || return
  painel_marco 5 DONE 2
  painel_marco 5 START 3
  testar_imagem || return
  painel_marco 5 DONE 3
  painel_marco 5 START 4
  local ref id
  ref=$(tag_atual); id=$(docker image inspect --format '{{.Id}}' "$ref") || return
  if [[ -f dist/.centraldark-imagem-publicada && $(cat dist/.centraldark-imagem-publicada) == "$id" ]] &&
    verificar_manifesto_imagem "$ref"; then
    painel_marco 5 DONE 4
    echo "Imagem ja publicada."; return 0
  fi
  docker push "$ref" || { falha "Publicacao recusada ou falhou. Confira a identidade e as permissoes do pacote."; return 1; }
  verificar_manifesto_imagem "$ref" || { falha "Digest remoto nao corresponde a imagem local."; return 1; }
  printf '%s\n' "$id" > dist/.centraldark-imagem-publicada
  painel_marco 5 DONE 4
  echo "APROVADO: imagem publicada no GHCR."
}
compose_pronto() {
  docker compose -f docker/compose.yaml config --format json | python3 -c '
import json,sys
d=json.load(sys.stdin); s=d["services"]["openbot"]
ok=s.get("image")=="ghcr.io/servervpss/centraldark-os-bot:producao" and s.get("pull_policy")=="always" and not s.get("build")
ok=ok and any(isinstance(m,dict) and m.get("source")=="openbot-data" and m.get("target")=="/data" for m in s.get("volumes",[]))
sys.exit(0 if ok else 1)
' || falha "EasyPanel ainda precisa apontar para a imagem propria, com pull_policy: always e o mesmo volume."
}
# Configuracao inicial do mesmo menu. Nunca dispara webhook durante a configuracao.
ghcr_configurado() {
  python3 -c '
import json,os,pathlib,sys
p=pathlib.Path(os.environ.get("DOCKER_CONFIG",str(pathlib.Path.home()/".docker")))/"config.json"
try:
 d=json.loads(p.read_text()); a=d.get("auths",{}); h=d.get("credHelpers",{})
 ok=any(k in a or k in h for k in ("ghcr.io","https://ghcr.io")) or bool(d.get("credsStore"))
except (OSError,ValueError): ok=False
sys.exit(0 if ok else 1)
'
}
diagnosticar_ghcr() {
  python3 - <<'PYGHCR'
import base64,json,os,pathlib,subprocess,sys,urllib.request,urllib.error
p=pathlib.Path(os.environ.get("DOCKER_CONFIG",str(pathlib.Path.home()/".docker")))/"config.json"
try:
 d=json.loads(p.read_text()); entry=d.get("auths",{}).get("ghcr.io") or d.get("auths",{}).get("https://ghcr.io") or {}
 helper=d.get("credHelpers",{}).get("ghcr.io") or d.get("credsStore")
 if entry.get("auth"): user,secret=base64.b64decode(entry["auth"]).decode().split(":",1)
 elif helper:
  r=subprocess.run(["docker-credential-"+helper,"get"],input="ghcr.io\n",text=True,capture_output=True,timeout=10)
  if r.returncode: raise ValueError()
  v=json.loads(r.stdout);user,secret=v["Username"],v["Secret"]
 else: print("GHCR: credencial ausente.");sys.exit(1)
 if not user or not secret: raise ValueError()
 req=urllib.request.Request("https://api.github.com/user",headers={"Authorization":"Bearer "+secret,"User-Agent":"centraldarkbot-diagnostic","Accept":"application/vnd.github+json"})
 try:
  with urllib.request.urlopen(req,timeout=15) as r:
   identity=json.load(r).get("login",""); scopes=r.headers.get("X-OAuth-Scopes")
 except urllib.error.HTTPError as e:
  print("GHCR: credencial inválida." if e.code==401 else "GHCR: autenticação não comprovada (HTTP %s)."%e.code);sys.exit(1)
 if identity.lower()!=user.lower(): print("GHCR: identidade do Docker difere da credencial.");sys.exit(1)
 if scopes is None: print("GHCR: permissão não comprovada; escopos indisponíveis.");sys.exit(1)
 if "write:packages" not in {x.strip() for x in scopes.split(",")}:
  print("GHCR: permissão insuficiente; falta write:packages.");sys.exit(1)
 print("GHCR: credencial válida para %s, com write:packages; permissão do pacote requer prova de publicação."%identity)
except FileNotFoundError: print("GHCR: credencial ausente.");sys.exit(1)
except (ValueError,KeyError,OSError,subprocess.SubprocessError,urllib.error.URLError):
 print("GHCR: credencial ou acesso não comprovado.");sys.exit(1)
PYGHCR
}
url_deploy_valida() {
  printf '%s' "$1" | python3 -c '
import re,sys,urllib.parse
try:
 u=urllib.parse.urlsplit(sys.stdin.read())
 ok=(u.scheme=="https" and bool(u.hostname) and not u.username and not u.password and not u.query and not u.fragment and bool(re.fullmatch(r"/api/compose/deploy/[A-Za-z0-9_-]+",u.path)) and bool(re.fullmatch(r"[A-Za-z0-9.-]+",u.hostname)))
except ValueError:ok=False
sys.exit(0 if ok else 1)
'
}

ler_url_deploy() {
  local arquivo="$BASE/.easypanel-deploy-url" url
  [[ -f "$arquivo" && ! -L "$arquivo" && $(stat -c %a "$arquivo") == 600 && $(stat -c %u "$arquivo") == "$(id -u)" ]] || return 1
  IFS= read -r url < "$arquivo" || return 1
  url_deploy_valida "$url" || return 1
  printf '%s' "$url"
}
gravar_url_deploy() (
  url_deploy_valida "$1" || exit 1
  umask 077
  local tmp
  tmp=$(mktemp "$BASE/.deploy-url.XXXXXX") || exit 1
  trap 'rm -f "$tmp"' EXIT
  printf '%s\n' "$1" > "$tmp" &&
    chmod 600 "$tmp" &&
    mv -fT "$tmp" "$BASE/.easypanel-deploy-url"
)
gh_tem_packages() {
  gh api -i user | python3 -c '
import sys
for line in sys.stdin:
 if line.lower().startswith("x-oauth-scopes:"):
  scopes={s.strip() for s in line.split(":",1)[1].split(",")}
  sys.exit(0 if "write:packages" in scopes else 1)
sys.exit(1)
'
}
login_ghcr() {
  local usuario token
  if gh auth status >/dev/null 2>&1; then
    if ! gh_tem_packages; then
      echo "O gh da VPS ja esta autenticado; falta write:packages."
      if confirmar "Autorizar write:packages pelo gh agora?"; then
        painel_interagir gh auth refresh -h github.com -s write:packages || return 1
      fi
    fi
    if gh_tem_packages; then
      usuario=$(gh api user --jq .login) || return 1
      if gh auth token | docker login ghcr.io -u "$usuario" --password-stdin; then
        echo "GHCR: login aceito com a credencial do gh."; return 0
      fi
    fi
  fi
  echo "Se o gh nao autorizar o registro, use um token classic com write:packages."
  painel_interagir read -r -p "Usuario GitHub: " usuario || return 1
  [[ "$usuario" =~ ^[a-zA-Z0-9-]+$ ]] || return 1
  painel_interagir read -rs -p "Token GitHub (entrada oculta): " token || return 1
  echo
  [[ -n "$token" ]] || return 1
  if ! printf '%s\n' "$token" | docker login ghcr.io -u "$usuario" --password-stdin; then
    unset token; return 1
  fi
  unset token
}
configurar_compose() {
  repo_correto || return 1
  [[ -z $(git status --porcelain -- docker/compose.yaml) ]] || { falha "Compose tem alteracoes locais; preservar e revisar."; return 1; }
  confirmar "Preparar compose.yaml para nossa imagem (mesmo servico e volume)?" || return 1
  python3 -c '
import pathlib,sys,tempfile,os
p=pathlib.Path("docker/compose.yaml")
old=p.read_text()
a="    image: ghcr.io/openbot-hub/openbot:latest\n"
b="    image: ghcr.io/servervpss/centraldark-os-bot:producao\n    pull_policy: always\n"
if old.count(a)!=1 or "pull_policy:" in old or "openbot-data:/data" not in old:
 sys.exit("Compose diferente da referencia; preservar e revisar.")
n=old.replace(a,b,1)
fd,tmp=tempfile.mkstemp(prefix=".compose-",dir=p.parent)
try:
 with os.fdopen(fd,"w") as f: f.write(n)
 os.chmod(tmp,p.stat().st_mode & 0o777)
 os.replace(tmp,p)
finally:
 if os.path.exists(tmp): os.unlink(tmp)
' || return 1
  compose_pronto || return 1
  git diff -- docker/compose.yaml
  echo "Compose preparado LOCALMENTE. A opcao 7 registra na MAIN antes de publicar."
}
solicitar_url_deploy() {
  echo "EasyPanel: Deployments > Refresh Deploy Token. Copie a URL nova sem mostrar na captura."
  read -rs -p "Deployment Trigger URL (entrada oculta): " url || return 1
  echo
}
configurar_integracao() {
  painel_marco 9 START 1
  local url
  printf '%sCONFIGURAR GITHUB + EASYPANEL%s\n' "$AIO_CYAN" "$C_RST"
  if ! diagnosticar_ghcr; then
    confirmar "Configurar GHCR?" || return 1
    painel_interagir login_ghcr || { falha "Login GHCR nao confirmado."; return 1; }
    diagnosticar_ghcr || return 1
  fi
  if verificar_manifesto_imagem "$(tag_atual)" >/dev/null 2>&1 && [[ -f dist/.centraldark-imagem-publicada ]] && [[ $(cat dist/.centraldark-imagem-publicada) == "$(docker image inspect --format '{{.Id}}' "$(tag_atual)" 2>/dev/null)" ]]; then
    echo "GHCR: publicacao comprovada pelo recibo e digest."
  else
    echo "GHCR: publicacao ainda nao comprovada; recusa exige consulta do resultado da opcao 5."
  fi
  painel_marco 9 DONE 1
  painel_marco 9 START 2
  if ! ler_url_deploy >/dev/null; then
    painel_interagir solicitar_url_deploy || return 1
    gravar_url_deploy "$url" || { falha "URL invalida ou nao foi possivel guardar."; return 1; }
    unset url
    echo "URL guardada com permissao 600; nenhum deploy disparado."
  else
    echo "Deployment Trigger URL: ja guardada."
  fi
  painel_marco 9 DONE 2
  painel_marco 9 START 3
  if ! compose_pronto; then configurar_compose || return 1; fi
  painel_marco 9 DONE 3
  echo "Configuracao inicial pronta. Nenhuma imagem publicada nem deploy disparado."
}
integracao_pronta() {
  ghcr_configurado && ler_url_deploy >/dev/null && compose_pronto
}
# Classifica somente caminhos comprovadamente exclusivos do Web ou do menu.
# Uma dependencia compartilhada exige analise adicional; nunca presumir Web-only.
plano_delta_web() {
  local base="$1" lista caminho web=0
  git cat-file -e "${base}^{commit}" 2>/dev/null || { echo DESCONHECIDO; return 1; }
  git merge-base --is-ancestor "$base" HEAD 2>/dev/null || { echo DESCONHECIDO; return 1; }
  [[ -z $(git status --porcelain) ]] || { echo DESCONHECIDO; return 1; }
  lista=$(git diff --name-only --no-renames "$base" HEAD) || return 1
  while IFS= read -r caminho; do
    [[ -n "$caminho" ]] || continue
    case "$caminho" in
      apps/web/*) web=1 ;;
      scripts/centraldark-menu.sh|scripts/test-centraldark-menu.sh|docs/centraldark-installer.md) ;;
      *) echo REVALIDAR; return 0 ;;
    esac
  done <<< "$lista"
  if (( web )); then echo WEB; else echo SEM_MUDANCA_WEB; fi
}

# Publica apenas assets no Worker existente. A versao antiga permanece para rollback.
publicar_web() (
  local etapa owner antes depois versao ativa resposta principal css local_hash remoto_hash sha
  main_publicada && gates || exit 1
  sha=$(head_atual) || exit 1
  command -v cloudflare >/dev/null 2>&1 || { falha "Cloudflare CLI ausente."; exit 1; }
  [[ -f apps/web/public/_redirects ]] || { falha "Redirecionamento Web ausente."; exit 1; }
  antes=$(arvore_atual) || exit 1
  owner=$(stat -c %U "$DEV") || exit 1
  if [[ $(id -u) == 0 && "$owner" != root ]]; then
    executar_etapa "Compilar Web" runuser -u "$owner" -- env HOME="$BASE/dev-home" PATH="$PATH" bun run --cwd apps/auth-api build:web || exit 1
  else
    executar_etapa "Compilar Web" bun run --cwd apps/auth-api build:web || exit 1
  fi
  [[ -s apps/web/dist/app.html ]] &&
    cmp -s apps/web/public/_redirects apps/web/dist/_redirects || { falha "Build Web ou redirecionamento nao confirmado."; exit 1; }
  depois=$(arvore_atual) || exit 1
  [[ "$antes" == "$depois" ]] && main_publicada || { falha "Fonte mudou durante o build."; exit 1; }
  # Diretorio privado deste deploy guarda config e saida; nao altera o Wrangler upstream.
  (umask 077; mkdir -p "$BASE/logs") || exit 1
  etapa=$(mktemp -d "$BASE/logs/web-XXXXXXXX") || exit 1
  cat > "$etapa/cloudflare.config.ts" <<'PYWEB'
export default { worker: {
  name: "centraldarkbot-web", compatibilityDate: "2026-08-18",
  assets: { htmlHandling: "drop-trailing-slash", notFoundHandling: "none", runWorkerFirst: false },
  workersDev: false, previewUrls: false
} };
PYWEB
  # Um resultado incerto nunca deve provocar outro upload automaticamente.
  (set -o noclobber; printf '%s\n' "$etapa" > "$BASE/.web-deploy-pendente") 2>/dev/null ||
    { falha "Existe deploy Web pendente; confira o recibo antes de repetir."; exit 1; }
  (
    cd "$etapa" || exit 1
    cloudflare deploy "$DEV/apps/web/dist" --dry-run --provision=false &&
      cloudflare workers versions create --prebuilt --message "CentralDark Web MAIN $sha" > upload.log 2>&1
  ) || { falha "Upload Web nao confirmado; confira $etapa/upload.log antes de repetir."; exit 1; }
  versao=$(python3 - "$etapa/upload.log" <<'PYWEB'
import pathlib,re,sys
s=pathlib.Path(sys.argv[1]).read_text(errors="replace")
v=re.findall(r"Worker Version ID:\s*([0-9a-f-]{36})",s)
if len(v)!=1: sys.exit(1)
print(v[0])
PYWEB
  ) || { falha "Versao Web nao identificada; confira o upload antes de repetir."; exit 1; }
  # Guardar a versao antes da mutacao permite investigar resultado incerto.
  printf '%s\n' "$versao" > "$etapa/versao.txt" || exit 1
  resposta=$(cloudflare workers deployments create --worker centraldarkbot-web --strategy percentage \
    --versions "[{\"version_id\":\"$versao\",\"percentage\":100}]") ||
    { falha "Deployment Web nao confirmado; verifique a versao $versao antes de repetir."; exit 1; }
  ativa=$(cloudflare workers deployments list --worker centraldarkbot-web |
    python3 -c 'import json,sys;d=json.load(sys.stdin)["deployments"];v=d[0]["versions"];print(v[0]["version_id"] if len(v)==1 and v[0]["percentage"]==100 else "")') || exit 1
  [[ "$ativa" == "$versao" ]] || { falha "Versao Web ativa nao confirmada."; exit 1; }
  # Prova os bytes servidos, nao somente o aceite da API de deploy.
  principal=$(python3 -c 'import pathlib,re; s=pathlib.Path("apps/web/dist/app.html").read_text(); x=re.findall(r"""src=["\x27](/app-assets/assets/app-[^"\x27]+\.js)""",s); print(x[0] if x else "")') || exit 1
  css=$(python3 -c 'import pathlib,re; s=pathlib.Path("apps/web/dist/app.html").read_text(); x=re.findall(r"""href=["\x27](/app-assets/assets/app-[^"\x27]+\.css)""",s); print(x[0] if x else "")') || exit 1
  [[ -n "$principal" && -n "$css" ]] || { falha "Assets principais nao identificados."; exit 1; }
  for resposta in "$principal" "$css"; do
    local_hash=$(sha256sum "apps/web/dist${resposta}" | cut -d' ' -f1) || exit 1
    remoto_hash=$(curl -fsS --max-time 30 "https://app.centralldark.com${resposta}" | sha256sum | cut -d' ' -f1) || exit 1
    [[ "$local_hash" == "$remoto_hash" ]] || { falha "Asset publico ainda nao confirmado; confira antes de repetir."; exit 1; }
  done
  curl -fsSL --max-time 20 https://app.centralldark.com/ -o "$etapa/publico.html" ||
    { falha "Entrada Web nao confirmada."; exit 1; }
  grep -Fq "$principal" "$etapa/publico.html" && grep -Fq "$css" "$etapa/publico.html" ||
    { falha "HTML publico ainda nao usa o build novo; confira antes de repetir."; exit 1; }
  local_hash=$(sha256sum apps/web/public/_redirects | cut -d' ' -f1) || exit 1
  printf '%s %s %s %s\n' "$sha" "$versao" "$sha" "$local_hash" > dist/.centraldark-web-publicada || exit 1
  rm -f "$BASE/.web-deploy-pendente" || exit 1
  echo "Web publicada: revisao $sha, versao $versao."
)
# Reutiliza somente a imagem exata e o volume esperados. O socket nao prova
# login, roteamento externo ou saude integral do aplicativo.
servico_atual_comprovado() {
  local sha ref esperado ativo volume
  sha=$(head_atual) && ref=$(tag_atual) || return 1
  esperado=$(docker image inspect --format '{{.Id}}' "$ref" 2>/dev/null) || return 1
  [[ "$esperado" =~ ^sha256:[0-9a-f]{64}$ ]] || return 1
  [[ $(docker image inspect --format '{{.Id}}' "$REGISTRO:producao" 2>/dev/null) == "$esperado" ]] || return 1
  ativo=$(docker inspect --format '{{.Image}}' "$PROD" 2>/dev/null) || return 1
  [[ "$ativo" == "$esperado" &&
     $(docker inspect --format '{{.State.Running}}' "$PROD" 2>/dev/null) == true &&
     $(docker inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$PROD" 2>/dev/null) == "$sha" ]] || return 1
  volume=$(docker inspect --format '{{range .Mounts}}{{if eq .Destination "/data"}}{{.Name}}{{end}}{{end}}' "$PROD" 2>/dev/null) || return 1
  [[ "$volume" == centraldarkbot_centraldarkbot_openbot-data ]] || return 1
  docker exec "$PROD" test -S /run/openbot/control.sock >/dev/null 2>&1 &&
    docker exec "$PROD" openbot status >/dev/null 2>&1
}
deploy() {
  painel_marco 6 START 1
  main_publicada && compose_pronto || return
  if servico_atual_comprovado; then
    painel_marco 6 REUSE
    echo "Servico ja usa a imagem desejada e o volume esperado; controle responde. Deploy reutilizado."
    echo "Login, roteamento e saude integral exigem verificacao separada."
    return 0
  fi
  local url ref sha volume_atual volume_novo
  url="${EASYPANEL_DEPLOY_URL:-}"
  if [[ -z "$url" ]]; then url=$(ler_url_deploy) || url=; fi
  if [[ -z "$url" ]]; then painel_interagir solicitar_url_deploy || return; fi
  url_deploy_valida "$url" || { falha "URL HTTPS do EasyPanel invalida."; return 1; }
  confirmar "Atualizar o servico centraldarkbot existente no EasyPanel?" || return 1
  volume_atual=$(docker inspect --format '{{range .Mounts}}{{if eq .Destination "/data"}}{{.Name}}{{end}}{{end}}' "$PROD") || return
  [[ "$volume_atual" == centraldarkbot_centraldarkbot_openbot-data ]] || { falha "Volume esperado nao confirmado."; return 1; }
  painel_marco 6 DONE 1
  painel_marco 6 START 2
  publicar_imagem || return
  main_publicada || return 1
  painel_marco 6 DONE 2
  painel_marco 6 START 3
  ref=$(tag_atual); sha=$(head_atual)
  docker tag "$ref" "$REGISTRO:producao" && docker push "$REGISTRO:producao" || return
  painel_marco 6 DONE 3
  painel_marco 6 START 4
  # O token nao aparece no terminal, argumentos do curl ou historico.
  printf 'url = "%s"\nrequest = "POST"\n' "$url" | curl --config - --fail --silent --output /dev/null --max-time 30 || { falha "Webhook nao confirmado; confira Deployments antes de repetir."; return 1; }
  unset url
  echo "Webhook enviado. Conferindo o servico existente..."
  for ((i=0;i<30;i++)); do
    if [[ $(docker inspect --format '{{.State.Running}}' "$PROD" 2>/dev/null) == true &&
      $(docker inspect --format '{{index .Config.Labels "org.opencontainers.image.revision"}}' "$PROD" 2>/dev/null) == "$sha" ]]; then
      volume_novo=$(docker inspect --format '{{range .Mounts}}{{if eq .Destination "/data"}}{{.Name}}{{end}}{{end}}' "$PROD") || return
      [[ "$volume_novo" == "$volume_atual" ]] || { falha "Volume mudou; investigar."; return 1; }
      painel_marco 6 DONE 4
      echo "APROVADO: novo commit em execucao, volume preservado."
      return 0
    fi
    sleep 2
  done
  falha "Webhook recebido, mas o novo container ainda nao foi confirmado. Confira Deployments."
}
tudo() {
  local base versao origem redirect_hash extra ativa plano
  echo "Fluxo: salvar MAIN -> identificar mudancas -> atualizar componentes necessarios."
  confirmar "Design aprovado, outro agente parou de editar e autoriza atualizar TUDO?" || return 1
  painel_marco 7 START 1
  salvar_main || return
  painel_marco 7 DONE 1
  painel_marco 7 START 2
  plano=DESCONHECIDO
  if [[ -f dist/.centraldark-web-publicada ]]; then
    read -r base versao origem redirect_hash extra < dist/.centraldark-web-publicada || return 1
    if [[ "$base" =~ ^[0-9a-f]{40}$ && "$origem" =~ ^[0-9a-f]{40}$ && "$versao" =~ ^[0-9a-f-]{36}$ && "$redirect_hash" =~ ^[0-9a-f]{64}$ && -z "${extra:-}" ]] &&
      [[ $(git show "$base:apps/web/public/_redirects" 2>/dev/null | sha256sum | cut -d' ' -f1) == "$redirect_hash" ]]; then
      ativa=$(cloudflare workers deployments list --worker centraldarkbot-web 2>/dev/null |
        python3 -c 'import json,sys;d=json.load(sys.stdin)["deployments"];v=d[0]["versions"];print(v[0]["version_id"] if len(v)==1 and v[0]["percentage"]==100 else "")') || ativa=
      [[ "$ativa" == "$versao" ]] && plano=$(plano_delta_web "$base") || plano=DESCONHECIDO
    fi
  fi
  painel_marco 7 DONE 2
  if [[ "$plano" == WEB || "$plano" == SEM_MUDANCA_WEB ]]; then
    painel_marco 7 START 3
    echo "Web: $plano. API, Docker e EasyPanel preservados."
    painel_marco 7 DONE 3
    painel_marco 7 START 4
    if [[ "$plano" == WEB ]]; then
      publicar_web || return 1
    else
      echo "Web ja publicada; nenhuma publicacao necessaria."
    fi
    painel_marco 7 DONE 4
    painel_marco 7 START 5
    empacotar || return 1
    painel_marco 7 DONE 5
    return 0
  fi
  falha "Sem recibo Web valido ou com mudancas compartilhadas: identificar superficies antes de publicar. Opcoes 1-6 continuam disponiveis."
  return 1
}

tem_dev() { [[ -f "$DEV/package.json" && -e "$DEV/.git" ]]; }
inventariar() {
  local ghok=no hookok=no dockauth=no
  gh auth status >/dev/null 2>&1 && ghok=sim
  ler_url_deploy >/dev/null && hookok=sim
  ghcr_configurado && dockauth=sim
  python3 - "$BASE" "$DEV" "$PROD" "$REGISTRO" "$DEV_REFERENCIA" "$ghok" "$hookok" "$dockauth" "${BASH_SOURCE[0]}" "${PACOTES_BASE[@]}" <<'PYINV'
import datetime,hashlib,json,os,pathlib,platform,shutil,subprocess,sys,tempfile
base,dev=map(pathlib.Path,sys.argv[1:3])
prod,registry,ref,ghok,hookok,dockauth=sys.argv[3:9]
menu=pathlib.Path(sys.argv[9]); expected=sys.argv[10:]
def run(args,cwd=None,timeout=12):
 try:
  r=subprocess.run(args,cwd=cwd,capture_output=True,text=True,timeout=timeout)
  return r.stdout.strip() if r.returncode==0 else None
 except (OSError,subprocess.TimeoutExpired):return None
def digest(p):
 if not p.is_file():return None
 h=hashlib.sha256()
 with p.open("rb") as f:
  for b in iter(lambda:f.read(1024*1024),b""):h.update(b)
 return h.hexdigest()
def version(args):
 r=run(args);return r.splitlines()[0] if r else None
def pkg(name):
 r=run(["dpkg-query","-W","-f=${Status}\t${Version}",name])
 return r.split("\t",1)[1] if r and r.startswith("install ok installed\t") else None
osrel={}
try:
 for l in pathlib.Path("/etc/os-release").read_text().splitlines():
  k,_,v=l.partition("=")
  if k in ("ID","VERSION_ID","PRETTY_NAME"):osrel[k]=v.strip('"')
except OSError:pass
head=run(["git","rev-parse","HEAD"],dev) if dev.is_dir() else None
tree=run(["git","rev-parse","HEAD^{tree}"],dev) if head else None
dirty=run(["git","status","--porcelain"],dev) if head else None
files=run(["git","ls-tree","-r","HEAD"],dev,30) if head else None
assets=[]
if (dev/"dist").is_dir():
 for p in sorted((dev/"dist").glob("*.AppImage"))+sorted((dev/"dist").glob("*.spdx.json")):
  if p.is_file():assets.append({"name":p.name,"bytes":p.stat().st_size,"sha256":digest(p)})
images=run(["docker","image","ls",registry,"--format","{{.Repository}}:{{.Tag}}|{{.ID}}|{{.Size}}"])
image_refs=[]
for line in (images or "").splitlines():
 tag,iid,size=line.split("|")
 details=run(["docker","image","inspect","--format",'{{json .RepoDigests}}|{{index .Config.Labels "org.opencontainers.image.revision"}}|{{index .Config.Labels "io.centraldark.appimage.sha256"}}',tag])
 image_refs.append({"ref":tag,"id":iid,"size":size,"metadata":details})
runtime=run(["docker","inspect","--format",'{{.Config.Image}}|{{.State.Status}}|{{index .Config.Labels "org.opencontainers.image.revision"}}|{{range .Mounts}}{{if eq .Destination "/data"}}{{.Name}}{{end}}{{end}}',prod])
checks=[]
remote=None
if head and ghok=="sim":
 remote=run(["gh","api","repos/ServerVpss/Centraldark-OS-Bot/branches/main","--jq",".commit.sha"])
 r=run(["gh","api",f"repos/ServerVpss/Centraldark-OS-Bot/commits/{head}/check-runs?per_page=100"],timeout=25)
 if r:
  try:
   j=json.loads(r)
   checks=[{"name":c["name"],"id":c["id"],"status":c["status"],"conclusion":c.get("conclusion"),"url":c.get("details_url")} for c in j["check_runs"]]
  except (ValueError,KeyError):pass
receipts=[]
for f in sorted((base/"logs").glob("etapa-*.json"),key=lambda p:p.stat().st_mtime,reverse=True)[:20]:
 try:receipts.append(json.loads(f.read_text()))
 except (OSError,ValueError):pass
packages={n:pkg(n) for n in expected}
tools={"git":version(["git","--version"]),"gh":version(["gh","--version"]),"node":version(["node","--version"]),"bun":version(["bun","--version"]),"docker":version(["docker","version","--format","{{.Server.Version}}"]),"compose":version(["docker","compose","version"])}
mem={}
try:
 for l in pathlib.Path("/proc/meminfo").read_text().splitlines():
  if l.startswith(("MemTotal:","SwapTotal:")):mem[l.split(":")[0]]=int(l.split()[1])*1024
except OSError:pass
doc={"schema":"centraldarkbot.inventory.v1","observed_at":datetime.datetime.now(datetime.timezone.utc).isoformat(),"esperado":{"perfil":"Ubuntu 24.04 x86_64 - candidato","source_reference":ref,"node":"v24.24.0","bun":"1.4.2","docker_baseline":"29.10.1","compose_baseline":"5.8.0","packages":expected,"production_image":registry+":producao"},"encontrado":{"os":osrel,"arch":platform.machine(),"cpu":os.cpu_count(),"memory":mem,"disk_free":shutil.disk_usage(base).free,"packages":packages,"tools":tools,"head":head,"tree":tree,"remote_main":remote,"dirty":dirty,"tracked_files":[{"git_entry":l} for l in (files or "").splitlines()],"lock_sha256":digest(dev/"bun.lock"),"menu_sha256":digest(menu),"artifacts":assets,"images":image_refs,"runtime":runtime,"github_authenticated":ghok=="sim","registry_credential_configured":dockauth=="sim","webhook_saved":hookok=="sim","checks":checks},"comprovado":{"build_receipt":(dev/"dist/.centraldark-preparo").read_text().strip() if (dev/"dist/.centraldark-preparo").is_file() else None,"last_stage_receipts":receipts,"main_readback":bool(head and head==remote),"production_reconciliation":"requires live image, same revision, volume and health proofs"}}
target=base/"inventario.json";fd,tmp=tempfile.mkstemp(prefix=".inventory-",dir=base)
try:
 with os.fdopen(fd,"w") as f:json.dump(doc,f,ensure_ascii=False,indent=2);f.write("\n");f.flush();os.fsync(f.fileno())
 os.chmod(tmp,0o600);os.replace(tmp,target)
finally:
 if os.path.exists(tmp):os.unlink(tmp)
print(f"{len([v for v in packages.values() if v])}/{len(expected)} pacotes base encontrados; {len(doc['encontrado']['tracked_files'])} arquivos versionados; {len(assets)} artefatos; {len(checks)} verificacoes.")
PYINV
}
plano_instalacao() {
  aio_detect_width; aio_bar_red "INSTALACAO INCREMENTAL"
  local osid osversion
  osid=$(awk -F= '$1=="ID"{gsub(/"/,"",$2);print $2}' /etc/os-release 2>/dev/null)
  osversion=$(awk -F= '$1=="VERSION_ID"{gsub(/"/,"",$2);print $2}' /etc/os-release 2>/dev/null)
  if [[ "$osid" == ubuntu && "$osversion" == 24.04 && $(uname -m) == x86_64 ]]; then
    painel_linha OK "Perfil detectado" "Ubuntu 24.04 x86_64"
  else painel_linha PENDENTE "Perfil nao homologado" "$osid $osversion $(uname -m)"; return 1; fi
  painel_linha ATENCAO "Referencia DEV" "${DEV_REFERENCIA:0:12} (nao equivale a producao homologada)"
  painel_linha OK "Plano" "Instala apenas dependencias ausentes; nao apaga servicos, volumes ou checkouts."
  [[ $(id -u) == 0 ]] || { painel_linha PENDENTE "Privilegio" "Execute a instalacao como root."; return 1; }
}
instalar_docker() {
  if command -v docker >/dev/null; then
    docker version --format '{{.Server.Version}}' >/dev/null && docker compose version >/dev/null || { falha "Docker existente sem daemon/Compose funcional; preservar e reparar antes."; return 1; }
    painel_linha OK "Docker existente" "$(docker version --format '{{.Server.Version}}') | $(docker compose version)"; return 0
  fi
  local x
  for x in docker.io containerd runc podman-docker; do
    [[ $(dpkg-query -W -f='${Status}' "$x" 2>/dev/null) != 'install ok installed' ]] || { falha "Runtime existente ($x); nao substituir automaticamente."; return 1; }
  done
  local source key=/etc/apt/keyrings/docker.asc src=/etc/apt/sources.list.d/docker.sources
  local expected_key=1500c1f56fa9e26b9b8f42452a553675796ade0807cdce11975eb98170b3a570
  source=$(printf '%s\n' 'Types: deb' 'URIs: https://download.docker.com/linux/ubuntu' 'Suites: noble' 'Components: stable' 'Architectures: amd64' 'Signed-By: /etc/apt/keyrings/docker.asc')
  [[ ! -e /etc/apt/sources.list.d/docker.list ]] || { falha "Fonte Docker legada existente; preservar."; return 1; }
  if [[ -e "$src" && "$(cat "$src")" != "$source" ]]; then falha "Fonte Docker diferente; preservar."; return 1; fi
  install -m 0755 -d /etc/apt/keyrings || return 1
  if [[ ! -e "$key" ]]; then
    local keytmp
    keytmp=$(mktemp /etc/apt/keyrings/.docker-XXXXXX) || return 1
    if ! curl -fsSL --proto '=https' https://download.docker.com/linux/ubuntu/gpg -o "$keytmp" ||
       [[ $(sha256sum "$keytmp" | cut -d' ' -f1) != "$expected_key" ]]; then
      rm -f "$keytmp"; falha "Chave Docker nao corresponde ao hash fixado."; return 1
    fi
    chmod 644 "$keytmp" && mv -T "$keytmp" "$key" || return 1
  fi
  [[ $(sha256sum "$key" | cut -d' ' -f1) == "$expected_key" ]] || { falha "Chave Docker existente diferente; preservar."; return 1; }
  [[ -e "$src" ]] || printf '%s\n' "$source" > "$src" || return 1
  executar_etapa "Repositorio Docker" apt-get update &&
  executar_etapa "Instalar Docker fixado" apt-get -y --no-install-recommends install "docker-ce=$DOCKER_VERSAO" "docker-ce-cli=$DOCKER_VERSAO" "containerd.io=$CONTAINERD_VERSAO" "docker-buildx-plugin=$BUILDX_VERSAO" "docker-compose-plugin=$COMPOSE_VERSAO" &&
  docker version --format '{{.Server.Version}}' && docker compose version
}
instalar_tools() (
  local tmp nodepath="$BASE/tools/node-v$NODE_VERSAO-linux-x64"
  mkdir -p "$BASE/tools" || exit 1
  tmp=$(mktemp -d "$BASE/tools/.download-XXXXXX") || exit 1
  trap 'rm -rf -- "$tmp"' EXIT
  if [[ -e "$nodepath" ]]; then
    [[ $("$nodepath/bin/node" --version 2>/dev/null) == "v$NODE_VERSAO" ]] || { falha "Node existente diferente; nao sobrescrever."; exit 1; }
  else
    curl -fsSL --proto '=https' "https://nodejs.org/dist/v$NODE_VERSAO/node-v$NODE_VERSAO-linux-x64.tar.xz" -o "$tmp/node.tar.xz" &&
    printf '%s  %s\n' "$NODE_SHA" "$tmp/node.tar.xz" | sha256sum -c - &&
    tar -xJf "$tmp/node.tar.xz" -C "$tmp" &&
    [[ $("$tmp/node-v$NODE_VERSAO-linux-x64/bin/node" --version) == "v$NODE_VERSAO" ]] &&
    mv -T "$tmp/node-v$NODE_VERSAO-linux-x64" "$nodepath" || exit 1
  fi
  if [[ -e "$BASE/tools/bun" ]]; then
    [[ $("$BASE/tools/bun" --version 2>/dev/null) == "$BUN_VERSAO" ]] || { falha "Bun existente diferente; nao sobrescrever."; exit 1; }
  else
    curl -fsSL --proto '=https' "https://github.com/oven-sh/bun/releases/download/bun-v$BUN_VERSAO/bun-linux-x64.zip" -o "$tmp/bun.zip" &&
    printf '%s  %s\n' "$BUN_ZIP_SHA" "$tmp/bun.zip" | sha256sum -c - &&
    python3 -c 'import zipfile,sys,pathlib; z=zipfile.ZipFile(sys.argv[1]); pathlib.Path(sys.argv[2]).write_bytes(z.read("bun-linux-x64/bun"))' "$tmp/bun.zip" "$tmp/bun" &&
    chmod 755 "$tmp/bun" && [[ $("$tmp/bun" --version) == "$BUN_VERSAO" ]] &&
    mv -T "$tmp/bun" "$BASE/tools/bun" || exit 1
  fi
  painel_linha OK "Node e Bun" "$("$nodepath/bin/node" --version) | $("$BASE/tools/bun" --version)"
)
instalar_repo() (
  if tem_dev; then cd "$DEV" && repo_correto || exit 1
  else
    [[ ! -e "$DEV" ]] || { falha "Diretorio DEV preexistente sem Git; preservar."; exit 1; }
    local tmp
    tmp=$(mktemp -d "$BASE/.clone-XXXXXX") || exit 1
    trap 'rm -rf -- "$tmp"' EXIT
    git clone --no-checkout "https://github.com/$REPO.git" "$tmp/repo" &&
    git -C "$tmp/repo" checkout -B main "$DEV_REFERENCIA" &&
    git -C "$tmp/repo" branch --set-upstream-to=origin/main main &&
    mv -T "$tmp/repo" "$DEV" || exit 1
  fi
  cd "$DEV" || exit 1
  [[ -f bun.lock && -d .githooks ]] || exit 1
  local hooks
  hooks=$(git config --get core.hooksPath || true)
  [[ -z "$hooks" || "$hooks" == .githooks ]] || { falha "Hooks existentes diferentes; preservar."; exit 1; }
  [[ -n "$hooks" ]] || git config --local core.hooksPath .githooks
  sincronizar_dependencias || exit 1
)
instalar_painel() {
  if docker service inspect easypanel >/dev/null 2>&1; then painel_linha OK "EasyPanel" "Servico existente preservado."; return 0; fi
  if docker ps -aq | grep -q . || [[ -e /etc/easypanel ]]; then
    painel_linha PENDENTE "EasyPanel" "Host nao vazio. Nao iniciar outro painel."; return 1
  fi
  if ss -H -ltn '( sport = :80 or sport = :443 )' | grep -q .; then falha "Portas 80/443 ocupadas; preservar."; return 1; fi
  confirmar "Instalar EasyPanel oficial nesta VPS vazia?" || return 1
  painel_interagir docker run --rm -it -v /etc/easypanel:/etc/easypanel -v /var/run/docker.sock:/var/run/docker.sock:ro "$PAINEL_IMAGEM" setup || return 1
  docker service inspect easypanel >/dev/null || return 1
  painel_linha PENDENTE "EasyPanel" "Abra o painel na porta 3000. Crie a conta e o projeto/servico centraldarkbot usando o Compose do repositorio. Gere o Deployment Trigger."
}
instalar_menu_local() {
  local origem destino="$BASE/menu.sh"
  origem="$MENU_ORIGEM"
  if [[ -e "$destino" ]]; then
    cmp -s "$origem" "$destino" || { falha "Menu existente diferente; preservar e reconciliar."; return 1; }
  else
    install -m 0750 "$origem" "$destino" && cmp -s "$origem" "$destino" || return 1
  fi
  painel_linha OK "Menu unico" "$destino"
}
empacotar() {
  python3 - "$BASE" "$MENU_ORIGEM" "$DEV_REFERENCIA" "$REPO" "$NODE_SHA" "$BUN_ZIP_SHA" <<'PYPACK'
import gzip,hashlib,io,json,os,pathlib,sys,tarfile,tempfile
base=pathlib.Path(sys.argv[1]);script=pathlib.Path(sys.argv[2]).read_bytes()
ref,repo,node_sha,bun_sha=sys.argv[3:7]
digest=lambda b:hashlib.sha256(b).hexdigest()
manifest={"schema":"centraldarkbot.installer.v1","status":"CANDIDATE_UNTIL_FRESH_VPS_AND_PRODUCTION_PROOF","source_repository":repo,"dev_reference":ref,"profile":"Ubuntu 24.04 x86_64","menu_sha256":digest(script),"node_archive_sha256":node_sha,"bun_archive_sha256":bun_sha,"secrets_included":False,"data_included":False,"entrypoint":"bash menu.sh --install","owner":"scripts/centraldark-menu.sh"}
readme=("Centraldark-OS-Bot - pacote cumulativo candidato\n\nUbuntu 24.04 x86_64, root. Confira o SHA256.\nExtraia e execute bash menu.sh --plan-install; para instalar: bash menu.sh --install.\nDepois use /srv/centraldarkbot/menu.sh. 8 = inventario; 10 = instalacao; 7 = atualizacao.\nA primeira VPS vazia e a publicacao propria ainda precisam de homologacao.\nNenhum segredo, token ou dado de producao e incluido. Gates continuam obrigatorios.\n").encode()
files={"menu.sh":script,"manifest.json":(json.dumps(manifest,indent=2,sort_keys=True)+"\n").encode(),"README.md":readme}
base.mkdir(parents=True,exist_ok=True)
out=base/"centraldark-os-bot-install.tar.gz"
fd,tmp=tempfile.mkstemp(prefix=".install-package-",dir=base)
try:
 with os.fdopen(fd,"wb") as f:
  with gzip.GzipFile(filename="",mode="wb",fileobj=f,mtime=0) as gz:
   with tarfile.open(fileobj=gz,mode="w",format=tarfile.USTAR_FORMAT) as tar:
    for name,data in sorted(files.items()):
     i=tarfile.TarInfo(name);i.size=len(data);i.mode=0o750 if name=="menu.sh" else 0o644;i.mtime=0;i.uid=i.gid=0
     tar.addfile(i,io.BytesIO(data))
  f.flush();os.fsync(f.fileno())
 with tarfile.open(tmp,"r:gz") as tar:
  assert set(tar.getnames())==set(files)
  assert all(tar.extractfile(k).read()==v for k,v in files.items())
 os.chmod(tmp,0o600);os.replace(tmp,out)
 print("Pacote candidato: "+str(out))
 print("SHA256: "+digest(out.read_bytes()))
finally:
 if os.path.exists(tmp):os.unlink(tmp)
PYPACK
}
confirmar_plano_instalacao() {
  plano_instalacao || return 1
  confirmar "Executar instalacao incremental neste host?"
}
instalar_recuperar() {
  painel_marco 10 START 1
  painel_interagir confirmar_plano_instalacao || return 1
  instalar_menu_local || return 1
  painel_marco 10 DONE 1
  painel_marco 10 START 2
  local pkg missing=()
  for pkg in "${PACOTES_BASE[@]}"; do
    [[ $(dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null) == 'install ok installed' ]] || missing+=("$pkg")
  done
  if (( ${#missing[@]} )); then
    executar_etapa "Atualizar indice APT" apt-get update &&
      executar_etapa "Dependencias ausentes" apt-get -y --no-install-recommends install "${missing[@]}" || return 1
  else painel_linha OK "Dependencias do sistema" "Todas as do perfil ja encontradas."; fi
  painel_marco 10 DONE 2
  painel_marco 10 START 3
  instalar_docker && instalar_tools || return 1
  painel_marco 10 DONE 3
  painel_marco 10 START 4
  instalar_repo || return 1
  painel_marco 10 DONE 4
  painel_marco 10 START 5
  cd "$DEV" || return 1
  inventariar || return 1
  instalar_painel || return 1
  if ! gh auth status >/dev/null 2>&1; then
    painel_interagir gh auth login -h github.com -p https -w || return 1
    gh auth setup-git -h github.com || return 1
  fi
  if ! git config --get user.name >/dev/null || ! git config --get user.email >/dev/null; then
    local login uid
    login=$(gh api user --jq .login) && uid=$(gh api user --jq .id) || return 1
    git config --local user.name "$login" && git config --local user.email "$uid+$login@users.noreply.github.com" || return 1
  fi
  if ! integracao_pronta; then
    configurar_integracao || { inventariar; return 1; }
  fi
  painel_marco 10 DONE 5
  painel_marco 10 START 6
  inventariar && empacotar || return 1
  painel_marco 10 DONE 6
  painel_linha PENDENTE "Instalacao base concluida" "Primeira implantacao ainda precisa passar pelos gates e pelo teste real. Opcao 7."
}

status() {
  local rc=0
  command -v python3 >/dev/null || { falha "Python 3 necessário para visualizar o inventário."; return 1; }
  inventariar >/dev/null 2>&1 || rc=$?
  if [[ "${1:-}" == view ]]; then sinais inventory-view "$rc"
  else sinais inventory "$rc"; fi
  local visual_rc=$?
  (( visual_rc == 0 )) || return "$visual_rc"
  return "$rc"
}

# Visual herdado: Experimento-Aranha/mini-tui.py, HSV e pulse_rgb (1.8 s).
# Um compositor no terminal; sondas de leitura separadas do relogio visual.
sinais() {
  python3 - "$1" "$BASE" "$DEV" "$REPO" "$REGISTRO" "$PROD" "${2:-0}" "$CD_DEPENDENCY_JS" <<'PYSINAIS'
import colorsys,concurrent.futures,datetime,hashlib,json,math,os,pathlib,re,select,shutil,subprocess,sys,termios,textwrap,time,tty
mode,base,dev,repo,registry,prod=sys.argv[1:7]
inventory_rc=int(sys.argv[7])
dependency_js=sys.argv[8]
base,dev=pathlib.Path(base),pathlib.Path(dev)
E="\x1b["; R=E+"0m"
NAMES={"host":"VPS / ferramentas","story":"Storybook","build":"Compilação / AppImage","git":"GitHub MAIN","ci":"Verificação CI","osv":"Segurança OSV (OSV-Scanner)","docker":"Docker / Compose","image":"Imagem local","ghcr":"Publicação GHCR","compose":"Compose local","panel":"EasyPanel / contêiner","account":"Conta / servidor","inventory":"Inventário"}
LABELS=["Sair","Ver telas do sistema (Storybook)","Gerar aplicativo (Storybook + Linux)","Salvar alterações no GitHub (MAIN)","Empacotar aplicativo (Docker local)","Publicar imagem na nuvem (GHCR)","Atualizar servidor (EasyPanel)","Atualizar TUDO de uma vez","Ver resumo do sistema e arquivos","Configurar acessos (GitHub + EasyPanel)","Instalar ou recuperar o sistema do zero","Diagnóstico de riscos e bloqueios"]
SHORT=["Sair","Ver telas (Storybook)","Gerar aplicativo","Salvar no GitHub MAIN","Empacotar (Docker)","Publicar no GHCR","Atualizar EasyPanel","Atualizar TUDO","Ver inventário","Configurar acessos","Instalar ou recuperar","Diagnóstico de riscos"]
TINY=["Sair","Storybook","Gerar app","Salvar MAIN","Docker","Publicar","EasyPanel","Atualizar TUDO","Inventário","Configurar","Instalar","Diagnóstico"]
GROUPS=[("DIA A DIA E PREPARAÇÃO",(1,2,3,4)),("PUBLICAÇÃO E SERVIDOR",(5,6,7)),("ADMINISTRAÇÃO E DIAGNÓSTICO",(8,9,10,11))]
ORDER=[i for _,ids in GROUPS for i in ids]+[0]
LINKS={1:["story"],2:["build"],3:["git"],4:["build","docker","image"],5:["build","ci","osv","ghcr"],6:["build","ci","osv","compose","panel","account"],7:["build","git","ci","osv","docker","image","ghcr","compose","panel","account"],8:["inventory"],9:["git","ghcr","compose"],10:["host","docker"],11:list(NAMES)}
REASON={"host":"VPS","story":"Storybook","build":"build","git":"MAIN","ci":"CI","osv":"OSV","docker":"Docker","image":"imagem","ghcr":"GHCR","compose":"Compose","panel":"servidor","account":"conta","inventory":"inventário"}
READY={1:"telas online",2:"compilação comprovada",3:"MAIN igual",4:"imagem local",5:"imagem publicada",6:"servidor confirmado",7:"fluxo comprovado",8:"inventário atual",9:"acessos comprovados",10:"instalação",11:"sem alertas"}

ACTIONS={"host":"Opção 10: verificar perfil e dependências.","story":"Opção 1: abrir Storybook.","build":"Opção 2: preparar aplicativo.","git":"Opção 3: reconciliar e salvar os arquivos aprovados.","ci":"Conferir GitHub Actions do commit atual.","osv":"Corrigir a vulnerabilidade antes de publicar.","docker":"Verificar o serviço Docker e Compose.","image":"Opção 4: vincular imagem ao artefato atual.","ghcr":"Opção 5: publicar e comprovar o digest.","compose":"Opção 9: conferir imagem e volume.","panel":"Opção 6 somente após as verificações.","account":"Conferir login e prontidão da API.","inventory":"Opção 8: atualizar inventário."}
def run(*a,cwd=None,timeout=7):
 try:
  r=subprocess.run(a,cwd=cwd,capture_output=True,text=True,timeout=timeout,env={**os.environ,"GH_PROMPT_DISABLED":"1","GIT_OPTIONAL_LOCKS":"0"})
  return r.returncode,r.stdout.strip()
 except (OSError,subprocess.TimeoutExpired):return 124,""
def obj(s):
 try:return json.loads(s)
 except (TypeError,ValueError):return {}
def digest(p):
 h=hashlib.sha256()
 with p.open("rb") as f:
  for b in iter(lambda:f.read(1048576),b""):h.update(b)
 return h.hexdigest()
def collect():
 start=time.monotonic();d={}
 def set_(k,state,detail):d[k]={"state":state,"detail":detail}
 head=run("git","rev-parse","HEAD",cwd=dev)[1]
 if not re.fullmatch("[0-9a-f]{40,64}",head):head=""
 def host():
  missing=[c for c in ("git","gh","docker","node","bun","python3","curl","flock") if not shutil.which(c)]
  rel=pathlib.Path("/etc/os-release").read_text()
  ok=not missing and os.uname().machine=="x86_64" and re.search(r'^ID="?ubuntu"?$',rel,re.M) and re.search(r'^VERSION_ID="?24\.04"?$',rel,re.M)
  set_("host","OK" if ok else "PENDENTE","Ferramentas básicas e perfil detectados." if ok else "Perfil/ferramentas a conferir: "+", ".join(missing))
 def story():
  rc,x=run("curl","-fsS","--max-time","3","http://127.0.0.1:6006/index.json")
  ok=rc==0 and isinstance(obj(x),dict) and isinstance(obj(x).get("entries"),dict)
  set_("story","OK" if ok else "PENDENTE","Índice Storybook respondeu." if ok else "Storybook não confirmado na porta 6006; pode estar fechado.")
 def build():
  rc,proof=run("env","CD_DEPENDENCY_CHECK=1","bun","-e",dependency_js,cwd=dev,timeout=10)
  if rc!=0 or not re.fullmatch("[0-9a-f]{64}",proof):
   set_("build","PENDENTE","Dependências: "+(proof if re.fullmatch(r"[A-Za-z0-9 .|:]+",proof) else "recibo nativo não comprovado.")+" Opção 2 atualiza e recompila.")
   return
  try:
   receipt=(dev/"dist/.centraldark-preparo").read_text().split()
   version=json.loads((dev/"package.json").read_text())["version"]
   f=dev/"dist"/("CentralDark-"+version+"-x86_64.AppImage")
   rc,dirty=run("git","status","--porcelain",cwd=dev)
   if rc!=0 or dirty or len(receipt)!=3 or receipt[2]!=proof or receipt[0]!=run("git","rev-parse","HEAD^{tree}",cwd=dev)[1]:raise ValueError()
   ok=digest(f)==receipt[1]
   set_("build","OK" if ok else "FALHOU","Recibo nativo, árvore e hash AppImage correspondem." if ok else "Hash do AppImage diverge.")
  except (OSError,ValueError,KeyError):set_("build","PENDENTE","Recibo da árvore e dependências atuais não confirmado.")
 def github():
  rc,remote=run("gh","api","repos/"+repo+"/branches/main","--jq",".commit.sha",timeout=10)
  c,dirty=run("git","status","--porcelain",cwd=dev)
  ok=bool(head and rc==0 and remote==head and c==0 and not dirty)
  set_("git","OK" if ok else "PENDENTE","MAIN e cópia local sem alterações: "+head[:12] if ok else "MAIN, cópia local ou consulta ao GitHub ainda não confirmadas.")
  rc,x=run("gh","api",f"repos/{repo}/commits/{head}/check-runs?per_page=100",timeout=10) if head else (1,"")
  j=obj(x)
  checks=j.get("check_runs",[])
  for key,name in (("ci","All required checks pass"),("osv","OSV-Scanner")):
   cs=[v for v in checks if v.get("name")==name and v.get("app",{}).get("slug")=="github-actions"]
   v=max(cs,key=lambda z:z.get("id",0)) if cs else {}
   state=v.get("conclusion") or v.get("status") or "ausente"
   if rc!=0 or j.get("total_count",1)>len(checks):state="consulta incompleta"
   st="OK" if state=="success" else "PENDENTE" if state in ("ausente","consulta incompleta","queued","in_progress","requested","waiting","pending") else "FALHOU"
   set_(key,st,name+": "+state+(" | check "+str(v["id"]) if "id" in v else ""))
 def docker():
  rc,v=run("docker","version","--format","{{.Server.Version}}")
  c,cv=run("docker","compose","version")
  set_("docker","OK" if rc==0 and c==0 and v else "PENDENTE",v+" | "+cv if rc==0 and c==0 else "Serviço Docker e Compose sem comprovação.")
  tag=registry+":sha-"+head
  c,x=run("docker","image","inspect","--format",'{{.Id}}|{{index .Config.Labels "org.opencontainers.image.revision"}}|{{index .Config.Labels "io.centraldark.appimage.sha256"}}|{{json .RepoDigests}}',tag)
  parts=x.split("|")
  try:receipt=(dev/"dist/.centraldark-preparo").read_text().split()
  except OSError:receipt=[]
  ok=c==0 and len(parts)==4 and parts[1]==head and len(receipt)==3 and parts[2]==receipt[1]
  set_("image","OK" if ok else "PENDENTE","Imagem vinculada ao SHA e recibo." if ok else "Falta imagem vinculada a revisão atual.")
  published=False
  if ok:
   try:published=(dev/"dist/.centraldark-imagem-publicada").read_text().strip()==parts[0]
   except OSError:pass
  if published:
   rc,m=run("docker","buildx","imagetools","inspect","--format","{{json .Manifest}}",tag,timeout=8)
   j=obj(m);ds=obj(parts[3])
   published=rc==0 and isinstance(ds,list) and bool(j.get("digest")) and registry+"@"+j["digest"] in ds
  set_("ghcr","OK" if published else "PENDENTE","Digest remoto e recibo correspondem." if published else "Publicação e digest da revisão ainda não comprovados.")
 def compose():
  rc,x=run("docker","compose","-f",str(dev/"docker/compose.yaml"),"config","--format","json",cwd=dev)
  j=obj(x).get("services",{}).get("openbot",{})
  ok=rc==0 and j.get("image")==registry+":producao" and j.get("pull_policy")=="always" and any(isinstance(v,dict) and v.get("source")=="openbot-data" and v.get("target")=="/data" for v in j.get("volumes",[]))
  set_("compose","OK" if ok else "PENDENTE","Imagem própria e volume declarados." if ok else "Compose esperado não confirmado.")
 def panel():
  rc,x=run("docker","inspect","--format",'{{.State.Status}}|{{if .State.Health}}{{.State.Health.Status}}{{else}}no-healthcheck{{end}}|{{.Config.Image}}|{{index .Config.Labels "org.opencontainers.image.revision"}}|{{range .Mounts}}{{if eq .Destination "/data"}}{{.Name}}{{end}}{{end}}',prod)
  a=x.split("|")
  if rc!=0 or len(a)!=5:set_("panel","PENDENTE","Contêiner esperado não identificado.")
  elif a[0]!="running" or a[1]=="unhealthy":set_("panel","FALHOU","Container "+a[0]+" | "+a[1])
  elif a[2]==registry+":producao" and a[3]==head and a[4]=="centraldarkbot_centraldarkbot_openbot-data" and a[1]=="healthy":set_("panel","OK","Imagem, revisão, volume e teste de saúde correspondem.")
  else:set_("panel","PENDENTE","Em execução, mas versão e saúde ainda não comprovadas: "+a[2]+" | "+a[3][:12])
  rc,x=run("docker","exec",prod,"openbot","status")
  signed=rc==0 and ("Account: signed out" in x or "Server: unconfigured" in x)
  set_("account","PENDENTE","CLI responde; conta desconectada ou servidor não configurado." if signed else "Prontidão da API de conta ainda não comprovada.")
 def inventory():
  try:
   j=json.loads((base/"inventario.json").read_text())["encontrado"]
   ok=bool(head and j["head"]==head and j["menu_sha256"]==digest(base/"menu.sh"))
  except (OSError,ValueError,KeyError):ok=False
  set_("inventory","OK" if ok else "PENDENTE","Inventário corresponde ao commit e ao menu." if ok else "Atualizar inventário pela opção 8.")
 with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
  for f in [pool.submit(f) for f in (host,story,build,github,docker,compose,panel,inventory)]:
   try:f.result()
   except Exception:pass
 for k in NAMES:d.setdefault(k,{"state":"PENDENTE","detail":"Sonda sem prova."})
 if d["build"]["state"]!="OK" and d["image"]["state"]=="OK":set_("image","PENDENTE","Compilação atual sem comprovação.")
 if d["image"]["state"]!="OK" and d["ghcr"]["state"]=="OK":set_("ghcr","PENDENTE","Vínculo local sem comprovação.")
 return {"head":head,"at":datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds"),"seconds":round(time.monotonic()-start,2),"nodes":d}
def states(snap,stale=False):
 d={} if stale else snap.get("nodes",{})
 out={}
 for i,ks in LINKS.items():
  x=[d.get(k,{}).get("state","PENDENTE") for k in ks]
  out[i]="FALHOU" if "FALHOU" in x else "OK" if all(t=="OK" for t in x) else "PENDENTE"
 if out[10]=="OK":out[10]="PENDENTE" # VPS nova ainda nao homologada.
 out[0]="NEUTRO"
 return out
def rgb(c):return E+"38;2;"+";".join(map(str,c))+"m"
def pulse(t):
 x=.5+.5*math.sin(t*math.tau/1.8)
 x=4*x*x*x if x<.5 else 1-((-2*x+2)**3)/2
 return tuple(round(a+(b-a)*x) for a,b in zip((24,139,71),(85,255,139)))
def dot(st,t,col=True):
 glyph={"OK":"●","PENDENTE":"○","FALHOU":"●","NEUTRO":"·"}[st]
 if not col:return {"OK":"+","PENDENTE":"?","FALHOU":"!","NEUTRO":"-"}[st]
 c=rgb(pulse(t)) if st=="OK" else E+{"PENDENTE":"93","FALHOU":"91","NEUTRO":"90"}[st]+"m"
 return c+glyph+R
def rail(w,t,col=True):
 if not col:return "━"*w
 return "".join(rgb(tuple(round(x*255) for x in colorsys.hsv_to_rgb((i/max(w,1)*.85+t*.15)%1,.72,1)))+"━" for i in range(w))+R
# Ajuda contextual: cada cor usa o mesmo snapshot das bolinhas.
# Inspiracao: Telegram menu descriptions e Gum choose. Nenhuma consulta por quadro.
def pt_detail(key,detail):
 detail=re.sub(r"[\x00-\x1f\x7f-\x9f]"," ",str(detail))
 if key in ("ci","osv"):
  m=re.fullmatch(r"(?:All required checks pass|OSV-Scanner): ([^|]+?)(?: \| check (\d+))?",detail)
  if m:
   labels={"success":"aprovada","failure":"falhou","queued":"na fila","in_progress":"em execução","requested":"solicitada","waiting":"aguardando","pending":"pendente","cancelled":"cancelada","timed_out":"tempo esgotado","skipped":"ignorada","neutral":"neutra","action_required":"requer ação","stale":"desatualizada","startup_failure":"falha ao iniciar","ausente":"ausente","consulta incompleta":"consulta incompleta"}
   return labels.get(m[1].strip(),"estado técnico: "+m[1].strip())+(" | verificação "+m[2] if m[2] else "")
 if key=="panel":
  for old,new in (("Container","Contêiner"),("running","em execução"),("unhealthy","não saudável"),("no-healthcheck","sem teste de saúde"),("exited","encerrado"),("healthy","saudável")):
   detail=re.sub(r"\b"+re.escape(old)+r"\b",new,detail)
 return detail
def brand_bar(w,title,col):
 return (E+"41m"+E+"1;37m" if col else "")+("◉ "+title+" ◉").center(w)+(R if col else "")
def help_rows(w,t,snap,choice="",col=True,stale=False,budget=10):
 W=E+"1;37m" if col else "";Z=R if col else ""
 muted=E+"90m" if col else ""
 d={} if stale else snap.get("nodes",{})
 st=states(snap,stale)
 rows=[]
 def add(text,prefix="  ",color=""):
  for line in textwrap.wrap(text,max(10,w-len(prefix)),break_long_words=True,break_on_hyphens=False) or [""]:
   rows.append(prefix+color+line+Z)
 def entry(state,label,detail):
  color=E+{"OK":"92","PENDENTE":"93","FALHOU":"91","NEUTRO":"90"}[state]+"m" if col else ""
  prefix="  "+dot(state,t,col)+" "
  chunks=textwrap.wrap(label+": "+detail,max(10,w-4),break_long_words=True,break_on_hyphens=False) or [""]
  rows.append(prefix+color+chunks[0]+Z)
  rows.extend("    "+line for line in chunks[1:])
 add("STATUS E EXPLICAÇÃO",color=W)
 if budget<=4:
  entry("OK","VERDE","Comprovado.")
  entry("PENDENTE","AMARELO","Pendente.")
  entry("FALHOU","VERMELHO","Falha medida.")
  return rows[:budget]
 if stale or not d:
  add("Verde: comprovado | Amarelo: pendente | Vermelho: falha.")
  entry("PENDENTE","Medição","Consultando os sinais; nenhuma cor confirma funcionamento ainda." if not snap.get("nodes") else "Prova vencida; aguardando nova leitura.")
 elif choice and choice.isdigit() and int(choice) in range(12):
  i=int(choice)
  add(f"[{i:2d}] {LABELS[i]}",color=W)
  if i==0:add("Sai do menu sem executar outra etapa.")
  else:
   keys=LINKS[i]
   priority={"FALHOU":0,"PENDENTE":1,"OK":2}
   ordered=sorted(keys,key=lambda k:priority.get(d.get(k,{}).get("state"),3))
   for k in ordered:
    node=d.get(k,{"state":"PENDENTE","detail":"Sonda sem prova."})
    entry(node["state"],NAMES[k],pt_detail(k,node.get("detail","Sem detalhe.")))
   if i==10:add("Instalação em VPS nova ainda não homologada.",color=E+"93m" if col else "")
 else:
  good=[str(i) for i in range(1,12) if st[i]=="OK"]
  waiting=[str(i) for i in range(1,12) if st[i]=="PENDENTE"]
  failed=[str(i) for i in range(1,12) if st[i]=="FALHOU"]
  if failed:
   causes=[NAMES[k] for k,x in d.items() if x.get("state")=="FALHOU"]
   entry("FALHOU","VERMELHO ["+", ".join(failed)+"]",(", ".join(causes) or "Falha medida")+". Publicação bloqueada se a verificação falhou.")
  else:entry("FALHOU","VERMELHO","Nenhuma falha medida.")
  if waiting:
   names=[NAMES[k] for k in LINKS[7] if d.get(k,{}).get("state")=="PENDENTE"]
   entry("PENDENTE","AMARELO ["+", ".join(waiting)+"]",(" / ".join(names[:3]) if names else "Configuração ou homologação pendente")+". Falta prova.")
  else:entry("PENDENTE","AMARELO","Nenhuma pendência nas opcoes medidas.")
  if good:
   names=[NAMES[k] for k in ("story","build","git","inventory","docker") if d.get(k,{}).get("state")=="OK"]
   entry("OK","VERDE ["+", ".join(good)+"]",(" / ".join(names) or "Sondas aprovadas")+". Funcionamento comprovado.")
  else:entry("OK","VERDE","Nenhuma prova positiva nesta leitura.")
 if choice and (not choice.isdigit() or int(choice) not in range(12)):add("Escolha um número de 0 a 11.")
 if not stale and d:
  stamp=snap.get("at","")
  add("Leitura UTC: "+(stamp[11:19] if len(stamp)>=19 else stamp or "sem horário")+" | 11: detalhes completos",color=muted)
 # Nunca ampliar o painel a ponto de expulsar o menu aprovado da tela.
 if len(rows)>budget:
  rows=rows[:max(1,budget-1)]+["  "+muted+("... opção 11: diagnóstico completo" if w>=36 else "... 11: detalhes")+Z]
 return rows
# Same snapshot for status labels, indicators and the selected option.
def inline_reason(i,snap,stale=False):
 st=states(snap,stale)[i]
 if i==0:return ""
 d={} if stale else snap.get("nodes",{})
 if not d:return "PEND: leitura"
 keys=LINKS[i]
 bad=[k for k in keys if d.get(k,{}).get("state")=="FALHOU"]
 waiting=[k for k in keys if d.get(k,{}).get("state","PENDENTE")=="PENDENTE"]
 if i==11:
  return ("VER AGORA: "+REASON[bad[0]]) if bad else ("VER: "+REASON[waiting[0]]) if waiting else "OK: sem alertas"
 if st=="FALHOU":
  k=bad[0]
  return ("BLOQ: " if i in (5,6,7) and k in ("ci","osv") else "FALHA: ")+REASON[k]
 if st=="PENDENTE":
  if i==10 and not waiting:return "PEND: VPS nova"
  return "PEND: "+(REASON[waiting[0]] if waiting else "prova")
 return "OK: "+READY[i]
def option_rows(w,t,snap,choice="",col=True,stale=False,animate=True,fixed_tags=False):
 W=E+"1;37m" if col else "";Z=R if col else ""
 rows=[]
 def wrap(text,indent="  "):
  return [indent+v for v in textwrap.wrap(text,max(8,w-len(indent)),break_long_words=True,break_on_hyphens=False)]
 st=states(snap,stale)
 selected=int(choice) if choice.isdigit() and int(choice) in ORDER else None
 def row(i):
  lead="› " if i==selected else "  "
  style=(E+"48;2;45;45;50m"+W if col and i==selected else W)
  prefix=lead+style+f"[{i:2d} ]"+Z+" "+dot(st[i],t if animate else 0,col)+" "
  reason=inline_reason(i,snap,stale)
  tag="["+reason+"]" if reason else ""
  color=(E+{"OK":"92","PENDENTE":"93","FALHOU":"91","NEUTRO":"90"}[st[i]]+"m") if col else ""
  # Keep the reason on the row wherever space permits, with a shorter but unambiguous label.
  available=w-10
  if fixed_tags:
   # Common badge bounds regardless of the measured state or label length.
   tag_width=28
   label_width=available-tag_width-1
   label=next((x for x in (LABELS[i],SHORT[i],TINY[i]) if len(x)<=label_width),TINY[i][:max(0,label_width)])
   badge=("["+reason.ljust(tag_width-2)+"]") if reason else " "*tag_width
   assert len(badge)==tag_width
   return [prefix+style+label.ljust(label_width)+Z+" "+color+badge+Z]
  label=next((x for x in (LABELS[i],SHORT[i],TINY[i]) if len(x)+len(tag)+(1 if tag else 0)<=available),TINY[i])
  if len(label)+len(tag)+(1 if tag else 0)<=available:
   gap=" "*max(1,available-len(label)-len(tag)) if tag else ""
   return [prefix+style+label+Z+gap+color+tag+Z]
  chunks=textwrap.wrap(label,max(7,available)) or [""]
  out=[prefix+style+chunks[0]+Z]+["          "+style+x+Z for x in chunks[1:]]
  out.extend(color+x+Z for x in wrap(tag,"          ")) if tag else None
  return out
 for title,ids in GROUPS:
  rows.extend(W+v+Z for v in wrap(title))
  for i in ids:rows.extend(row(i))
 rows.append(W+"  SAÍDA"+Z)
 rows.extend(row(0))
 return rows
def wide_panel(w,h,t,snap,choice="",col=True,stale=False,animate=True):
 # Fit the content instead of stretching the divider through unused rows.
 h=min(h,37)
 # Same compositor, same snapshot, responsive columns; no extra probes.
 W=E+"1;37m" if col else ""; Z=R if col else ""
 cyan=E+"96m" if col else ""; muted=E+"90m" if col else ""
 def plain(s):return re.sub(r"\x1b\[[0-?]*[ -/]*[@-~]","",s)
 def pad(s,n):
  v=plain(s)
  if len(v)>n:return v[:n]
  return s+" "*(n-len(v))
 def tint(s,c):return (E+c+"m"+s+Z) if col else s
 def line(text,color=""):
  return [color+x+Z for x in textwrap.wrap(text,w,break_long_words=True,break_on_hyphens=False)]
 separator=lambda:rail(w,t if animate else 0,col)
 d={} if stale else snap.get("nodes",{})
 stamp=snap.get("at","")
 read="aguardando" if not stamp else "vencida" if stale else stamp[11:19]+" UTC"
 sha=snap.get("head","")[:12] if d else ""
 heading="PAINEL DE CONTROLE   |   Leitura: "+read+"   |   Ambiente: dev"
 if sha:heading+="   |   MAIN/DEV: "+sha if d.get("git",{}).get("state")=="OK" else "   |   DEV: "+sha
 rows=[brand_bar(w,"CentralDark-OS-Bot",col),separator()]
 rows.extend(line(heading,W))
 rows.append(separator())
 # Fixed-size menu area, with a status column on the right.
 left=max(62,int(w*.59));right=w-left-3
 if right<34:left=w-37;right=34
 left_rows=[cyan+"  OPÇÕES / ESTADO"+Z,muted+"  "+"─"*(left-2)+Z]+option_rows(left,t,snap,choice,col,stale,animate,fixed_tags=True)
 right_rows=[]
 def entry(text,c=""):
  for x in textwrap.wrap(text,right,break_long_words=True,break_on_hyphens=False) or [""]:
   right_rows.append(c+x+Z)
 entry("RESUMO DO SISTEMA",W)
 signal_order=(("git","GitHub MAIN"),("story","Storybook"),("build","Compilação / AppImage"),("ci","CI"),("osv","OSV"),("host","VPS / ferramentas"),("docker","Docker / Compose"),("compose","Compose / volume"),("image","Imagem Docker"),("ghcr","GHCR"),("panel","EasyPanel"),("account","Conta / servidor"),("inventory","Inventário"))
 assert {k for k,_ in signal_order}==set(NAMES)
 counts={st:sum(1 for k in NAMES if d.get(k,{}).get("state","PENDENTE")==st) for st in ("OK","FALHOU")}
 counts["PENDENTE"]=len(NAMES)-sum(counts.values())
 entry(f"{counts['OK']}/{len(NAMES)} sinais comprovados",cyan)
 colors={"OK":"92","PENDENTE":"93","FALHOU":"91"}
 glyphs={"OK":"+","PENDENTE":"?","FALHOU":"!"}
 block="██" if right>=38 else "█"
 right_rows.append(" ".join(tint(block,colors[st]) if col else glyphs[st]*len(block) for st in ("OK","PENDENTE","FALHOU") for _ in range(counts[st])))
 entry(f"OK {counts['OK']}  |  PEND {counts['PENDENTE']}  |  FALHA {counts['FALHOU']}",muted)
 if not d:entry("Sem leitura válida; estados pendentes.",muted)
 for k,label in signal_order:
  node=d.get(k,{})
  state=node.get("state","PENDENTE")
  if state not in ("OK","PENDENTE","FALHOU"):state="PENDENTE"
  word={"OK":"OK","PENDENTE":"PEND","FALHOU":"FALHA"}[state]
  right_rows.append(dot(state,t if animate else 0,col)+" "+pad(label,right-8)+tint(word.ljust(6),colors[state]))
 right_rows.append(muted+"─"*right+Z)
 selected=int(choice) if choice.isdigit() and int(choice) in ORDER else None
 footer=[separator(),brand_bar(w,"Feito por CentralDark",col),pad("Setas: detalhes | Enter: executar | Ctrl+C: sair",w),pad("Escolha: "+choice,w)]
 budget=max(0,h-len(rows)-len(footer))
 if len(left_rows)>budget or len(right_rows)+3>budget:
  # In a short terminal use the existing compact menu rather than hide options.
  return frame(w,t,snap,choice,col,stale,0,animate)
 if selected is None:
  entry("PRÓXIMA AÇÃO",W)
  if not d:entry("Aguardando a leitura das verificações.",muted)
  else:
   priority=("osv","ci","build","git","docker","image","ghcr","compose","panel","account","inventory","story","host")
   bad=[k for k in priority if d.get(k,{}).get("state")=="FALHOU"]
   pending=[k for k in priority if d.get(k,{}).get("state","PENDENTE")=="PENDENTE"]
   target=next(iter(bad or pending),None)
   if target:
    entry(NAMES[target],E+("91" if bad else "93")+"m" if col else "")
    entry(ACTIONS[target])
   else:entry("Nenhuma pendência nas sondas atuais.",E+"92m" if col else "")
  entry("Use as setas ou digite uma opção.",muted)
 else:
  # Keep the existing explanations and their priority order.
  room=max(0,budget-len(right_rows))
  if room:right_rows.extend(help_rows(right,t,snap,choice,col,stale,room))
 for i in range(budget):
  a=left_rows[i] if i<len(left_rows) else ""
  b=right_rows[i] if i<len(right_rows) else ""
  rows.append(pad(a,left)+cyan+" │ "+Z+pad(b,right))
 return rows+footer
def frame(w,t,snap,choice="",col=True,stale=False,panel_budget=10,animate=True,height=None):
 if w>=100 and height is not None and height>=32:
  return wide_panel(w,height,t,snap,choice,col,stale,animate)
 W=E+"1;37m" if col else "";Z=R if col else "";red=E+"41m"+W if col else ""
 muted=E+"90m" if col else ""
 bar=lambda x:brand_bar(w,x,col)
 def separator():
  return rail(w,t,col) if animate else (E+"1;36m" if col else "")+"━"*w+Z
 def wrap(text,indent="  "):
  return [indent+v for v in textwrap.wrap(text,max(8,w-len(indent)),break_long_words=True,break_on_hyphens=False)]
 stamp=snap.get("at","")
 read="aguardando" if not stamp else "vencida" if stale else stamp[11:19]+" UTC"
 rows=[bar("CentralDark-OS-Bot"),separator()]
 rows.extend(W+v+Z for v in wrap("PAINEL DE CONTROLE"))
 rows.extend(muted+v+Z for v in wrap("Leitura: "+read+" | Ambiente: dev"))
 rows.append(separator())
 rows.extend(option_rows(w,t,snap,choice,col,stale,animate))
 rows.extend([separator(),bar("Feito por CentralDark")])
 rows.extend(wrap("Setas: detalhes | Enter: executar | Ctrl+C: sair"))
 rows.extend(wrap("Escolha: "+choice))
 # Full explanation only when a number is selected; no repeated list of status IDs.
 if choice and panel_budget>=3:
  rows.extend(["",muted+"─"*w+Z])
  rows.extend(help_rows(w,t,snap,choice,col,stale,panel_budget-2))
 return rows
def navigate(choice,step):
 i=int(choice) if choice.isdigit() and int(choice) in ORDER else None
 return str(ORDER[(ORDER.index(i)+step)%len(ORDER)]) if i is not None else str(ORDER[0 if step>0 else -1])

def report_sections(w,snap,kind="status",inv=None,inv_rc=0,col=True):
 Z=R if col else ""
 bold=E+"1;37m" if col else ""
 color=lambda state:(E+{"OK":"92","PENDENTE":"93","FALHOU":"91"}[state]+"m" if col else "")
 rows=[]
 def add(message,indent="  ",style=""):
  message=re.sub(r"[\x00-\x1f\x7f-\x9f]"," ",str(message))
  rows.extend(indent+style+line+Z for line in textwrap.wrap(message,max(8,w-len(indent)),break_long_words=True,break_on_hyphens=False))
 d={k:dict(snap.get("nodes",{}).get(k,{"state":"PENDENTE","detail":"Sonda sem comprovação."})) for k in NAMES}
 if kind=="inventory" and inv_rc:
  d["inventory"]={"state":"PENDENTE","detail":"Inventário não atualizado nesta consulta (código "+str(inv_rc)+")."}
 failed=[k for k in NAMES if d[k]["state"]=="FALHOU"]
 pending=[k for k in NAMES if d[k]["state"]=="PENDENTE"]
 good=[k for k in NAMES if d[k]["state"]=="OK"]
 blocked=any(k in failed for k in ("ci","osv"))
 groups=(
  ("FALHOU","BLOQUEIO ATIVO" if blocked else "FALHAS MEDIDAS",failed,"Nenhuma falha medida."),
  ("PENDENTE","PENDÊNCIAS",pending,"Nenhuma pendência nas sondas."),
  ("OK","FUNCIONAMENTO COMPROVADO",good,"Nenhuma prova positiva nesta leitura."))
 for state,title,keys,empty in (tuple(reversed(groups)) if kind=="inventory" else groups):
  if state=="FALHOU" and not failed:title="BLOQUEIOS"
  add(title,style=(color(state) if keys else bold))
  if not keys:add(empty,"    ")
  for k in keys:
   add(NAMES[k]+": "+pt_detail(k,d[k]["detail"]),"    • ")
  if state=="FALHOU" and blocked:add("Publicação bloqueada até corrigir a verificação.","    ",color(state))
  rows.append("")
 if kind=="inventory":
  add("INVENTÁRIO REGISTRADO",style=bold)
  if inv_rc or not isinstance(inv,dict) or inv.get("schema")!="centraldarkbot.inventory.v1":
   add("Dados desta consulta não confirmados. O inventário anterior não representa esta leitura.","    ")
  else:
   data=inv.get("encontrado",{})
   packages=data.get("packages",{})
   add(f"Pacotes encontrados: {sum(bool(v) for v in packages.values())}/{len(packages)} | Arquivos versionados: {len(data.get('tracked_files',[]))}","    ")
   add(f"Artefatos: {len(data.get('artifacts',[]))} | Verificações registradas: {len(data.get('checks',[]))}","    ")
   add("GitHub CLI: "+("autenticado" if data.get("github_authenticated") else "não confirmado"),"    ")
   add("Acesso GHCR: "+("credencial configurada; publicação exige comprovação" if data.get("registry_credential_configured") else "pendente"),"    ")
   add("Webhook: "+("guardado; entrega não comprovada nesta consulta" if data.get("webhook_saved") else "pendente"),"    ")
   add("Arquivo: "+str(base/"inventario.json"),"    ")
  rows.append("")
 add("Consulta sem publicação ou alteração dos serviços.",style=bold)
 return rows
def recommended_action(snap,kind,inv_rc):
 d=snap.get("nodes",{})
 failed=[k for k in NAMES if d.get(k,{}).get("state")=="FALHOU"]
 pending=[k for k in NAMES if d.get(k,{}).get("state","PENDENTE")=="PENDENTE"]
 key=next((k for k in ("osv","ci") if k in failed),None)
 if key is None and kind=="inventory" and inv_rc:return "Opção 8: tentar gerar o inventário novamente."
 if key is None:key=next(iter(failed or [k for k in LINKS[7] if k in pending] or pending),None)
 return ACTIONS[key] if key else "Nenhuma ação pendente nas sondas medidas."
def report_frame(w,t,snap,kind,body,offset=0,limit=None,col=True,animate=True,interactive=False,inv_rc=0):
 Z=R if col else "";bold=E+"1;37m" if col else ""
 title="INVENTÁRIO DO SISTEMA" if kind=="inventory" else "DIAGNÓSTICO DE RISCOS"
 separator=lambda:rail(w,t if animate else 0,col)
 stamp=snap.get("at","")
 meta="Leitura: "+(stamp[11:19]+" UTC" if len(stamp)>=19 else "não confirmada")+" | Commit: "+(snap.get("head","")[:12] or "ausente")
 wrap=lambda value:["  "+line for line in textwrap.wrap(value,max(8,w-2),break_long_words=True,break_on_hyphens=False)]
 head=[brand_bar(w,"Centraldark-OS-Bot",col),separator()]+[bold+x+Z for x in wrap(title)]+wrap(meta)+[separator()]
 tail=[separator()]+[bold+x+Z for x in wrap("AÇÃO RECOMENDADA")]+wrap(recommended_action(snap,kind,inv_rc))
 if inv_rc:tail+=wrap("[!] Inventário não atualizado.")
 else:tail+=wrap("[OK] Consulta encerrada.")
 if interactive:
  if limit is not None and len(body)>limit:tail+=wrap("↑ ↓: outras linhas | "+str(offset+1)+"–"+str(min(len(body),offset+limit))+"/"+str(len(body)))
  tail+=wrap("[Enter] Voltar ao painel")
 tail+=[brand_bar(w,"Feito por CentralDark",col)]
 return head+body[offset:None if limit is None else offset+limit]+tail
def report(snap,kind="status",interactive=False,inv_rc=0):
 inv=None
 if kind=="inventory" and not inv_rc:
  try:
   inv=json.loads((base/"inventario.json").read_text())
   if inv.get("schema")!="centraldarkbot.inventory.v1":inv_rc=1
  except (OSError,ValueError,AttributeError):inv_rc=1
 col=bool(not os.environ.get("NO_COLOR") and sys.stdout.isatty() and os.environ.get("TERM") not in ("dumb",""))
 animate=os.environ.get("CD_NO_ANIMATION")!="1"
 fd=None;old=None;entered=False
 def dim():
  z=shutil.get_terminal_size((64,24))
  return max(24,min(78,z.columns-4)),z.lines
 def write(value):os.write(fd,value.encode("utf-8"))
 try:
  if interactive and sys.stdout.isatty():
   try:fd=os.open("/dev/tty",os.O_RDWR)
   except OSError:pass
  w,h=dim()
  body=report_sections(w,snap,kind,inv,inv_rc,col)
  fixed=len(report_frame(w,0,snap,kind,[],col=col,interactive=True,inv_rc=inv_rc))
  if fd is None or not col or h<fixed+5:
   print("\n".join(report_frame(w,0,snap,kind,body,col=col,animate=False,interactive=fd is not None,inv_rc=inv_rc)),flush=True)
   if fd is not None:os.read(fd,4096)
   return inv_rc
  old=termios.tcgetattr(fd);tty.setcbreak(fd)
  write(E+"?1049h"+E+"?25l");entered=True
  offset=0;start=time.monotonic();body_width=w
  while True:
   w,h=dim()
   if w!=body_width:
    body=report_sections(w,snap,kind,inv,inv_rc,col);body_width=w
   fixed=len(report_frame(w,0,snap,kind,[],col=col,interactive=True,inv_rc=inv_rc))
   limit=max(1,h-fixed-4)
   offset=max(0,min(offset,max(0,len(body)-limit)))
   lines=report_frame(w,time.monotonic()-start,snap,kind,body,offset,limit,col,animate,True,inv_rc)
   if len(lines)>h:
    limit=max(1,limit-(len(lines)-h))
    offset=min(offset,max(0,len(body)-limit))
    lines=report_frame(w,0,snap,kind,body,offset,limit,col,False,True,inv_rc)
   if len(lines)>h:
    # Redimensionamento extremo: sair do quadro alternativo e preservar a leitura.
    write(R+E+"?25h"+E+"?1049l");entered=False
    termios.tcsetattr(fd,termios.TCSADRAIN,old);old=None
    print("\n".join(report_frame(w,0,snap,kind,body,col=col,animate=False,interactive=True,inv_rc=inv_rc)),flush=True)
    os.read(fd,4096)
    return inv_rc
   write(E+"H"+"\r\n".join(line+E+"K" for line in lines)+E+"J")
   if not select.select([fd],[],[],.125)[0]:continue
   key=os.read(fd,1)
   if key in (b"\r",b"\n"):return inv_rc
   if key in (b"\x03",b"\x04",b""):return 130
   if key==b"\x1b":
    seq=b""
    for _ in range(5):
     if not select.select([fd],[],[],.04)[0]:break
     seq+=os.read(fd,1)
     if seq[-1:] in (b"A",b"B",b"~"):break
    if seq in (b"[A",b"OA"):offset-=1
    elif seq in (b"[B",b"OB"):offset+=1
    elif seq==b"[5~":offset-=limit
    elif seq==b"[6~":offset+=limit
   elif key==b" ":offset+=limit
 except KeyboardInterrupt:return 130
 finally:
  if entered:write(R+E+"?25h"+E+"?1049l")
  if old is not None:termios.tcsetattr(fd,termios.TCSADRAIN,old)
  if fd is not None:os.close(fd)
def live():
 if os.environ.get("NO_COLOR") or os.environ.get("CD_NO_ANIMATION")=="1" or os.environ.get("TERM") in ("dumb",""):return 75
 try:fd=os.open("/dev/tty",os.O_RDWR)
 except OSError:return 75
 old=None;entered=False
 def write(x):os.write(fd,x.encode("utf-8"))
 def dim():
  z=os.get_terminal_size(fd);return min(124,z.columns-4),z.lines
 try:
  w,h=dim()
  if w<30 or len(frame(w,0,{},panel_budget=0))+1>h:return 75
  old=termios.tcgetattr(fd);tty.setcbreak(fd)
  write(E+"?1049h"+E+"?25l");entered=True
  start=time.monotonic();snap={};sample=0.;choice=""
  with concurrent.futures.ThreadPoolExecutor(max_workers=1) as pool:
   task=pool.submit(collect)
   while True:
    now=time.monotonic()
    if task is not None and task.done():
     try:snap=task.result();sample=now
     except Exception:snap={}
     task=None
    if task is None and now-sample>=60:task=pool.submit(collect)
    w,h=dim()
    stale=not sample or now-sample>90
    base_rows=frame(w,now-start,snap,choice,stale=stale,panel_budget=0)
    if w<30 or len(base_rows)+1>h:return 75
    rows=frame(w,now-start,snap,choice,stale=stale,panel_budget=max(0,min(12,h-len(base_rows)-1)),height=h-1)
    write(E+"H"+"\r\n".join(x+E+"K" for x in rows)+E+"J")
    if not select.select([fd],[],[],.125)[0]:continue
    b=os.read(fd,1)
    if b==b"\x1b":
     seq=b""
     for _ in range(5):
      if not select.select([fd],[],[],.04)[0]:break
      seq+=os.read(fd,1)
      if seq[-1:] in (b"A",b"B",b"C",b"D",b"~"):break
     if seq in (b"[A",b"OA"):choice=navigate(choice,-1)
     elif seq in (b"[B",b"OB"):choice=navigate(choice,1)
     elif not seq:choice=""
     continue
    if b in (b"\r",b"\n") and choice and choice.isdigit() and int(choice) in range(12):print(str(int(choice)),flush=True);return 0
    if b in (b"\x7f",b"\x08"):choice=choice[:-1]
    elif b in (b"\x03",b"\x04",b""):return 130
    elif b.isdigit() and len(choice)<2:choice+=b.decode()
 except KeyboardInterrupt:return 130
 finally:
  if entered:write(R+E+"?25h"+E+"?1049l")
  if old is not None:termios.tcsetattr(fd,termios.TCSADRAIN,old)
  os.close(fd)
if mode in ("static","snapshot"):
 col=bool(not os.environ.get("NO_COLOR") and (sys.stdout.isatty() or os.environ.get("CD_FORCE_COLOR")=="1") and os.environ.get("TERM")!="dumb")
 w=max(24,min(78,shutil.get_terminal_size((64,24)).columns-4))
 snap=collect() if mode=="snapshot" else {}
 print("\n".join(frame(w,0,snap,col=col,stale=not snap,panel_budget=0,animate=False)))
elif mode=="json":print(json.dumps(collect(),ensure_ascii=False))
elif mode in ("status","status-view","inventory","inventory-view"):
 sys.exit(report(collect(),"inventory" if mode.startswith("inventory") else "status",mode.endswith("-view"),inventory_rc))
elif mode=="live":sys.exit(live())
elif mode=="test":
 snap={"at":"2026-12-17T22:03:00+00:00","nodes":{k:{"state":"OK","detail":"Prova simulada"} for k in NAMES}}
 assert states(snap)[7]=="OK" and states(snap)[10]=="PENDENTE"
 snap["nodes"]["osv"]={"state":"FALHOU","detail":"OSV-Scanner: failure"}
 snap["nodes"]["image"]={"state":"PENDENTE","detail":"Falta imagem da revisao"}
 assert states(snap)[5]==states(snap)[7]=="FALHOU" and states(snap,True)[7]=="PENDENTE"
 a,b=frame(60,0,snap),frame(60,.8,snap)
 assert a[0]==b[0] and a[1]!=b[1] and a[2]==b[2]
 footer=lambda rows:next(x for x in rows if "Feito por CentralDark" in x)
 assert footer(a)==footer(b)
 assert dot("OK",0)!=dot("OK",.8) and dot("FALHOU",0)==dot("FALHOU",.8)
 assert all("\x1b" not in x and len(x)<=45 for x in frame(45,0,snap,col=False))
 overview="\n".join(help_rows(64,0,snap,col=False,budget=12))
 assert all(x in overview for x in ("VERMELHO","AMARELO","VERDE","Segurança OSV"))
 selected="\n".join(help_rows(64,0,snap,"5",False,budget=12))
 assert "falhou" in selected and "Publicar imagem na nuvem" in selected
 assert "Prova vencida" in "\n".join(help_rows(64,0,snap,col=False,stale=True))
 assert navigate("",1)=="1" and navigate("1",1)=="2" and navigate("0",1)=="1" and navigate("1",-1)=="0"
 assert ORDER==list(range(1,12))+[0]
 assert all(navigate(str(i),1)==str((i+1)%12) for i in range(12))
 assert all(navigate(str(i),-1)==str((i-1)%12) for i in range(12))
 assert len(frame(60,0,snap,"5",panel_budget=0))<len(frame(60,0,snap,"5",panel_budget=10))
 for width in (30,35,45,60,78):
  for budget in (0,3,4,6,10,12):
   for choice in ("","5","10","11","0"):
    rows=frame(width,0,snap,choice,col=False,panel_budget=budget)
    assert all(len(x)<=width for x in rows),(width,budget,choice,rows)
 assert all(x in "\\n".join(help_rows(60,0,snap,col=False,stale=True,budget=12)) for x in ("Verde:","Amarelo:","Vermelho:"))

 assert inline_reason(5,snap)=="BLOQ: OSV" and inline_reason(6,snap)=="BLOQ: OSV" and inline_reason(7,snap)=="BLOQ: OSV"
 assert inline_reason(11,snap)=="VER AGORA: OSV"
 assert inline_reason(5,snap,True)=="PEND: leitura"
 assert inline_reason(1,snap).startswith("OK:")
 flat=frame(76,0,snap,col=False)
 assert [int(m.group(1)) for line in flat if (m:=re.match(r"^..\[\s*(\d+) \]",line))]==ORDER
 assert all(any(f"[{i:2d} ]" in l and "["+inline_reason(i,snap)+"]" in l for l in flat) for i in ORDER if i)
 assert not any("VERMELHO [" in l for l in flat)
 snap["head"]="584ad2b3cf7e";snap["seconds"]=1
 snap["nodes"]["ci"]={"state":"PENDENTE","detail":"All required checks pass: ausente"}
 inv={"schema":"centraldarkbot.inventory.v1","encontrado":{"packages":{"git":"1","bun":None},"tracked_files":[{}],"artifacts":[{}],"checks":[{}],"webhook_saved":True}}
 for width in (30,45,60,78):
  for kind in ("inventory","status"):
   body=report_sections(width,snap,kind,inv,0,False)
   rows=report_frame(width,0,snap,kind,body,col=False,interactive=True)
   assert all(len(line)<=width and "\x1b" not in line for line in rows)
   out=" ".join(rows)
   assert out.count("Centraldark-OS-Bot")==1 and out.count("Feito por CentralDark")==1
   assert "falhou" in out and "failure" not in out and "All required checks pass" not in out
   assert "Voltar ao painel" in out and "Publicação bloqueada" in out
   assert "AÇÃO RECOMENDADA" in out
   if kind=="inventory":assert "Pacotes encontrados: 1/2" in out
   assert report_frame(width,0,snap,kind,body,col=True)[1]!=report_frame(width,.8,snap,kind,body,col=True)[1]
 failbody=" ".join(report_sections(78,snap,"inventory",inv,1,False))
 assert "não atualizado" in failbody and "Pacotes encontrados" not in failbody
 assert pt_detail("ci","All required checks pass: in_progress | check 42")=="em execução | verificação 42"
 assert pt_detail("osv","OSV-Scanner: failure")=="falhou"

 print("PASS: grupos, 12 IDs, motivos na linha, OSV bloqueia 5/6/7, diagnóstico 11 acessível, RGB, largura, expiração e NO_COLOR.")


else:sys.exit(2)
PYSINAIS
}

menu() {
  if command -v python3 >/dev/null; then
    sinais "${1:-static}"
    return $?
  fi
  aio_detect_width
  printf '\n'
  aio_bar_red "Centraldark-OS-Bot"
  aio_sep
  printf '  %sCENTRAL DE ATUALIZAÇÃO%s\n' "$AIO_WHITE" "$C_RST"
  aio_sep
  printf '  DIA A DIA E PREPARAÇÃO\n'
  aio_menu_row 1 "Ver telas do sistema (Storybook)"
  aio_menu_row 2 "Gerar aplicativo (Storybook + Linux)"
  aio_menu_row 3 "Salvar alterações no GitHub MAIN"
  aio_menu_row 4 "Empacotar aplicativo (Docker local)"
  printf '  PUBLICAÇÃO E SERVIDOR\n'
  aio_menu_row 5 "Publicar imagem na nuvem (GHCR)"
  aio_menu_row 6 "Atualizar servidor (EasyPanel)"
  aio_menu_row 7 "Atualizar TUDO de uma vez"
  printf '  ADMINISTRAÇÃO E DIAGNÓSTICO\n'
  aio_menu_row 8 "Ver resumo do sistema e arquivos"
  aio_menu_row 9 "Configurar acessos (GitHub + EasyPanel)"
  aio_menu_row 10 "Instalar ou recuperar o sistema do zero"
  aio_menu_row 11 "Diagnóstico de riscos e bloqueios"
  printf '  SAÍDA\n'
  aio_menu_row 0 "Sair"
  aio_sep
  aio_bar_red "Feito por CentralDark"
  printf '\n'
  printf '  %s●%s Verde: funcionamento comprovado.\n' "$AIO_GREEN" "$C_RST"
  printf '  %s○%s Amarelo: pendente ou sem prova.\n' "$AIO_YELLOW" "$C_RST"
  printf '  %s●%s Vermelho: falha comprovada.\n' "$AIO_RED" "$C_RST"
  printf '  11: motivos reais das cores.\n\n'
}
executar_opcao() {
  case "$1" in
    1) visualizar ;;
    2) preparar ;;
    3) salvar_main ;;
    4) criar_imagem ;;
    5) confirmar "Publicar imagem no GHCR após validar CI e OSV?" && publicar_imagem ;;
    6) deploy ;;
    7) tudo ;;
    9) configurar_integracao ;;
    10) instalar_recuperar ;;
    *) return 2 ;;
  esac
}
if [[ "${1:-}" == --painel-worker ]]; then
  [[ "${CD_EXEC_WORKER:-0}" == 1 && "${CD_EXEC_OPTION:-}" =~ ^(1|2|3|4|5|6|7|9|10)$ && "${CD_EXEC_EVENT_FD:-}" =~ ^[0-9]+$ && "${CD_EXEC_ACK_FD:-}" =~ ^[0-9]+$ ]] || exit 2
  [[ "$(stat -Lc '%d:%i' /proc/self/fd/9 2>/dev/null)" == "$(stat -Lc '%d:%i' "$BASE/.menu.lock" 2>/dev/null)" && -f "$BASE/.menu.lock" ]] || exit 2
  flock -n 9 || exit 3
  executar_opcao "$CD_EXEC_OPTION"
  exit $?
fi
if [[ "${1:-}" == --plan-install ]]; then plano_instalacao; exit $?; fi
if [[ "${1:-}" == --package ]]; then empacotar; exit $?; fi
if [[ "${1:-}" == --status ]]; then status; exit $?; fi
if [[ "${1:-}" == --menu ]]; then menu; exit 0; fi
if [[ "${1:-}" == --signals ]]; then sinais json; exit $?; fi
if [[ "${1:-}" == --health ]]; then sinais status; exit $?; fi
if [[ "${1:-}" == --test-signals ]]; then sinais test; exit $?; fi
# Um menu escritor por vez; o usuario confirma que o Hermes encerrou a edicao.
mkdir -p "$BASE" || exit 1
exec 9>"$BASE/.menu.lock" || exit 1
flock -n 9 || { falha "Outro menu está aberto."; exit 1; }
if [[ "${1:-}" == --install ]]; then painel_execucao 10; exit $?; fi
if [[ "${1:-}" == --tudo ]]; then tem_dev || exit 1; painel_execucao 7; exit $?; fi
while true; do
  if [[ -t 0 && -t 1 ]] && command -v python3 >/dev/null; then
    escolha=$(sinais live); live_rc=$?
    if (( live_rc == 75 )); then
      menu snapshot
      printf '%sEscolha:%s ' "$AIO_GREEN" "$C_RST"
      read -r escolha || break
    elif (( live_rc != 0 )); then break
    fi
  else
    menu
    printf '%sEscolha:%s ' "$AIO_GREEN" "$C_RST"
    read -r escolha || break
  fi
  case "$escolha" in 1|2|3|4|5|6|7|9) tem_dev || { falha "Use a opção 10 para preparar o ambiente."; continue; } ;; esac
  case "$escolha" in
    1|2|3|4|5|6|7|9|10) painel_execucao "$escolha" ;;
    8) status view ;;
    11) sinais status-view ;;
    0) break ;;
    "") continue ;;
    *) printf '%sOpção inválida.%s\n' "$AIO_YELLOW" "$C_RST"; continue ;;
  esac
  rc=$?
  if [[ "$escolha" == 8 || "$escolha" == 11 ]]; then
    (( rc != 130 )) || break
    continue
  fi
  if [[ "$rc" == 0 ]]; then
    printf '%s[OK]%s Etapa encerrada.\n' "$AIO_GREEN" "$C_RST"
  else
    printf '%s[!]%s Etapa interrompida. Código: %s. Nenhum próximo passo automático.\n' "$AIO_RED" "$C_RST" "$rc"
  fi
done
