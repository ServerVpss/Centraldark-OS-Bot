import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/app";

export const messages = {
  "error.app.externalLinkProtocol": "W zewnętrznej przeglądarce można otwierać tylko linki HTTP(S).",
  "error.app.notificationsUnsupported": "Ten system nie obsługuje powiadomień na pulpicie.",
  "error.app.notificationSettingsMissing": "Ten system nie ma strony ustawień powiadomień.",
  "error.app.notReady": "{productName} nie jest gotowy.",
  "error.app.macSecureStorageUnavailable": "Bezpieczny magazyn macOS jest niedostępny.",
  "error.app.secretStorageUnavailable": "Systemowy magazyn sekretów jest niedostępny.",
  "error.app.remoteIdentityUnavailable": "Tożsamość zdalnego hosta jest niedostępna.",
  "error.app.iceServersMissing": "Remote Signal nie dostarczył jeszcze serwerów ICE.",
  "error.app.finishLocalTest": "Zakończ test lokalny przed przełączeniem ekranów.",
  "error.app.windowBlockedBySecuritySoftware":
    "Oprogramowanie zabezpieczające na tym komputerze prawdopodobnie zatrzymało okno {productName}. W oprogramowaniu zabezpieczającym, na przykład Kaspersky, dodaj {productName}.exe jako zaufaną aplikację. Następnie uruchom {productName} ponownie.",
  "error.app.fileWindowUnavailable":
    "{productName} nie może otworzyć okna plików, ponieważ ten pulpit Linux nie może wczytać jego obrazów. Zainstaluj lub napraw bubblewrap i zainstaluj portal pulpitu z wyborem plików, na przykład xdg-desktop-portal-gtk. Następnie uruchom {productName} ponownie.",
} as const satisfies PartialTranslation<typeof source>;
