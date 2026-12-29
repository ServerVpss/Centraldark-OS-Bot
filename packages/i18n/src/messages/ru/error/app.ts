import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/app";

export const messages = {
  "error.app.externalLinkProtocol": "Во внешнем браузере открываются только ссылки HTTP(S).",
  "error.app.notificationsUnsupported": "Уведомления на рабочем столе в этой системе не поддерживаются.",
  "error.app.notificationSettingsMissing": "В этой системе нет страницы с настройками уведомлений.",
  "error.app.notReady": "{productName} ещё не готов.",
  "error.app.macSecureStorageUnavailable": "Безопасное хранилище macOS недоступно.",
  "error.app.secretStorageUnavailable": "Хранилище секретов системы недоступно.",
  "error.app.remoteIdentityUnavailable": "Удостоверение удалённого хоста недоступно.",
  "error.app.iceServersMissing": "Удалённый Signal пока не передал серверы ICE.",
  "error.app.finishLocalTest": "Завершите локальную проверку, прежде чем переключать дисплеи.",
  "error.app.windowBlockedBySecuritySoftware":
    "Вероятно, защитная программа на этом компьютере остановила окно {productName}. Добавьте {productName}.exe в доверенные программы в защитной программе, например в Kaspersky. Затем снова запустите {productName}.",
  "error.app.fileWindowUnavailable":
    "{productName} не может открыть окно файлов, потому что этот рабочий стол Linux не может загрузить для него изображения. Установите или исправьте bubblewrap и установите портал рабочего стола с выбором файлов, например xdg-desktop-portal-gtk. Затем перезапустите {productName}.",
} as const satisfies PartialTranslation<typeof source>;
