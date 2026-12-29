import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "{productName} ini telah didaftarkan untuk akses WebRTC.",
  "status.host.keyRotated": "Kunci server berubah. Perangkat tidak perlu dipasangkan ulang.",
  "status.host.identityUpdated": "Identitas server diperbarui.",
  "status.host.starting": "Memulai host WebRTC…",
  "status.host.ready": "{productName} ini siap menerima koneksi WebRTC.",
  "status.host.readyEmailSubject": "Server {productName} Anda siap",
  "status.host.readyEmailTitle": "Server Anda siap",
  "status.host.readyEmailInstructions":
    "Masuk ke {productName} dengan alamat email ini. Lalu pilih {name} dari daftar server Anda.",
  "status.host.readyEmailOpen": "Buka {productName}",
  "status.host.readyEmailHelp": "Perlu bantuan? Balas email ini.",
  "status.host.readyEmailFooter": "Anda menerima email ini karena memesan server khusus.",
  "status.host.computerLinkEmailSubject": "Siapkan {productName} di komputer Anda",
  "status.host.computerLinkEmailIntro": "Buka email ini di komputer Anda. Ponsel Anda menunggunya.",
  "status.host.computerLinkEmailStepInstall": "Unduh dan instal {productName}.",
  "status.host.computerLinkEmailStepSignIn": "Masuk dengan alamat email ini.",
  "status.host.computerLinkEmailStepPhone": "Kembali ke ponsel Anda. Ponsel terhubung sendiri.",
  "status.host.computerLinkEmailDownload": "Unduh {productName}",
  "status.host.computerLinkEmailFooter":
    "Anda menerima email ini karena Anda memintanya di aplikasi {productName} di ponsel Anda.",
  "status.host.signalLost": "Perangkat lain belum dapat menjangkau {productName} ini. {productName} sedang menghubungkan kembali.",
  "status.host.stopping": "Menjadikan {productName} ini pribadi…",
  "status.host.private": "{productName} ini bersifat pribadi.",
  "status.host.removed": "{productName} ini telah dihapus dari akun Anda. Publikasikan lagi untuk membagikannya.",
} as const satisfies PartialTranslation<typeof source>;
