import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "Zarejestrowano ten {productName} do dostępu przez WebRTC.",
  "status.host.keyRotated": "Zmieniono klucz serwera. Sparowane urządzenia pozostają sparowane.",
  "status.host.identityUpdated": "Zaktualizowano tożsamość serwera.",
  "status.host.starting": "Uruchamianie hosta WebRTC…",
  "status.host.ready": "Ten {productName} jest gotowy na połączenia WebRTC.",
  "status.host.readyEmailSubject": "Twój serwer {productName} jest gotowy",
  "status.host.readyEmailTitle": "Twój serwer jest gotowy",
  "status.host.readyEmailInstructions":
    "Zaloguj się do {productName} za pomocą tego adresu e-mail. Następnie wybierz {name} z listy serwerów.",
  "status.host.readyEmailOpen": "Przejdź do {productName}",
  "status.host.readyEmailHelp": "Potrzebujesz pomocy? Odpowiedz na tę wiadomość.",
  "status.host.readyEmailFooter": "Otrzymujesz tę wiadomość w związku z zamówieniem serwera o własnej konfiguracji.",
  "status.host.computerLinkEmailSubject": "Skonfiguruj {productName} na komputerze",
  "status.host.computerLinkEmailIntro": "Otwórz tę wiadomość na komputerze. Twój telefon na niego czeka.",
  "status.host.computerLinkEmailStepInstall": "Pobierz i zainstaluj {productName}.",
  "status.host.computerLinkEmailStepSignIn": "Zaloguj się tym adresem e-mail.",
  "status.host.computerLinkEmailStepPhone": "Wróć do telefonu. Połączy się sam.",
  "status.host.computerLinkEmailDownload": "Pobierz {productName}",
  "status.host.computerLinkEmailFooter":
    "Otrzymujesz tę wiadomość, bo poproszono o nią w aplikacji {productName} na twoim telefonie.",
  "status.host.signalLost": "Inne urządzenia nie mogą teraz połączyć się z tym OpenBotem. Łączy się ponownie.",
  "status.host.stopping": "Ustawianie tego serwera {productName} jako prywatnego…",
  "status.host.private": "Ten {productName} jest prywatny.",
  "status.host.removed": "Ten {productName} został usunięty z Twojego konta. Opublikuj go ponownie, aby go udostępnić.",
} as const satisfies PartialTranslation<typeof source>;
