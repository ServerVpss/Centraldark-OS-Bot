import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "Deze {productName} is geregistreerd voor WebRTC-toegang.",
  "status.host.keyRotated": "Serversleutel gewijzigd. Gekoppelde apparaten blijven gekoppeld.",
  "status.host.identityUpdated": "Serveridentiteit bijgewerkt.",
  "status.host.starting": "WebRTC-host starten…",
  "status.host.ready": "Deze {productName} is klaar voor WebRTC-verbindingen.",
  "status.host.readyEmailSubject": "Je {productName}-server is klaar",
  "status.host.readyEmailTitle": "Je server is klaar",
  "status.host.readyEmailInstructions":
    "Meld je met dit e-mailadres aan bij {productName}. Selecteer daarna {name} in je serverlijst.",
  "status.host.readyEmailOpen": "Naar {productName}",
  "status.host.readyEmailHelp": "Hulp nodig? Beantwoord deze e-mail.",
  "status.host.readyEmailFooter": "Je ontvangt deze e-mail omdat je een server op maat hebt besteld.",
  "status.host.computerLinkEmailSubject": "Stel {productName} in op je computer",
  "status.host.computerLinkEmailIntro": "Open deze e-mail op je computer. Je telefoon wacht erop.",
  "status.host.computerLinkEmailStepInstall": "Download en installeer {productName}.",
  "status.host.computerLinkEmailStepSignIn": "Log in met dit e-mailadres.",
  "status.host.computerLinkEmailStepPhone": "Ga terug naar je telefoon. Die verbindt vanzelf.",
  "status.host.computerLinkEmailDownload": "Download {productName}",
  "status.host.computerLinkEmailFooter": "Je krijgt deze e-mail omdat je erom vroeg in de {productName}-app op je telefoon.",
  "status.host.signalLost": "Andere apparaten kunnen deze {productName} nu niet bereiken. Hij maakt opnieuw verbinding.",
  "status.host.stopping": "Deze {productName} privé maken…",
  "status.host.private": "Deze {productName} is privé.",
  "status.host.removed": "Deze {productName} is uit je account verwijderd. Publiceer hem opnieuw om hem te delen.",
} as const satisfies PartialTranslation<typeof source>;
