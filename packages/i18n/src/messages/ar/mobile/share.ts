import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/mobile/share";

export const messages = {
  "mobile.share.signInTitle": "سجّل الدخول للمشاركة",
  "mobile.share.signInDescription":
    "امسح رمز QR في {productName} على حاسوبك. بعدها يمكنك اختيار الوكيل أو القناة التي تتلقى ما شاركته.",
  "mobile.share.reading": "جارٍ قراءة ما شاركته…",
  "mobile.share.readFailedTitle": "تعذّرت قراءة المحتوى المشارَك",
  "mobile.share.readFailed": "تعذّر على {productName} قراءة ما شاركته. شاركه مرة أخرى.",
  "mobile.share.content": "للمشاركة",
  "mobile.share.footer": "تُفتح الدردشة وهذا المحتوى في حقل الرسالة. لا يُرسل شيء حتى ترسله أنت.",
  "mobile.share.sendFooter": "يرسل {productName} هذا، ثم يفتح الدردشة.",
  "mobile.share.lastUsed": "آخر استخدام",
  "mobile.share.noAgents": "لا وكلاء ولا قنوات",
  "mobile.share.chooseAgent": "اختر دردشة",
  "mobile.share.action": "مشاركة مع {name}",
  "mobile.share.extension.send": "إرسال",
  "mobile.share.extension.footer": "يرسل {productName} هذا الآن. لا يُفتح التطبيق.",
  "mobile.share.extension.message": "أضف رسالة",
  "mobile.share.extension.sending": "جارٍ الإرسال إلى {name}…",
  "mobile.share.extension.sent": "أُرسل إلى {name}",
  "mobile.share.extension.failed": "تعذّر على {productName} إرسال هذا. افتح التطبيق لإرساله من هناك.",
  "mobile.share.extension.unconfirmed": "لم يؤكد الخادم الرسالة. تحقّق من الدردشة قبل أن ترسلها مرة أخرى.",
  "mobile.share.extension.openApp": "فتح {productName}",
} as const satisfies PartialTranslation<typeof source>;
