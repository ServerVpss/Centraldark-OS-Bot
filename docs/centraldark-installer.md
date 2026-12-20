# Centraldark-OS-Bot — instalador e menu único

Owner: scripts/centraldark-menu.sh. O arquivo operacional instalado em /srv/centraldarkbot/menu.sh é uma cópia do mesmo código, não um segundo menu. Perfil inicial: Ubuntu 24.04 x86_64. O estado deste instalador é CANDIDATO até prova real de instalação em VPS vazia e publicação funcional.

## Comandos

- Menu: bash /srv/centraldarkbot/menu.sh
- Pré-verificação sem instalar: bash scripts/centraldark-menu.sh --plan-install
- Instalação incremental: bash scripts/centraldark-menu.sh --install
- Inventário: opção 8 ou --status
- Configuração inicial: opção 9
- Instalar/recuperar: opção 10
- Status geral, sinais e riscos: opção 11 ou --health
- Sinais em JSON: --signals
- Desativar animação: CD_NO_ANIMATION=1; saída sem cor: NO_COLOR=1
- Atualização mestre: opção 7
- Pacote cumulativo: --package
- Contraprova local sem rede: bash scripts/test-centraldark-menu.sh scripts/centraldark-menu.sh

O pacote centraldark-os-bot-install.tar.gz é reproduzível e contém menu.sh, manifest.json e README.md. Não contém credenciais, inventário privado, dados, caches ou uma imagem de produção não homologada. O inventário real é local, em /srv/centraldarkbot/inventario.json (0600). Logs e recibos de etapa permanecem em /srv/centraldarkbot/logs. O manifesto fixa a referência DEV e hashes de ferramentas; APT reutiliza as dependências existentes e instala as ausentes. Não substitui serviços ou volumes existentes. EasyPanel novo requer host vazio, conta administrativa, criação do serviço e URL do próprio painel. Outros sistemas e arquiteturas permanecem pendentes.

## Verificações e limites

O GitHub CLI consulta as verificações da revisão exata. Se a verificação OSV não foi criada pelos filtros de caminhos, solicita o workflow oficial uma vez. Estado pendente não equivale a falha; falha não equivale a aprovação. Limite de acompanhamento: 30 min por execução. A imagem só é publicada após gates aprovados e o teste de inicialização original, e o webhook é chamado depois do push da imagem. Nenhum segredo é impresso pelo menu.

O painel universal reutiliza os mesmos comandos e identifica falhas na etapa ativa. Transferência só recebe percentual quando há total informado. A opção 9 distingue credencial ausente, inválida e sem `write:packages`; uma credencial válida não prova autorização para publicar. A opção 5 confirma o índice remoto e o manifesto `linux/amd64` contra a imagem local antes de registrar publicação. O cancelamento da consulta CI usa `timeout --foreground`, para que o processo de consulta acompanhe o grupo do worker.

#OBSERVACOES# A opção 6 reutiliza um serviço já atualizado somente quando a imagem local da revisão e a tag `producao` têm o mesmo ID que o container, a revisão e o volume esperado coincidem, e o socket e `openbot status` respondem. Nesse caso não envia webhook nem publica imagem. Essa prova não verifica login, roteamento externo ou saúde integral. Uma mudança somente no menu ainda invalida a revisão global: equivalência de insumos entre revisões e recuperação dos demais marcos permanecem pendentes.

#OBSERVACOES# O fluxo Web candidato da opção 7 exige recibo local de revisão e versão ativa. Com recibo válido, alterações exclusivas em `apps/web` executam o build e o upload de versão no Worker `centraldarkbot-web`; alterações somente no menu não disparam publicação. Mudanças compartilhadas ou recibos ausentes permanecem pendentes, sem iniciar Docker ou API por suposição. Um upload de resultado incerto deixa `.web-deploy-pendente` e exige reconciliação antes de outra tentativa. Este fluxo ainda não foi homologado em produção nem instalado.

Em 18/12/2026, a imagem da revisão `713c0473af92fe41e9f98976f57f2234f18637ae` foi publicada com índice `sha256:1e178be9a327a9dd2e1415a3343017eda5566df690c68d10942459e6161cef32` e manifesto Linux `sha256:f9a609f2a50e851c6a04a35f0766a567dc2574ba1bfe1632a8bce4e13f1cdc4f`. Esta prova pertence àquela revisão; não atribui a imagem a commits posteriores. A causa histórica da recusa `denied` permanece desconhecida. Código 1 observado fora do recibo de build não comprova falha de compilação: o recibo `etapa-OfrtWQtQ.json` registra build Docker com exit 0.

As contraprovas PTY com serviços simulados cobrem recusa, manifesto divergente, entrada oculta, Ctrl+C, retorno ao painel e trava. Fonte na MAIN, pacote candidato e imagem publicada são provas distintas; a instalação em VPS vazia continua pendente.

## Recibo de desenvolvimento — 2026-12-17

Base: 584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a. Menu instalado na Contabo e lido de volta. Perfil atual observado: Ubuntu 24.04 x86_64, Node 24.24.0, Bun 1.4.2, Docker 29.10.1, Compose 5.8.0. Inventário: 15/15 pacotes base encontrados, 13.244 arquivos versionados no commit, um AppImage encontrado com recibo de build correspondente à árvore. Testes de sintaxe, largura, tema, pacote e contraprova simulada dos estados CI aprovados. Instalação completa em VPS vazia, publicação GHCR, SBOM completo e saúde final do serviço próprio ainda não comprovados. Não promover produção enquanto OSV/CI falharem.

## Referências

- https://cli.github.com/manual/gh_run_watch
- https://docs.github.com/rest/checks/runs
- https://docs.docker.com/engine/install/ubuntu/
- https://docs.docker.com/build/metadata/attestations/
- https://bun.com/docs/pm/cli/install
- https://easypanel.io/docs
- https://github.com/ServerVpss/CentralDark/blob/main/CentralDark-Core/docs/ARQUITETURA/CENTRALDARK-TRIGGER-FABRIC/PROVEN-DETERMINISTIC-LOCK.yml


## Evolução visual e sinais — 2026-12-17

#OBSERVACOES# | owner: scripts/centraldark-menu.sh | escopo: renderização e sondas de leitura | doc_ref: docs/centraldark-installer.md

Fonte visual local: Experimento-Aranha/mini-tui.py, função de interpolação HSV (linhas 576–583), ease_cubic, blend_rgb e pulse_rgb (1604–1617). O menu adapta a mesma técnica, com Python padrão já presente no perfil. Sem dependências gráficas novas. Um compositor em primeiro plano; a animação RGB modifica apenas os três separadores originalmente ciano. Cabeçalho/rodapé vermelhos preservados. Verde pulsa suavemente em 1,8 s somente com prova positiva; vermelho e amarelo são estáveis; informação vencida volta a pendente. Opção 0 neutra. As sondas são limitadas e independentes do relógio visual: atualização a cada 60 s, validade de 90 s. Encerrar a tela restaura o cursor. Terminais não interativos, estreitos/baixos, NO_COLOR ou CD_NO_ANIMATION usam o menu estático, cujos indicadores não alegam saúde.

A opção 11 consulta 13 pontos: VPS/ferramentas, Storybook, build/AppImage, GitHub MAIN, CI, OSV, Docker/Compose, imagem, GHCR, Compose local, container de produção, conta/servidor e inventário. Mostra o SHA observado, falhas e primeiro ponto pendente, com ação indicada. Não lê arquivos de credenciais, não chama webhook, não autentica conta e não promove produção. A prontidão da API de conta e a entrega do gatilho ainda não foram comprovadas; um container running não equivale a serviço saudável. A opção 10 não recebe verde apenas por detectar o perfil instalado, pois falta homologação em VPS vazia.

Recibo: testes locais de sintaxe, 12 opções, largura 45, NO_COLOR, isolamento de RGB, pulso verde, falha fixa, expiração e propagação de falhas passaram; PTY isolado com 5 quadros, 324 cores e restauração da tela/cursor passou. Sonda real no SHA 584ad2b3cf7e: Storybook, build, MAIN, Docker e Compose local OK; OSV failure (check 154698944513), CI ausente, imagem/GHCR/produção/conta pendentes. Nenhum deploy executado. Aceite visual na janela do CHEFE ainda pendente.

Referências: https://code.visualstudio.com/docs/terminal/appearance ; https://invisible-island.net/xterm/ctlseqs/ctlseqs.html ; https://no-color.org/ ; https://docs.docker.com/reference/cli/docker/inspect/ ; https://docs.github.com/en/rest/checks/runs .


## Painel de explicação contextual — 2026-12-17

#OBSERVACOES# | owner: scripts/centraldark-menu.sh | doc_ref: docs/centraldark-installer.md | escopo: área abaixo de Escolha, navegação e retenção de relatórios.

O painel resume por cor os estados do mesmo snapshot das bolinhas, com os números das opções e a causa comprovada ou pendente. Não gera consultas por quadro. Antes da primeira leitura ou quando a prova expira, informa que ainda não há comprovação. Digitar o número ou navegar com as setas destaca a opção e mostra os detalhes; apenas Enter confirma a execução. Não altera os nomes, a numeração, os gates ou as receitas operacionais. As opções 8 e 11 mantêm a saída visível até Enter no modo interativo; o sucesso da consulta não transforma uma falha observada em aprovação. A largura e altura limitam o painel; a opção 11 oferece o relatório completo. O fallback estático mantém a legenda sem declarar saúde.

Referências de interação consultadas: https://github.com/charmbracelet/gum (choose, cursor e ajuda); https://core.telegram.org/bots/features (comandos com descrições); https://code.visualstudio.com/docs/terminal/appearance (cores do terminal). Nenhuma dependência adicional.

Provas: sintaxe, 12 opções, RGB seletivo, expiração, seleção por número/setas, renderização sem cores e largura 30/35/45/60/78 com orçamentos 0/3/4/6/10/12. O primeiro teste da revisão de acabamento detectou overflow da mensagem de truncamento em 30 colunas; corrigido e retestado antes de instalar. PTY isolado de 80x42 com sondas reais: resumo de cores, prévia de 5 com falha OSV (check 154698944513), seta para 6, opção 11 com relatório retido, Enter para voltar e opção 0 passaram. Nenhum deploy, alteração de configuração ou execução da opção 5/6. Aceite visual do novo painel na janela do CHEFE pendente.


## Painel de controle por intenção — 2026-12-17

#OBSERVACOES# | owner: scripts/centraldark-menu.sh | doc_ref: docs/centraldark-installer.md | escopo: organização visual e confirmação de ações críticas.

O menu único mantém IDs e execução existentes: DIA A DIA (1,2,3,8), BUILD E SERVIDOR (4,6,9,10), ACOES CRITICAS E DIAGNOSTICO (5,7,11), Sair (0). Horário da leitura UTC e ambiente DEV no cabeçalho. Cada linha apresenta o estado e a causa curta do mesmo snapshot; a seleção detalha os motivos, sem exigir decodificar uma lista de números no rodapé. CI/OSV integram também a condição visual da opção 6, pois deploy chama a publicação. A opção 11 apresenta alerta e continua acessível, mesmo se houver falha. A opção 5 pede confirmação antes de executar; a opção 7 preserva sua confirmação inicial, explicitando a autorização de atualização completa. Confirmações posteriores e gates existentes permanecem. Nenhuma alteração nas receitas de build, publicação ou deploy. Sem nova biblioteca ou arquitetura: apresentação Python padrão, execução Bash e sondas únicas, no mesmo script portátil e pacote cumulativo. O fallback Python usa a mesma apresentação estática; --menu é somente prévia sem consultas, com estados pendentes. Terminal estreito usa rótulos curtos e quebra de linha quando necessário.

Provas: bash -n, testes de agrupamento/12 IDs, motivos inline, propagação OSV para 5/6/7, opção 11 não bloqueada, RGB, largura 30/35/45/60/78, expiração, NO_COLOR. PTY isolado 80x42 com medição real às 22:22:07 UTC: 1/2/3 OK; 4/8/9/10 pendentes; 5/6/7 bloqueados por OSV; 11 alerta OSV. Setas 3→8→4, recusas das confirmações 5/7, saída e restauração da tela/cursor passaram. Não houve publicação nem deploy. Inventário anterior ao novo menu torna-se pendente até ser renovado. Aceite visual pelo CHEFE e CI de promoção permanecem separados.

Referências: https://github.com/charmbracelet/gum (choose/confirm/spin) e https://code.visualstudio.com/docs/terminal/appearance (true color). ShellCheck não encontrado na Contabo; nenhuma extensão, fonte ou configuração do VS Code alterada. Testes existentes e bash -n usados.


## Subtelas unificadas e português natural — 2026-12-17

#OBSERVACOES# | owner: scripts/centraldark-menu.sh | doc_ref: docs/centraldark-installer.md | escopo: apresentação do menu e subtelas 8/11 | base: 3c95f63338e3f2f5541b1bc6c5b4b492740292d3.

O painel preserva as 12 opções, a ordem, os motivos na mesma linha e as confirmações existentes. Os rótulos das seções e das sondas usam português acentuado. As verificações continuam comparando os nomes e estados técnicos originais; apenas a apresentação traduz, por exemplo, `All required checks pass: ausente` e `OSV-Scanner: failure`. O JSON técnico continua preservado. A identidade vermelha e a função RGB existentes são compartilhadas entre as telas.

A opção 8 gera o inventário pelo owner existente, sem despejar uma saída intermediária. A opção 11 mantém a consulta de diagnóstico. As duas apresentam blocos por estado, horário UTC, commit, ação recomendada fixa no rodapé e retorno por Enter. A opção 8 prioriza os verdes e inclui contagens, autenticação constatada, referência ao inventário e estado de configuração do webhook sem expor segredos. A opção 11 prioriza bloqueios e pendências. Falha da consulta do inventário conserva o código de saída e não reutiliza os números anteriores como prova. A saída interativa usa o buffer alternativo do terminal, rolagem por setas e restauração no finally; sem cor, sem TTY ou em terminal muito baixo, usa relatório estático. A saída estática não é prova de aprovação. A ação de consulta não ignora CI/OSV nem publica ou implanta.

**Recibo de teste isolado:** candidato script blob e33b2494c717e839e3abaab1610316b76825585a, teste blob 0f0d6d3aedf29fde852c1d3770b9f38025e126a2. bash -n e contrato existente, 12 IDs, ordem, estado por cor, larguras 30/35/45/60/78, traduções, três membros do pacote sem segredos e hash determinístico em duas gerações: PASS. Pacote de teste SHA-256 63afcabe1ce8a70291919a8f1955d2faa6b5e40ae5872972ade48f9a20390c42. PTY 80x42 com sondas e inventário simulados: opção 8, opção 11, rolagem, retorno único, restauração da tela e contraprova de inventário com falha: PASS, exit 0. Os comandos operacionais anteriores à função status permaneceram byte a byte iguais. O ensaio foi feito em diretório temporário isolado; o menu instalado na Contabo manteve SHA-256 0b819ba02272fceaa23ffae6b3d8764ed23649ebf05a1a46c621c9a2972816ed antes/depois. Nenhum arquivo de instalação, serviço ou produção foi atualizado. Aceite visual do CHEFE, integração e aplicação na Contabo continuam pendentes por autorização separada. Sem declaração de FIXED_POINT global.

Referências: https://code.visualstudio.com/docs/terminal/appearance ; https://invisible-island.net/xterm/xterm.faq.html ; https://docs.python.org/pt-br/3/library/textwrap.html .


## Continuidade do owner — !MCCC, checklist e RASTRO

<!-- CD-BOT-PR3-CHECKPOINT-OWNER -->
Identidade estável: `CD-BOT-PR3-MENU` / `CD-BOT-PR3-MENU-CHECKPOINT`. IDs atribuídos nesta reconciliação; não apresentados como IDs históricos de runtime. Este documento existente é o registro versionado de continuidade do menu/instalador. Reutilizar este arquivo e o [PR #3](https://github.com/ServerVpss/Centraldark-OS-Bot/pull/3); não criar outro checklist ativo. A pasta de trabalho local ainda não foi conferida nesta auditoria porque a inspeção remota foi bloqueada; caso exista checkpoint anterior do mesmo owner, reconciliar e vincular ao responsável vigente em vez de manter dois registros. A regra original do fork sobre TASKS.md local ignorado pelo Git permanece aplicável; não presumir seu conteúdo ou substituí-lo.

**Entrada e retomada:** consultar BOOT → LEIA → owner e !MCCC; buscar checkpoint da pasta atual, superiores e subpastas pertinentes, mapa central e links reais. Para módulos já mapeados, reutilizar o checkpoint central. Para owner sem registro comprovado, com escrita autorizada, criar somente um `checkpoint/README.md` na raiz real. Ausência de prova não autoriza criar. Antes de todo delta material, recuperar o último PASS; atualizar o mesmo roadmap, checklist e registro de descoberta, erro, correção ou aprendizado; teste, contraprova e readback; registrar `NEXT_CURSOR`. Manter as 29 chaves na ordem abaixo, inclusive quando um valor for UNKNOWN/PENDENTE ou NAO_APLICAVEL justificado. Commit curto referencia a prova versionada; não duplicar todo o recibo na mensagem Git. Preservar o histórico e usar links diretos para commit, arquivo/linha e PR.

### Checklist vivo / roadmap

| ID | Etapa | Estado e prova |
| --- | --- | --- |
| C01 | Menu, 12 opções, português, RGB e subtelas 8/11 | PASS histórico — [código e teste](https://github.com/ServerVpss/Centraldark-OS-Bot/commit/747c1bc0e6d21d218bfc7a3e5b42993078ce0627); aceite visual separado. |
| C02 | Instalação local, pacote cumulativo, inventário e backup | PASS histórico — [recibo](https://github.com/ServerVpss/Centraldark-OS-Bot/pull/3#issuecomment-7823594838); não equivale a deploy. |
| C03 | Conferir checkpoint e recibo estruturado | PENDENTE — leitura local bloqueada; validação documental de 29 campos nesta revisão. |
| C04 | Aceite visual do CHEFE | PENDENTE — conferir as subtelas 8/11. |
| C05 | CI e segurança OSV da revisão efetiva | PENDENTE — falha OSV registrada na DEV anterior; revalidar a revisão exata. |
| C06 | Integrar PR e publicar imagem própria | PENDENTE — depende de C04/C05 e gates vigentes. |
| C07 | EasyPanel, digest, saúde e webhook | PENDENTE — depende de C06. |
| C08 | Instalação em VPS vazia | PENDENTE — homologação independente, sem alterar a produção atual. |

Último PASS: C02, conforme recibo de 2026-12-17T22:45:36Z. Próximo passo: conferir a persistência do RASTRO e reconciliar o checkpoint local quando a rota estiver disponível, sem impedir frentes independentes autorizadas. Não declarar FIXED_POINT global.

### Registro recuperado — instalação local (data do recibo original)

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-PR3-INSTALL-20261217"
FINDING_ID: "CD-BOT-PR3-F-INSTALL-001"
DATA_ISO: "2026-12-17T22:45:36Z"
AGENTE: "ChatGPT"
OWNER: "scripts/centraldark-menu.sh; continuidade: docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/menu-instalador-inventario"
MAIN_SHA: "584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a"
HEAD_SHA: "747c1bc0e6d21d218bfc7a3e5b42993078ce0627"
BLOB_SHA: "e33b2494c717e839e3abaab1610316b76825585a"
ARQUIVO: "scripts/centraldark-menu.sh"
LINHA: "750; 1046–1113; 1372; 1375"
DESCOBERTA: "Subtelas 8/11 unificadas e menu local instalado; recibo original com provas técnicas e bloqueios."
HIPOTESE: "Reutilizar o renderizador existente sem criar outro instalador."
CAUSA: "Saídas anteriores sem isolamento e rótulos sem acentuação, conforme recibos do documento."
BASELINE_T0: "HEAD 3c95f63338e3f2f5541b1bc6c5b4b492740292d3; menu anterior SHA-256 0b819ba02272fceaa23ffae6b3d8764ed23649ebf05a1a46c621c9a2972816ed (recibo histórico)."
MENOR_DELTA: "Mesma fonte, subtelas e testes; instalação local de 747c1bc0e6d2 autorizada, sem deploy."
TESTE: "Recibo histórico: bash -n, --test-signals, --package, --status, --menu e readback, exit 0."
RESULTADO_T1: "Recibo histórico: menu instalado; 15/15 pacotes; 13.244 arquivos versionados; pacote 3/3; CI pendente e OSV falhou na revisão DEV."
CONTRAPROVA: "PTY isolado; hash antes/depois da instalação e backup registrados; DEV permaneceu no commit MAIN informado. Não repetidos nesta auditoria."
EVIDENCIA_SHA256: "034b6c865361dbe35524c6a4480f0eea63b263c18f279f9adeab0115617ef085"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/pull/3#issuecomment-7823594838 ; https://github.com/ServerVpss/Centraldark-OS-Bot/blob/747c1bc0e6d21d218bfc7a3e5b42993078ce0627/scripts/centraldark-menu.sh#L1046-L1113"
STATUS: "PASS_HISTORICO_LOCAL_MENU_INSTALL; nova leitura Contabo não comprovada."
DEPENDENCIAS: "CI/OSV do código efetivo; aceite visual; publicação GHCR e saúde EasyPanel."
ULTIMO_PASS: "Instalação local e readback descritos no recibo de 22:45:36 UTC."
NEXT_CURSOR: "Conferir 8/11 visualmente; reconciliar CI/OSV sem dispensar gates."
FIXED_POINT: "PENDENTE: aceite visual, CI/OSV, integração e publicação real não comprovados."
```

### Descoberta e correção — lacuna no RASTRO

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-PR3-RASTRO-20261217"
FINDING_ID: "CD-BOT-PR3-F-RASTRO-001"
DATA_ISO: "2026-12-17T22:50:37.741Z"
AGENTE: "ChatGPT"
OWNER: "scripts/centraldark-menu.sh; continuidade: docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/menu-instalador-inventario"
MAIN_SHA: "584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a"
HEAD_SHA: "747c1bc0e6d21d218bfc7a3e5b42993078ce0627"
BLOB_SHA: "0c6a8c98045a868dfa0fdd7691954fc0115a042a"
ARQUIVO: "docs/centraldark-installer.md"
LINHA: "81–87 (documento anterior, recibo de teste); comentário 7823594838"
DESCOBERTA: "Último recibo do PR #3: 0/29 campos com rótulos YAML exatos, embora contenha evidências em texto. A Skill Segredo Agente Remoto já exige os 29 campos."
HIPOTESE: "Completar o contrato no documento de continuidade existente, sem segundo checkpoint."
CAUSA: "O recibo anterior não aplicou a estrutura obrigatória; causa da omissão interna não medida."
BASELINE_T0: "Documento já reúne owner, comandos, provas e histórico. Árvore HEAD consultada sem truncamento: 14.972 entradas; único candidato documental do escopo é este arquivo. MAIN e PR #2 não contêm este documento/menu. Inspeção de checkpoints locais na Contabo bloqueada pela ferramenta; ausência local não comprovada."
MENOR_DELTA: "Preservar integralmente o documento anterior e acrescentar um checklist vivo, roadmap e registros no contrato de 29 campos. Não criar pasta ou mudar código, Skill, runtime ou gate."
TESTE: "Contagem de 29 chaves únicas e ordem exata em cada registro; prefixo histórico preservado; comparação de escopo Git; readback após publicação exigido."
RESULTADO_T1: "Registro estruturado preparado; aprovação da persistência depende de readback do commit e blob."
CONTRAPROVA: "Nenhuma alteração do script, dos testes, MAIN ou Contabo neste delta; ausência de outro checkpoint local não inferida."
EVIDENCIA_SHA256: "UNKNOWN: hash SHA-256 próprio da auditoria não medido; blob Git e recibo histórico identificados separadamente."
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/commit/747c1bc0e6d21d218bfc7a3e5b42993078ce0627 ; https://github.com/ServerVpss/Centraldark-OS-Bot/pull/3#issuecomment-7823594838"
STATUS: "PENDENTE até readback; auditoria documental de conformidade do recibo concluída."
DEPENDENCIAS: "Checkpoint local ainda não confirmado; fiscal canônico exige jornada/proveniência, validação automática dos 29 campos em todos os consumidores não comprovada."
ULTIMO_PASS: "Recibo histórico de instalação local; fonte e PR relidos nesta auditoria."
NEXT_CURSOR: "Conferir commit/documento; resolver checkpoint local na próxima entrada autorizada; manter mesmo registro ou reconciliar com o owner existente, sem duplicação."
FIXED_POINT: "PENDENTE: aceite visual, CI/OSV, integração e publicação real não comprovados."
```

Fonte canônica: [Skill Mãe !MCCC](https://github.com/ServerVpss/CentralDark/blob/cf9bd4e206642125c646d94b6f2837de20a5a7fe/CentralDark-Core/.agents/skills/centraldark-operational-method/SKILL.md#centraldark_mccc_propagacao_20261212) e [RULES — continuidade](https://github.com/ServerVpss/CentralDark/blob/cf9bd4e206642125c646d94b6f2837de20a5a7fe/CentralDark-Core/RULES.md#alterar-arquivos-sem-perder-continuidade). O rastro permanente não cria um novo banco de memória.


### Verificação automática real — C03 (continuidade do mesmo checkpoint)

🟢 Estrutura dos 2 registros anteriores: 29/29 cada. 🟢 Commits, blobs e vínculos relidos no GitHub. 🟡 Evidência SHA-256 da auditoria anterior (linha 147) não comprovada; preservar UNKNOWN. Exit 2, sem promoção. O verificador foi implementado e testado no [PR #2309 do CentralDark](https://github.com/ServerVpss/CentralDark/pull/2309), HEAD `3a3812594387ce9fa99034e180c860a23317e5c2`. A execução ocorreu em cópia temporária na Casa; a Contabo não foi modificada. A obrigação de chamar o fiscal com as identidades reais do achado permanece; consumo em todos os agentes não comprovado. Este registro referencia o checkpoint anterior efetivamente lido e não altera seus fatos históricos.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-PR3-FISCAL-20261217"
FINDING_ID: "CD-BOT-PR3-F-FISCAL-001"
DATA_ISO: "2026-12-17T23:06:58.108Z"
AGENTE: "ChatGPT"
OWNER: "docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/menu-instalador-inventario"
MAIN_SHA: "584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a"
HEAD_SHA: "14d0f4cbbdb5319904850888023cefff3245d92d"
BLOB_SHA: "ec74eca0475888f0b0462eebd1f96ac550eb876c"
ARQUIVO: "docs/centraldark-installer.md"
LINHA: "113–176: dois registros !MCCC anteriores"
DESCOBERTA: "Fiscal canônico executado contra o checkpoint real: os dois registros têm 29 campos na ordem correta; evidência SHA-256 do segundo permanece não comprovada."
HIPOTESE: "O mesmo fiscal permite separar registro completo de prova empírica, sem duplicar checkpoints."
CAUSA: "Registro histórico da auditoria já declarou ausência de hash medido; a validação não deve inventar o valor."
BASELINE_T0: "HEAD 14d0f4cbbdb5319904850888023cefff3245d92d; blob ec74eca0475888f0b0462eebd1f96ac550eb876c."
MENOR_DELTA: "Registrar execução real do fiscal e linkar PR #2309 no mesmo documento; nenhuma mudança do menu, gates, instalação ou VPS."
TESTE: "Casa, Python 3.14.7, fiscal candidato --checkpoint-file com --expect-record da auditoria; revisão final com 50/50 testes focais e replay do documento."
RESULTADO_T1: "2/2 recibos, 29/29 cada, 4 commits e 2 blobs relidos, 2 vínculos de recibo, 1 SHA-256 confirmado; estrutura PASS, evidência UNKNOWN, exit 2."
CONTRAPROVA: "O fiscal reprovou 29 omissões isoladas, achado esperado ausente, ordem/duplicata, falso verde por UNKNOWN e validou os códigos de saída. Prova do hash ausente não inventada."
EVIDENCIA_SHA256: "94e5d8a575b84921da21faffb1532c2aa31592e7a5b0cf0b498b98adeb610b9e"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/blob/14d0f4cbbdb5319904850888023cefff3245d92d/docs/centraldark-installer.md#L113 ; https://github.com/ServerVpss/CentralDark/pull/2309 ; https://github.com/ServerVpss/CentralDark/blob/3a3812594387ce9fa99034e180c860a23317e5c2/CentralDark-Core/docs/ARQUITETURA/CENTRALDARK-TRIGGER-FABRIC/RASTRO.md"
STATUS: "PASS_ESTRUTURAL; UNKNOWN evidência histórica da linha 147; integração do fiscal PENDENTE."
DEPENDENCIAS: "CI/MAIN do fiscal, consumo obrigatório por agente; gates OSV/CI/GHCR/EasyPanel do Bot independentes."
ULTIMO_PASS: "50/50 testes focais e estrutura 2/2 do checkpoint anterior."
NEXT_CURSOR: "Conferir este registro no PR #3; localizar prova SHA-256 da auditoria anterior se recuperável; usar o mesmo fiscal com identidade esperada em cada delta."
FIXED_POINT: "PENDENTE: prova histórica, integração do fiscal e publicação do Bot não concluídas."
```


### Continuidade !MCCC — commit e checkpoint com os mesmos 29 campos

A partir desta evolução, usar o padrão `#OBSERVACOES#` no corpo de todos os novos commits materiais deste owner, com bloco YAML idêntico ao registro do mesmo checkpoint, na ordem canônica. Não alterar o histórico Git, não fabricar provas de execução antigas e não duplicar os registros existentes. O SHA do commit portador será relido depois da criação; HEAD_SHA do recibo representa a revisão imutável da evidência já medida. Reutilizar o [fiscal existente no PR #2309](https://github.com/ServerVpss/CentralDark/pull/2309); [candidato](https://github.com/ServerVpss/CentralDark/commit/51581c6a79abb40ccd5839c154a11bb1a7f56fbc). Conferir com `--commit-sha SHA_INTEGRAL --checkpoint-path docs/centraldark-installer.md --expect-record MISSION CHECKPOINT DELTA FINDING` e repo correto. Uma estrutura completa não substitui o aceite visual ou a execução dos gates de publicação.

**Auditoria dos sete commits anteriores do PR #3:** as mensagens históricas permanecem imutáveis. A lacuna fica associada individualmente aos seus SHAs abaixo e ao registro material desta reconciliação.

| Commit original | Assunto | Situação |
| --- | --- | --- |
| [f9a910bea27b](https://github.com/ServerVpss/Centraldark-OS-Bot/commit/f9a910bea27b4762f4dd5612025c2567efd29138) | feat(installer): menu unico, inventario e pacote incremental | 0/29 na mensagem histórica |
| [a7e09e9714d5](https://github.com/ServerVpss/Centraldark-OS-Bot/commit/a7e09e9714d51cc3c5e7818ef380bcdd40a27c8f) | feat(menu): RGB seletivo e sinais reais de saude | 0/29 na mensagem histórica |
| [ad1f75583917](https://github.com/ServerVpss/Centraldark-OS-Bot/commit/ad1f755839170be53d95d1dc5435de4c8b639d4c) | feat(menu): painel contextual das cores e navegacao por setas | 0/29 na mensagem histórica |
| [3c95f63338e3](https://github.com/ServerVpss/Centraldark-OS-Bot/commit/3c95f63338e3f2f5541b1bc6c5b4b492740292d3) | feat(menu): painel por intencao e estado na mesma linha | 0/29 na mensagem histórica |
| [747c1bc0e6d2](https://github.com/ServerVpss/Centraldark-OS-Bot/commit/747c1bc0e6d21d218bfc7a3e5b42993078ce0627) | feat(menu): português natural e subtelas isoladas de inventário e riscos | 0/29 na mensagem histórica |
| [14d0f4cbbdb5](https://github.com/ServerVpss/Centraldark-OS-Bot/commit/14d0f4cbbdb5319904850888023cefff3245d92d) | docs(rastro): aplicar !MCCC e 29 campos no checkpoint existente do PR #3 | 0/29 na mensagem histórica |
| [d3f59204b273](https://github.com/ServerVpss/Centraldark-OS-Bot/commit/d3f59204b273f94e9414677a088b4d86b91a9721) | docs(rastro): registrar execução real do fiscal !MCCC no checkpoint do PR #3 | 0/29 na mensagem histórica |

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-PR3-COMMIT-29-20261217"
FINDING_ID: "CD-BOT-PR3-F-COMMIT-001"
DATA_ISO: "2026-12-17T23:15:12.525Z"
AGENTE: "ChatGPT"
OWNER: "docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/menu-instalador-inventario"
MAIN_SHA: "584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a"
HEAD_SHA: "d3f59204b273f94e9414677a088b4d86b91a9721"
BLOB_SHA: "e0d40870d56a6b0ce47f147df2937a37211b1d40"
ARQUIVO: "docs/centraldark-installer.md"
LINHA: "Registros anteriores e histórico integral do arquivo relido no HEAD declarado."
DESCOBERTA: "7/7 mensagens históricas do PR #3 não apresentam o bloco de 29 campos; os registros completos existentes estavam apenas no checkpoint."
HIPOTESE: "Mesmo bloco no #OBSERVACOES# da mensagem e no checkpoint preserva rastreabilidade sem alterar SHAs anteriores."
CAUSA: "Escolha anterior do executor por mensagem curta e recibo completo apenas no documento."
BASELINE_T0: "HEAD d3f59204b273f94e9414677a088b4d86b91a9721; três recibos 29/29 no checkpoint; SHA-256 do arquivo relido na Casa."
MENOR_DELTA: "Adicionar somente documentação de continuidade e commit com 29 campos idênticos. Auditar todos os sete commits históricos sem reescrever. Reutilizar fiscal candidato 51581c6a79abb40ccd5839c154a11bb1a7f56fbc do PR #2309."
TESTE: "Casa: SHA-256 do blob documental anterior conferido; fiscal candidato: 56/56 testes unitários e contraprovas, exit 0. Verificação deste novo commit pelo mesmo fiscal ainda precisa de readback."
RESULTADO_T1: "Sete mensagens históricas inventariadas, 0/29 nelas; registro de correção preparado. Nenhuma alteração do menu, inventário local, instalação ou produção."
CONTRAPROVA: "Comparar bloco e identidade na mensagem e no checkpoint do mesmo SHA; fiscal candidato detecta ausência, divergência, duplicata e 29 omissões. Aplicação real ao novo commit pendente de readback."
EVIDENCIA_SHA256: "420886a33605f570ca950a3b411579aad20783e60d5279ab8701ac5943a9c054"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/blob/d3f59204b273f94e9414677a088b4d86b91a9721/docs/centraldark-installer.md ; https://github.com/ServerVpss/Centraldark-OS-Bot/pull/3 ; https://github.com/ServerVpss/CentralDark/commit/51581c6a79abb40ccd5839c154a11bb1a7f56fbc"
STATUS: "PENDENTE_READBACK: documento candidato com estrutura completa; evidência histórica anterior UNKNOWN preservada."
DEPENDENCIAS: "Fiscal PR #2309, CI/MAIN, gates do Bot e chamada de fiscalização pelos consumidores."
ULTIMO_PASS: "Três registros documentais completos e 56/56 testes focais do fiscal candidato; hash do documento anterior medido."
NEXT_CURSOR: "Reler commit novo e checkpoint com o fiscal; preservar últimos verdes e investigar CI/OSV sem dispensar gates."
FIXED_POINT: "PENDENTE: CI, MAIN, publicação e adoção universal não comprovadas."
```

### Continuidade C04 — correção causal do CI: notas de versão

- Changelog: candidato em português validado em teste focal; confirmação do gate remoto pendente.
- Mobile Chart View: falha herdada da MAIN; preservar gates. Regeneração e E2E ainda pendentes de prova.
- All required checks pass: dependente dos dois gates anteriores; não desabilitar.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-PR3-FIX-CHANGELOG-20261217"
FINDING_ID: "CD-BOT-PR3-F-CI-CHANGELOG-001"
DATA_ISO: "2026-12-17T23:33:40Z"
AGENTE: "ChatGPT"
OWNER: "docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/menu-instalador-inventario"
MAIN_SHA: "584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a"
HEAD_SHA: "d5bf00f5ca42bf877efb999c64aa5a8384ca49ae"
BLOB_SHA: "68f242787eec153bea20a5f67036b1532f70ee9f"
ARQUIVO: "docs/centraldark-installer.md"
LINHA: "265 (fim do checkpoint anterior); novo bloco de continuidade abaixo."
DESCOBERTA: "Gate Release notes falhou por ausência de changelog.d/centraldark-menu-instalador-inventario.md; Check e Surfaces também falham por gráfico mobile herdado da MAIN."
HIPOTESE: "O fragmento de release notes em português, com grupo Added e dois itens, resolve a ausência sem alterar os gates."
CAUSA: "Fragmento exigido pelo workflow Changelog não estava na branch; gráfico mobile permanece divergente independentemente do menu, conforme CI da MAIN 50164197851 e do PR 50181391212."
BASELINE_T0: "HEAD d5bf00f5ca42bf877efb999c64aa5a8384ca49ae; Changelog 50181390298 failure; mobile 33/34; CI MAIN com os mesmos dois passos mobile em falha."
MENOR_DELTA: "Criar apenas changelog.d/centraldark-menu-instalador-inventario.md e atualizar o mesmo checkpoint, sem alterar workflow, menu, lockfile ou gráfico. Preservar a frente do gráfico como pendente."
TESTE: "Bun 1.4.2 confirmado na Casa. Validador nativo executado sobre primeiro candidato, exit 0, mas inspeção revelou quebra de acentuação; versão corrigida submetida em ambiente isolado a teste focal Node 22.16.0 das regras Unreleased/fragmentProblems e collectGroups extraídas de scripts/release-notes.ts, mais conferência UTF-8 de três linhas."
RESULTADO_T1: "Candidato corrigido: teste focal PASS, quatro casos negativos rejeitados, UTF-8 e três linhas PASS. SHA-256 medido do fragmento. CI da revisão publicada ainda PENDENTE."
CONTRAPROVA: "Rejeitados fragmento vazio, TODO, grupo inválido e cabeçalho inválido. Primeiro candidato com quebra de caracteres não foi publicado. Fiscal de commit completo e CI real da versão corrigida pendentes de readback."
EVIDENCIA_SHA256: "428e65506bbd7cf9817e894ee8eca1d8a6167052602277bc16b32c20296ef7a6"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50181390298 ; https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50164197851 ; https://api.github.com/repos/ServerVpss/Centraldark-OS-Bot/git/blobs/2bda5015943dbe90e23d19b018b248f8ca88851a"
STATUS: "CANDIDATO_PASS_FOCAL; CI e fiscal completo PENDENTES. Gráfico ainda não regenerado com prova; terminal Casa teve timeout no controle de comandos, instalação isolada sem conclusão confirmada."
DEPENDENCIAS: "Bun 1.4.2, bun.lock da revisão, builder nativo e verificação E2E 34/34 para gráfico; CI/OSV e gates existentes."
ULTIMO_PASS: "Changelog candidato corrigido passou no teste focal com contraprovas; 29 campos do último commit reconciliados; 56/56 testes históricos do fiscal candidato."
NEXT_CURSOR: "Confirmar blob, mensagem e checkpoint após push; reler Changelog no novo HEAD; recuperar instalação isolada e regenerar gráfico pelo builder nativo, testar --check e E2E, publicar delta comprovado."
FIXED_POINT: "PENDENTE: CI, gráfico mobile, evidência histórica e publicação não homologados."
```


### Continuidade C05 - fix do grafico mobile

- C04: changelog remoto PASS.
- C05: grafico regenerado, 34/34 testes na Casa; CI remoto pendente.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-PR3-FIX-MOBILE-CHART-20261217"
FINDING_ID: "CD-BOT-PR3-F-CI-MOBILE-001"
DATA_ISO: "2026-12-17T23:41:14.8583630+00:00"
AGENTE: "ChatGPT"
OWNER: "docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/menu-instalador-inventario"
MAIN_SHA: "584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a"
HEAD_SHA: "229beff19673d4d834908e95d8614443305ec8cd"
BLOB_SHA: "9b55b5ea9a529f748e021d90e8817d1eb0e6a2bf"
ARQUIVO: "docs/centraldark-installer.md"
LINHA: "304; continuidade C05."
DESCOBERTA: "MAIN e PR #3 apresentam o mesmo erro de divergência do documento gerado do gráfico mobile. Changelog C04 passou no CI remoto."
HIPOTESE: "Regenerar pelo builder nativo, com Bun 1.4.2 e lockfile fixado, restabelece a igualdade."
CAUSA: "Documento versionado diverge do resultado do builder; falha herdada da MAIN, não introduzida pelo menu."
BASELINE_T0: "MAIN 584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a; PR 229beff19673d4d834908e95d8614443305ec8cd; blob anterior do gráfico b8787fe8ee3436be8ba89064795fca1885f9781b; CI mobile 33/34; check exit 1 reproduzido na Casa."
MENOR_DELTA: "Regenerar apps/mobile/src/shared/components/chart-view-document.generated.ts e acrescentar este registro ao checkpoint existente; sem alteração de workflow, builder, lockfile, menu ou produção."
TESTE: "Casa Windows, cópia isolada HEAD d5bf00f5ca42bf877efb999c64aa5a8384ca49ae; Bun 1.4.2; bun install --frozen-lockfile --ignore-scripts exit 0, 1633 pacotes; bun run mobile:build:chart-view exit 0; bun run mobile:build:chart-view -- --check exit 0; bun run test:mobile-chart-view 34/34 exit 0. Cone do gráfico inalterado entre esse HEAD e 229beff19673d4d834908e95d8614443305ec8cd (apenas changelog e checkpoint)."
RESULTADO_T1: "Documento regenerado: 681893 bytes, blob Git 38a529d2b0b00ff38fb2ad9f151063d02ee2eca8; 34/34 verificações aprovadas; lockfile sem alteração. Changelog remoto PASS. CI novo PENDENTE."
CONTRAPROVA: "Antes: check exit 1; depois: check exit 0 e E2E 34/34. SHA-256 calculado diretamente do arquivo e comparado antes da publicação. Erro de gravação PowerShell corrigido sem regenerar novamente."
EVIDENCIA_SHA256: "e2341f3f414d7359cee06b9c41e35076bc2a2f25aafb4a127db653d67d9332d1"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50164197851 ; https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50184621707/job/154766020366 ; https://github.com/ServerVpss/Centraldark-OS-Bot/pull/3#issuecomment-7824760716 ; https://github.com/ServerVpss/Centraldark-OS-Bot/blob/229beff19673d4d834908e95d8614443305ec8cd/docs/centraldark-installer.md"
STATUS: "PASS_LOCAL_34/34; CI remoto e fiscal completo do novo commit PENDENTES."
DEPENDENCIAS: "CI do novo HEAD e gates de segurança existentes."
ULTIMO_PASS: "Changelog remoto PASS; gráfico mobile 34/34 na Casa; --check exit 0; SHA-256 medido."
NEXT_CURSOR: "Conferir mensagem, checkpoint e blob após push; verificar CI do novo HEAD e tratar falhas restantes."
FIXED_POINT: "PENDENTE: CI remoto, evidência histórica e publicação final não homologados."
```

### Continuidade C06 — referência original das migrações congeladas

- C05: gráfico mobile e Browser smoke aprovados no GitHub.
- C06: ausência de tags no fork; referência original fixada e teste focal aprovado. O gate continua obrigatório.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-PR3-FIX-MIGRATION-TAG-20261217"
FINDING_ID: "CD-BOT-PR3-F-CI-MIGRATIONS-001"
DATA_ISO: "2026-12-17T23:51:12Z"
AGENTE: "ChatGPT"
OWNER: "docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/menu-instalador-inventario"
MAIN_SHA: "584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a"
HEAD_SHA: "26064ccbb9ca1de0064f8bd9fbf6d2c3a87af9e1"
BLOB_SHA: "796affda6a133243f504ff08b3529e82af8114de"
ARQUIVO: "docs/centraldark-installer.md"
LINHA: "344; continuidade C06."
DESCOBERTA: "CI 50185430735: Check frozen migrations falhou por ausência de tags estáveis no fork; Browser smoke, Surfaces e gráfico mobile aprovados. CHEFE comprovou execução nativa com tag v0.90.0 na Contabo."
HIPOTESE: "Quando origin responde sem tag estável, recuperar somente a referência original v0.90.0 e conferir o commit fixado, sem desativar o fiscal."
CAUSA: "Fork sem tags de release; newestReleaseTag não trata origin acessível com lista vazia. Última versão original v0.90.0 é ancestral do PR e coincide com package.json; v0.91.0 e posteriores divergem."
BASELINE_T0: "MAIN 584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a; PR 26064ccbb9ca1de0064f8bd9fbf6d2c3a87af9e1; script blob a4b4275f0ab9ac1cf22f80662bc7c91948fbaabd; zero tags no origin; Check failure, Browser smoke success."
MENOR_DELTA: "Alterar scripts/check-frozen-migrations.ts apenas na resolução automática da tag e acrescentar o registro ao mesmo checkpoint. Buscar com depth=1 apenas v0.90.0 de openbot-hub/openbot e conferir commit 6716a8bd5660619d45dc6192c56b4102296e7962. Preservar tags próprias, opção --tag, fiscal, workflows e migrações."
TESTE: "CHEFE, Contabo DEV /srv/centraldarkbot/dev: git fetch da tag original e bun run check:migrations --tag v0.90.0 retornou Migrations are frozen: v0.90.0, 75 released files unchanged. HEAD da Contabo não informado. GitHub: 73/73 blobs estritamente congelados idênticos no HEAD do PR. Ensaio focal isolado Node 22.16.0 com Git real e repos locais: 7/7 cenários da resolução candidata, exit 0; URL e SHA substituídos somente por fixtures."
RESULTADO_T1: "7/7 cenários aprovados. Blob candidato dc67658e0a4ff4dbd06d56bc6882aa2fdcd34414 conferido com o objeto criado pelo GitHub. CI automático do candidato ainda não executado."
CONTRAPROVA: "Tag anotada recuperada; segunda execução reutiliza referência correta; tag local incorreta rejeitada; origin com release própria tem prioridade e ignora prerelease; origin indisponível sem tag local falha; fallback local próprio preservado; tag herdada incorreta com origin indisponível rejeitada. Nenhuma alteração de dados ou gate."
EVIDENCIA_SHA256: "baf6a85c58db9557d6470e30ced05c27b7a6b47022de821c3011dd1eafa198df"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50185430735/job/154769030162 ; https://github.com/openbot-hub/openbot/releases/tag/v0.90.0 ; https://api.github.com/repos/ServerVpss/Centraldark-OS-Bot/git/blobs/dc67658e0a4ff4dbd06d56bc6882aa2fdcd34414 ; saída nativa da Contabo fornecida pelo CHEFE."
STATUS: "PASS_FOCAL_7/7; PASS_NATIVO_REPORTADO_CONTABO; CI do novo HEAD e fiscal integral pendentes."
DEPENDENCIAS: "Git, Bun, acesso HTTPS ao upstream original para a referência fixada; CI e OSV obrigatórios. O gate separado de schemas históricos não foi alterado e deve preservar as tags históricas quando acionado."
ULTIMO_PASS: "Changelog, gráfico mobile, Surfaces e Browser smoke passaram no CI 50185430735; fiscal nativo com tag explícita aprovado na Contabo; 7/7 cenários focais de resolução."
NEXT_CURSOR: "Conferir commit, blob e identidade dos 29 campos após publicação; observar Check frozen migrations e All required checks pass no novo HEAD; tratar apenas falhas reais."
FIXED_POINT: "PENDENTE: CI do novo HEAD, fiscal integral, merge e publicação final não homologados."
```

### Continuidade C07 — catálogos de tradução

- C06: migrações congeladas aprovadas no CI #25.
- C07: correção causal dos catálogos e inventário pelo fiscal nativo, sem modificar regras.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-PR3-FIX-I18N-20261218"
FINDING_ID: "CD-BOT-PR3-F-CI-I18N-001"
DATA_ISO: "2026-12-18T00:00:12.645Z"
AGENTE: "ChatGPT"
OWNER: "docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/menu-instalador-inventario"
MAIN_SHA: "584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a"
HEAD_SHA: "89a13a894f35cb771c3a2e27778b8ee21c222cb6"
BLOB_SHA: "9cb79952454f440fe5bf9ccff000bb4aff4e1e71"
ARQUIVO: "docs/centraldark-installer.md"
LINHA: "380; continuidade C07."
DESCOBERTA: "CI #25, run 50187058297: migrações congeladas PASS; Check translation catalogs FAIL por dois placeholders incompatíveis e inventário de traduções desatualizado."
HIPOTESE: "Alinhar a chave About do chinês simplificado ao inglês; regenerar chinês tradicional e inventário pelo fiscal nativo."
CAUSA: "Os dois catálogos usam productName em mobile.app.route.about, ausente no inglês; cinco entradas já traduzidas em pt continuam no inventário. Os quatro blobs de idiomas e inventário são idênticos na MAIN e HEAD anterior."
BASELINE_T0: "PR 89a13a894f35cb771c3a2e27778b8ee21c222cb6; MAIN 584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a; CI 50187058297 job 154774626174: migrations success, translation catalogs failure. 19827 chaves inglesas."
MENOR_DELTA: "Retirar somente placeholder indevido em zh/mobile/app.ts; regenerar zh-Hant/mobile/app.ts e packages/i18n/untranslated.json pelo --fix nativo. Acrescentar este recibo ao checkpoint existente; não mudar fiscal, inglês, português, gates, workflow ou dependências."
TESTE: "Casa Windows, bancada isolada cd-bot-pr3-fix-d5bf00f5, HEAD 89a13a894f35cb771c3a2e27778b8ee21c222cb6, Bun 1.4.2: bun run i18n:check --fix exit 0 às 00:00:12.645Z. git diff --check exit 0; delta de 3 arquivos, 7 inserções e 22 remoções, contagem 19827 preservada."
RESULTADO_T1: "Fiscal nativo --fix PASS, 16 idiomas reportados; 18298/19827 chaves pt, 18568/19827 zh e zh-Hant preservadas. Blobs gerados na Casa e materializados no GitHub idênticos 3/3: 55c62c8bd71cfe029527ba5b0c68eba4bfa15a27, 6c6471636b9ab41247f8ed9e0d1900eacd059fd5, 3201cc1cdc4a4a3377e3d98838fab9230ce32a27."
CONTRAPROVA: "CI anterior reproduziu erro; diff confirmado limitado à remoção de productName nos dois catálogos e de pt das cinco chaves account.login.inviteCode, inviteCodeInvalid, inviteCorner, inviteRemove e inviteUse. Segunda execução nativa sem --fix iniciada, resultado ainda pendente no momento deste registro. SHA dos três blobs conferido."
EVIDENCIA_SHA256: "eae185a06173d71b2b2b3bdd45cf8f3e6e7f96bec01f6152ea26c869e7ed761f"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50187058297/job/154774626174 ; https://api.github.com/repos/ServerVpss/Centraldark-OS-Bot/git/blobs/3201cc1cdc4a4a3377e3d98838fab9230ce32a27 ; saída nativa da Casa, processo 16128."
STATUS: "PASS_NATIVO_FIX; contraprova sem --fix, CI do novo HEAD e fiscal integral pendentes."
DEPENDENCIAS: "Bun 1.4.2, bun.lock preservado, gerador Hant e fiscal i18n existentes. CI e gates obrigatórios."
ULTIMO_PASS: "Migrações congeladas e gráfico mobile PASS no CI #25; Browser smoke PASS; i18n:check --fix exit 0; blobs 3/3 conferidos."
NEXT_CURSOR: "Conferir mensagem e checkpoint após publicação; recuperar saída sem --fix; conferir novo CI e All required checks pass; preservar verdes e tratar falhas reais."
FIXED_POINT: "PENDENTE: contraprova sem --fix, CI do novo HEAD, fiscal integral, merge e publicação final não homologados."
```

### Continuidade C08 — esquemas históricos liberados

- C07: traduções e migrações congeladas aprovadas no CI #26.
- C08: fiscal integral aprovado em DEV isolado; candidato de recuperação preparado sem publicação.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-PR3-FIX-RELEASED-SCHEMAS-20261218"
FINDING_ID: "CD-BOT-PR3-F-CI-SCHEMA-001"
DATA_ISO: "2026-12-18T00:46:45.432181+00:00"
AGENTE: "ChatGPT"
OWNER: "docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/menu-instalador-inventario"
MAIN_SHA: "584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a"
HEAD_SHA: "308ab579a82e990dfbf9f9d9e68dd3c40d104069"
BLOB_SHA: "72c22064a1f888665f7144754192cf4f2ac76383"
ARQUIVO: ".github/workflows/ci.yml"
LINHA: "281; etapa Check released database schemas."
DESCOBERTA: "CI 50188434949 job 154779394126: i18n e migrações congeladas PASS; recuperação de tags históricas do origin sem releases próprias FAIL."
HIPOTESE: "Reusar a solução histórica db49f0c4d471 somente na etapa de schemas, limitada a v0.90.0; preservar o fiscal original e releases próprias."
CAUSA: "Fork sem tags v* no origin. Ensaio inicial na Contabo falhou adicionalmente em v0.5.0 por permissão de travessia no DEV original (ts-log 3.0.3). Bancada alternativa tinha lockfile divergente, portanto não foi usada."
BASELINE_T0: "PR 308ab579a82e; workflow blob 0dea904995a60cf54805c41c8ecb0f000eed272a; bun.lock 5da1fdea8115bc3b448d64ada338dea114a2a5ab; fiscal cbbd76f6ae9f7fc728222d140c43768dd30cd7c1; releases.json f4dc382ea74daa5b68297f49d1dbd3fb06472f15. CI #26 falhou apenas no fiscal de schemas do job Check."
MENOR_DELTA: "Candidato local: recuperar 142 tags oficiais de v0.1.12 a v0.90.0 sem force, verificar commit herdado, preservar releases próprias do fork e comportamento original nos demais repositórios. Nenhuma alteração no fiscal, schema, migração, lockfile, i18n ou gate. Registrar no checkpoint único."
TESTE: "Contabo DEV, cópia isolada cd-bot-pr3-schema-c08.4qwDr9, Bun 1.4.2, Node 24.24.0: bun install --frozen-lockfile exit 0 (1655 pacotes), ts-log 3.0.3. bun scripts/released-schema-fixtures.ts --check exit 0. Bash syntax e reexecução da recuperação de tags do candidato exit 0; inventário de refs idêntico."
RESULTADO_T1: "54/54 snapshots emitidos e nomes conferidos contra releases.json, v0.90.0 schema 79 / 225 objetos; saída nativa do processo RDC 17384: NATIVE_SCHEMA_CHECK_EXIT=0, C08_NATIVE_PASS, SSH_EXIT=0; duração total instalação+fiscal 256.23s. 142 tags herdadas, pin 6716a8bd5660619d45dc6192c56b4102296e7962."
CONTRAPROVA: "Ensaio anterior falhou por acesso a ts-log em v0.5.0; instalação congelada isolada resolveu sem alterar permissões externas. Origem sem tags confirmou causa do CI; reexecução do bloco candidato preservou o inventário de tags. Fiscal e fixture mantidos byte a byte. git diff --check PASS."
EVIDENCIA_SHA256: "f4ccda71fa85e1d7b08c23efc01448cf62688b1a7bcba1f3ff21a9e8b730ad88"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50188434949/job/154779394126 ; https://github.com/ServerVpss/Centraldark-OS-Bot/commit/db49f0c4d471451789a3cf813be9f9bc20962442 ; recibo local sanitizado .git/c08-native-receipt.txt (54 linhas do fiscal e marcadores de saída, processo RDC 17384)."
STATUS: "PASS_NATIVO_54/54; PASS_FOCAL_RECUPERACAO; candidato local não publicado. Writer da bancada isolada confirmado pelo lock local; writer do PR ainda sem handoff/lease comprovado."
DEPENDENCIAS: "Git HTTPS upstream, Bun 1.4.2, lockfile congelado, CI e gates obrigatórios."
ULTIMO_PASS: "CI #26: i18n, 75 migrações congeladas, Browser smoke, Desktop, Surfaces e Storybook PASS; fiscal de schemas local 54/54 PASS."
NEXT_CURSOR: "Reconciliar writer e HEAD no PR; publicar somente candidato de workflow e checkpoint pelo fluxo autorizado com os mesmos 29 campos no commit; conferir CI do novo HEAD, todos os gates e readback; preservar últimos verdes."
FIXED_POINT: "PENDENTE: publicação, CI do candidato, fiscal de 29 campos do commit, merge e deploy não comprovados."
```

### C08 — normalização do recibo !MCCC

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-PR3-RASTRO-C08-20261218"
FINDING_ID: "CD-BOT-PR3-F-MCCC-C08-001"
DATA_ISO: "2026-12-18T00:52:22.544868+00:00"
AGENTE: "ChatGPT"
OWNER: "docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/menu-instalador-inventario"
MAIN_SHA: "584ad2b3cf7ea9a3c9694fd22eec469e3bf16e3a"
HEAD_SHA: "cd4134724aa478eb792e964e8a33440934911d43"
BLOB_SHA: "72c22064a1f888665f7144754192cf4f2ac76383"
ARQUIVO: ".github/workflows/ci.yml"
LINHA: "281; etapa Check released database schemas."
DESCOBERTA: "A publicação C08 tem 29 campos idênticos ao checkpoint, mas o fiscal atual do PR CentralDark #2309 (51581c6a79abb40ccd5839c154a11bb1a7f56fbc) exige bloco YAML delimitado na mensagem."
HIPOTESE: "Normalizar a prova documental por novo recibo com identidade única e bloco YAML idêntico no commit/checkpoint; ancorar blob e SHA-256 ao mesmo HEAD publicado sem reescrever o histórico."
CAUSA: "O commit cd4134724aa4 tem #OBSERVACOES# sem cercas YAML; o recibo anterior cita o HEAD pai, enquanto o blob é do candidato. O SHA-256 do log privado não é o SHA-256 do arquivo relido pelo fiscal."
BASELINE_T0: "CI #26 50188434949 reprovou released schemas; C08 publicada cd4134724aa478eb792e964e8a33440934911d43; fiscal PR #2309 exit 1 no readback do commit por ausência de bloco YAML."
MENOR_DELTA: "Apenas acrescentar este recibo ao checkpoint existente e colocar o mesmo bloco YAML após #OBSERVACOES# no novo commit. Conservar C08 original, workflow, i18n, migrações, schema, lockfile e gates byte a byte."
TESTE: "C08 Contabo DEV isolada: 142 tags recuperadas, 54/54 schemas, fiscal original exit 0, git diff --check exit 0. Hash do workflow publicado recalculado para a prova documental. Fiscal candidato do PR #2309 executado antes da promoção do novo recibo."
RESULTADO_T1: "C08 publicada com 2/2 blobs idênticos ao ensaio; HEAD e workflow relidos. Recibo nativo sanitizado SHA-256 f4ccda71fa85e1d7b08c23efc01448cf62688b1a7bcba1f3ff21a9e8b730ad88, C08_NATIVE_PASS, NATIVE_SCHEMA_CHECK_EXIT=0. O SHA-256 abaixo identifica o workflow no HEAD citado, não o log do fiscal nativo."
CONTRAPROVA: "Fiscal de commit publicado cd4134724aa4 retornou EXIT 1: nenhum recibo !MCCC localizado na mensagem, registro esperado ausente e marcador sem bloco delimitado. A estrutura do novo bloco e a igualdade literal com o checkpoint são verificadas sem modificar o fiscal."
EVIDENCIA_SHA256: "af50eeed7720417c37b1460c32feb88fc05e2994b8633ffdd72964cee7b9573a"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/commit/cd4134724aa478eb792e964e8a33440934911d43 ; https://github.com/ServerVpss/Centraldark-OS-Bot/pull/3#issuecomment-7826182728 ; https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50195908689"
STATUS: "C08 técnico publicado e aprovado em DEV; normalização documental candidata; CI GitHub em andamento. Fiscal #2309 ainda é candidato no Core, não gate novo."
DEPENDENCIAS: "Fiscal !RASTRO existente no PR CentralDark #2309, gh API autorizada; CI e gates do Bot preservados."
ULTIMO_PASS: "54/54 schemas e 142 tags, 2/2 blobs publicados e readback cd4134724aa4."
NEXT_CURSOR: "Validar o novo recibo pelo fiscal existente, publicar exclusivamente o checkpoint se passar, conferir HEAD e CI efetivos sem repetir os testes nativos já válidos."
FIXED_POINT: "PENDENTE: CI final, merge e deploy não homologados."
```


### Continuidade C10 — correção de segurança para publicação

No mesmo checkpoint; candidato isolado, não prova de deploy.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-OSV-VITE-20261218"
FINDING_ID: "CD-BOT-F-OSV-VITE-001"
DATA_ISO: "2026-12-18T01:48:35.876542+00:00"
AGENTE: "ChatGPT"
OWNER: "docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/fix-osv-vite-8.3.7"
MAIN_SHA: "65aa8e0839b04d0a2215528fba340cbf369c15e3"
HEAD_SHA: "65aa8e0839b04d0a2215528fba340cbf369c15e3"
BLOB_SHA: "22c4e0af4089a420a8ae36e6027ee28de7090edd"
ARQUIVO: "bun.lock"
LINHA: "3758; resolução Vite 8.3.7 no candidato."
DESCOBERTA: "OSV da MAIN integrada falhou por 1 vulnerabilidade alta: GHSA-p4f5-76q4-ffq7, Vite 8.3.5, CVSS 9.1. Todos os checks obrigatórios de CI passaram; deploy Cloudflare herdado falhou em Select Cloudflare deployments."
HIPOTESE: "Reutilizar candidato de dependência Vite 8.3.7 já preparado na bancada anterior, somente com lockfile correspondente e gráfico mobile gerado pelo script oficial."
CAUSA: "Versão vulnerável 8.3.5 presente no lockfile. A atualização do lockfile altera entrada do gerador do gráfico mobile. Primeira sonda Vite usou Node 18 do sistema, incompatível com Rolldown; reutilizado Node 24.24.0 do instalador."
BASELINE_T0: "MAIN 65aa8e0839b0, tree 524edfd1ba8d. OSV run 50202514931 failure; CI 50202467679 All required checks pass success. Scanner nativo v2.7.1 checksum pin original, HIGH=1."
MENOR_DELTA: "package.json: Vite 8.3.5 para 8.3.7; reutilizar bun.lock candidato com dependências transitivas; regenerar gráfico mobile; fragmento de changelog e este recibo. Sem alteração de menu, visual, workflow, dados, produção, credenciais ou NorbiAI."
TESTE: "Contabo DEV isolada: OSV baseline e candidato (processo RDC 13936) com binário oficial SHA-256 conferido; Bun 1.4.2 install --frozen-lockfile --ignore-scripts exit 0, 1661 pacotes (13700); Node 24.24.0 Vite --version, gerador gráfico e --check exit 0 (29528); fiscal fragmento/OTA (2536) exit 0. CI integral do candidato ainda necessário."
RESULTADO_T1: "HIGH 1 -> 0. Scanner raw exit 1 em ambos por demais achados; gate oficial CVSS>=7 reproduzido: candidato zero altos. JSON candidato SHA-256 cd8268c73ab2233e44a1f83be856d34ce1b21935c80b0aa3beda6ec52c15e9a0. Vite 8.3.7 linux-x64 Node 24.24.0, gráfico mobile current."
CONTRAPROVA: "Blobs de package.json e bun.lock da base anterior idênticos à MAIN integrada antes de reutilizar candidato. Instalação congelada preservou 2/2 blobs; regeneração alterou somente linha gerada; primeiro --check reprovou e segundo passou. DEV principal limpo no SHA integrado; menu idêntico e Storybook HTTP 200. Produção original preservada."
EVIDENCIA_SHA256: "bdf2ca4b1b2866b3b838c06793f297fcf7ab43046116eb572dd97595becb167f"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50202514931 ; https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50202467679 ; https://github.com/ServerVpss/Centraldark-OS-Bot/pull/3#issuecomment-7827070245 ; saídas locais sanitizadas processos 13936, 13700, 29528, 2536."
STATUS: "PASS_FOCAL_OSV_ZERO_HIGH; PASS_LOCKFILE_FROZEN_IGNORE_SCRIPTS; PASS_VITE_NATIVE; PASS_CHART; candidato para CI. Instalação integral com scripts, OSV remoto, CI, merge e deploy ainda pendentes."
DEPENDENCIAS: "Bun 1.4.2, Node 24.24.0, scanner OSV v2.7.1 e gates existentes; revisão NorbiAI opcional fora do escopo."
ULTIMO_PASS: "PR #3 integrado árvore idêntica; MAIN All required checks pass success; candidato HIGH=0, Vite e chart PASS."
NEXT_CURSOR: "Conferir publicação dos cinco blobs e bloco de 29 campos no commit/checkpoint; CI e OSV do novo HEAD; integrar somente após gates aplicáveis. Preparar imagem no menu existente e publicar GHCR/EasyPanel com mesmo volume."
FIXED_POINT: "PENDENTE: CI/OSV remoto, merge do delta de segurança, artefato exato, GHCR, deploy e saúde."
```


### Continuidade C11 — integração direta autorizada

**Padrão Bot:** AUTO_MERGE=true integra por squash os PRs internos para MAIN, não rascunhos, com autor e ator que tenham permissão de escrita. A abertura de PR interno elegível é a autorização permanente definida pelo CHEFE para este repositório. Para manter um PR fora da integração, abra como rascunho ou use no-auto-merge, history-only ou do-not-merge antes de torná-lo elegível. PR externo fica manual. O workflow não usa código do PR, segredo externo, admin bypass ou force push; o HEAD deve corresponder ao evento e à revisão aceita pela API. Não modifica regras de proteção.

**Interruptor:** Settings > Secrets and variables > Actions > Variables > AUTO_MERGE. Valor false impede novos jobs elegíveis; operações já iniciadas podem terminar. O dispatch manual na MAIN tem dry_run=true por padrão. O token nativo não gera evento push que inicie CI: após merge confirmado, o workflow solicita explicitamente ci.yml e vulnerability-scan.yml na MAIN corrente. CI/OSV são informativos para integração, mas os gates da publicação GHCR/EasyPanel continuam intactos. O deploy Cloudflare dependente de push não é disparado por esse dispatch. Não há garantia de disparo automático para PRs criados por outro workflow usando GITHUB_TOKEN; a política nativa do GitHub continua aplicável. Nenhuma alteração no Core ou no NorbiAI.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-AUTO-MERGE-20261218"
FINDING_ID: "CD-BOT-F-AUTO-MERGE-001"
DATA_ISO: "2026-12-18T02:06:07.804364+00:00"
AGENTE: "ChatGPT"
OWNER: ".github/workflows/centraldark-auto-merge.yml"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/auto-merge-direto"
MAIN_SHA: "703aa9ff523908fa46873510fd2cc51b124c47b8"
HEAD_SHA: "703aa9ff523908fa46873510fd2cc51b124c47b8"
BLOB_SHA: "8b636fb568cc052f2d9c6e82e62f9921b0b24e5b"
ARQUIVO: ".github/workflows/centraldark-auto-merge.yml"
LINHA: "1; workflow integral"
DESCOBERTA: "Auto-Merge nativo habilitado, mas nao integra cada PR automaticamente. Bot sem ruleset ativo para MAIN e sem credenciais do GitHub App do Core. CI e OSV possuem workflow_dispatch."
HIPOTESE: "Usar um workflow interno pull_request, com GITHUB_TOKEN do repositorio e sem checkout, para squash direto do HEAD autorizado e dispatch explicito de CI/OSV."
CAUSA: "Falta automatismo por PR; GITHUB_TOKEN nao dispara workflows push por merge."
BASELINE_T0: "MAIN 703aa9ff5239; PR #4 integrado, allow_auto_merge=true, allow_squash_merge=true, zero PRs abertos; regras existentes preservadas."
MENOR_DELTA: "Um workflow, interruptor AUTO_MERGE, registro neste checkpoint e nota de changelog. Sem segredos novos, sem checks obrigatorios novos, sem alterar Core, CI, OSV, deploy ou menu."
TESTE: "Contabo isolada, processo RDC 25260: YAML BaseLoader, bash -n, 12/12 simulacoes com API simulada. Casos success, draft, external, held, closed, other_base, actor_read, author_read, stale, dry, merge_rejected, dispatch_fail."
RESULTADO_T1: "PASS_LOCAL_12/12. SHA-256 do workflow 4c9b032fd279f7fcab5097c189c33479eec7590aa6bd7af3e993084fb0909808. Execucao GitHub real ainda pendente."
CONTRAPROVA: "Rascunho, externo, history-only, fechado, destino diferente, ator/autor sem write, HEAD divergente e dry-run nao fazem merge nem dispatch. Rejeicao do merge nao dispara checks; falha de um dispatch nao impede tentativa do outro. SHA exato no merge."
EVIDENCIA_SHA256: "4c9b032fd279f7fcab5097c189c33479eec7590aa6bd7af3e993084fb0909808"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/pull/4#issuecomment-7827568731 ; teste isolado RDC 25260 SSH_EXIT=0 ; https://docs.github.com/en/actions/concepts/security/github_token"
STATUS: "PASS_LOCAL; CANDIDATO para bootstrap autorizado; runtime, interruptor e merge automatico real ainda pendentes"
DEPENDENCIAS: "GitHub Actions hospedado, GITHUB_TOKEN com contents/pull-requests/actions write por job, gh/jq, ci.yml e vulnerability-scan.yml com workflow_dispatch. Autorizacao do CHEFE para integrar PR interno elegivel direto, checks informativos no GitHub; gates de publicacao permanecem."
ULTIMO_PASS: "PR #4 integrado com CI e OSV aprovados; configuracao nativa Auto-Merge ligada; 12/12 simulacoes."
NEXT_CURSOR: "Publicar candidato testado, reler MAIN, ligar AUTO_MERGE e comprovar execucao nativa. Nao confundir teste simulado com merge automatico real."
FIXED_POINT: "PENDENTE: runtime GitHub e prova de PR elegivel"
```


### C11 — recibo da ativação (prova real)

Workflow ID 458696636 ativo e AUTO_MERGE=true confirmado. Dry-run em PR fechado concluiu sem alterar MAIN. Este registro documenta o estado efetivamente medido e é o PR de contraprova automática, sem código de aplicativo.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-AUTO-MERGE-ATIVACAO-20261218"
FINDING_ID: "CD-BOT-F-AUTO-MERGE-001"
DATA_ISO: "2026-12-18T02:08:10.172971+00:00"
AGENTE: "ChatGPT"
OWNER: ".github/workflows/centraldark-auto-merge.yml"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/auto-merge-recibo-ativacao"
MAIN_SHA: "92965cfd1f285623d9c46cee0010c71639c57fae"
HEAD_SHA: "92965cfd1f285623d9c46cee0010c71639c57fae"
BLOB_SHA: "8b636fb568cc052f2d9c6e82e62f9921b0b24e5b"
ARQUIVO: "docs/centraldark-installer.md"
LINHA: "Apêndice de ativação no mesmo checkpoint"
DESCOBERTA: "Workflow integrado no PR #5, ativo no GitHub ID 458696636; variável AUTO_MERGE=true relida. Dry-run real #50206739757 success."
HIPOTESE: "O mesmo workflow integra um PR interno elegível sem intervenção e solicita CI e OSV após merge."
CAUSA: "Necessidade de comprovar efeito real além de teste local e configuração ativa."
BASELINE_T0: "MAIN 92965cfd1f285623d9c46cee0010c71639c57fae; PR #5 merged, árvore publicada idêntica; nenhum PR aberto."
MENOR_DELTA: "Registrar ativação comprovada neste documento existente. Nenhuma alteração em código, workflow, configuração ou produção. Usar este registro como PR elegível para contraprova da integração automática."
TESTE: "GitHub Actions workflow_dispatch 50206739757, dry_run=true no PR #5 já fechado; job 154840967753 success, log SKIP Closed, draft, external, non-MAIN or held PR. API readback AUTO_MERGE=true, workflow active, MAIN preservada."
RESULTADO_T1: "ATIVADO + DRY_RUN_REAL_PASS. Merge automático de PR aberto ainda será observado pelo evento deste registro."
CONTRAPROVA: "O PR fechado não foi integrado de novo; MAIN inalterada durante o dry-run. Workflow SHA e configuração confirmados por API."
EVIDENCIA_SHA256: "4c9b032fd279f7fcab5097c189c33479eec7590aa6bd7af3e993084fb0909808"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/pull/5 ; https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50206739757 ; https://github.com/ServerVpss/Centraldark-OS-Bot/pull/4#issuecomment-7827568731"
STATUS: "PASS_ATIVACAO; PASS_DRY_RUN; PROVA_MERGE_AUTO_PENDENTE"
DEPENDENCIAS: "Workflow ativo e AUTO_MERGE=true; ator/autor com write; PR interno elegível. Nenhuma nova regra de proteção."
ULTIMO_PASS: "12/12 simulações + PR #5 bootstrap + dry-run real"
NEXT_CURSOR: "Conferir evento pull_request, merged_by, MAIN, identidade de árvore e dispatch de CI/OSV. Registrar efeito no comentário deste PR sem criar outro registro ativo."
FIXED_POINT: "PENDENTE_PROVA_MERGE_AUTO"
```

### Publicação nativa dos serviços — 2026-12-18

**#OBSERVACOES#** Owner: SOL. Doc_ref: docs/centraldark-installer.md. UTC: 2026-12-18T15:55:00Z. Mesmo MISSION_ID CD-BOT-PR3-MENU e CHECKPOINT_ID CD-BOT-PR3-MENU-CHECKPOINT. Base MAIN: 5b9d49a6224a868615ba4705296b6fbb1ac7b331.

O CHEFE autorizou publicar os serviços existentes com o visual aprovado. A Web, o Storybook e a imagem própria do Bot já estavam ativos. O delta publicou a API de contas e os serviços nativos Signal/TURN, conectou as origens próprias no Bot e preservou o volume centraldarkbot_centraldarkbot_openbot-data e a imagem do aplicativo.

| Superfície | Resultado real |
| --- | --- |
| Web | https://app.centralldark.com/app, HTTP 200; raiz redireciona para /app. Componentes visuais preservados. |
| API | centraldarkbot-auth-api, versão e7bf10a7-0394-477b-8031-06e426fe5619; /health/live e /health/ready 200; /api/browser/session 401 sign_in_required sem sessão. |
| Signal | https://signal.centralldark.com/health/ready 200; WebSocket público 101, token inválido rejeitado com authentication_required e fechamento 1008. |
| TURN | turn.centralldark.com:3478; probeTurnAllocation nativo concluiu desafio, alocação autenticada e liberação. Relay UDP 49160–49200; TLS 5349 desativado. |
| Bot | Mesmo artefato ghcr.io/servervpss/centraldark-os-bot:producao, revisão 1699341514eb; OPENBOT_AUTH_API_URL e OPENBOT_REMOTE_SIGNAL_URL apontam para os destinos próprios. |
| E-mail | Transporte EMAIL_FALLBACK nativo. Destinatário da conta existente cadastrado com autorização do CHEFE e relido como verificado. Entrega completa de um código de login não foi testada. |

Causas corrigidas: a ausência de Worker da API deixava /api/* cair na origem 2053 e retornar 418; o helper de e-mail exigia SMTP mesmo com o transporte Cloudflare disponível; a imagem nativa Signal perdia os vínculos node_modules dos workspaces contracts/i18n. O Dockerfile agora preserva esses vínculos. A API usa cinco D1 e três R2 já existentes. Usa o modo D1 nativo, sem provisionar os Durable Objects e integrações comerciais herdadas. O ingresso reutiliza Traefik e a regra wildcard Cloudflare existentes; o guard global permaneceu intacto.

Testes: Biome focal e typecheck da API aprovados; nove casos do módulo real de e-mail em Node 24/tsx aprovados, sem envio externo; build:account e empacotamento Wrangler aprovados; provas HTTP, WebSocket e TURN acima. O ensaio workerd do helper não foi concluído porque a versão Miniflare instalada mudou a interface; não é contado como PASS. CI remoto do novo commit não é declarado concluído por estas provas.

Imagens Signal/TURN publicadas nas tags sha-1699341514eb e producao, com readback remoto:

- Signal: sha256:7528f9ae93fce20dd12129ff5f36f600b45c29eeaeb58462e84ff376d09cb371.
- TURN: sha256:b91a6dcde480e0f2bba69d5e1d389aead3251ff9cad81301bc4ff6f9d6ca14d4.

O código nativo dessas imagens não mudou entre 1699341514eb e 5b9d49a6224a. O reparo de empacotamento está neste delta. A imagem do Bot não foi recompilada por alterações exclusivas da infraestrutura de contas. A versão do aplicativo e o commit da configuração são evidências distintas.

#### Receita usada

Reutilizar Node 24 e Bun do instalador e o login Cloudflare existente. Compilar a superfície account com `bun run --cwd apps/auth-api build:account`. Publicar a configuração gerada apps/auth-api/dist/server/wrangler.json com o Wrangler do lockfile e `--secrets-file /srv/centraldarkbot/.auth-api-secrets.json`. Validar name centraldarkbot-auth-api e account_id 07710ec11bbd46fad5c16513e45ccbd9 antes da operação. O perfil OAuth existente do cf é carregado somente no ambiente do subprocesso Wrangler, sem imprimir nem versionar o token:

```python
import json, os, pathlib, subprocess
subprocess.run(['cf', 'auth', 'whoami'], check=True, capture_output=True)
profile = json.loads(pathlib.Path('/root/.config/cloudflare/config/default.json').read_text())
environment = dict(os.environ, CLOUDFLARE_API_TOKEN=profile['oauth_token'],
                   CLOUDFLARE_ACCOUNT_ID='07710ec11bbd46fad5c16513e45ccbd9')
subprocess.run(['node', 'node_modules/wrangler/bin/wrangler.js', 'deploy',
                '--config', 'apps/auth-api/dist/server/wrangler.json',
                '--secrets-file', '/srv/centraldarkbot/.auth-api-secrets.json'],
               env=environment, check=True)
```

Signal/TURN reutilizam os Dockerfiles nativos e `docker compose --env-file /srv/centraldarkbot/.remote.env -f remote/compose.centraldark.yaml up -d --build`. As duas configurações privadas ficam fora do Git, modo 0600; reutilizar seus valores nas próximas publicações. Não gerar outras chaves sobre o estado existente. O arquivo remote/traefik.centraldark.yaml corresponde à rota em /etc/easypanel/traefik/config/centraldarkbot-signal.yaml. O Compose do Bot preserva /data e injeta apenas as duas origens próprias; nenhuma migração ou remoção de dados foi feita nesta publicação.

A modalidade gratuita de e-mail permanece verified_only. Novos destinatários precisam da verificação nativa Cloudflare. Nenhum plano pago foi contratado. O menu incremental publicado no commit 5b9d49a6224a foi preservado; não iniciar outro menu enquanto o atual estiver aberto.

Referências de execução: logs privados em /srv/centraldarkbot/logs/auth-api-*-20261218.log; readback Cloudflare das versões e rotas; health públicos acima; readback GHCR com docker buildx imagetools inspect. Documentação oficial: https://developers.cloudflare.com/workers/configuration/secrets/#upload-secrets-alongside-code ; https://developers.cloudflare.com/workers/configuration/routing/routes/ ; https://developers.cloudflare.com/email-service/platform/limits/ ; https://developers.cloudflare.com/email-service/configuration/destination-addresses/ .

NEXT_CURSOR: usar o site publicado e o e-mail verificado; preservar os artefatos e publicar somente o próximo delta solicitado. Homologação de uma sessão real de usuário permanece distinta da saúde dos serviços.

### Identidade textual dos e-mails transacionais — 2026-12-19

**#OBSERVACOES#** Delta no mesmo owner de continuidade do Bot; sem alterar o mecanismo de autenticacao.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-EMAIL-MARCA-20261219"
FINDING_ID: "CD-BOT-EMAIL-F01"
DATA_ISO: "2026-12-19T21:31:40.915342+00:00"
AGENTE: "SOL (ChatGPT via Remote Desktop Commander)"
OWNER: "apps/auth-api/AGENTS.md; modelos e transporte de e-mail"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "main (checkout DEV local; alteracoes nao publicadas)"
MAIN_SHA: "1c874bc7566bb223fba701836fb607de29b12981"
HEAD_SHA: "1c874bc7566bb223fba701836fb607de29b12981"
BLOB_SHA: "5157ee0c311de6586de80566a2b64154c5867e82"
ARQUIVO: "apps/auth-api/src/server/email-templates.ts; apps/auth-api/src/server/smtp-email-delivery.ts; apps/auth-api/src/server/email-delivery.ts"
LINHA: "email-templates.ts:100-124, 129-495, 561; smtp-email-delivery.ts:493; email-delivery.ts:271"
DESCOBERTA: "Modelo real e Storybook Site/Emails usam renderSignInCodeEmail; marca OpenBot fixa em 40 textos e 2 nomes de remetente."
HIPOTESE: "Substituir somente o nome exibido sem alterar autenticacao ou transporte."
CAUSA: "Identidade textual herdada do upstream, fixa no modelo e nos remetentes."
BASELINE_T0: "DEV e origin/main em 1c874bc7566bb223fba701836fb607de29b12981; assunto anterior Your OpenBot sign-in code; arquivos alvo limpos e nenhum PR aberto."
MENOR_DELTA: "42 substituicoes OpenBot -> CentralDark nos tres arquivos existentes; ajuste gramatical de artigo em ingles; URLs, codigo, validade, CSS e logotipo preservados."
TESTE: "Node 24 --import tsx: 8 verificacoes do login e 6 variantes de email; curl no Vite 6006/index.json e modulo real; git diff --check."
RESULTADO_T1: "PASS 8/8 e 6/6; Storybook HTTP 200 e modulo atualizado. Primeiro teste amplo detectou OpenBot em URL externa; contraprova ajustada para distinguir texto e URL, preservando o achado."
CONTRAPROVA: "3/3 arquivos iguais ao baseline com apenas a substituicao de marca e artigo; SHA-256 do diff abaixo. Nenhum envio, credencial, deploy ou restart. Sem temporarios."
EVIDENCIA_SHA256: "39e638a2588f82e54332d52c29d105d54ef667178675fca0aa1e5175a5d2cfca"
RECIBO: "VPS vmi3790535 /srv/centraldarkbot/dev; RDC PID 238751 exit 0; http://127.0.0.1:6006/?path=/story/site-emails--sign-in-code"
STATUS: "DEV_APROVADO; PUBLICACAO_E_ACEITE_VISUAL_PENDENTES"
DEPENDENCIAS: "Publicacao autorizada do Worker de contas e teste real de entrega; logotipo e URLs externos permanecem, fora do delta textual."
ULTIMO_PASS: "6 modelos renderizados, 8 checks de login, 3 contraprovas de diff; Vite serve novo texto."
NEXT_CURSOR: "Revisar visual no Storybook e publicar somente o Worker de contas quando autorizado; registrar readback e prova de entrega sem expor codigo."
FIXED_POINT: "PENDENTE: deploy e entrega real nao medidos."
```

### Publicacao da marca nos e-mails — 2026-12-19

**#OBSERVACOES#** Formato e compilacao da superficie de contas; preservado o recibo anterior.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-EMAIL-MARCA-PUBLISH-20261219"
FINDING_ID: "CD-BOT-EMAIL-F02"
DATA_ISO: "2026-12-19T21:35:43.786652+00:00"
AGENTE: "SOL (ChatGPT via Remote Desktop Commander)"
OWNER: "apps/auth-api/AGENTS.md; modelos e transporte de e-mail"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "main"
MAIN_SHA: "1c874bc7566bb223fba701836fb607de29b12981"
HEAD_SHA: "1c874bc7566bb223fba701836fb607de29b12981"
BLOB_SHA: "ce793efb714ab64534a4ff89b1edb191ec54f40c"
ARQUIVO: "apps/auth-api/src/server/email-templates.ts; apps/auth-api/src/server/smtp-email-delivery.ts; apps/auth-api/src/server/email-delivery.ts"
LINHA: "email-templates.ts:100-130 e modelos existentes; email-delivery.ts:271; smtp-email-delivery.ts:493"
DESCOBERTA: "A marca maior exigiu reformatar uma lista; o primeiro Biome focal detectou a quebra de largura."
HIPOTESE: "Aplicar somente o formatador no arquivo afetado e compilar a superficie account existente."
CAUSA: "Texto CentralDark maior que OpenBot; regra de formatacao do Biome."
BASELINE_T0: "Delta DEV anterior CD-BOT-EMAIL-MARCA-20261219; MAIN sem divergencia; HTTP 200/200/401 antes da publicacao."
MENOR_DELTA: "Formatar a lista com Biome; manter as 42 substituicoes textuais, sem mexer em autenticacao, bancos, CSS ou logotipo."
TESTE: "Biome focal, typecheck account, build:account, git diff --check e leitura do JS compilado."
RESULTADO_T1: "PASS Biome 3/3, typecheck exit 0, build exit 0; pacote centraldarkbot-auth-api tem assunto novo e nenhum assunto antigo."
CONTRAPROVA: "Worker alvo e rota app.centralldark.com preservados; 5 D1, 3 R2, migrations vazias; log de build existente; nenhum deploy ainda."
EVIDENCIA_SHA256: "1e649670c0e777fcd02fa063810d7f82cd042820b2d8ab6d82b1c955cb081263"
RECIBO: "VPS vmi3790535; RDC PIDs 247988 e 254828 exit 0; /srv/centraldarkbot/logs/auth-api-email-brand-build-20261219.log; SHA256 JS 95a6955e285410bf0962f4dc4b540fed8880cc511c61d81d161fd650c190dfc9"
STATUS: "APROVADO_PARA_PUBLICACAO; MAIN_E_WORKER_PENDENTES_NESTE_RECIBO"
DEPENDENCIAS: "Publicar somente o delta aprovado, preservar credenciais e recursos, verificar Worker e entrega."
ULTIMO_PASS: "Build account e leitura do pacote novo; testes de render DEV 6/6 no recibo anterior."
NEXT_CURSOR: "Commit com este bloco, push sem force e readback; publicar Worker de contas e confirmar saude."
FIXED_POINT: "PENDENTE: MAIN, Worker e entrega real ainda nao aferidos."
```

### Recibo de ativacao da marca de email — 2026-12-19

**#OBSERVACOES#** Producao confirmada; recibos anteriores preservados.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-EMAIL-MARCA-DEPLOY-20261219"
FINDING_ID: "CD-BOT-EMAIL-F03"
DATA_ISO: "2026-12-19T22:10:15.495352+00:00"
AGENTE: "SOL (ChatGPT via Remote Desktop Commander)"
OWNER: "apps/auth-api/AGENTS.md; modelos e transporte de e-mail"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "main"
MAIN_SHA: "ceae6afeae8e0c0f106a9da121d3844d3b4a5a7f"
HEAD_SHA: "ceae6afeae8e0c0f106a9da121d3844d3b4a5a7f"
BLOB_SHA: "ce793efb714ab64534a4ff89b1edb191ec54f40c"
ARQUIVO: "apps/auth-api/src/server/email-templates.ts; email-delivery.ts; smtp-email-delivery.ts"
LINHA: "Modelos transacionais e remetentes; ambiente do menu scripts/centraldark-menu.sh:24"
DESCOBERTA: "Pre-commit inicialmente falhou fora do PATH do menu. A conexao RDC da VPS oscilou, mas SSH confirmou host ativo; RDC retornou e comando real foi aprovado."
HIPOTESE: "Reutilizar o PATH existente do menu no mesmo processo e publicar o pacote de contas aprovado, sem alterar hooks nem infraestrutura."
CAUSA: "Bun instalado em /srv/centraldarkbot/tools, ausente no PATH do terminal inicial. Motivo da oscilacao RDC nao confirmado."
BASELINE_T0: "MAIN 1c874bc7566bb223fba701836fb607de29b12981; Worker e7bf10a7-0394-477b-8031-06e426fe5619; health 200/200/401."
MENOR_DELTA: "Commit ceae6afeae8e0c0f106a9da121d3844d3b4a5a7f; deploy exclusivo centraldarkbot-auth-api com keep-vars; sem migracoes, alteracao global de PATH, novas credenciais, reinicio ou rebuild geral."
TESTE: "Hooks originais Biome, UI foundation e typechecks node/API exit 0; pacote aprovado, Wrangler 4.152.0 dry-run e deploy exit 0; readback Cloudflare e 3 sondas HTTP."
RESULTADO_T1: "MAIN ceae6afeae8e; deployment 850b655d-c878-4a8e-bcbc-ea0e912c9007; version 8fbf553c-0774-4d45-a470-1a9626d309be com 100% do trafego. HTTP live/ready 200/200, session 401 esperado."
CONTRAPROVA: "Hashes dos menus instalado e versionado identicos b06edaf077de99cd9c0f2022eb7f1e2460a3007dd36afcf3559f8132bfb2c52c. Diff fonte preservado 1e649670c0e777fcd02fa063810d7f82cd042820b2d8ab6d82b1c955cb081263. Worker anterior identificado para rollback se necessario."
EVIDENCIA_SHA256: "b4511003024ecbed226f8bb9d57bdcdb55ced2299ec2a25d345cb69423aca548"
RECIBO: "VPS vmi3790535; RDC 371306,373473,377808,381184,383496 exit 0; log privado /srv/centraldarkbot/logs/auth-api-email-brand-deploy-20261219.log; https://github.com/ServerVpss/Centraldark-OS-Bot/commit/ceae6afeae8e0c0f106a9da121d3844d3b4a5a7f ; https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50545819861"
STATUS: "MAIN_APROVADA; DEPLOY_APROVADO; CI_GERAL_E_ENTREGA_REAL_PENDENTES"
DEPENDENCIAS: "CI geral em fila no ultimo readback; solicitar novo codigo na propria sessao para aceite visual. Logotipo, links externos e traducao fora do delta."
ULTIMO_PASS: "Worker novo ativo 100%, tres sondas HTTP confirmadas, sem regressao observada."
NEXT_CURSOR: "Conferir CI e validar recebimento de novo email de login na conta do CHEFE, sem expor o codigo."
FIXED_POINT: "PENDENTE: aceite de entrega real e CI geral nao concluidos."
```

### Links neutros no rodape dos emails — 2026-12-19

**#OBSERVACOES#** Mesmo modelo e checkpoint, sem arquitetura paralela.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-EMAIL-FOOTER-20261219"
FINDING_ID: "CD-BOT-EMAIL-F04"
DATA_ISO: "2026-12-19T22:15:41.791680+00:00"
AGENTE: "SOL (ChatGPT via Remote Desktop Commander)"
OWNER: "apps/auth-api/AGENTS.md; modelos transacionais"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "main"
MAIN_SHA: "9355aa4247f24a1c2a22a76c4e0226583750bc7a"
HEAD_SHA: "9355aa4247f24a1c2a22a76c4e0226583750bc7a"
BLOB_SHA: "2be34b6474a8ca45911f6892509ef03b7eb058df"
ARQUIVO: "apps/auth-api/src/server/email-templates.ts"
LINHA: "3; 78-82; 494-505"
DESCOBERTA: "CHEFE identificou tres links externos do projeto original no rodape de email recebido: site, X, GitHub."
HIPOTESE: "Reutilizar FOOTER_LINKS com destinos # e adaptar o texto simples; manter apresentacao e demais links funcionais."
CAUSA: "Rodape referenciava SITE_URL e OPENBOT_LINKS; texto simples repetia SITE_URL."
BASELINE_T0: "MAIN 9355aa4247f24a1c2a22a76c4e0226583750bc7a; Worker ativo 8fbf553c-0774-4d45-a470-1a9626d309be; tres URLs externas confirmadas no codigo e imagem do CHEFE."
MENOR_DELTA: "Tres href #, rotulo CentralDark em vez do dominio antigo para evitar autolink, reaproveitar dados do rodape no texto simples e remover import nao usado; sem alterar logo, corpo, autenticacao ou outros links."
TESTE: "Biome focal exit 0; Node 24/tsx render de 6 variantes: cada uma possui exatamente os tres pares de rotulo/href esperados e texto simples sem URL externa no rodape. Vite serviu modulo; build account exit 0."
RESULTADO_T1: "PASS 6/6; pacote Worker centraldarkbot-auth-api gerado; migrations vazias."
CONTRAPROVA: "Diff exclusivo 5 insercoes e 5 remocoes no modelo; SITE_URL, links funcionais, renderer e transporte preservados. Fragmento # pode navegar internamente conforme cliente de email, nao define site externo."
EVIDENCIA_SHA256: "57b1c6d00146dca56478e73e05f34388b3276f8dc79556148ef97e3b9ced8a2c"
RECIBO: "VPS vmi3790535; RDC 400383,401308,402408 exit 0; /srv/centraldarkbot/logs/auth-api-email-footer-build-20261219.log; SHA256 pacote JS 96f9d5b9390f5f90e2eb51d1564df1cab99d3a94d8aac370bcc09f6a38f0db1a"
STATUS: "DEV_APROVADO; MAIN_E_DEPLOY_PENDENTES_NESTE_RECIBO"
DEPENDENCIAS: "Hooks originais, push sem force, dry-run e deploy apenas Worker existente; aceite real do cliente de email."
ULTIMO_PASS: "Render 6/6 e build account aprovados; Storybook DEV serve modulo atualizado."
NEXT_CURSOR: "Publicar commit com 29 campos, conferir MAIN e ativar Worker; validar versao e HTTP; solicitar novo email para aceite."
FIXED_POINT: "PENDENTE: publicacao e aceite real ainda nao confirmados."
```

### Recibo de ativacao dos links neutros — 2026-12-19

**#OBSERVACOES#** Mesmo checkpoint e owner; publicacao comprovada.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-EMAIL-FOOTER-DEPLOY-20261219"
FINDING_ID: "CD-BOT-EMAIL-F05"
DATA_ISO: "2026-12-19T22:17:23.699091+00:00"
AGENTE: "SOL (ChatGPT via Remote Desktop Commander)"
OWNER: "apps/auth-api/AGENTS.md; modelos transacionais"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "main"
MAIN_SHA: "3c7d770d8a05e32a8d1034263248d87f4b949046"
HEAD_SHA: "3c7d770d8a05e32a8d1034263248d87f4b949046"
BLOB_SHA: "2be34b6474a8ca45911f6892509ef03b7eb058df"
ARQUIVO: "apps/auth-api/src/server/email-templates.ts"
LINHA: "3; 78-82; 494-505"
DESCOBERTA: "Rodape antigo ainda tinha tres destinos externos, apontados pelo CHEFE na mensagem recebida."
HIPOTESE: "Substituir exclusivamente os destinos do rodape por fragmentos # e publicar o Worker existente."
CAUSA: "Constantes legadas SITE_URL e OPENBOT_LINKS usadas no rodape HTML e texto simples."
BASELINE_T0: "MAIN 9355aa4247f24a1c2a22a76c4e0226583750bc7a; Worker anterior 8fbf553c-0774-4d45-a470-1a9626d309be."
MENOR_DELTA: "Commit 3c7d770d8a05e32a8d1034263248d87f4b949046; deploy exclusivo centraldarkbot-auth-api com keep-vars; sem migracao, troca de segredo ou alteracao de outros links."
TESTE: "6/6 modelos renderizados, Biome, UI foundation e typechecks node/API aprovados; build account, dry-run e deploy exit 0; readback de versao e 3 sondas HTTP."
RESULTADO_T1: "Deployment bf35f1e5-6a4b-4d8c-9ba6-2e08424ae559; Worker 244a5f4e-1188-4532-8f3a-1db33b027368 ativo com 100% do trafego; HTTP live/ready 200/200, session 401 esperado."
CONTRAPROVA: "Diff exclusivo do rodape e import nao usado; pacote JS SHA256 96f9d5b9390f5f90e2eb51d1564df1cab99d3a94d8aac370bcc09f6a38f0db1a; versao anterior identificada. # pode navegar internamente conforme cliente de email; nao aponta para site externo."
EVIDENCIA_SHA256: "2b43047d50a77934880c1ee2437f187680ac93b623d8fb59eb7b830293d0c657"
RECIBO: "RDC 401308,402408,405790,407831,410540 exit 0; /srv/centraldarkbot/logs/auth-api-email-footer-deploy-20261219.log; https://github.com/ServerVpss/Centraldark-OS-Bot/commit/3c7d770d8a05e32a8d1034263248d87f4b949046 ; https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50546686100"
STATUS: "MAIN_APROVADA; DEPLOY_APROVADO; CI_GERAL_E_ACEITE_EMAIL_PENDENTES"
DEPENDENCIAS: "CI geral pendente no readback; cliente de email real ainda nao conferido. Logo e outros links funcionais fora do escopo."
ULTIMO_PASS: "Worker novo ativo 100%; tres sondas HTTP confirmadas; rodape de seis modelos validado."
NEXT_CURSOR: "Solicitar novo email na propria sessao e conferir os tres elementos; acompanhar CI existente."
FIXED_POINT: "PENDENTE: aceite real de email e CI geral ainda nao confirmados."
```

### Exemplo do e-mail de login em português — 2026-12-19

**#OBSERVACOES#** Mesmo componente, catalogos e checkpoint existentes.

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-LOGIN-EMAIL-PLACEHOLDER-20261219"
FINDING_ID: "CD-BOT-EMAIL-F06"
DATA_ISO: "2026-12-19T22:32:17.865478+00:00"
AGENTE: "SOL (ChatGPT via Remote Desktop Commander)"
OWNER: "packages/ui/AGENTS.md; docs/i18n.md; AccountLogin"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "main"
MAIN_SHA: "0aeafaf8bbfb695f732a2bb0631fd306ed174b52"
HEAD_SHA: "0aeafaf8bbfb695f732a2bb0631fd306ed174b52"
BLOB_SHA: "408cff2bc129474550810ecf11bd543888d37d65"
ARQUIVO: "packages/ui/src/features/account/AccountLogin.tsx; packages/i18n/src/messages/en/account.ts; packages/i18n/src/messages/pt/account.ts; packages/i18n/untranslated.json"
LINHA: "AccountLogin.tsx:54,683; catalogos en/pt account.login.emailPlaceholder"
DESCOBERTA: "Campo existente de login em portugues exibia you@example.com conforme imagem do CHEFE."
HIPOTESE: "Usar o tradutor t ja presente no componente e a chave da area account; preservar texto anterior nos demais idiomas."
CAUSA: "Placeholder fixo em ingles fora dos catalogos, enquanto os outros textos do formulario usam i18n."
BASELINE_T0: "MAIN 0aeafaf8bbfb695f732a2bb0631fd306ed174b52; componente AccountLogin compartilhado entre Web, Desktop e Storybook; placeholder fixo you@example.com."
MENOR_DELTA: "Um atributo placeholder passa a consumir chave de i18n existente no mesmo sistema; chave en/pt e fallback explicitado no registro oficial untranslated.json. Sem novos campos, estilos, validacao ou componentes."
TESTE: "Biome focal 4 arquivos, i18n:check integral exit 0, teste translateFor de 17 locales, git diff --check, comparacao exata do componente e indice Storybook."
RESULTADO_T1: "17/17 locales corretos; PT seu@exemplo.com; demais you@example.com. Contraprova do campo PASS."
CONTRAPROVA: "Componente equivale ao baseline salvo remocao da constante e substituicao do atributo placeholder. Login, layout, aria-label, limite e callbacks intactos."
EVIDENCIA_SHA256: "b5dce7c9c809d161f5714b0fcca58f686cab9626ca37b2561590e271b09d4744"
RECIBO: "VPS vmi3790535; RDC 460851,464874 exit 0; /srv/centraldarkbot/logs/login-email-placeholder-i18n-20261219.log; Storybook Auth/AccountLogin/Sign In"
STATUS: "DEV_APROVADO; MAIN_E_WEB_PENDENTES_NESTE_RECIBO"
DEPENDENCIAS: "Hooks originais, MAIN, gates CI/OSV exigidos por publicar_web; nao contornar validadores."
ULTIMO_PASS: "17/17 traducoes, i18n integral e Biome focal aprovados."
NEXT_CURSOR: "Commit e push; verificar gates do SHA; preparar build web nativo; publicar pelo menu quando aprovado; reler bytes do asset publico."
FIXED_POINT: "PENDENTE: build, publicacao e aceite visual ainda nao confirmados."
```

### Continuidade C12 — executor híbrido Docker isolado (2026-12-20)

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-RUNNER-DOCKER-ISOLADO-20261220"
FINDING_ID: "CD-BOT-RUNNER-KVM-AUSENTE"
DATA_ISO: "2026-12-20T00:10:00+00:00"
AGENTE: "OpenCode (VPS Contabo)"
OWNER: "scripts/ci-runners; docs/ci-runners.md; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "main"
MAIN_SHA: "c57ec3d6012aeac1fd9ddc24cbd418d42659007c"
HEAD_SHA: "c57ec3d6012aeac1fd9ddc24cbd418d42659007c"
BLOB_SHA: "NAO_MEDIDO_NESTA_ENTRADA"
ARQUIVO: "docs/centraldark-installer.md; imagem centraldark-os-bot-runner:dependencias-c57ec3d601"
LINHA: "checkpoint CD-BOT-PR3-MENU-CHECKPOINT"
DESCOBERTA: "KVM ausente exige alternativa Docker. Rede cd-bot-runner-net 172.30.0.0/24 foi isolada por regras iptables escopadas ao prefixo; executor efêmero registrou-se no grupo 4 com label openbot-ci; canário OSV-Scanner run 50556649721 concluiu success no executor; segundo ambiente ficou online e foi removido. MAIN do Bot não tinha proteção antes desta rodada."
HIPOTESE: "Container Docker não privilegiado, com rede exclusiva e runner efêmero, substitui a VM do slot sem reter estado entre trabalhos."
CAUSA: "Arquitetura original baseada em VMs/KVM; nenhum runner do Bot existia no grupo 4; branch main sem proteção."
BASELINE_T0: "MAIN c57ec3d6; imagem sha256:dacecc6d; grupo 4 sem runners; CI_SELF_HOSTED ausente; main não protegida."
MENOR_DELTA: "Reutilizar imagem aprovada e scripts existentes; criar rede Docker dedicada com regras restritas ao seu prefixo; registrar runner efêmero no grupo 4; canário no workflow OSV já autorizado; proteção mínima de MAIN sem force-push nem exclusão."
TESTE: "Preflight da imagem já aprovado; container sem CapEff, NoNewPrivs=1, sudo recusado e socket ausente; acessos a host 22/9100, Gateway 9100 e metadata bloqueados; GitHub HTTP 200; runner ONLINE no grupo 4; OSV-Scanner success no runner; segundo ambiente ONLINE e removido; CI integral dispatch 50556922840 ficou pending sem jobs."
RESULTADO_T1: "Isolamento de rede PASS, sem privilégios PASS, runner ONLINE PASS, trabalho autorizado executado PASS, OSV do canário PASS e renovação efêmera PASS. CI integral e deploy de produto não concluídos."
CONTRAPROVA: "Alvos privados inacessíveis e internet funcional; Core runner e Gateway preservados/healthy; grupo 4 retornou a zero; nenhum socket Docker; MAIN agora com allow_force_pushes=false e allow_deletions=false. O job hosted detect ficou queued desde 22:33 sem runner, portanto a alternativa GitHub-hosted ainda não tem PASS."
EVIDENCIA_SHA256: "dacecc6df8b8b4670a6419fb609bf3f9fe13e5436e906a25ce6af9ca426fbe7c"
RECIBO: "https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50556649721 ; logs locais /srv/centraldarkbot/logs/runner-dependencias-SB2GVJSL ; run CI 50556922840"
STATUS: "REDE_ISOLADA_PASS; RUNNER_ONLINE_PASS; CANARY_OSV_PASS; CI_INTEGRAL_PENDENTE; MAIN_PROTEGIDA_MINIMAMENTE"
DEPENDENCIAS: "Resolver fila do CI integral; publicar slot Docker reutilizável se canônico; revisar roteamento/guardião candidatos antes de ativar; publicar produto e provar rollback e sessão."
ULTIMO_PASS: "OSV-Scanner success no runner próprio; isolamento e privilégios negativos aprovados."
NEXT_CURSOR: "Investigar por que jobs ubuntu-latest ficam queued sem runner; concluir CI integral; consolidar regras Docker e docs; validar candidatos de roteamento/guardião; publicar produto."
FIXED_POINT: "PENDENTE: CI integral, publicação do produto e homologação final não concluídos."
```

### Continuidade C13 — revisão de gates e capacidade (2026-12-20)

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-RUNNER-GATES-CAPACITY-20261220"
FINDING_ID: "CD-BOT-RUNNER-HOSTED-QUEUE-001"
DATA_ISO: "2026-12-20T00:16:00+00:00"
AGENTE: "OpenCode (VPS Contabo)"
OWNER: "scripts/ci-runners; .github/workflows/ci.yml; .github/workflows/vulnerability-scan.yml; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "main"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
BLOB_SHA: "65431108f0303312fb6180b3e17de7eb3770d4eb"
ARQUIVO: "docs/centraldark-installer.md; scripts/ci-runners/slot.sh; scripts/ci-runners/preboot-slot.sh; scripts/ci-runners/ci-host.sh; scripts/ci-runners/job-guard.sh; workflows CI e OSV"
LINHA: "checkpoint C12; fila Actions runs 50557703717 e 50558056268; proteção main"
DESCOBERTA: "Checkpoint C12 recuperado no commit 892e81b62007eb2260f194fd413bb03983b05325. O supervisor e instalador de slots atuais dependem de KVM/QEMU; não existe backend Docker automático no owner. O runner group 4 está restrito a workflows selecionados, mas tem zero runners. Run CI 50557703717 permanece pending e OSV hosted run 50558056268 queued, ambos sem início comprovado. A organização não expõe o endpoint de GitHub-hosted runners; configuração Actions do repo está enabled e allowed_actions=all. VPS medida com 8 CPUs, 23 GiB RAM, 10 GiB disponíveis, sem swap e pressão de CPU presente. Patches candidatos reconciliados localmente: guard agora só permite repo Bot + refs/heads/main + push/workflow_dispatch; CI/OSV selecionam self-hosted somente para esses eventos quando CI_SELF_HOSTED=true; detect e Changelog continuam hosted."
HIPOTESE: "Só é seguro ativar o híbrido após fornecer supervisor descartável no owner existente, passar guard para eventos/ref permitidos, comprovar capacidades de todos os jobs destinados ao runner e liberar a fila hosted."
CAUSA: "Backend do owner é KVM-only; não há runner do Bot no grupo; alocação GitHub-hosted permanece queued sem motivo acionável pela API disponível; capacidade livre da VPS não sustenta múltiplos slots grandes sem afetar produção."
BASELINE_T0: "MAIN 892e81b6; grupo 4 zero runners; CI_SELF_HOSTED ausente; CI e OSV sem execução atribuída; main bloqueava force-push/exclusão, mas não exigia revisão."
MENOR_DELTA: "Não ativar runner nem alterar executor principal. Exigir revisão CODEOWNER na main; manter variável híbrida desligada; restringir guard/roteamento a main confiável; pedir diagnóstico à GitHub Support para a alocação hosted."
TESTE: "Readback GitHub Actions: enabled=true, allowed_actions=all; OSV job labels ubuntu-latest, queued, duration_ms=0; CI status pending sem jobs atribuídos; API de hosted runners da org retorna 'not supported'; recursos medidos localmente; proteção da main lida por API após atualização; guard real testado em 7 cenários; bun run check:ci-shards e hook original passaram dentro da imagem existente."
RESULTADO_T1: "Proteção main agora exige PR, uma aprovação CODEOWNER, descarta aprovações obsoletas, exige aprovação após último push e aplica a administradores; force-push e exclusão seguem proibidos. Guard e roteamento local reconciliados; CI/OSV atuais e slot automático continuam pendentes."
CONTRAPROVA: "Não houve runner registrado no grupo 4, não houve alteração de CI_SELF_HOSTED, instalação, rede, canário ou executor principal; container/network existentes não foram removidos nem reiniciados. Alterações guard/workflows permanecem apenas locais, sem publicação ou ativação."
EVIDENCIA_SHA256: "85affe4ee101875fa83891dad1a0e4bef7d7da61b58157b07b61f51ebc25607f"
RECIBO: "Checkpoint C12 no commit 892e81b62007eb2260f194fd413bb03983b05325; runs https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50557703717 e https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50558056268; API branch protection; API actions/permissions; leitura dos owners ci-runners e workflows."
STATUS: "CHECKPOINT_RECUPERADO; PROTECAO_CODEOWNER_PASS; GUARD_ROTEAMENTO_RECONCILIADOS_LOCAL; CI_HOSTED_PENDENTE; OSV_HOSTED_PENDENTE; SLOT_DOCKER_AUTOMATICO_NAO_IMPLEMENTADO; ATIVACAO_BLOQUEADA"
DEPENDENCIAS: "Diagnóstico/recuperação de alocação GitHub-hosted; especificação e homologação do ciclo Docker dentro do owner, com guard instalado antes de job; prova de capacidade e job CI integral; gates OSV; publicação pelo mecanismo original e teste funcional."
ULTIMO_PASS: "Guard local passou 7/7; bun run check:ci-shards passou para 5 jobs; hook original passou. OSV run 50556649721 success no runner próprio em SHA anterior; isolamento/restrição de privilégios permanecem evidências anteriores, não repetidas."
NEXT_CURSOR: "Abrir solicitação GitHub Support com IDs e duração zero; desenhar e homologar ciclo descartável no slot.sh sem substituir backend VM; configurar somente os dois workflows autorizados; não ativar até gates e capacidade PASS."
FIXED_POINT: "PENDENTE: alocação hosted sem resolução, CI/OSV atuais sem PASS, ciclo automático e capacidade não homologados, produto não publicado nem verificado."
```

### Continuidade C14 — slot Docker opcional no owner original (2026-12-20)

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-RUNNER-DOCKER-SLOT-OWNER-20261220"
FINDING_ID: "CD-BOT-RUNNER-SLOT-AUTOMATION-001"
DATA_ISO: "2026-12-20T00:45:00+00:00"
AGENTE: "OpenCode (VPS Contabo)"
OWNER: "scripts/ci-runners/slot.sh; scripts/ci-runners/net.sh; scripts/ci-runners/ci-host.sh; docs/ci-runners.md; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "7e19093f15fb4afe3cf70cb3e2f2ad1ed826cbdf"
BLOB_SHA: "954f9ed9bd1d3d84f0d4e244f626bc3c63f78aea"
ARQUIVO: "scripts/ci-runners/config; scripts/ci-runners/slot.sh; scripts/ci-runners/net.sh; scripts/ci-runners/ci-host.sh; scripts/ci-runners/openbot-ci.slice; docs/ci-runners.md; docs/centraldark-installer.md"
LINHA: "slot.sh: backend docker opcional; net.sh: apply/check; ci-host.sh: check por backend"
DESCOBERTA: "O supervisor systemd existente pode reutilizar o registro JIT e backoff do slot-lib sem um escalonador paralelo. Adicionado backend Docker opcional ao slot.sh, mantendo vm como padrão; um container novo recebe um JIT por trabalho e é removido ao sair. net.sh valida a rede preexistente, limita CPU/memória, aplica regras em chains próprias e oferece check somente leitura; ci-host.sh check reconhece os dois backends."
HIPOTESE: "O ciclo pode ser operacionalizado com imagem local fixada por image ID, um job por container, sem socket Docker nem privilégios, desde que os dois workflows autorizados, rede, cgroup, capacidade e guard estejam válidos."
CAUSA: "O owner anterior era KVM/QEMU-only; o canário Docker foi manual, sem ciclo de slots; regras de rede e orçamento precisavam de preflight no owner original."
BASELINE_T0: "Branch PR em 7e19093f; VM é backend default; rede cd-bot-runner-net existente não foi recriada; grupo 4 sem runners; variável CI_SELF_HOSTED ausente."
MENOR_DELTA: "Estender slot.sh/net.sh e ci-host.sh no mesmo owner; não alterar modo VM padrão; não instalar nada; não criar/remover rede; não iniciar serviço nem runner."
TESTE: "bash -n em slot.sh/net.sh/ci-host.sh PASS. Mock isolado PASS para JIT somente em stdin, image ID local com --pull=never, guard read-only, cap-drop ALL, no-new-privileges, user 1001, sysctl IPv6 off, límites de CPU/memória/PIDs e cgroup-parent. Timeout remove container/runner e incrementa backoff. net.sh apply/check PASS em mock; check não altera firewall/cgroup; apply só cria/reconstrói chains próprias e regras do prefixo; sem docker network create. Rejeitou firewall ausente, CPU budget excessivo, MemAvailable insuficiente, rede/subnet/IPv6 incorreta, driver cgroupfs e guard ausente. Evidência completa na validação mock."
RESULTADO_T1: "Automação opcional consolidada no owner e validada por mocks; backend VM preservado. Preflight de rede/capacidade e caminho de cleanup estão implementados. Homologação real do JIT no grupo 4, capacidade de produção, CI/OSV e publicação continuam pendentes."
CONTRAPROVA: "Toda validação do novo backend usou comandos Docker/iptables/systemctl falsos em ambiente de teste; nenhuma chamada à API GitHub, criação de container/rede real, alteração do firewall do host, registro de runner ou ativação de serviço ocorreu. A imagem aprovada não foi reconstruída e o executor principal permaneceu intacto."
EVIDENCIA_SHA256: "889644060f218e245d7f266adc524940b9f5d850e358949c1939af20af35227f"
RECIBO: "/srv/centraldarkbot/logs/runner-dependencias-SB2GVJSL/docker-slot-validation2-20261220.log; branch do PR #7; cgroup Docker local systemd/v2; testes sintáticos e mocks."
STATUS: "DOCKER_SLOT_OWNER_MOCK_PASS; VM_BACKEND_PRESERVADO; REDE_NAO_RECRIADA; HOMOLOGACAO_REAL_PENDENTE; ATIVACAO_BLOQUEADA"
DEPENDENCIAS: "CODEOWNER válido e CI/OSV do PR; resolver fila GitHub-hosted com GitHub Support; obter config Bot revisada para grupo 4/imagem/rede/orçamento; executar ci-host check real; provar reinício, JIT e trabalho descartável; medir capacidade de cada lane; publicar produto pelo mecanismo original e testar."
ULTIMO_PASS: "Mock do ciclo completo e cleanup/backoff passou; net.sh check/apply e fail-closed passaram; guard 7/7 e check-ci-shards 5/5 permanecem evidências anteriores."
NEXT_CURSOR: "Submeter delta C14 à revisão do PR; só após aprovação e CI/OSV verdes, configurar preflight read-only no host; validar capacidade real sem iniciar slot; pedir autorização operacional para primeiro JIT."
FIXED_POINT: "PENDENTE: novo backend ainda sem execução real; CI/OSV, revisão, capacidade, publicação e prova funcional não concluídos."
```

### Continuidade C15 — governança e fila hosted (2026-12-20)

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-GOVERNANCA-20261220"
FINDING_ID: "CD-BOT-REVIEWER-HOSTED-001"
DATA_ISO: "2026-12-20T00:55:41Z"
AGENTE: "OpenCode (VPS Contabo)"
OWNER: ".github/CODEOWNERS; scripts/ci-runners; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "b587b5fc3845b9e723e72f5f309ec1ec0a43c9bc"
BLOB_SHA: "8c37e10b82a74a472a74a894fb2c0a9b09f2fdff"
ARQUIVO: ".github/CODEOWNERS; docs/centraldark-installer.md; PR 7"
LINHA: "CODEOWNERS linha 1; branch protection main; runners grupo 4"
DESCOBERTA: "API listou segredounlock como único membro e colaborador, também autor do PR 7. CODEOWNERS ainda aponta aos três owners herdados; pedido de revisão anterior recebeu HTTP 422 por não serem colaboradores elegíveis. Grupo 4 tem zero runners e é restrito a ci.yml e vulnerability-scan.yml na main."
HIPOTESE: "Um responsável CentralDark independente, identificado e autorizado pelo administrador, com acesso adequado e inscrito como CODEOWNER, é necessário para obter revisão genuína sem reduzir a proteção."
CAUSA: "CODEOWNERS herdado não corresponde aos colaboradores elegíveis do fork; não foi comprovada segunda identidade independente na organização ou repositório. A causa da fila hosted não foi determinada."
BASELINE_T0: "PR 7 aberto em b587b5fc; main com CODEOWNER review e uma aprovação obrigatória, last-push approval e enforce admins; CI_SELF_HOSTED ausente."
MENOR_DELTA: "Não alterar CODEOWNERS sem identidade independente autorizada; não convidar terceiros, contornar revisão ou alterar proteção. Registrar diagnóstico no PR existente."
TESTE: "Leitura das APIs membros, colaboradores, branch protection, runner group, variáveis Actions e jobs: OSV 50561175541 solicita ubuntu-latest e está queued sem runner; CI 50561175455 está pending sem jobs; Actions enabled/all. API de billing exibiu uso Actions descontado e netAmount zero nas entradas retornadas; isso não prova causa ou disponibilidade da fila."
RESULTADO_T1: "Identidade de revisor independente UNKNOWN; PR permanece REVIEW_REQUIRED; grupo 4 sem runners; seletor próprio desligado; fila hosted permanece bloqueada. CODEOWNERS e proteção main não alterados."
CONTRAPROVA: "Grupo 4 autoriza apenas os dois workflows @refs/heads/main; usá-lo para o PR contrariaria a restrição e o guard. Canário OSV do SHA anterior não homologa o backend automático nem capacidade CI atual."
EVIDENCIA_SHA256: "889644060f218e245d7f266adc524940b9f5d850e358949c1939af20af35227f"
RECIBO: "PR https://github.com/ServerVpss/Centraldark-OS-Bot/pull/7 ; runs 50561175541 e 50561175455; APIs orgs/ServerVpss/members, repos/ServerVpss/Centraldark-OS-Bot/collaborators e actions/runner-groups/4."
STATUS: "GOVERNANCA_DIAGNOSTICADA; REVISOR_INDEPENDENTE_UNKNOWN; FILA_HOSTED_PENDENTE; EXECUTOR_AUTOMATICO_NAO_HOMOLOGADO; PUBLICACAO_BLOQUEADA"
DEPENDENCIAS: "Administrador indicar revisor CentralDark independente autorizado e prover acesso adequado; reconciliar CODEOWNERS em fluxo revisado; diagnóstico GitHub Support para fila; CI/OSV completos; homologação real e capacidade antes da ativação e publicação."
ULTIMO_PASS: "Guard e slot Docker passaram nos testes locais anteriores, inclusive mocks de isolamento e cleanup; isso não é PASS de produção."
NEXT_CURSOR: "Obter identidade autorizada independente e acesso para revisão; investigar fila com GitHub Support; manter PR 7, proteção main e seletor desativado."
FIXED_POINT: "PENDENTE: revisão, CI/OSV, homologação real, capacidade, publicação e prova funcional."
```

### Continuidade C16 — firewall fail-closed e fila compartilhada (2026-12-20)

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-ANTECIPAR-20261220"
FINDING_ID: "CD-BOT-FIREWALL-FLUSH-001"
DATA_ISO: "2026-12-20T00:58:25Z"
AGENTE: "OpenCode (VPS Contabo)"
OWNER: "scripts/ci-runners/net.sh; docs/ci-runners.md; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "a9dc2d0ef24bdb759dd5402a72f717a5a7def082"
BLOB_SHA: "054294a1ebb4baeb586eb0486a782075897ab712"
ARQUIVO: "scripts/ci-runners/net.sh; docs/ci-runners.md; docs/centraldark-installer.md"
LINHA: "net.sh backend docker modo apply; API de runs da organização"
DESCOBERTA: "O apply anterior esvaziava chains existentes antes de reconstruí-las, podendo suspender a filtragem enquanto slots estivessem ativos. API da organização retornou 987 runs queued no repositório CentralDark e 8 no Bot; amostra de quatro runs ativos do CentralDark mostrou jobs GitHub-hosted e um job no runner principal."
HIPOTESE: "Recusar substituição não atômica preserva regras existentes; backlog compartilhado pode contribuir para a espera hosted, sem provar saturação de cota ou causa raiz."
CAUSA: "Atualização incremental da firewall chain não era segura para execução ativa; múltiplos workflows da organização competem por capacidade hosted."
BASELINE_T0: "PR 7 aberto em a9dc2d0e; group 4 vazio; CI_SELF_HOSTED ausente; CODEOWNERS herdado sem revisor independente comprovado; backend Docker ainda sem homologação real."
MENOR_DELTA: "Recusar apply se qualquer chain dedicada já existir; não esvaziar chains; documentar recuperação com slots parados. Não cancelar runs de outros projetos, não ativar runner nem alterar proteção."
TESTE: "Em mocks isolados, chain existente causou recusa e zero comandos mutantes; chains novas passaram e não houve flush. bash -n e git diff --check PASS. API de runs em todos os 20 repositórios retornou contagens, sem mutação."
RESULTADO_T1: "Refinamento fail-closed em revisão; fila compartilhada medida; hipótese de concorrência ainda não comprovada. A capacidade real, persistência de firewall, ordem das regras e ciclo JIT real continuam sem PASS."
CONTRAPROVA: "987 é contagem de runs queued, não slots usados; amostra mostrou jobs hosted efetivamente ativos. Não há demonstração de causa da fila do Bot. Nenhum serviço, firewall host, runner principal ou execução de outro projeto foi alterado."
EVIDENCIA_SHA256: "1de13be1967689e8f162e5321a382b02b5b0aac04a88f8dc213b70de0428c0d0"
RECIBO: "/tmp/opencode/runner-existing-chain-result.log; API repos/ServerVpss/CentralDark/actions/runs e actions/runs/50561175541; PR 7."
STATUS: "FIREWALL_FLUSH_CORRIGIDO_LOCAL; MOCK_PASS; FILA_ORG_DIAGNOSTICO_PARCIAL; REVISAO_E_HOMOLOGACAO_REAL_PENDENTES"
DEPENDENCIAS: "Revisor CentralDark independente e elegível; diagnóstico da fila sem alterar projetos alheios; homologação real da rede e capacidade; CI e OSV; publicação original e teste funcional."
ULTIMO_PASS: "Mock de recusa de chain existente sem mutação; mock de criação inicial sem flush; bash -n e diff --check."
NEXT_CURSOR: "Revisar segurança do backend incluindo ordem das regras e falhas parciais; preparar diagnóstico para GitHub Support; obter identidade autorizada independente; não ativar até gates."
FIXED_POINT: "PENDENTE: revisão, CI/OSV, rede e ciclo JIT real, capacidade, publicação e funcionamento não comprovados."
```

**Minuta para diagnóstico da fila GitHub Actions:** organização `ServerVpss`, repositório público
`Centraldark-OS-Bot`; OSV run `50561175541`, job `156011865037`, solicitou `ubuntu-latest` e ficou
queued sem runner e com duração faturável zero; CI run `50561175455` ficou pending sem jobs.
Actions estava habilitado (`allowed_actions=all`). Em 2026-12-20, a API listou 987 runs queued
em `ServerVpss/CentralDark` e uma amostra desse repositório mostrou jobs hosted em execução.
Solicitar confirmação dos limites efetivos de concorrência, posição e motivo da fila, e eventuais
restrições de alocação da organização; não presumir causa nem solicitar cancelamento de trabalhos
de outros projetos. O chamado ainda não foi enviado.

### Continuidade C17 — classificação conservadora e recuperação simulada

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-QUEUE-RECOVERY-20261220"
FINDING_ID: "CD-BOT-QUEUE-CLASSIFICATION-001"
DATA_ISO: "2026-12-20T01:01:39Z"
AGENTE: "OpenCode (VPS Contabo)"
OWNER: "scripts/ci-runners/net.sh; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "4b00693a8246ab12f2fd552c4dcea58c77fa12dc"
BLOB_SHA: "2d7b9c746f75618fdae8fd71e43ea9ab8c181e60"
ARQUIVO: "docs/centraldark-installer.md; scripts/ci-runners/net.sh"
LINHA: "C16; coleta Actions de ServerVpss/CentralDark; net.sh apply"
DESCOBERTA: "Coleta paginada capturou 989 runs queued e 1444 PRs do CentralDark. Cruzamento por branch: 709 candidatos a obsoletos em branches de PRs fechados, 152 candidatos em PR aberto com SHA diferente, 62 candidatos potencialmente necessários em PR aberto com SHA atual e 66 não-PR não classificados. Sete grupos compartilham workflow, evento, branch e SHA, com 58 repetições aparentes; 53 são workflow_run e podem ter origens distintas."
HIPOTESE: "Cada run candidato requer inspeção da associação exata ao PR, evento, dependências e política do owner antes de ser considerado cancelável; falha parcial de firewall deve impedir nova aplicação automática."
CAUSA: "Backlog compartilhado contém muitos runs ligados a branches históricas, mas ordenação, limites e causa da fila do Bot continuam desconhecidos."
BASELINE_T0: "C16 em 4b00693a; group 4 vazio; CI_SELF_HOSTED ausente; firewall apply recusa chains existentes; nenhum revisor independente comprovado."
MENOR_DELTA: "Coletar metadados read-only sem cancelar; testar falha parcial de firewall com docker/iptables/systemctl falsos em container isolado; preservar produção e checkpoint anterior."
TESTE: "Paginação de runs e PRs; agrupamento por workflow/evento/branch/SHA e cruzamento conservador por branch. Mock injetou falha na primeira escrita da chain: primeira execução falhou, segunda recusou chain parcial e executou zero comandos iptables mutantes."
RESULTADO_T1: "Classificação apenas indicativa documentada; recuperação simulada fail-closed PASS. Persistência após reboot, JIT real, isolamento real, ordem efetiva das regras e capacidade sob carga permanecem UNKNOWN."
CONTRAPROVA: "Branches podem ser reutilizadas e workflow_run pode representar eventos distintos; não se presume duplicidade real, obsolescência definitiva nem autorização de cancelamento. Nenhum run foi cancelado; nenhuma chamada JIT, mudança no firewall host ou reinício foi realizado."
EVIDENCIA_SHA256: "98f7324aa02159bab0e3870e2905c26b09cba67a1e2e8973bfb33831c6b6dd98"
RECIBO: "/tmp/opencode/centraldark-queued-c16.tsv; /tmp/opencode/centraldark-prs-c16.tsv; /tmp/opencode/docker-slot-recovery-c17/state/iptables.log sha256 a6a8b56764ba6242e104b5c178d154bfe8a3d7c2a9313ae5734d27571080d2cf."
STATUS: "FILA_CLASSIFICACAO_CANDIDATA; RECUPERACAO_MOCK_PASS; REVISOR_INDEPENDENTE_UNKNOWN; HOMOLOGACAO_REAL_PENDENTE"
DEPENDENCIAS: "Inspeção caso a caso com owner do CentralDark; revisor CentralDark independente elegível; diagnóstico hosted; validação real controlada de rede, persistência, recursos e JIT; gates CI/OSV."
ULTIMO_PASS: "Falha parcial simulada detectada; repetição recusada sem mutação; PR e slot principal preservados."
NEXT_CURSOR: "Reconciliar runs com IDs de PR/evento e dependências antes de propor qualquer cancelamento; corrigir verificação de ordem efetiva de regras e provar persistência; obter revisão independente."
FIXED_POINT: "PENDENTE: não há homologação real de slot, CI/OSV completos, revisão ou publicação aprovada."
```

### Continuidade C18 — validação conservadora da fila

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-QUEUE-VALIDATION-20261220"
FINDING_ID: "CD-BOT-QUEUE-EXACT-PR-001"
DATA_ISO: "2026-12-20T01:10:52Z"
AGENTE: "OpenCode (VPS Contabo)"
OWNER: "ServerVpss/CentralDark/.github/workflows; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "c41bd87ad82dbd2b051ec31cd5eed78bfcf0698d"
BLOB_SHA: "6c15a31ce2cf8c2806f01d5fcf52276025bba57b"
ARQUIVO: "docs/centraldark-installer.md; inventário local centraldark-queue-classification-c18.csv"
LINHA: "C17; API runs e pulls do repositório CentralDark"
DESCOBERTA: "Amostra posterior capturou 987 runs queued, não os 989 da coleta anterior. Dos eventos pull_request, 706 não trazem ID de PR pela API, 144 trazem PR aberto com SHA diferente e 70 PR aberto com SHA atual; 67 são push ou workflow_run. Dos 706 sem associação, somente 7 corresponderam unicamente ao head atual de um PR fechado por branch/SHA/repositório; isso não comprova associação ao evento."
HIPOTESE: "Runs antigos ligados por ID a PR aberto podem ser candidatos a obsolescência, mas evento, efeito lateral e dependências precisam ser validados individualmente; uma configuração de concorrência específica por PR pode prevenir acúmulo em workflows compatíveis sem remover gates."
CAUSA: "Causa raiz da fila permanece UNKNOWN. Observou-se workflow PR Title Contract com eventos opened/edited/reopened/synchronize e sem concurrency declarada no binding atual; Autonomia reage ao término de oito workflows e possui concurrency própria. Esses fatos não demonstram por si só saturação ou que runs possam ser cancelados."
BASELINE_T0: "C17 em c41bd87a; 989 runs em coleta anterior, classificação por branch apenas; PR 7 REVIEW_REQUIRED; nenhum cancelamento autorizado."
MENOR_DELTA: "Coleta paginada read-only e manifesto por run; preservar PR atual e todos os eventos não classificados; preparar proposta preventiva para revisão do owner, sem modificar workflows de outro projeto."
TESTE: "Correlacionados 987 runs com 1444 PRs pela associação explícita da API; consulta individual amostral e check suite de run sem associação também retornaram pull_requests vazio; examinados bindings PR Title Contract, Autonomia e CI review comment. Manifesto CSV registra classificação e cancellation_authorized=NO por run."
RESULTADO_T1: "144 candidatos de SHA antigo requerem revisão individual; 70 runs ligados ao head atual preservados; 706 sem ID exato UNKNOWN, inclusive 7 com head fechado coincidente; 67 push/workflow_run preservados. Lista de cancelamento comprovado tem zero itens."
CONTRAPROVA: "SHA do run não identifica necessariamente o evento edited nem dependências downstream. Não há classificação definitiva das 709 antigas nem prova de causa/efeito da limpeza. Nenhum run foi cancelado, nenhum workflow do CentralDark foi alterado."
EVIDENCIA_SHA256: "a6150a6d8d7f2d4aba6e48437234150eaa74f29b92a54d5eb733200ef0052041"
RECIBO: "/tmp/opencode/centraldark-queue-classification-c18.csv; /tmp/opencode/centraldark-queued-validation-c18.json; /tmp/opencode/centraldark-prs-validation-c18.json; API check suite 136473059048."
STATUS: "INVENTARIO_POR_RUN; CANCELAMENTO_NAO_AUTORIZADO; CAUSA_RAIZ_UNKNOWN; GATES_CI_OSV_PENDENTES"
DEPENDENCIAS: "Dados que comprovem PR/evento para runs sem associação; avaliação do owner CentralDark de efeitos e dependências; autorização explícita antes de cancelar; diagnóstico hosted; revisão independente e homologação Docker."
ULTIMO_PASS: "Manifesto de 987 itens gerado com zero cancelamentos autorizados; coleta e análise read-only."
NEXT_CURSOR: "Revalidar estado de cada candidato e impacto em checks/artefatos/workflow_run; revisar proposta de concurrency por PR com owner; apresentar somente lista comprovada e solicitar autorização."
FIXED_POINT: "PENDENTE: associação exata de 706 runs, classificação de eventos não-PR, prevenção aprovada, CI/OSV e publicação."
```

### Continuidade C19 — guard real e preparação das frentes

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-GUARD-REAL-20261220"
FINDING_ID: "CD-BOT-C09-GUARD-MOUNT-001"
DATA_ISO: "2026-12-20T01:13:07Z"
AGENTE: "OpenCode (VPS Contabo)"
OWNER: "scripts/ci-runners/job-guard.sh; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "05c38629b3ea6887fa454af13b5d3327e81886e9"
BLOB_SHA: "464a481bee3ad8b6c34e2f6e998724f0922f5c52"
ARQUIVO: "scripts/ci-runners/job-guard.sh; docs/centraldark-installer.md"
LINHA: "C18; guard montado em /usr/local/sbin/openbot-ci-job-guard.sh"
DESCOBERTA: "Guard do PR foi executado dentro da imagem real previamente aprovada, via bind mount read-only, UID/GID 1001, capabilities descartadas, no-new-privileges e rede none. Push main permitido; pull_request e schedule recusados; socket Docker ausente."
HIPOTESE: "Guard montado corretamente pode ser uma camada de bloqueio do slot Docker; a aprovação não substitui prova de hook integrado ao runner real nem de isolamento da rede de produção."
CAUSA: "C18 encerra investigação parcial da fila com causa raiz UNKNOWN; automação precisa de provas reais além dos mocks."
BASELINE_T0: "PR 7 aberto em 05c38629; grupo 4 zero runners; CI_SELF_HOSTED ausente; canário OSV e imagem aprovados em rodada anterior."
MENOR_DELTA: "Rodar guard real offline em container descartável sem credenciais, JIT, registro, rede de produção ou alteração de serviços; preparar propostas e preservar C18."
TESTE: "Container real: mount somente leitura PASS; push main permitido PASS; PR negado PASS; schedule negado PASS; socket ausente PASS; CapEff=0000000000000000 e NoNewPrivs=1."
RESULTADO_T1: "Guard em container real PASS para cenários medidos. JIT real, integração do hook com runner, rede, persistência após reinício e capacidade sob carga continuam UNKNOWN; nenhuma execução GitHub foi ativada."
CONTRAPROVA: "Teste usa network none e invocação direta, não é canário OSV nem comprovação de hook do Actions; não demonstra isolamento de rede operacional, compatibilidade CI ou capacidade. Nenhum trabalho em fila foi cancelado."
EVIDENCIA_SHA256: "e58a54b4cf6939b701175115718f3da81211cdeffebe41ed08e46ea3a347e981"
RECIBO: "/tmp/opencode/c19-guard-real-container.log; imagem sha256:dacecc6df8b8b4670a6419fb609bf3f9fe13e5436e906a25ce6af9ca426fbe7c; PR 7."
STATUS: "GUARD_REAL_OFFLINE_PASS; JIT_E_REDE_REAIS_PENDENTES; SUPORTE_MINUTA_PENDENTE_ENVIO; REVISAO_INDEPENDENTE_UNKNOWN"
DEPENDENCIAS: "Revisor CentralDark independente elegível; avaliação do owner CentralDark para concorrência; GitHub Support; provas reais controladas de rede, persistência, recursos e JIT; CI/OSV antes de publicação."
ULTIMO_PASS: "Guard read-only real permitiu push main e recusou PR/schedule; capabilities zero e socket ausente."
NEXT_CURSOR: "Revisar proposta preventiva sem aplicá-la ao outro repositório; enviar minuta ao suporte por usuário habilitado; planejar JIT controlado somente com grupo, guard, capacidade e rede comprovados, preservando seletor."
FIXED_POINT: "PENDENTE: revisão, JIT integrado, capacidade, persistência, CI/OSV e publicação não comprovados."
```

**Proposta preventiva para revisão do owner:** no workflow existente
`ServerVpss/CentralDark/.github/workflows/pr-title-contract.yml`, avaliar concorrência por número
de PR para eventos `pull_request`, mantendo `workflow_dispatch` em grupo exclusivo por
`github.run_id`. Antes de aplicar `cancel-in-progress` em PRs, demonstrar que apenas a versão
mais recente do título precisa produzir resultado, inclusive para `edited` no mesmo SHA; testar
que gates, artefatos e workflows dependentes não perdem resultados necessários. Não aplicar essa
política a `push`, `workflow_run`, publicação ou outros workflows sem análise própria. Proposta
não aplicada; o owner do outro repositório precisa revisá-la.

### Continuidade C20 — ordem efetiva do firewall antes do JIT

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-FIREWALL-ORDER-20261220"
FINDING_ID: "CD-BOT-FIREWALL-ORDER-001"
DATA_ISO: "2026-12-20T01:16:07Z"
AGENTE: "OpenCode (VPS Contabo)"
OWNER: "scripts/ci-runners/net.sh; scripts/ci-runners/slot.sh; docs/ci-runners.md; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "660e1f769915424a40bf0d678aa6b85c8a1a2f8f"
BLOB_SHA: "19d9269a5cb3d1b0da0698b8f8eeced67b5948a8"
ARQUIVO: "scripts/ci-runners/net.sh; scripts/ci-runners/slot.sh; docs/ci-runners.md"
LINHA: "net.sh check docker; slot.sh antes de register_runner"
DESCOBERTA: "O preflight anterior verificava presença das regras, mas não sua ordem, permitindo falso PASS se um RETURN ou ACCEPT anterior neutralizasse o bloqueio. Também não verificava novamente a rede antes de cada JIT."
HIPOTESE: "Exigir chains dedicadas exatas em ordem e hooks como primeira regra, e repetir o check read-only antes de registrar cada runner, reduz risco de registrar JIT após alteração de firewall."
CAUSA: "iptables -C comprova existência da regra, não precedência nem ausência de regras adicionais."
BASELINE_T0: "C19 em 660e1f7699; runner group 4 vazio; CI_SELF_HOSTED ausente; rede cd-bot-runner-net presente sem endpoints; backend Docker não instalado."
MENOR_DELTA: "net.sh check compara regras ordenadas e primeiro hook; slot Docker chama check antes de solicitar JIT; caminho VM mantido."
TESTE: "Mocks isolados: chain esperada PASS; RETURN antecipado recusado PASS; ACCEPT anterior ao hook recusado PASS; falha de preflight no slot impediu chamada JIT PASS; bash -n e diff --check PASS. Estado real lido: bridge IPv6 false, 172.30.0.0/24, endpoints zero; Docker cgroup systemd/v2; 9.2 GiB disponíveis sem swap."
RESULTADO_T1: "Verificação de ordem e preflight por slot implementados e testados em mocks. Não houve registro JIT ou trabalho real; capacidade sob carga e persistência continuam pendentes."
CONTRAPROVA: "A VPS não possui /etc/openbot-ci/config e openbot-ci-net.service está inactive; portanto o supervisor proposto não está configurado/ativo. Nenhum firewall, serviço, runner principal ou variável de roteamento foi alterado."
EVIDENCIA_SHA256: "b3313c036302c0b5bd357e431f5ede52197f21c48e7b7236aeb54e9ad81e0966"
RECIBO: "/tmp/opencode/c20-firewall-order/bad-order.log; bad-hook.log; slot-preflight.log; API grupo 4 e inspeção Docker somente leitura."
STATUS: "ORDEM_FIREWALL_MOCK_PASS; CHECK_ANTES_JIT_MOCK_PASS; SUPERVISOR_NAO_CONFIGURADO; HOMOLOGACAO_REAL_PENDENTE"
DEPENDENCIAS: "Configuração Bot revisada para supervisor, credencial de gerenciamento fora dos jobs, capacidade e persistência comprovadas; revisão independente; JIT descartável controlado; CI/OSV e publicação."
ULTIMO_PASS: "Chain correta aceita e regras/precedência inseguras recusadas; preflight falho impede JIT em mock."
NEXT_CURSOR: "Revisar e testar configuração real com isolamento e orçamento sem registrar runner; validar ordem após reinício e credenciais de controle; então executar ciclo JIT autorizado sem expor credenciais administrativas aos jobs."
FIXED_POINT: "PENDENTE: preflight real integrado, JIT, capacidade sob carga, revisão, CI/OSV e publicação."
```

### Continuidade C21 — preflight real e carga limitada

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-REAL-PREFLIGHT-20261220"
FINDING_ID: "CD-BOT-SLICE-UNCONFIGURED-001"
DATA_ISO: "2026-12-20T01:26:24Z"
AGENTE: "OpenCode (VPS Contabo)"
OWNER: "scripts/ci-runners/net.sh; scripts/ci-runners/slot.sh; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "fedbcc1000af11f19d0dbbd00731a2518d6a20b7"
BLOB_SHA: "9f142cf1785137de6739f24d667012dfaa336350"
ARQUIVO: "scripts/ci-runners/net.sh; configuração temporária /tmp/opencode/c21-supervisor-preflight/config"
LINHA: "net.sh check docker; openbot-ci.slice MemoryMax"
DESCOBERTA: "A rede dedicada existe e tem zero endpoints; cgroup driver systemd/v2; /etc/openbot-ci/config ausente, openbot-ci-net.service inativo e openbot-ci.slice sem cap: MemoryMax=infinity."
HIPOTESE: "Configuração separada e orçamento explícito podem habilitar um ensaio JIT controlado após revisão dos limites, credenciais e política de recuperação; um microteste não comprova capacidade de CI integral."
CAUSA: "Supervisor candidato ainda não foi instalado ou configurado no host; cgroup dedicado não possui limite aplicado."
BASELINE_T0: "C20 fedbcc1000; grupo 4 vazio; CI_SELF_HOSTED ausente; 8 CPUs, 23 GiB RAM, 9.2 GiB disponíveis, sem swap; firewall e produção existentes preservados."
MENOR_DELTA: "Preparar config temporária não instalada com um slot, CPU 1, memória 512 MiB e slice 1 GiB; executar somente net.sh check adaptando apenas o caminho da config; executar carga curta em container isolado sem registrar runner."
TESTE: "net.sh check real verificou rede e ordem de firewall e rejeitou MemoryMax=infinity em vez de 1073741824 bytes, exit 1. Container descartável network none, cap-drop ALL, no-new-privileges, UID 1001, CPU 1 e limite 512 MiB executou carga de memória 128 MiB por 3 s: memory.max=536870912, memory.current=153518080 e VmHWM=143876 kB."
RESULTADO_T1: "Preflight real fail-closed PASS para slice sem cap; limite de memória do microteste PASS. Supervisor não configurado, persistência após reboot, JIT real e capacidade das lanes permanecem UNKNOWN."
CONTRAPROVA: "A config de teste ficou em /tmp/opencode, não em /etc; check não alterou host; teste de carga não executou workflow, não usou credenciais, socket, rede de produção ou runner principal. Não equivale a teste sob carga CI."
EVIDENCIA_SHA256: "e44ea5075f2b54e6e31168603174800b92fee6e1c825647f4a9cee26b5f9ade2"
RECIBO: "/tmp/opencode/c21-supervisor-preflight/result.log; load.log sha256 6ef0b89accb9c73014384b88ae6ca92b8ac3d8a9274ea38029053a1abad6acf1; APIs grupo 4 e variáveis Actions."
STATUS: "PREFLIGHT_REAL_FAIL_CLOSED_PASS; CARGA_MICRO_PASS; SUPERVISOR_CONFIG_PENDENTE; JIT_REAL_PENDENTE"
DEPENDENCIAS: "Provisionar controladamente apenas o owner existente com limites, guard e credenciais gerenciais protegidas; provar persistência, recuperação, orçamento e execução JIT antes de ativar; revisão independente e CI/OSV."
ULTIMO_PASS: "Preflight real recusou slice sem MemoryMax; container descartável observou memory.max de 512 MiB sob carga limitada."
NEXT_CURSOR: "Revisar preparação reversível do supervisor sem alterar executor principal; aplicar cap somente ao slice dedicado e validar por leitura; planejar JIT de label exclusivo sem jobs em fila e sem credencial administrativa no job; não confundir disponibilidade com execução de job."
FIXED_POINT: "PENDENTE: persistência, ciclo JIT com trabalho, capacidade CI, revisão, CI/OSV e publicação."
```

### Continuidade C22 — JIT real com rótulo exclusivo

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-JIT-REAL-20261220"
FINDING_ID: "CD-BOT-JIT-WORKFOLDER-001"
DATA_ISO: "2026-12-20T01:34:09Z"
AGENTE: "OpenCode (VPS Contabo)"
OWNER: "scripts/ci-runners/slot.sh; slot-lib.sh; net.sh; docs/ci-runners.md; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "21a76f322b083efc75c237c94cb63771b428828a"
BLOB_SHA: "2333937ddd850e58fddad74be44cd27c6276c63e"
ARQUIVO: "scripts/ci-runners/slot.sh; slot-lib.sh; net.sh; docs/ci-runners.md"
LINHA: "register_runner work_folder; slot Docker; net.sh apply/check"
DESCOBERTA: "Runner Docker vive em /home/runner e precisa de _work, ao contrário da VM. Configuração reversível do owner foi preparada em /etc/openbot-ci e /opt/openbot-ci, com credencial temporária restrita ao controlador. Slice exclusivo recebeu MemoryMax=1GiB em /run; supervisor registrou JIT 591 no grupo 4 e ficou ONLINE com label exclusivo cd-bot-jit-isolated-c22."
HIPOTESE: "O supervisor pode registrar, iniciar e descartar um JIT por slot preservando imagem e rede existentes; ciclo completo com trabalho e persistência continuam precisando de homologação."
CAUSA: "Backend VM usava ../work; no container isso apontaria fora de /home/runner. net.sh apply também recusava chains válidas preexistentes, impedindo reutilização segura sem flush."
BASELINE_T0: "C21 em 21a76f322b; /etc/openbot-ci e /opt/openbot-ci ausentes; group 4 vazio; CI_SELF_HOSTED ausente; slice inativo e sem limite."
MENOR_DELTA: "Usar _work apenas no backend Docker; preservar ../work VM; aceitar chains existentes apenas após check exato e sem flush; configurar um slot de teste 1 CPU/512MiB/128 PIDs com label exclusivo e timeout 90s; credencial no host root-only e temporária."
TESTE: "Preflight real PASS; MemoryMax lido 1073741824 bytes; JIT API ONLINE group 4 com label único; container privileged=false, UID 1001, capdrop ALL, no-new-privileges, mount guard read-only e sem socket. Runner reportou WorkFolder _work, Ephemeral true e Listening for Jobs. Após timeout 124, remoção API HTTP 204; registro, container e token temporário ausentes; contador de falhas 1. Em mock net apply reutilizou chains válidas e recusou inválidas/parciais sem flush."
RESULTADO_T1: "Registro, conexão, restrições e cleanup após timeout sem job PASS. Não houve job no JIT; persistência após reboot, ciclo com job, capacidade CI e publicação permanecem pendentes."
CONTRAPROVA: "Label exclusivo não consta nos workflows existentes; nenhum job foi dirigido ao executor. Group 4 voltou a zero, rede voltou a zero endpoints, variável CI_SELF_HOSTED segue ausente; runner principal permaneceu ONLINE e Gateway HTTP 200. Slice configurado somente em /run, não persistente após reboot."
EVIDENCIA_SHA256: "c68ccd498616a3d2e0502eccee14171636c6e037a09b5895b2a8c5af55700d71"
RECIBO: "/srv/centraldarkbot/logs/runner-dependencias-SB2GVJSL/c22-jit-no-job.log modo 600; /tmp/opencode/c22-real-preflight.log sha256 8000eb1f96fa1def07e11ab789a0c7b37087d4235d181c23b265017ec88e0cac; API runner group 4."
STATUS: "JIT_ONLINE_TIMEOUT_CLEANUP_PASS; SEM_JOB; PERSISTENCIA_E_CAPACIDADE_CI_PENDENTES; ATIVACAO_DEFINITIVA_BLOQUEADA"
DEPENDENCIAS: "Credencial dedicada de controlador e configuração persistente revisadas; prova de reinício sem afetar produção; job autorizado com guard integrado; capacidade por lane; revisão independente e CI/OSV."
ULTIMO_PASS: "JIT real ficou ONLINE e foi removido por cleanup após timeout; credencial temporária removida; preflight e limites confirmados."
NEXT_CURSOR: "Revisar serviços de rede/slot e persistência sem reinstalar; planejar um job autorizado sem alterar seletor global até gates; executar CI/OSV e somente então publicação original."
FIXED_POINT: "PENDENTE: JIT com job, persistência, capacidade CI, revisão independente, CI/OSV e publicação."
```

### Continuidade C23 — decisão de roteamento e auditoria delegada

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-ROUTING-DECISION-20261220"
FINDING_ID: "CD-BOT-JIT-SELECTOR-GLOBAL-001"
DATA_ISO: "2026-12-20T01:37:46Z"
AGENTE: "OpenCode (coordenador e subagentes Luna)"
OWNER: ".github/workflows/ci.yml; .github/workflows/vulnerability-scan.yml; scripts/ci-runners; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "5e5b042fa466679f0aba3041eabbda4172f57f25"
BLOB_SHA: "733603495135b065f0d9f08a315fdab188aa5dc7"
ARQUIVO: ".github/workflows/ci.yml; vulnerability-scan.yml; scripts/ci-runners/job-guard.sh"
LINHA: "ci.yml linhas 37 e 40; vulnerability-scan.yml linha 35; guard do PR"
DESCOBERTA: "MAIN usa label openbot-ci e variável global CI_SELF_HOSTED; o rótulo exclusivo do JIT C22 não é solicitado pelos workflows. Ativar a variável pode afetar CI, OSV e PRs internos, não somente um job. Guard instalado coincide em SHA256 com guard do PR e restringe repo, main e push/workflow_dispatch."
HIPOTESE: "Um roteamento controlado específico ao workflow e despacho, revisto e testado no owner, pode permitir canário JIT sem alterar a seleção global; sua aplicabilidade ainda precisa ser avaliada contra restrição de workflows do grupo."
CAUSA: "O contrato atual expõe apenas seletor global e label compartilhada; a prova C22 deliberadamente usou label sem correspondência para evitar captura de trabalhos."
BASELINE_T0: "PR 7 aberto em 5e5b042fa4; variável CI_SELF_HOSTED ausente; grupo 4 vazio; JIT C22 ONLINE e removido após timeout, sem job."
MENOR_DELTA: "Não alterar o seletor nem registrar novo runner; validar leitura da MAIN, proteção, grupo e guard; delegar auditorias read-only e registrar seus limites."
TESTE: "Leitura das workflows de MAIN via API confirmou runs-on/variável; proteção main exige revisão CODEOWNER e admins, mas required_status_checks=null; OSV PR 50565648611 queued em ubuntu-latest; hashes dos guards instalados e do PR iguais. iptables-translate expandiu os oito CIDRs da regra VM, refutando suspeita de erro sintático no parser local."
RESULTADO_T1: "Risco de corrida do seletor global identificado; nenhuma forma de job isolado foi homologada. Capacidade por lane, CI/OSV atuais, revisão independente e persistência continuam UNKNOWN."
CONTRAPROVA: "Dez subagentes Luna foram delegados; seis recusaram equivocadamente por tema de eleições, um não conseguiu acessar ferramentas, escritor validou 29 campos C22, auditor identificou riscos defensivos e capacidade não encontrou evidência para aprovar lanes. O juiz não emitiu parecer técnico; não presumir validação."
EVIDENCIA_SHA256: "c68ccd498616a3d2e0502eccee14171636c6e037a09b5895b2a8c5af55700d71"
RECIBO: "C22 e /srv/centraldarkbot/logs/runner-dependencias-SB2GVJSL/c22-jit-no-job.log; APIs branches/main/protection e runner-groups/4; iptables-translate read-only."
STATUS: "C22_PRESERVADO; SELETOR_GLOBAL_NAO_ATIVADO; JIT_COM_JOB_PENDENTE; CAPACIDADE_E_REVISAO_UNKNOWN"
DEPENDENCIAS: "Roteamento específico revisado e autorizado para grupo 4; guard e isolamento por job; disponibilidade hosted; capacidade e persistência; revisão CODEOWNER; CI/OSV; publicação original."
ULTIMO_PASS: "JIT real ONLINE e cleanup sem job no C22; parser local expandiu CIDRs VM; guard instalado e do PR com mesmo hash."
NEXT_CURSOR: "Desenhar canário autorizado sem captura de trabalhos não relacionados; revisar opções com owner; manter proteção main e fallback; homologar persistência/capacidade antes de ativação definitiva."
FIXED_POINT: "PENDENTE: JIT com job, persistência, capacidade CI, revisão, CI/OSV e publicação."
```

### Continuidade C24 — proposta de canário JIT por despacho explícito

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-JIT-CANARY-20261220"
FINDING_ID: "CD-BOT-JIT-SELECTOR-GLOBAL-001"
DATA_ISO: "2026-12-20T01:40:52Z"
AGENTE: "OpenCode (coordenador)"
OWNER: ".github/workflows/vulnerability-scan.yml; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "149398d33993d74276e5fa04fd507003625e70a7"
BLOB_SHA: "9fe9b4a8fcb53a550bca5ace375716b78b940870"
ARQUIVO: ".github/workflows/vulnerability-scan.yml; docs/centraldark-installer.md"
LINHA: "workflow_dispatch.inputs.isolated_jit_canary; jobs.osv-scanner.runs-on"
DESCOBERTA: "A MAIN só permite selecionar openbot-ci pela variável global, afetando outros workflows. Proposto input booleano false por padrão para workflow_dispatch do OSV na MAIN do Bot, com label exclusivo cd-bot-jit-isolated-c22, sem usar variável global."
HIPOTESE: "Após revisão, validação GitHub e publicação aprovada na MAIN, um despacho explícito poderá testar o mesmo scanner por JIT sem direcionar outros trabalhos. A restrição do grupo 4 e o guard continuam necessários."
CAUSA: "O label isolado de C22 não é solicitado pelo workflow atual e o seletor global cria risco de capturar outros jobs."
BASELINE_T0: "C23 em 149398d339; CI_SELF_HOSTED ausente; group 4 vazio; JIT C22 online e descartado sem job; PR 7 ainda não aprovada."
MENOR_DELTA: "Somente no PR, acrescentar input opcional false e seleção explícita restrita a repository Bot, refs/heads/main e workflow_dispatch; manter demais seletores, job, etapas e permissões."
TESTE: "Parse YAML PASS; comparação estrutural com HEAD confirmou que etapas, permissões e demais propriedades do workflow permanecem idênticas. Tabela local com tradução Python da expressão PASS 8 casos: default hosted, opt-in main, fork, branch, PR, schedule e seletores anteriores push/manual."
RESULTADO_T1: "Proposta isolada preparada no PR; teste local indica fallback hosted preservado e canário restrito. Expressão ainda não foi validada pelo motor GitHub; JIT com job não executado."
CONTRAPROVA: "Tradução Python não é o avaliador GitHub; nenhuma variável, runner, grupo, MAIN ou produção foi alterado. O grupo 4 autoriza workflow somente @refs/heads/main; a proposta no PR não autoriza canário real antes de revisão e merge."
EVIDENCIA_SHA256: "4edde260c0f7a7301e6c34f90e5e58f6ec58633a46491c54c837409d6846410e"
RECIBO: "Tabela local de oito cenários e comparação YAML executadas em 2026-12-20; PR 7; group 4 e lista de variáveis lidos via API."
STATUS: "CANARY_ROUTING_LOCAL_PASS; VALIDACAO_GITHUB_E_REVISAO_PENDENTES; NENHUM_JOB_JIT"
DEPENDENCIAS: "Revisão independente e validação GitHub da expressão; persistência e capacidade adequadas; supervisor com guard e label exclusivo; gate OSV original; CI/OSV do SHA publicado."
ULTIMO_PASS: "Oito cenários de roteamento passaram em tradução local; scanner, permissões e demais propriedades estruturalmente preservados."
NEXT_CURSOR: "Submeter delta na PR 7; aguardar validação e revisão; após gates, despachar opt-in na MAIN com slot exclusivo, registrar job/cleanup e não ativar CI_SELF_HOSTED global."
FIXED_POINT: "PENDENTE: revisão, validação GitHub, JIT com job, persistência, capacidade CI, CI/OSV e publicação."
```

### Continuidade C25 — preflight e reinício controlado no systemd

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-SYSTEMD-CONTROLLED-20261220"
FINDING_ID: "CD-BOT-SYSTEMD-PERSISTENCE-001"
DATA_ISO: "2026-12-20T01:45:27Z"
AGENTE: "OpenCode (coordenador)"
OWNER: "scripts/ci-runners/openbot-ci-net.service; openbot-ci-runner@.service; net.sh; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "399613a3a9357a68760d5c2e76c2dd2f425542b8"
BLOB_SHA: "a24be16b95c4653d702b2b8a469bbe6b79303a00"
ARQUIVO: "scripts/ci-runners/openbot-ci-net.service; openbot-ci-runner@.service; openbot-ci.slice; /opt/openbot-ci/net.sh"
LINHA: "C24; systemd transient units cd-bot-c25-*"
DESCOBERTA: "Unidades versionadas passaram systemd-analyze verify; o net.sh de /opt ainda difere da versão mais recente da PR, e openbot-ci-net.service não está instalado/enabled. Slice mantém MemoryMax=1GiB apenas em drop-in /run."
HIPOTESE: "O preflight pode ser invocado e reiniciado pelo systemd mantendo firewall e serviços intactos, mas persistência após reboot exige instalação/configuração revisada e teste próprio."
CAUSA: "C22 configurou somente ensaio reversível; não instalou units persistentes nem homologou reinicialização do host."
BASELINE_T0: "C24 em 399613a3; group 4 vazio; CI_SELF_HOSTED ausente; credencial temporária removida; slice 1GiB em /run; Gateway e runner principal ativos."
MENOR_DELTA: "Executar net.sh check em unidades transitórias exclusivas e um teste negativo com config temporária, sem instalar units, alterar firewall ou reiniciar produção."
TESTE: "systemd-analyze verify dos três units exit 0. Preflight real em unidade transitória exit 0. Outra unidade oneshot foi iniciada e reiniciada, Result=success e ExecMainStatus=0. Unidade negativa com SLICE_MEMORY_MAX=2G recusou mismatch com limite real 1G e saiu 1. Todas as unidades de teste foram coletadas/paradas."
RESULTADO_T1: "Preflight e reinício controlado de unidade transitória PASS; mismatch fail-closed PASS. Persistência após reboot, funcionamento do unit instalado, capacidade de lanes e job JIT real continuam UNKNOWN."
CONTRAPROVA: "Não houve reboot, daemon-reload, instalação persistente, mudança de firewall nem início de runner. Unit transitório não prova persistência; /opt/net.sh difere do PR. Grupo 4 permaneceu vazio, Gateway HTTP 200 e runner principal ONLINE."
EVIDENCIA_SHA256: "a334aa462af49209985c9fb31d628f8b3ed8ad2581388d7c87396a6604a7ce7b"
RECIBO: "/tmp/opencode/c25-systemd-preflight.log; /tmp/opencode/c25-systemd-negative/result.log sha256 f3ee253c4934563fac0be18e5f0ed038237b540c1509e848c933c70c86805207; systemd-analyze verify."
STATUS: "SYSTEMD_TRANSIENT_RESTART_PASS; PREFLIGHT_NEGATIVO_PASS; BOOT_PERSISTENCIA_UNKNOWN; CAPACIDADE_CI_UNKNOWN"
DEPENDENCIAS: "Revisão e configuração reversível dos units persistentes e versão de net.sh; teste de recuperação sem impacto de produção; canário JIT após integração autorizada; capacidade e CI/OSV."
ULTIMO_PASS: "Preflight real via systemd e reinício transitório passaram; configuração de memória incorreta foi recusada."
NEXT_CURSOR: "Revisar instalação dos units e persistência de firewall em staging que não reinicie a VPS; manter canário opt-in na PR até revisão e integração; medir capacidade de job representativo sem afetar produção."
FIXED_POINT: "PENDENTE: persistência boot, job JIT, capacidade CI, revisão independente, CI/OSV e publicação."
```

### Continuidade C26 — pausa preventiva do Auto-Merge

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-AUTOMERGE-GATES-20261220"
FINDING_ID: "CD-BOT-AUTOMERGE-PREGATE-001"
DATA_ISO: "2026-12-20T01:46:57Z"
AGENTE: "OpenCode (coordenador)"
OWNER: ".github/workflows/centraldark-auto-merge.yml; branch protection main; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "399613a3a9357a68760d5c2e76c2dd2f425542b8"
BLOB_SHA: "a24be16b95c4653d702b2b8a469bbe6b79303a00"
ARQUIVO: ".github/workflows/centraldark-auto-merge.yml; variável AUTO_MERGE; branch protection main"
LINHA: "workflow linhas 81-100; branch protection required_status_checks"
DESCOBERTA: "Auto-Merge verifica ator, autor e HEAD, solicita merge na linha 87 e somente depois despacha CI/OSV; API administrativa retorna required_status_checks=null. Proteção atual exige CODEOWNER, uma aprovação e aprovação pós último push, aplicada a admins."
HIPOTESE: "Manter Auto-Merge desligado até os gates CI/OSV pré-merge estarem definidos, implementados e testados evita depender somente de dispatch pós-merge; requisitos de aprovação devem permanecer intactos."
CAUSA: "Política anterior documentada no checkpoint tratava CI/OSV como informativos para integração e como gates apenas da publicação; isso não atende ao requisito atual de gates antes da integração."
BASELINE_T0: "MAIN 892e81b6; PR 7 aberta, REVIEW_REQUIRED, sem autoMergeRequest; AUTO_MERGE=true; required_status_checks=null; múltiplos runs Auto-Merge antigos pending/queued."
MENOR_DELTA: "PATCH somente da variável AUTO_MERGE para false, com leitura posterior; não cancelar runs, não alterar workflows, branch protection, CI_SELF_HOSTED ou serviços."
TESTE: "Leitura do workflow existente e API branch protection; PATCH variável seguido de GET confirmou value=false; branch protection continuou exigindo CODEOWNER, aprovação e enforce_admins=true. Nenhuma prova de cancelamento de jobs já iniciados."
RESULTADO_T1: "Novas avaliações do job condicionado devem respeitar AUTO_MERGE=false; execução já iniciada pode terminar. Governança pré-merge ainda não implementada nem homologada; PR continua sem aprovação e merge."
CONTRAPROVA: "Pausa da variável não equivale a checks obrigatórios nem elimina riscos de runs cujo if já foi avaliado. O OSV filtra paths em pull_request e deve ser considerado ao projetar gate universal sem fabricá-lo ou ignorá-lo."
EVIDENCIA_SHA256: "4c9b032fd279f7fcab5097c189c33479eec7590aa6bd7af3e993084fb0909808"
RECIBO: "API repos/ServerVpss/Centraldark-OS-Bot/actions/variables/AUTO_MERGE updated_at 2026-12-20T01:46:13Z; branch protection main; workflow centraldark-auto-merge.yml."
STATUS: "AUTO_MERGE_PAUSADO; PRE_MERGE_CI_OSV_NAO_IMPLEMENTADO; REVISAO_E_CHECKS_PENDENTES"
DEPENDENCIAS: "Definir verificação confiável por SHA e workflow dos gates CI/OSV, cobrir ausência de OSV por paths sem remover validadores, testes negativos e revisão; só então considerar reativação e proteções de status."
ULTIMO_PASS: "Readback da variável false e preservação da proteção de revisão; nenhum merge ou deploy solicitado."
NEXT_CURSOR: "Projetar e testar fail-closed para gates atuais e reavaliação após conclusão, sem bypass e sem mudança de produção; preservar pausa até revisão e aprovação."
FIXED_POINT: "PENDENTE: governança pré-merge, revisão independente, CI/OSV, JIT com job, persistência, capacidade e publicação."
```

### Continuidade C27 — supervisor persistente e gates pré-merge candidatos

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-PERSISTENT-PREGATE-20261220"
FINDING_ID: "CD-BOT-SUPERVISOR-PREGATE-001"
DATA_ISO: "2026-12-20T01:53:16Z"
AGENTE: "OpenCode (coordenador)"
OWNER: "scripts/ci-runners; .github/workflows/centraldark-auto-merge.yml; .github/workflows/vulnerability-scan.yml; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "52873baab04d664750ae1aa9c4e65bc506de45d6"
BLOB_SHA: "c04f6df825ec285993cdf7f317f8826d03aeb349"
ARQUIVO: "scripts/ci-runners/net.sh; systemd units openbot-ci; .github/workflows/centraldark-auto-merge.yml; vulnerability-scan.yml"
LINHA: "net.sh apply/check; auto-merge após validação do HEAD; OSV trigger pull_request"
DESCOBERTA: "O net.sh instalado em C22 divergia do PR; a unit de rede não existia no host. Auto-Merge anterior solicita merge antes de gates; OSV em PR usava paths que não geravam check em alterações documentais."
HIPOTESE: "Unit de rede habilitada com firewall validado e cap persistente prepara recuperação sem habilitar slots. Gate candidato pode exigir sucesso de CI e OSV associados ao HEAD, workflow e PR antes de solicitar merge."
CAUSA: "Ensaio C22 era reversível e sem persistência de units; política anterior considerava CI/OSV após merge como informativos e OSV filtrava mudanças."
BASELINE_T0: "C26 em 52873baa; AUTO_MERGE=false; main sem status checks obrigatórios; unit de rede ausente; slot sem credencial e desabilitado; group 4 vazio."
MENOR_DELTA: "Backup root-only do net.sh C22, instalar candidato atual e units originais; habilitar somente unit de rede e manter slot disabled. No PR, gate candidato consulta checks/run/workflow/HEAD e falha fechado; retirar somente filtro paths de pull_request do OSV sem alterar scanner, push, permissões ou testes."
TESTE: "Unit de rede real enabled/active, reinício Result=success e ExecMainStatus=0; iptables antes/depois SHA256 idêntico 1274bfae5556ec48b8bf65b7017e6677ac1adf54d777364c0f7883e75362e5af; slice MemoryMax=1073741824 e drop-in também em /etc; slot disabled; Gateway 200. Script efetivo do Auto-Merge em mocks PASS 16 cenários, incluindo gates ausentes/pendentes/falhos/skipped, HEAD, URL, workflow, evento e PR divergentes. Parse YAML confirmou somente remoção do filtro PR no OSV."
RESULTADO_T1: "Rede e cap preparados para persistência e restart controlado PASS; reboot não testado. Gate pré-merge candidato passa matriz mock, não foi executado pelo GitHub nem aprovado; AUTO_MERGE continua false."
CONTRAPROVA: "Nenhum reboot, job JIT, mudança CI_SELF_HOSTED ou runner principal. A proteção main continua sem required_status_checks; o gate candidato por si só não substitui proteção atômica. O workflow atual não reavalia automaticamente ao concluírem checks após sua execução; não reativar AUTO_MERGE até corrigir e homologar isso."
EVIDENCIA_SHA256: "ac8412e2f9fcd7819132e8fdbea8ff5db8e87fefcd744db1be6f9bf66a480ce2"
RECIBO: "/tmp/opencode/c27-automerge-tests/workflow-run.sh e fixtures; /tmp/opencode/c27-persistence/firewall-before.txt e firewall-after.txt; backup /srv/centraldarkbot/logs/runner-dependencias-SB2GVJSL/c27-net-c22-backup.sh."
STATUS: "NET_UNIT_PERSISTENCE_PREPARED; RESTART_WITHOUT_FIREWALL_CHANGE_PASS; PREMERGE_GATE_MOCK_PASS; AUTO_MERGE_FALSE"
DEPENDENCIAS: "Validar reavaliação após conclusão de checks, concorrência/races e proteção obrigatória GitHub; revisão independente; teste real de reboot em staging; job JIT, capacidade e CI/OSV."
ULTIMO_PASS: "Unit de rede real reiniciada sem mudança nas regras; slice 1GiB lido; 16 cenários mock rejeitaram gates inválidos e aceitaram apenas CI/OSV comprovados no cenário positivo."
NEXT_CURSOR: "Revisar gate e estratégia de reavaliação segura; manter AUTO_MERGE=false e slot desabilitado; testar boot em staging; após revisão e gates, executar canário JIT explícito e medir lanes."
FIXED_POINT: "PENDENTE: reboot, reavaliação automática e proteção atômica de gates, revisão, job JIT, capacidade CI, CI/OSV e publicação."
```

### Continuidade C28 — checks obrigatórios e recuperação isolada

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-RECHECK-BOOT-20261220"
FINDING_ID: "CD-BOT-AUTOMERGE-RECHECK-001"
DATA_ISO: "2026-12-20T01:59:09Z"
AGENTE: "OpenCode (coordenador)"
OWNER: ".github/workflows/centraldark-auto-merge.yml; branch protection main; scripts/ci-runners/net.sh; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "389d9bc524712e62f892d84138f465595610859b"
BLOB_SHA: "3ba17bdd0a32ff3112ea31fd9ba6b3f439355803"
ARQUIVO: ".github/workflows/centraldark-auto-merge.yml; branch protection main; scripts/ci-runners/net.sh"
LINHA: "workflow_run completed, job integrate if, PR/EVENT_SHA; required_status_checks"
DESCOBERTA: "C27 não reavaliava após checks e bloqueava dry-run com AUTO_MERGE=false. Proteção main não exigia checks, apesar de CODEOWNER/admins ativos."
HIPOTESE: "Dry-run manual explícito na MAIN pode ser testado com automação pausada; reavaliação apenas de workflow_run de CI/OSV bem-sucedidos, evento pull_request interno e um PR associado evita loop pós-merge e mantém autorização por ator, autor, HEAD e gates."
CAUSA: "Triggers anteriores eram pull_request e manual apenas; condição global exigia AUTO_MERGE=true inclusive em dry-run. Checks de status não estavam configurados na branch."
BASELINE_T0: "C27 em 389d9bc5; AUTO_MERGE=false; required_status_checks=null; CODEOWNER e enforce_admins ativos; unit rede enabled e slice 1GiB."
MENOR_DELTA: "No PR, permitir somente dry_run=true manual com AUTO_MERGE=false e preparar workflow_run completed restrito; preservar validações originais. Na MAIN exigir checks estritos All required checks pass e OSV-Scanner vinculados ao app GitHub Actions 15368, mantendo revisão e demais opções."
TESTE: "Tabela local de 11 cenários de condição PASS em tradução Python, não motor GitHub; 4 cenários novos do script real em mocks PASS, incluindo evento stale e ausência de SHA. Em dois namespaces novos, net.sh real e iptables real reconstruíram firewall vazio, reaplicaram sem mudança e passaram check; systemctl e IP foram simulados. Hash das regras host antes/depois idêntico. API branch protection confirmou strict=true e dois checks app 15368; revisão CODEOWNER/admins mantida."
RESULTADO_T1: "Proteção main exige os dois checks e revisão; AUTO_MERGE permanece false. Reavaliação e dry-run são candidatos na PR; reconstrução em namespace PASS. Reboot real, execução GitHub e job JIT seguem UNKNOWN."
CONTRAPROVA: "Checks obrigatórios podem bloquear PRs cujo workflow OSV atual da MAIN não gere check por filtro; PR contém remoção do filtro para PRs e requer revisão. GitHub pode omitir associação workflow_run.pull_requests; nesses casos reavaliação falha fechado/skip, não é PASS. Namespaces não simulam boot integral, Docker daemon ou rede real. Nenhum reboot, job JIT ou merge."
EVIDENCIA_SHA256: "9be85f9030d90b6faae07c63447a6fe4f80b5ddcb0122ff1a5ce70dcb3f85a12"
RECIBO: "/srv/centraldarkbot/logs/runner-dependencias-SB2GVJSL/c28-netns-rebuild.log; c28-protection-before.json e c28-protection-after.json; c28-trigger-tests.log; /tmp/opencode/c28-auto/."
STATUS: "CHECKS_MAIN_STRICT_CONFIGURADOS; DRYRUN_RECHECK_LOCAL_PASS; NETNS_REBUILD_PASS; BOOT_REAL_E_GITHUB_PENDING"
DEPENDENCIAS: "Revisão independente, execução real dos checks e confirmação de associação workflow_run; teste de persistência em ambiente descartável completo; capacidade, canário JIT com job e CI/OSV."
ULTIMO_PASS: "API releu checks estritos app 15368 e preservação da revisão; 11 cenários locais e 4 novos cenários mock passaram; namespace reconstruiu firewall sem alterar host."
NEXT_CURSOR: "Submeter delta agrupado na PR 7; manter AUTO_MERGE=false; validar dry-run/reavaliação no GitHub quando disponível e revisar casos sem PR associado; obter revisão e homologar JIT com job."
FIXED_POINT: "PENDENTE: revisão, CI/OSV no GitHub, persistência de boot real, job JIT, capacidade e publicação."
```

### Continuidade C29 — nota de lançamento e dry-run read-only

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-RELEASE-DRYRUN-20261220"
FINDING_ID: "CD-BOT-RELEASE-NOTES-IMAGE-001"
DATA_ISO: "2026-12-20T02:24:26Z"
AGENTE: "OpenCode (coordenador)"
OWNER: "changelog.d; .github/workflows/centraldark-auto-merge.yml; scripts/ci-runners; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "44886c008cb402d5749d1b5850e300fecca3e989"
BLOB_SHA: "ef897ea6b0b06c8be7dc5b7974842e853fe00941"
ARQUIVO: "changelog.d/centraldark-runner-guard-routing-reconcile-20261220.md; docs/centraldark-installer.md"
LINHA: "Release notes job 156032754434; OSV run 50567869464; dry-run local"
DESCOBERTA: "OSV-Scanner no GitHub concluiu success no HEAD 44886c0 usando GitHub-hosted; Release notes falhou por falta de fragmento. A imagem aprovada centraldark-os-bot-runner:dependencias-c57ec3d601 e o digest dacecc6d não estão mais no daemon local; causa da remoção não medida."
HIPOTESE: "Fragmento de release documenta a opção operacional visível sem usar no-changelog; executar o corpo real do dry-run com barreira read-only contra APIs reais testa falha fechada sem exigir integração na MAIN."
CAUSA: "PR não tinha changelog.d exigido; implementação do dry-run ainda está na PR, não na MAIN; tag e digest da imagem anterior não estão disponíveis localmente."
BASELINE_T0: "C28 em 44886c0; OSV success nesse SHA; CI detect queued; Release notes failure; AUTO_MERGE=false; group 4 vazio."
MENOR_DELTA: "Adicionar fragmento no padrão docs/RELEASING.md; não usar no-changelog. Executar corpo do workflow localmente com gh limitado a GET/pr view; não recriar imagem nem acionar merge, runner ou dispatch."
TESTE: "Log do Release notes confirmou fragmento ausente; bun 1.4.2 preexistente validou fragmento com scripts/check-release-notes.ts --fragments PASS. Dry-run local contra API real retornou erro esperado de CI pendente e barreira confirmou zero chamadas mutantes. API confirmou OSV run 50567869464 success e head_sha 44886c0."
RESULTADO_T1: "Fragmento preparado e validado; dry-run local real-API fail-closed PASS para CI pendente. Imagem não está disponível por tag nem digest; dry-run GitHub e testes do novo HEAD continuam pendentes."
CONTRAPROVA: "A execução local não é um workflow_dispatch GitHub e usou contexto simulado de MAIN. OSV aprovado pertence ao SHA anterior ao novo fragmento; não transferir PASS ao novo HEAD. Nenhuma imagem foi reconstruída ou removida nesta rodada; executor principal segue ONLINE."
EVIDENCIA_SHA256: "d5c1b44712837461b8e61eab0c3d171ea52e7412dc94da4f459825ef48762f22"
RECIBO: "Run https://github.com/ServerVpss/Centraldark-OS-Bot/actions/runs/50567869464 ; Release notes run 50567869445; /tmp/opencode/c29-real-api-dryrun/result.log e gh-calls.log."
STATUS: "OSV_HEAD_448_PASS; RELEASE_NOTES_LOCAL_PASS; DRYRUN_REAL_API_FAIL_CLOSED_PASS; IMAGEM_AUSENTE; C09_PENDENTE"
DEPENDENCIAS: "Restaurar por origem comprovada a imagem idêntica sem reinstalação; revisão independente; checks do novo HEAD; validação dry-run GitHub após integração autorizada; persistência e capacidade CI."
ULTIMO_PASS: "OSV GitHub success em 44886c0; validador original de fragmento com Bun PASS; dry-run read-only recusou CI pendente."
NEXT_CURSOR: "Preservar imagem e evidências; localizar cópia comprovada ou obter responsável para restauração; publicar fragmento e C29 agrupados; verificar checks do novo SHA sem declarar equivalência."
FIXED_POINT: "PENDENTE: imagem indisponível, revisão, CI/OSV do novo HEAD, job JIT, persistência/capacidade e publicação."
```

### Continuidade C30 — investigação da imagem e preservação do CI

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C09-IMAGE-RECOVERY-20261220"
FINDING_ID: "CD-BOT-RUNNER-IMAGE-MISSING-001"
DATA_ISO: "2026-12-20T02:54:20Z"
AGENTE: "OpenCode (coordenador)"
OWNER: "scripts/ci-runners; /srv/centraldarkbot/logs/runner-dependencias-SB2GVJSL; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "9686b72ffecc20d93f21acfcb305c869d83c5c14"
BLOB_SHA: "4301ab0a4f3c346fab7ad7d331147264de0c6e9b"
ARQUIVO: "Dockerfile; source.tar; export-retry.log; content store containerd"
LINHA: "export-retry.log linhas 38-47; manifesto OCI sha256:dacecc6d"
DESCOBERTA: "Imagem não aparece em Docker por tag nem digest; build cache contém 0 entradas. Content store mantém índice OCI dacecc6d, manifesto 5d2a3662 e config 5b9dca9c com hashes íntegros, porém faltam quatro camadas do manifesto de execução e uma camada da atestação. Não foi encontrada cópia completa nos caminhos e pacotes de organização consultados."
HIPOTESE: "Pode existir backup externo não consultado; sem ele, a receita existente pode produzir candidata com novo digest, mas não garante reconstrução byte a byte nem substitui a homologação anterior."
CAUSA: "Origem da remoção UNKNOWN: eventos Docker consultados e logs docker/auth/syslog não identificaram operação ou responsável; daemon estava ativo desde 2026-12-12 e não há evidência suficiente para atribuir prune."
BASELINE_T0: "C29 no HEAD 9686b72; OSV, Release notes e authorize success nesse HEAD; CI run 50570231605 em andamento com lanes em execução e fila; AUTO_MERGE=false."
MENOR_DELTA: "Somente leitura do daemon, content store, logs, receitas e pacotes; não importar conteúdo parcial, não reconstruir, não cancelar jobs e não alterar HEAD enquanto CI existente progride."
TESTE: "Hashes SHA256 de cada blob presente conferidos: 20 blobs referenciados, 15 presentes íntegros, 5 ausentes, incluindo 4 camadas executáveis. Docker buildx du informa cache 0B. Receita existente tem base fixada, mas apt-get update/install e repositórios móveis sem versões completas; Dockerfile e source.tar têm hashes registrados."
RESULTADO_T1: "Cópia local idêntica completa NÃO ENCONTRADA nos locais consultados; recuperação exata não comprovada. Receita disponível para avaliação de candidata distinta, sujeita a comparação de dependências e nova homologação antes de qualquer promoção."
CONTRAPROVA: "O digest dacecc6d é do índice OCI exportado, não prova de que todas as camadas ainda existam. Metadados restantes não constituem imagem executável. Ausência local não prova inexistência de backup fora dos locais e registries consultados. Nenhuma imagem foi recriada ou removida."
EVIDENCIA_SHA256: "f2f711244bad744ede412658acefb8726b950623478a9896703d3e0937e98b4b"
RECIBO: "export-retry.log; Dockerfile sha256 16cfee7aec01a948ad37be1363a8a2463ea9bf7d43df4ad0e2321ceac87dedee; source.tar sha256 092d386f321ce989f87b328a7ce98ef28519b4de5d790a8987230b2e31bbac73; OCI content store /var/lib/containerd; CI run 50570231605."
STATUS: "CAUSA_REMOCAO_UNKNOWN; COPIA_LOCAL_INCOMPLETA; RECONSTRUCAO_NAO_EXECUTADA; CI_EM_ANDAMENTO"
DEPENDENCIAS: "Localizar eventual backup idêntico em origem autorizada; caso indisponível, revisar receita e reconstrução controlada, medir novo digest e repetir homologações afetadas; preservar revisão independente, CI/OSV e publicação."
ULTIMO_PASS: "OSV, Release notes e authorize success em 9686b72; índice e blobs presentes verificaram hashes; nenhum blob ausente foi declarado íntegro."
NEXT_CURSOR: "Aguardar conclusão do CI 50570231605 sem alterar HEAD; consultar responsável por backup do digest; se autorizado preparar candidata pela receita existente em tag separada e homologar antes de promover."
FIXED_POINT: "PENDENTE: origem da remoção, imagem completa ou candidata homologada, revisão, CI integral, JIT com job, persistência e capacidade CI."
```

### Continuidade C31 — handoff, recuperação e candidatos CI

```yaml
MISSION_ID: "CD-BOT-PR3-MENU"
CHECKPOINT_ID: "CD-BOT-PR3-MENU-CHECKPOINT"
DELTA_ID: "CD-BOT-C31-HANDOFF-20261220"
FINDING_ID: "D1_LOCAL_ALIAS_NOT_SAME_AS_CI_SERVICE_BINDINGS"
DATA_ISO: "2026-12-20T03:25:11Z"
AGENTE: "OpenCode"
OWNER: "apps/auth-api; scripts/ci-runners; docs/centraldark-installer.md"
REPO: "ServerVpss/Centraldark-OS-Bot"
BRANCH: "centraldark/runner-guard-routing-reconcile-20261220"
MAIN_SHA: "892e81b62007eb2260f194fd413bb03983b05325"
HEAD_SHA: "9686b72ffecc20d93f21acfcb305c869d83c5c14"
BLOB_SHA: "package.json base db3db971dd78cf959f82780df826768a96e08248; wrangler.jsonc 30d531171a5a518238f1b3f5c1c29058dadd1b47"
ARQUIVO: "apps/auth-api/package.json; apps/auth-api/scripts/cloudflare-frontends-e2e.ts; c31-recovery-017ec1e30d1d-linux-amd64.tar.gz"
LINHA: "db:migrate:local; harness site workers e bindingOverrides"
DESCOBERTA: "Handoff PR 7879628193 relata smoke e 114 migrações; job 156045591745 confirma 155 unitários. Landing tem 115 padrões de rota fora dos prefixos account do baseline, incluindo 13 dinâmicos. Conta Cloudflare consultada não lista landing próprio. Emissor self-hosted existente produz openbot://join."
HIPOTESE: "Roteamento seletivo de /join ao build account, mantendo LANDING no web, pode preservar /app; a candidata experimental requer validar cliente, todas as rotas e efeitos da troca do root de rotas antes de ser elegível."
CAUSA: "O harness usava nome antigo e omitia worker web. Após correção desses vínculos, account-entry encaminha /join pelo binding LANDING configurado como centraldarkbot-web, que retorna 404; o worker landing contém a rota."
BASELINE_T0: "CI 50570231605 falhou API e agregador no HEAD 9686b72; OSV aprovado; AUTO_MERGE=false; revisão independente pendente."
MENOR_DELTA: "Alterar apenas db:migrate:local para DB; reconciliar nomes e workers no harness; manter db:migrate:remote e configurações Wrangler de produção intactos."
TESTE: "Arquivo: 16 blobs e descritores passaram. Override landing passou 90 checks, mas quebrou /app. Seletiva: build, HTTP, assets, hidratação, sessão sintética e 13 respostas comparadas; navegador navegou /join para /app sem Referer. E2E original com LANDING no web chegou a /pricing e falhou 404 != 200."
RESULTADO_T1: "Variante accessor: /app 200, /join 200 no-referrer, navegação /join para /app 200 sem Referer, sessão sintética autenticada 200 nos dois builds; E2E original exit 1 em /pricing 404. Treze respostas preservaram status e headers medidos; dois GETs mudaram HTML. Candidata apenas na bancada."
CONTRAPROVA: "Checksum não prova restauração executável. Round-trip sintético não prova emissão ou aceite real; browser sem rede não prova fluxo real. Primeiro ensaio de sessão deu 500 por SMTP sintético incompleto e foi corrigido; PASS cobre somente fixture. Root original deu /join 500; shell condicional inicial deu tela de erro por ler accessor useLocation como objeto. Após correção somente na bancada, HTML e hidratação do convite upstream passaram; testes de regressão do root seguem pendentes."
EVIDENCIA_SHA256: "ffae7ba7c54440f0ca04b739642f3d29ee72aafa18b3aeefa6232d603014f63c"
RECIBO: "PR comment 7879628193; job 156045591745; imagem sha256:017ec1e30d1db7019f3ffd0994eb376298f185d9156f1f50acb39bed556dd886; /srv/centraldarkbot/logs/runner-dependencias-SB2GVJSL/c31-recovery-017ec1e30d1d-linux-amd64.tar.gz"
STATUS: "ARQUIVO_CHECKSUM_PASS; SELETIVA_HTTP_PARCIAL_PASS; E2E_PRICING_FALHA; SEM_PROMOCAO"
DEPENDENCIAS: "Provar emissão e aceite de convite nativo sem expor segredo; investigar diferenças HTML, autenticação com sessão e demais rotas após mudança de root, /pricing e CI/OSV; comprovar restauração descartável; revisão independente, capacidade, boot e job JIT real."
ULTIMO_PASS: "155 unitários no CI anterior; 90 checks com override landing; build seletivo 26813825 bytes, HTTP, hidratação upstream e sessão sintética autenticada em ambos os builds. AUTO_MERGE=false e checks estritos preservados."
NEXT_CURSOR: "Reconciliar responsabilidade das 115 rotas landing e /pricing com a arquitetura autorizada sem quebrar /app; E2E /tmp/opencode/c31-real-topology-e2e.log SHA256 00f4b1a3d7bcf666b96580d3b4d5d0f630dd312d6532d61e333c36b31f905ffe. Não publicar delta experimental sem homologação."
FIXED_POINT: "PENDENTE: E2E, restauração, CI integral, revisão, job JIT, persistência e publicação."
```
