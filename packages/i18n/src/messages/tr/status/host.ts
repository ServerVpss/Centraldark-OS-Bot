import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "Bu {productName}, WebRTC üzerinden erişim için kaydedildi.",
  "status.host.keyRotated": "Sunucu anahtarı değiştirildi. Eşlenmiş cihazlar eşli kalır.",
  "status.host.identityUpdated": "Sunucunun kimliği yenilendi.",
  "status.host.starting": "WebRTC ana makinesi açılıyor…",
  "status.host.ready": "Bu {productName}, WebRTC bağlantılarını kabul etmeye hazır.",
  "status.host.readyEmailSubject": "{productName} sunucunuz hazır",
  "status.host.readyEmailTitle": "Sunucunuz hazır",
  "status.host.readyEmailInstructions":
    "Bu e-posta adresiyle {productName}’a giriş yapın. Ardından sunucu listenizden {name} adlı sunucuyu seçin.",
  "status.host.readyEmailOpen": "{productName}’a git",
  "status.host.readyEmailHelp": "Yardıma mı ihtiyacınız var? Bu e-postayı yanıtlayın.",
  "status.host.readyEmailFooter": "Özel bir sunucu sipariş ettiğiniz için bu e-postayı aldınız.",
  "status.host.computerLinkEmailSubject": "{productName}'u bilgisayarınızda kurun",
  "status.host.computerLinkEmailIntro": "Bu e-postayı bilgisayarınızda açın. Telefonunuz onu bekliyor.",
  "status.host.computerLinkEmailStepInstall": "{productName}'u indirip yükleyin.",
  "status.host.computerLinkEmailStepSignIn": "Bu e-posta adresiyle oturum açın.",
  "status.host.computerLinkEmailStepPhone": "Telefonunuza dönün. Kendiliğinden bağlanır.",
  "status.host.computerLinkEmailDownload": "{productName}'u indir",
  "status.host.computerLinkEmailFooter":
    "Bu e-postayı, telefonunuzdaki {productName} uygulamasında istediğiniz için aldınız.",
  "status.host.signalLost": "Diğer cihazlar şu anda bu {productName}'a ulaşamıyor. Yeniden bağlanıyor.",
  "status.host.stopping": "Bu {productName} özel yapılıyor…",
  "status.host.private": "Bu {productName} özel.",
  "status.host.removed": "Bu {productName} hesabınızdan kaldırıldı. Paylaşmak için yeniden yayımlayın.",
} as const satisfies PartialTranslation<typeof source>;
