import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/app";

export const messages = {
  "error.app.externalLinkProtocol": "Yalnızca HTTP(S) bağlantıları harici tarayıcıda açılabilir.",
  "error.app.notificationsUnsupported": "Masaüstü bildirimleri bu sistemde desteklenmiyor.",
  "error.app.notificationSettingsMissing": "Bu sistemde bildirim ayarları sayfası yok.",
  "error.app.notReady": "{productName} henüz hazır değil.",
  "error.app.macSecureStorageUnavailable": "macOS güvenli depolaması mevcut değil.",
  "error.app.secretStorageUnavailable": "Sistem sır depolaması kullanılamıyor.",
  "error.app.remoteIdentityUnavailable": "Uzak ana makinenin kimlik bilgisine ulaşılamıyor.",
  "error.app.iceServersMissing": "Uzak Signal ICE sunucularını henüz vermedi.",
  "error.app.finishLocalTest": "Ekran değiştirmeden önce yerel testi tamamlayın.",
  "error.app.windowBlockedBySecuritySoftware":
    "Bu bilgisayardaki güvenlik yazılımı muhtemelen {productName} penceresini durdurdu. Güvenlik yazılımınızda, örneğin Kaspersky'de, {productName}.exe dosyasını güvenilir uygulama olarak ekleyin. Ardından {productName}'u yeniden başlatın.",
  "error.app.fileWindowUnavailable":
    "Bu Linux masaüstü dosya penceresinin resimlerini yükleyemediği için {productName} dosya penceresi açamıyor. bubblewrap paketini yükleyin veya onarın ve dosya seçicisi olan bir masaüstü portalı yükleyin, örneğin xdg-desktop-portal-gtk. Ardından {productName}'u yeniden başlatın.",
} as const satisfies PartialTranslation<typeof source>;
