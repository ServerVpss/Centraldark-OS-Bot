import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/app";

export const messages = {
  "error.app.externalLinkProtocol": "Seuls les liens HTTP(S) peuvent s’ouvrir dans le navigateur externe.",
  "error.app.notificationsUnsupported": "Ce système ne prend pas en charge les notifications de bureau.",
  "error.app.notificationSettingsMissing": "Ce système n’a pas de page de réglages des notifications.",
  "error.app.notReady": "{productName} n’est pas prêt.",
  "error.app.macSecureStorageUnavailable": "Le stockage sécurisé de macOS n’est pas disponible.",
  "error.app.secretStorageUnavailable": "Le stockage des secrets du système n’est pas disponible.",
  "error.app.remoteIdentityUnavailable": "L’identité de l’hôte distant n’est pas disponible.",
  "error.app.iceServersMissing": "Remote Signal n’a pas encore fourni de serveurs ICE.",
  "error.app.finishLocalTest": "Terminez le test local avant de changer d’écran.",
  "error.app.windowBlockedBySecuritySoftware":
    "Un logiciel de sécurité de cet ordinateur a probablement arrêté la fenêtre d’{productName}. Dans votre logiciel de sécurité, par exemple Kaspersky, ajoutez {productName}.exe comme application de confiance. Puis redémarrez {productName}.",
  "error.app.fileWindowUnavailable":
    "{productName} ne peut pas ouvrir de fenêtre de fichiers, car ce bureau Linux ne peut pas en charger les images. Installez ou réparez bubblewrap, et installez un portail de bureau avec un sélecteur de fichiers, par exemple xdg-desktop-portal-gtk. Puis redémarrez {productName}.",
} as const satisfies PartialTranslation<typeof source>;
