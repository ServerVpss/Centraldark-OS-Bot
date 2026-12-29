import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "Cet {productName} est enregistré pour l’accès WebRTC.",
  "status.host.keyRotated": "Clé du serveur changée. Les appareils associés restent associés.",
  "status.host.identityUpdated": "Identité du serveur mise à jour.",
  "status.host.starting": "Démarrage de l’hôte WebRTC…",
  "status.host.ready": "Cet {productName} est prêt pour les connexions WebRTC.",
  "status.host.readyEmailSubject": "Votre serveur {productName} est prêt",
  "status.host.readyEmailTitle": "Votre serveur est prêt",
  "status.host.readyEmailInstructions":
    "Connectez-vous à {productName} avec cette adresse e-mail. Sélectionnez ensuite {name} dans votre liste de serveurs.",
  "status.host.readyEmailOpen": "Accéder à {productName}",
  "status.host.readyEmailHelp": "Besoin d’aide ? Répondez à cet e-mail.",
  "status.host.readyEmailFooter": "Vous avez reçu cet e-mail car vous avez commandé un serveur personnalisé.",
  "status.host.computerLinkEmailSubject": "Installez {productName} sur votre ordinateur",
  "status.host.computerLinkEmailIntro": "Ouvrez cet e-mail sur votre ordinateur. Votre téléphone l'attend.",
  "status.host.computerLinkEmailStepInstall": "Téléchargez et installez {productName}.",
  "status.host.computerLinkEmailStepSignIn": "Connectez-vous avec cette adresse e-mail.",
  "status.host.computerLinkEmailStepPhone": "Revenez à votre téléphone. Il se connecte tout seul.",
  "status.host.computerLinkEmailDownload": "Télécharger {productName}",
  "status.host.computerLinkEmailFooter":
    "Vous recevez cet e-mail parce que vous l'avez demandé dans l'app {productName} sur votre téléphone.",
  "status.host.signalLost": "Les autres appareils ne peuvent pas joindre cet {productName} pour le moment. Il se reconnecte.",
  "status.host.stopping": "Passage de cet {productName} en mode privé…",
  "status.host.private": "Cet {productName} est privé.",
  "status.host.removed": "Cet {productName} a été retiré de votre compte. Publiez-le à nouveau pour le partager.",
} as const satisfies PartialTranslation<typeof source>;
