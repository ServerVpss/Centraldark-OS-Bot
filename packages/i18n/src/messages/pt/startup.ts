import type { PartialTranslation } from "../../message";
import type { messages as source } from "../en/startup";

export const messages = {
  "startup.failedTitle": "Não foi possível iniciar o {productName}",
  "startup.failedBody":
    "{message}\n\nSeus dados locais não foram redefinidos nem sobrescritos. Consulte o guia de solução de problemas para ver as etapas de recuperação.",
  "startup.damagedDataBody":
    "Os dados do {productName} neste computador estão danificados, e o {productName} não consegue abri-los. Seus dados locais não foram redefinidos nem substituídos.\n\nNão exclua a pasta de dados do {productName}. Faça uma cópia dela antes de tentar novamente. Se o {productName} não abrir após várias tentativas, ele mostra uma janela de recuperação. Lá você pode exportar o diagnóstico e enviar o arquivo com seu relato.",
  "startup.archiveChangedTitle": "Arquivos do {productName} foram alterados",
  "startup.archiveChangedBody":
    "Outro programa alterou o arquivo app.asar do {productName}. O {productName} funciona agora, mas não vai abrir depois que você fechá-lo.\n\nPara reparar, instale o {productName} novamente. Seus dados locais são mantidos.",
  "startup.archiveChangedDownload": "Baixar {productName}",
  "startup.filesDamagedBody":
    "Alguns arquivos do {productName} estão danificados ou faltando.\n\nPara reparar, instale o {productName} novamente. Seus dados locais são mantidos.",
  "startup.newerDataUpdatingTitle": "Atualizando o {productName}",
  "startup.newerDataUpdatingBody":
    "Uma versão mais recente do {productName} salvou seus dados. O {productName} instala a versão mais recente e depois abre de novo.\n\nSeus dados locais não foram redefinidos nem substituídos.",
  "startup.newerDataTitle": "Instale o {productName} mais recente",
  "startup.newerDataBody":
    "Uma versão mais recente do {productName} salvou seus dados, e esta versão ({version}) não consegue abri-los. Instale a versão mais recente para abrir seus dados.\n\nSeus dados locais não foram redefinidos nem substituídos.",
  "startup.newerDataDownload": "Baixar {productName}",
  "startup.newerDataGuide": "Abrir guia",
  "startup.newerDataQuit": "Sair",
  "startup.newerDataLoopTitle": "A versão mais recente do {productName} não abriu",
  "startup.newerDataLoopBody":
    "Uma versão mais recente do {productName} salvou seus dados, e esta versão ({version}) não consegue abri-los. O {productName} {loopVersion} parou antes de abrir várias vezes seguidas, então ele não será instalado de novo.\n\nInstale uma versão mais recente que a {loopVersion} quando houver uma disponível. Para obter ajuda, abra o guia.\n\nSeus dados locais não foram redefinidos nem substituídos.",
  "startup.newerDataReleases": "Ver versões",
  "startup.windowBlockedTitle": "O {productName} não conseguiu abrir a janela",
  "startup.windowBlockedBody":
    "Um software de segurança neste computador provavelmente parou a janela do {productName}. Instale a versão mais recente do {productName} e abra-o de novo. Se o {productName} ainda não abrir, adicione o {productName}.exe como aplicativo confiável no seu software de segurança. O Controle Inteligente de Aplicativos da Segurança do Windows não tem uma configuração para isso.\n\nSeus dados locais não foram redefinidos nem substituídos.",
  "startup.windowBlockedUpdatingBody":
    "Um software de segurança neste computador provavelmente parou a janela do {productName}. O {productName} instala a versão mais recente e depois abre de novo.\n\nSeus dados locais não foram redefinidos nem substituídos.",
  "startup.recoveryWindowTitle": "Recuperação do {productName}",
  "startup.recoveryTitle": "O {productName} não abriu",
  "startup.recoveryBody": {
    one: "O {productName} {version} parou antes de abrir, {count} vez seguida. Seus dados locais não foram redefinidos nem substituídos.",
    other:
      "O {productName} {version} parou antes de abrir, {count} vezes seguidas. Seus dados locais não foram redefinidos nem substituídos.",
  },
  "startup.recoveryHint":
    "Tente novamente ou instale a última versão que abriu. Para obter ajuda, exporte o diagnóstico e envie o arquivo com seu relato.",
  "startup.recoveryHintLatest":
    "O {productName} não encontrou uma versão anterior que consiga abrir seus dados. Tente novamente ou instale a versão mais recente. Para obter ajuda, exporte o diagnóstico e envie o arquivo com seu relato.",
  "startup.recoveryHintDamagedData":
    "Os dados do {productName} neste computador estão danificados. Outra versão do {productName} também não consegue abri-los. Não exclua a pasta de dados: abra-a e faça uma cópia. Depois exporte o diagnóstico e envie o arquivo com seu relato.",
  "startup.recoveryRetry": "Tentar de novo",
  "startup.recoveryPreviousVersion": "Baixar versão anterior",
  "startup.recoveryLatestVersion": "Baixar versão mais recente",
  "startup.recoveryExportDiagnostics": "Exportar diagnóstico",
  "startup.recoveryOpenDataFolder": "Abrir pasta de dados",
  "startup.recoveryQuit": "Sair",
  "startup.recoveryDiagnosticsSaved": "O arquivo de diagnóstico foi salvo.",
  "startup.recoveryActionFailed": "O {productName} não conseguiu fazer esta ação.",
  "startup.databaseCheckTitle": "Verificando o banco de dados",
  "startup.databaseCheckBody":
    "O {productName} verifica seus dados antes de abrir. Com um banco de dados grande, isso pode levar alguns minutos.",
} as const satisfies PartialTranslation<typeof source>;
