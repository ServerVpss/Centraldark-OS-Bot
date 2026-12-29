import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/update";

export const messages = {
  "error.update.unsupported": "Güncellemeler, kurulu masaüstü sürümlerinde kullanılabilir.",
  "error.update.notReady": "Kurulmaya hazır bir güncelleme yok.",
  "error.update.restartFailed": "{productName}, güncellemeyi kurmak için yeniden başlatılamadı.",
  "error.update.downloadStalled": "Güncelleme indirmesi yanıt vermeyi bıraktı. Tekrar deneyin.",
  "error.update.downloadStopped":
    "Güncelleme indirmesi durdu. İnternet bağlantısını kontrol edin, ardından yeniden deneyin.",
  "error.update.installFailed": "Güncelleme kurulamadı. {productName}'tan çıkıp yeniden açın, sonra tekrar deneyin.",
  "error.update.notInstalled": "Son yeniden başlatma güncellemeyi yüklemedi. Tekrar denemek için yeniden başlatın.",
  "error.update.notInstalledAgain":
    "Güncelleme yine yüklenmedi. {productName}’u openbot.run/download adresinden indirip elle yükleyin.",
  "error.update.needsAdministrator":
    "macOS, {productName}'u değiştirmek için yönetici parolası istediğinden {productName} güncellemeyi kendisi yükleyemedi. Bu bilgisayarda Yeniden başlat'a tıklayın, ardından parolayı girin.",
  "error.update.downloadFailed": "Güncelleme indirilemedi. Yeniden deneyin.",
  "error.update.signatureNotConfirmed":
    "{productName} güncellemeyi doğrulayamadı. Tekrar deneyin. Bu hata sürerse {productName}'u openbot.run/download adresinden indirin.",
  "error.update.macSignatureRejected":
    "macOS güncellemenin imzasını doğrulayamadı. {productName}’u openbot.run/download adresinden indirip elle yükleyin.",
  "error.update.checkFailed": "Güncellemeler denetlenemedi. Tekrar deneyin.",
  "error.update.checkStalled": "Güncelleme denetimi yanıt vermeyi durdurdu. Tekrar deneyin.",
  "error.update.checkOffline": "Güncelleme hizmetine ulaşılamadı. İnternet bağlantınızı kontrol edip tekrar deneyin.",
  "error.update.checkUnavailable":
    "Güncelleme hizmeti yanıt vermedi. {productName} birkaç dakika içinde kendiliğinden yeniden dener.",
  "error.update.checkUnavailableLater":
    "Güncelleme hizmeti yanıt vermedi. {productName} yaklaşık bir saat içinde kendiliğinden yeniden dener.",
  "error.update.checkNoRelease":
    "Bu platform için yayımlanmış bir güncelleme bulunamadı. {productName} birkaç dakika içinde kendiliğinden yeniden dener.",
  "error.update.checkNoReleaseLater":
    "Bu platform için yayımlanmış bir güncelleme bulunamadı. {productName} yaklaşık bir saat içinde kendiliğinden yeniden dener.",
  "error.update.managedByNix": "Bu {productName} kopyasının güncellemelerini Nix yükler. Nix ile güncelleyin.",
  "error.update.managedByHost":
    "Bu Mac'teki güncellemeleri ana makine kurar. Güncelleme, ana makinenin bakımı çalışana kadar hazır bekler.",
  "error.update.siblingSession":
    "Bu uygulamadan başka bir {productName} oturumu hâlâ çalışıyor. Önce diğer tüm macOS kullanıcı hesaplarında {productName}'u durdurun, sonra güncellemeyi yeniden kurun.",
  "error.update.siblingSessionSameAccount":
    "Bu kullanıcı hesabında başka bir {productName} işlemi hâlâ çalışıyor. Bu işlemi kapatın, ardından güncellemeyi tekrar yükleyin.",
  "error.update.siblingCheckFailed": "Diğer {productName} oturumları doğrulanamadı. Kurmadan önce tekrar deneyin.",
  "error.update.readOnlyLocation":
    "{productName} bu konumdan güncelleme yükleyemez. {productName}'tan çıkın. Finder'da {productName}'u Uygulamalar klasörüne sürükleyin (zaten oradaysa dışarı sürükleyip geri koyun). Ardından {productName}'u açın ve güncellemeyi yeniden yükleyin.",
  "error.update.appImageMissing":
    "AppImage dosyası taşındığı, yeniden adlandırıldığı veya değiştirildiği için {productName} güncellemeyi yükleyemiyor. {productName}'tan çıkın, sonra AppImage dosyasını yeniden açın.",
  "error.update.appImageReadOnly":
    "{productName}, AppImage dosyasının bulunduğu klasöre güncelleme yükleyemiyor. {productName}'tan çıkın, AppImage dosyasını ana klasörünüzdeki bir klasöre taşıyın, sonra dosyayı açıp güncellemeyi yeniden yükleyin.",
  "error.update.remoteDisabled": "Bu bilgisayarda sunucu yöneticilerinin gönderdiği güncellemeler kapatılmış.",
  "error.update.restartStarted": "{productName}, güncellemeyi kurmak için zaten yeniden başlıyor.",
  "error.update.alreadyRestarting": "{productName} zaten yeniden başlıyor.",
} as const satisfies PartialTranslation<typeof source>;
