import type { PartialTranslation } from "../../message";
import type { messages as source } from "../en/messaging";

export const messages = {
  "messaging.help.invalid_token":
    "Slack artık bu çalışma alanında {productName}'u kabul etmiyor. Kaldırılmış olabilir. Çalışma alanını yeniden bağlayın.",
  "messaging.help.secret_storage_unavailable":
    "{productName} bu bilgisayardaki kayıtlı token'ları okuyamıyor. Çalışma alanının bağlantısını kesin, sonra yeniden bağlayın.",
  "messaging.help.relay_unavailable":
    "{productName} bu bilgisayarda Slack olaylarını alamıyor. Oturum açın, Sunucu ayarlarında bu bilgisayara bir ad verin ve {productName}'u açık tutun.",
  "messaging.help.not_linked": "Bu çalışma alanı bu sunucuya bağlı değil. Bağlamak için Yeniden bağlan'ı seçin.",
  "messaging.discordHelp.invalid_token":
    "Discord artık bu Discord sunucusunda {productName}'u kabul etmiyor. Kaldırılmış olabilir. Discord sunucusunu tekrar bağlayın.",
  "messaging.discordHelp.secret_storage_unavailable":
    "{productName} bu bilgisayardaki kayıtlı belirteçleri okuyamıyor. Discord sunucusu bağlantısını kesin, ardından tekrar bağlayın.",
  "messaging.discordHelp.relay_unavailable":
    "{productName} bu bilgisayarda Discord etkinliklerini alamıyor. Oturum açın, Sunucu ayarlarından bu bilgisayara bir ad verin ve {productName}'u açık tutun.",
  "messaging.discordHelp.not_linked":
    "Bu Discord sunucusu bu {productName} sunucusuna bağlı değil. Bağlamak için Yeniden bağlan'ı seçin.",
} as const satisfies PartialTranslation<typeof source>;
