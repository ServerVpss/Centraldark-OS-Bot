import type { PartialTranslation } from "../../message";
import type { messages as source } from "../en/startup";

export const messages = {
  "startup.failedTitle": "Не удалось запустить {productName}",
  "startup.failedBody":
    "{message}\n\nВаши локальные данные не сброшены и не перезаписаны. Шаги восстановления описаны в руководстве по устранению неполадок.",
  "startup.damagedDataBody":
    "Данные {productName} на этом компьютере повреждены, и {productName} не может их открыть. Ваши локальные данные не были сброшены или перезаписаны.\n\nНе удаляйте папку данных {productName}. Сделайте её копию, прежде чем пробовать снова. Если {productName} не откроется после нескольких попыток, он покажет окно восстановления. Там можно экспортировать диагностику и отправить файл вместе с отчётом.",
  "startup.archiveChangedTitle": "Файлы {productName} изменены",
  "startup.archiveChangedBody":
    "Другая программа изменила файл {productName} app.asar. Сейчас {productName} работает, но после выхода он больше не запустится.\n\nЧтобы исправить это, установите {productName} заново. Ваши локальные данные сохранятся.",
  "startup.archiveChangedDownload": "Скачать {productName}",
  "startup.filesDamagedBody":
    "Некоторые файлы {productName} повреждены или отсутствуют.\n\nЧтобы исправить это, установите {productName} заново. Ваши локальные данные сохранятся.",
  "startup.newerDataUpdatingTitle": "Обновление {productName}",
  "startup.newerDataUpdatingBody":
    "Более новая версия {productName} сохранила ваши данные. {productName} устанавливает последнюю версию и затем откроется снова.\n\nВаши локальные данные не были сброшены или перезаписаны.",
  "startup.newerDataTitle": "Установите последнюю версию {productName}",
  "startup.newerDataBody":
    "Более новая версия {productName} сохранила ваши данные, и эта версия ({version}) не может их открыть. Установите последнюю версию, чтобы открыть данные.\n\nВаши локальные данные не были сброшены или перезаписаны.",
  "startup.newerDataDownload": "Скачать {productName}",
  "startup.newerDataGuide": "Открыть руководство",
  "startup.newerDataQuit": "Выйти",
  "startup.newerDataLoopTitle": "Последняя версия {productName} не открылась",
  "startup.newerDataLoopBody":
    "Более новая версия {productName} сохранила ваши данные, и эта версия ({version}) не может их открыть. {productName} {loopVersion} несколько раз подряд останавливался до открытия, поэтому он не будет установлен снова.\n\nУстановите версию новее {loopVersion}, когда она появится. Чтобы получить помощь, откройте руководство.\n\nВаши локальные данные не были сброшены или перезаписаны.",
  "startup.newerDataReleases": "Показать версии",
  "startup.windowBlockedTitle": "{productName} не смог открыть окно",
  "startup.windowBlockedBody":
    "Вероятно, защитная программа на этом компьютере остановила окно {productName}. Установите последнюю версию {productName} и запустите его снова. Если {productName} всё ещё не открывается, добавьте {productName}.exe в доверенные программы в защитной программе. У интеллектуального управления приложениями в «Безопасности Windows» нет такой настройки.\n\nВаши локальные данные не были сброшены или перезаписаны.",
  "startup.windowBlockedUpdatingBody":
    "Вероятно, защитная программа на этом компьютере остановила окно {productName}. {productName} устанавливает последнюю версию и затем откроется снова.\n\nВаши локальные данные не были сброшены или перезаписаны.",
  "startup.recoveryWindowTitle": "Восстановление {productName}",
  "startup.recoveryTitle": "{productName} не открылся",
  "startup.recoveryBody": {
    one: "{productName} {version} остановился до открытия {count} раз подряд. Ваши локальные данные не сброшены и не перезаписаны.",
    few: "{productName} {version} остановился до открытия {count} раза подряд. Ваши локальные данные не сброшены и не перезаписаны.",
    many: "{productName} {version} остановился до открытия {count} раз подряд. Ваши локальные данные не сброшены и не перезаписаны.",
    other:
      "{productName} {version} остановился до открытия {count} раза подряд. Ваши локальные данные не сброшены и не перезаписаны.",
  },
  "startup.recoveryHint":
    "Попробуйте снова или установите последнюю версию, которая открывалась. Чтобы получить помощь, экспортируйте диагностику и отправьте файл вместе с отчётом.",
  "startup.recoveryHintLatest":
    "{productName} не нашёл более раннюю версию, которая может открыть ваши данные. Попробуйте снова или установите последнюю версию. Чтобы получить помощь, экспортируйте диагностику и отправьте файл вместе с отчётом.",
  "startup.recoveryHintDamagedData":
    "Данные {productName} на этом компьютере повреждены. Другая версия {productName} тоже не сможет их открыть. Не удаляйте папку данных: откройте её и сделайте копию. Затем экспортируйте диагностику и отправьте файл вместе с отчётом.",
  "startup.recoveryRetry": "Повторить",
  "startup.recoveryPreviousVersion": "Скачать прошлую версию",
  "startup.recoveryLatestVersion": "Скачать последнюю версию",
  "startup.recoveryExportDiagnostics": "Экспорт диагностики",
  "startup.recoveryOpenDataFolder": "Открыть папку данных",
  "startup.recoveryQuit": "Выйти",
  "startup.recoveryDiagnosticsSaved": "Файл диагностики сохранён.",
  "startup.recoveryActionFailed": "{productName} не удалось выполнить это действие.",
  "startup.databaseCheckTitle": "Проверка базы данных",
  "startup.databaseCheckBody":
    "{productName} проверяет ваши данные перед запуском. Для большой базы данных это может занять несколько минут.",
} as const satisfies PartialTranslation<typeof source>;
