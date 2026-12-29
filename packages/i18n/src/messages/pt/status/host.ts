import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "Este {productName} foi cadastrado para acesso via WebRTC.",
  "status.host.keyRotated": "Chave do servidor alterada. Os dispositivos pareados continuam pareados.",
  "status.host.identityUpdated": "A identidade do servidor foi atualizada.",
  "status.host.starting": "Iniciando o anfitrião WebRTC…",
  "status.host.ready": "Este {productName} está preparado para conexões WebRTC.",
  "status.host.readyEmailSubject": "Seu servidor {productName} está pronto",
  "status.host.readyEmailTitle": "Seu servidor está pronto",
  "status.host.readyEmailInstructions":
    "Entre no {productName} com este endereço de e-mail. Depois, selecione {name} na lista de servidores.",
  "status.host.readyEmailOpen": "Acessar o {productName}",
  "status.host.readyEmailHelp": "Precisa de ajuda? Responda a este e-mail.",
  "status.host.readyEmailFooter": "Você recebeu este e-mail porque solicitou um servidor personalizado.",
  "status.host.computerLinkEmailSubject": "Configure o {productName} no seu computador",
  "status.host.computerLinkEmailIntro": "Abra este e-mail no computador. Seu celular está esperando por ele.",
  "status.host.computerLinkEmailStepInstall": "Baixe e instale o {productName}.",
  "status.host.computerLinkEmailStepSignIn": "Entre com este endereço de e-mail.",
  "status.host.computerLinkEmailStepPhone": "Volte ao celular. Ele se conecta sozinho.",
  "status.host.computerLinkEmailDownload": "Baixar o {productName}",
  "status.host.computerLinkEmailFooter": "Você recebeu este e-mail porque o pediu no app {productName} do seu celular.",
  "status.host.signalLost":
    "Outros dispositivos não conseguem acessar este {productName} agora. Ele está se conectando novamente.",
  "status.host.stopping": "Deixando este {productName} privado…",
  "status.host.private": "Este {productName} está privado.",
  "status.host.removed": "Este {productName} foi removido da sua conta. Publique-o novamente para compartilhá-lo.",
} as const satisfies PartialTranslation<typeof source>;
