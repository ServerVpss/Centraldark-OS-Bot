# Centraldark-OS-Bot — instalador e menu único

Owner: scripts/centraldark-menu.sh. O arquivo operacional instalado em /srv/centraldarkbot/menu.sh é uma cópia do mesmo código, não um segundo menu. Perfil inicial: Ubuntu 24.04 x86_64. O estado deste instalador é CANDIDATO até prova real de instalação em VPS vazia e publicação funcional.

## Comandos

- Menu: bash /srv/centraldarkbot/menu.sh
- Pré-verificação sem instalar: bash scripts/centraldark-menu.sh --plan-install
- Instalação incremental: bash scripts/centraldark-menu.sh --install
- Inventário: opção 8 ou --status
- Configuração inicial: opção 9
- Instalar/recuperar: opção 10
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
