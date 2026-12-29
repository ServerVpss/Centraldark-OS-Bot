import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/attachment";

export const messages = {
  "error.attachment.notFound": "Такого вложения нет.",
  "error.attachment.fileTooLarge": "Файл превышает лимит в 100 МБ.",
  "error.attachment.namedFileTooLarge": "{name} превышает лимит 100 МБ.",
  "error.attachment.emptyFile":
    "Файл {name} пуст, или {productName} не может его прочитать. Сохраните файл заново, затем прикрепите его снова.",
  "error.attachment.totalTooLarge": "Вложения превышают общий лимит в 250 МБ.",
  "error.attachment.unavailable": "Этого файла больше нет.",
  "error.attachment.noApp":
    "Ни одно приложение на этом компьютере не открыло этот файл. Скачайте его, а затем откройте в файловом менеджере.",
  "error.attachment.downloadsUnavailable":
    "{productName} не может найти или создать папку «Загрузки». Проверьте папку и повторите попытку.",
  "error.attachment.tooMany": "Выберите не больше файлов: {limit}.",
  "error.attachment.hiddenFiles":
    "Другие файлы в этом сообщении ({total}): {names}. Обновите {productName}, чтобы их увидеть.",
  "error.attachment.mediaUnsupported":
    "Вложения MP3 и MOV на этом сервере не поддерживаются. Обновите {productName} на хосте и повторите.",
  "error.attachment.emlUnsupported":
    "Вложения EML на этом сервере не поддерживаются. Обновите {productName} на хосте и повторите.",
  "error.attachment.zipUnsupported":
    "Этот сервер не поддерживает вложения ZIP. Обновите {productName} на хосте и повторите попытку.",
  "error.attachment.mp4Unsupported":
    "Этот сервер не поддерживает вложения MP4. Обновите {productName} на хосте и повторите попытку.",
  "error.attachment.svgUnsupported":
    "Этот сервер не поддерживает вложения SVG. Обновите {productName} на хосте и повторите попытку.",
  "error.attachment.previewTooLarge": "Файл превышает лимит в 100 МБ.",
} as const satisfies PartialTranslation<typeof source>;
