import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/storage";

export const messages = {
  "error.storage.unsupported": "Хранилище на этом сервере не поддерживается.",
  "error.storage.agentMissing": "Агент не существует.",
  "error.storage.unreadableFile": "{productName} не может прочитать {path}. Файл повреждён.",
  "error.storage.studioToolsInUse":
    "App Studio сейчас использует свои инструменты. Попробуйте снова, когда он закончит.",
} as const satisfies PartialTranslation<typeof source>;
