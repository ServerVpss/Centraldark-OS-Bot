import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/update";

export const messages = {
  "error.update.unsupported": "อัปเดตใช้ได้ในแอปเดสก์ท็อปที่ติดตั้งแล้ว",
  "error.update.notReady": "อัปเดตยังไม่พร้อมติดตั้ง",
  "error.update.restartFailed": "{productName} ไม่สามารถรีสตาร์ตเพื่อติดตั้งอัปเดตได้",
  "error.update.downloadStalled": "การดาวน์โหลดอัปเดตหยุดตอบสนอง ลองอีกครั้ง",
  "error.update.downloadStopped": "การดาวน์โหลดอัปเดตหยุดลง ตรวจสอบการเชื่อมต่ออินเทอร์เน็ต แล้วลองอีกครั้ง",
  "error.update.installFailed": "ติดตั้งอัปเดตไม่สำเร็จ ปิดแล้วเปิด {productName} ใหม่ แล้วลองอีกครั้ง",
  "error.update.notInstalled": "การรีสตาร์ตครั้งล่าสุดไม่ได้ติดตั้งอัปเดต รีสตาร์ตเพื่อลองอีกครั้ง",
  "error.update.notInstalledAgain": "อัปเดตไม่ได้ติดตั้งอีกครั้ง ดาวน์โหลด {productName} จาก openbot.run/download แล้วติดตั้งด้วยตนเอง",
  "error.update.needsAdministrator":
    "{productName} ติดตั้งอัปเดตเองไม่ได้ เพราะ macOS ขอรหัสผ่านผู้ดูแลระบบเพื่อแทนที่ {productName} คลิก รีสตาร์ต บนคอมพิวเตอร์เครื่องนี้ แล้วใส่รหัสผ่าน",
  "error.update.downloadFailed": "ดาวน์โหลดอัปเดตไม่สำเร็จ ลองอีกครั้ง",
  "error.update.signatureNotConfirmed":
    "{productName} ไม่สามารถยืนยันอัปเดตได้ ลองอีกครั้ง หากยังเกิดข้อผิดพลาดนี้ ให้ดาวน์โหลด {productName} จาก openbot.run/download",
  "error.update.macSignatureRejected":
    "macOS ตรวจสอบลายเซ็นของการอัปเดตไม่ได้ ดาวน์โหลด {productName} จาก openbot.run/download แล้วติดตั้งด้วยตนเอง",
  "error.update.checkFailed": "ตรวจหาอัปเดตไม่สำเร็จ ลองอีกครั้ง",
  "error.update.checkStalled": "การตรวจหาอัปเดตหยุดตอบสนอง ลองอีกครั้ง",
  "error.update.checkOffline": "ไม่สามารถเชื่อมต่อบริการอัปเดตได้ ตรวจสอบการเชื่อมต่ออินเทอร์เน็ต แล้วลองอีกครั้ง",
  "error.update.checkUnavailable": "บริการอัปเดตไม่ตอบกลับ {productName} จะลองอีกครั้งเองในอีกไม่กี่นาที",
  "error.update.checkUnavailableLater": "บริการอัปเดตไม่ตอบกลับ {productName} จะลองอีกครั้งเองในอีกประมาณหนึ่งชั่วโมง",
  "error.update.checkNoRelease": "ไม่พบอัปเดตที่เผยแพร่สำหรับแพลตฟอร์มนี้ {productName} จะลองอีกครั้งเองในอีกไม่กี่นาที",
  "error.update.checkNoReleaseLater": "ไม่พบอัปเดตที่เผยแพร่สำหรับแพลตฟอร์มนี้ {productName} จะลองอีกครั้งเองในอีกประมาณหนึ่งชั่วโมง",
  "error.update.managedByNix": "Nix เป็นผู้ติดตั้งอัปเดตสำหรับ {productName} ชุดนี้ อัปเดตด้วย Nix",
  "error.update.managedByHost": "โฮสต์เป็นผู้ติดตั้งอัปเดตบน Mac เครื่องนี้ อัปเดตจะพร้อมอยู่จนกว่าการบำรุงรักษาของโฮสต์จะทำงาน",
  "error.update.siblingSession":
    "ยังมีเซสชัน {productName} อื่นทำงานอยู่จากแอปพลิเคชันนี้ หยุด {productName} ในบัญชีผู้ใช้ macOS อื่นทั้งหมดก่อน แล้วติดตั้งอัปเดตอีกครั้ง",
  "error.update.siblingSessionSameAccount": "ยังมีโปรเซส {productName} อื่นทำงานอยู่ในบัญชีผู้ใช้นี้ ปิดโปรเซสนั้น แล้วติดตั้งอัปเดตอีกครั้ง",
  "error.update.siblingCheckFailed": "ไม่สามารถตรวจสอบเซสชัน {productName} อื่นได้ ลองอีกครั้งก่อนติดตั้ง",
  "error.update.readOnlyLocation":
    "{productName} ไม่สามารถติดตั้งอัปเดตจากตำแหน่งนี้ได้ ปิด {productName} ใน Finder ให้ลาก {productName} ไปไว้ในโฟลเดอร์ Applications (หากอยู่ในนั้นแล้ว ให้ลากออกแล้วลากกลับเข้าไป) จากนั้นเปิด {productName} แล้วติดตั้งอัปเดตอีกครั้ง",
  "error.update.appImageMissing":
    "{productName} ไม่สามารถติดตั้งอัปเดตได้เพราะไฟล์ AppImage ถูกย้าย เปลี่ยนชื่อ หรือแทนที่ ปิด {productName} แล้วเปิดไฟล์ AppImage อีกครั้ง",
  "error.update.appImageReadOnly":
    "{productName} ไม่สามารถติดตั้งอัปเดตในโฟลเดอร์ของไฟล์ AppImage ได้ ปิด {productName} ย้ายไฟล์ AppImage ไปไว้ในโฟลเดอร์ภายในโฟลเดอร์หลักของคุณ แล้วเปิดไฟล์และติดตั้งอัปเดตอีกครั้ง",
  "error.update.remoteDisabled": "อัปเดตจากผู้ดูแลเซิร์ฟเวอร์ถูกปิดอยู่บนคอมพิวเตอร์เครื่องนี้",
  "error.update.restartStarted": "{productName} กำลังรีสตาร์ตเพื่อติดตั้งอัปเดตอยู่แล้ว",
  "error.update.alreadyRestarting": "{productName} กำลังรีสตาร์ตอยู่แล้ว",
} as const satisfies PartialTranslation<typeof source>;
