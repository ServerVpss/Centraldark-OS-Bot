import type { PartialTranslation } from "../../message";
import type { messages as source } from "../en/window";

export const messages = {
  "window.localHostTitle": "{productName} โฮสต์ในเครื่อง",
  "window.localClientTitle": "{productName} ไคลเอนต์ในเครื่อง",
  "window.computerUsePermissionTitle": "เปิดควบคุมคอมพิวเตอร์",
  "window.rendererStoppedTitle": "{productName} หยุดทำงาน",
  "window.rendererStoppedBody": "หน้าต่างหยุดทำงานหลายครั้ง แชทของคุณบันทึกไว้แล้ว และเอเจนต์ยังคงทำงานต่อ",
  "window.rendererStoppedReload": "โหลดใหม่",
} as const satisfies PartialTranslation<typeof source>;
