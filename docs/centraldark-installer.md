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
