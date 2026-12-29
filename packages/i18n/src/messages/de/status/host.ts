import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "Dieser {productName} wurde für den WebRTC-Zugriff registriert.",
  "status.host.keyRotated": "Serverschlüssel geändert. Gekoppelte Geräte bleiben gekoppelt.",
  "status.host.identityUpdated": "Serveridentität aktualisiert.",
  "status.host.starting": "WebRTC-Host wird gestartet…",
  "status.host.ready": "Dieser {productName} ist für WebRTC-Verbindungen bereit.",
  "status.host.readyEmailSubject": "Dein {productName}-Server ist bereit",
  "status.host.readyEmailTitle": "Dein Server ist bereit",
  "status.host.readyEmailInstructions":
    "Melde dich mit dieser E-Mail-Adresse bei {productName} an. Wähle dann {name} aus deiner Serverliste aus.",
  "status.host.readyEmailOpen": "Zu {productName}",
  "status.host.readyEmailHelp": "Brauchst du Hilfe? Antworte auf diese E-Mail.",
  "status.host.readyEmailFooter":
    "Du erhältst diese E-Mail, weil du einen individuell konfigurierten Server bestellt hast.",
  "status.host.computerLinkEmailSubject": "Richte {productName} auf deinem Computer ein",
  "status.host.computerLinkEmailIntro": "Öffne diese E-Mail auf deinem Computer. Dein Telefon wartet auf ihn.",
  "status.host.computerLinkEmailStepInstall": "Lade {productName} herunter und installiere es.",
  "status.host.computerLinkEmailStepSignIn": "Melde dich mit dieser E-Mail-Adresse an.",
  "status.host.computerLinkEmailStepPhone": "Geh zurück zu deinem Telefon. Es verbindet sich von selbst.",
  "status.host.computerLinkEmailDownload": "{productName} herunterladen",
  "status.host.computerLinkEmailFooter":
    "Du erhältst diese E-Mail, weil du sie in der {productName}-App auf deinem Telefon angefordert hast.",
  "status.host.signalLost": "Andere Geräte erreichen diesen {productName} gerade nicht. Er verbindet sich erneut.",
  "status.host.stopping": "Dieser {productName} wird auf privat gesetzt…",
  "status.host.private": "Dieser {productName} ist privat.",
  "status.host.removed": "Dieser {productName} wurde aus deinem Konto entfernt. Veröffentliche ihn erneut, um ihn zu teilen.",
} as const satisfies PartialTranslation<typeof source>;
