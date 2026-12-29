import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "Se registró este {productName} para el acceso WebRTC.",
  "status.host.keyRotated": "Clave del servidor cambiada. Los dispositivos vinculados siguen vinculados.",
  "status.host.identityUpdated": "Identidad del servidor actualizada.",
  "status.host.starting": "Iniciando el host WebRTC…",
  "status.host.ready": "Este {productName} está listo para conexiones WebRTC.",
  "status.host.readyEmailSubject": "Tu servidor de {productName} está listo",
  "status.host.readyEmailTitle": "Tu servidor está listo",
  "status.host.readyEmailInstructions":
    "Inicia sesión en {productName} con esta dirección de correo electrónico. Luego selecciona {name} en tu lista de servidores.",
  "status.host.readyEmailOpen": "Ir a {productName}",
  "status.host.readyEmailHelp": "¿Necesitas ayuda? Responde a este correo.",
  "status.host.readyEmailFooter": "Recibes este correo porque pediste un servidor personalizado.",
  "status.host.computerLinkEmailSubject": "Configura {productName} en tu equipo",
  "status.host.computerLinkEmailIntro": "Abre este correo en tu equipo. Tu teléfono lo está esperando.",
  "status.host.computerLinkEmailStepInstall": "Descarga e instala {productName}.",
  "status.host.computerLinkEmailStepSignIn": "Inicia sesión con esta dirección de correo.",
  "status.host.computerLinkEmailStepPhone": "Vuelve a tu teléfono. Se conecta solo.",
  "status.host.computerLinkEmailDownload": "Descargar {productName}",
  "status.host.computerLinkEmailFooter": "Recibes este correo porque lo pediste en la app {productName} de tu teléfono.",
  "status.host.signalLost": "Otros dispositivos no pueden llegar a este {productName} ahora. Se vuelve a conectar.",
  "status.host.stopping": "Haciendo privado este {productName}…",
  "status.host.private": "Este {productName} es privado.",
  "status.host.removed": "Este {productName} se quitó de tu cuenta. Publícalo de nuevo para compartirlo.",
} as const satisfies PartialTranslation<typeof source>;
