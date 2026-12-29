import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/update";

export const messages = {
  "error.update.unsupported": "Обновления доступны в установленных версиях для компьютера.",
  "error.update.notReady": "Обновление ещё не готово к установке.",
  "error.update.restartFailed": "{productName} не удалось перезапуститься для установки обновления.",
  "error.update.downloadStalled": "Скачивание обновления перестало отвечать. Повторите попытку.",
  "error.update.downloadStopped":
    "Загрузка обновления остановилась. Проверьте подключение к интернету и повторите попытку.",
  "error.update.installFailed":
    "Обновление установить не удалось. Выйдите из {productName}, откройте его снова и попробуйте ещё раз.",
  "error.update.notInstalled": "Последний перезапуск не установил обновление. Перезапустите, чтобы повторить попытку.",
  "error.update.notInstalledAgain":
    "Обновление снова не установилось. Скачайте {productName} с сайта openbot.run/download и установите его вручную.",
  "error.update.needsAdministrator":
    "{productName} не смог сам установить обновление, потому что macOS запрашивает пароль администратора для замены {productName}. Нажмите «Перезапустить» на этом компьютере, затем введите пароль.",
  "error.update.downloadFailed": "Не удалось скачать обновление. Повторите попытку.",
  "error.update.signatureNotConfirmed":
    "{productName} не удалось проверить обновление. Повторите попытку. Если ошибка повторяется, скачайте {productName} на openbot.run/download.",
  "error.update.macSignatureRejected":
    "macOS не удалось проверить подпись обновления. Скачайте {productName} с сайта openbot.run/download и установите его вручную.",
  "error.update.checkFailed": "Не удалось проверить наличие обновлений. Повторите попытку.",
  "error.update.checkStalled": "Проверка обновлений зависла. Попробуйте ещё раз.",
  "error.update.checkOffline":
    "Не удалось подключиться к службе обновлений. Проверьте подключение к интернету и повторите попытку.",
  "error.update.checkUnavailable": "Сервис обновлений не ответил. Через несколько минут {productName} попробует снова сам.",
  "error.update.checkUnavailableLater": "Сервис обновлений не ответил. Примерно через час {productName} попробует снова сам.",
  "error.update.checkNoRelease":
    "Опубликованных обновлений для этой платформы не найдено. Через несколько минут {productName} попробует снова сам.",
  "error.update.checkNoReleaseLater":
    "Опубликованных обновлений для этой платформы не найдено. Примерно через час {productName} попробует снова сам.",
  "error.update.managedByNix": "Обновления этой копии {productName} устанавливает Nix. Обновите её через Nix.",
  "error.update.managedByHost":
    "Обновления на этом Mac устанавливает хост. Обновление остаётся готовым до запуска обслуживания хоста.",
  "error.update.siblingSession":
    "Из этого приложения всё ещё работает другой сеанс {productName}. Сначала закройте {productName} во всех других учётных записях пользователей macOS, затем установите обновление снова.",
  "error.update.siblingSessionSameAccount":
    "В этой учётной записи пользователя всё ещё работает другой процесс {productName}. Закройте его и установите обновление снова.",
  "error.update.siblingCheckFailed": "Не удалось проверить другие сеансы {productName}. Повторите попытку перед установкой.",
  "error.update.readOnlyLocation":
    "{productName} не может устанавливать обновления из этого места. Закройте {productName}. В Finder перетащите {productName} в папку «Программы» (если он уже там, перетащите его наружу и обратно). Затем откройте {productName} и установите обновление снова.",
  "error.update.appImageMissing":
    "{productName} не может установить обновление, потому что его файл AppImage был перемещён, переименован или заменён. Закройте {productName}, затем снова откройте файл AppImage.",
  "error.update.appImageReadOnly":
    "{productName} не может устанавливать обновления в папку своего файла AppImage. Закройте {productName}, переместите файл AppImage в папку внутри домашней папки, затем откройте его и снова установите обновление.",
  "error.update.remoteDisabled": "На этом компьютере обновления по команде администраторов сервера отключены.",
  "error.update.restartStarted": "{productName} уже перезапускается, чтобы установить обновление.",
  "error.update.alreadyRestarting": "{productName} уже в процессе перезапуска.",
} as const satisfies PartialTranslation<typeof source>;
