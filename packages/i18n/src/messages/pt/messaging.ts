import type { PartialTranslation } from "../../message";
import type { messages as source } from "../en/messaging";

export const messages = {
  "messaging.help.invalid_token":
    "O Slack não aceita mais o {productName} neste workspace. Ele pode ter sido desinstalado. Conecte o workspace de novo.",
  "messaging.help.secret_storage_unavailable":
    "O {productName} não consegue ler os tokens salvos neste computador. Desconecte o workspace e conecte-o de novo.",
  "messaging.help.relay_unavailable":
    "O {productName} não consegue receber eventos do Slack neste computador. Entre na sua conta, dê um nome a este computador em Configurações do servidor e mantenha o {productName} aberto.",
  "messaging.help.not_linked":
    "Este workspace não está vinculado a este servidor. Selecione Reconectar para vinculá-lo.",
  "messaging.discordHelp.invalid_token":
    "O Discord não aceita mais o {productName} neste servidor do Discord. Ele pode ter sido removido. Conecte o servidor do Discord novamente.",
  "messaging.discordHelp.secret_storage_unavailable":
    "O {productName} não consegue ler os tokens salvos neste computador. Desconecte o servidor do Discord e conecte-o novamente.",
  "messaging.discordHelp.relay_unavailable":
    "O {productName} não consegue receber eventos do Discord neste computador. Entre na sua conta, dê um nome a este computador nas configurações do servidor e mantenha o {productName} aberto.",
  "messaging.discordHelp.not_linked":
    "Este servidor do Discord não está vinculado a este servidor do {productName}. Selecione Reconectar para vinculá-lo.",
} as const satisfies PartialTranslation<typeof source>;
