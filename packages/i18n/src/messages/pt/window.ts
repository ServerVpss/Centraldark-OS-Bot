import type { PartialTranslation } from "../../message";
import type { messages as source } from "../en/window";

export const messages = {
  "window.localHostTitle": "Anfitrião local do {productName}",
  "window.localClientTitle": "{productName} · Cliente local",
  "window.computerUsePermissionTitle": "Ativar o Uso do computador",
  "window.rendererStoppedTitle": "O {productName} parou de funcionar",
  "window.rendererStoppedBody":
    "A janela parou várias vezes. Suas conversas estão salvas e seus agentes continuam trabalhando.",
  "window.rendererStoppedReload": "Recarregar",
} as const satisfies PartialTranslation<typeof source>;
