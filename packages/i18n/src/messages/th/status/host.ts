import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "ลงทะเบียน {productName} นี้สำหรับการเข้าถึงผ่าน WebRTC แล้ว",
  "status.host.keyRotated": "คีย์เซิร์ฟเวอร์เปลี่ยนแล้ว อุปกรณ์ที่จับคู่ไว้ยังคงจับคู่อยู่",
  "status.host.identityUpdated": "อัปเดตข้อมูลประจำตัวของเซิร์ฟเวอร์แล้ว",
  "status.host.starting": "กำลังเริ่มโฮสต์ WebRTC…",
  "status.host.ready": "{productName} นี้พร้อมรับการเชื่อมต่อ WebRTC แล้ว",
  "status.host.readyEmailSubject": "เซิร์ฟเวอร์ {productName} ของคุณพร้อมแล้ว",
  "status.host.readyEmailTitle": "เซิร์ฟเวอร์ของคุณพร้อมแล้ว",
  "status.host.readyEmailInstructions": "ลงชื่อเข้าใช้ {productName} ด้วยอีเมลนี้ จากนั้นเลือก {name} จากรายการเซิร์ฟเวอร์ของคุณ",
  "status.host.readyEmailOpen": "ไปที่ {productName}",
  "status.host.readyEmailHelp": "หากต้องการความช่วยเหลือ โปรดตอบกลับอีเมลนี้",
  "status.host.readyEmailFooter": "คุณได้รับอีเมลนี้เนื่องจากคุณสั่งซื้อเซิร์ฟเวอร์แบบกำหนดเอง",
  "status.host.computerLinkEmailSubject": "ตั้งค่า {productName} บนคอมพิวเตอร์ของคุณ",
  "status.host.computerLinkEmailIntro": "เปิดอีเมลนี้บนคอมพิวเตอร์ของคุณ โทรศัพท์ของคุณกำลังรออยู่",
  "status.host.computerLinkEmailStepInstall": "ดาวน์โหลดและติดตั้ง {productName}",
  "status.host.computerLinkEmailStepSignIn": "ลงชื่อเข้าใช้ด้วยที่อยู่อีเมลนี้",
  "status.host.computerLinkEmailStepPhone": "กลับไปที่โทรศัพท์ของคุณ โทรศัพท์จะเชื่อมต่อเอง",
  "status.host.computerLinkEmailDownload": "ดาวน์โหลด {productName}",
  "status.host.computerLinkEmailFooter": "คุณได้รับอีเมลนี้เพราะคุณขอไว้ในแอป {productName} บนโทรศัพท์ของคุณ",
  "status.host.signalLost": "ขณะนี้อุปกรณ์อื่นเข้าถึง {productName} นี้ไม่ได้ ระบบกำลังเชื่อมต่ออีกครั้ง",
  "status.host.stopping": "กำลังทำให้ {productName} นี้เป็นแบบส่วนตัว…",
  "status.host.private": "{productName} นี้เป็นแบบส่วนตัว",
  "status.host.removed": "{productName} นี้ถูกนำออกจากบัญชีของคุณแล้ว เผยแพร่อีกครั้งเพื่อแชร์",
} as const satisfies PartialTranslation<typeof source>;
