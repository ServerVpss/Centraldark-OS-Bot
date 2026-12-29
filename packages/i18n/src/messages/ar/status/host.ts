import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "تم تسجيل {productName} هذا للوصول عبر WebRTC.",
  "status.host.keyRotated": "تغيّر مفتاح الخادم. تبقى الأجهزة المقترنة مقترنة.",
  "status.host.identityUpdated": "تم تحديث هوية الخادم.",
  "status.host.starting": "جارٍ تشغيل مضيف WebRTC…",
  "status.host.ready": "{productName} هذا جاهز لاتصالات WebRTC.",
  "status.host.readyEmailSubject": "خادم {productName} الخاص بك جاهز",
  "status.host.readyEmailTitle": "خادمك جاهز",
  "status.host.readyEmailInstructions":
    "سجّل الدخول إلى {productName} باستخدام عنوان البريد الإلكتروني هذا. ثم اختر {name} من قائمة خوادمك.",
  "status.host.readyEmailOpen": "الانتقال إلى {productName}",
  "status.host.readyEmailHelp": "هل تحتاج إلى مساعدة؟ ردّ على هذه الرسالة.",
  "status.host.readyEmailFooter": "تلقيت هذه الرسالة لأنك طلبت خادمًا مخصصًا.",
  "status.host.computerLinkEmailSubject": "جهّز {productName} على حاسوبك",
  "status.host.computerLinkEmailIntro": "افتح هذه الرسالة على حاسوبك. هاتفك في انتظاره.",
  "status.host.computerLinkEmailStepInstall": "نزّل {productName} وثبّته.",
  "status.host.computerLinkEmailStepSignIn": "سجّل الدخول بعنوان البريد الإلكتروني هذا.",
  "status.host.computerLinkEmailStepPhone": "عُد إلى هاتفك. سيتصل تلقائيًا.",
  "status.host.computerLinkEmailDownload": "تنزيل {productName}",
  "status.host.computerLinkEmailFooter": "تلقيت هذه الرسالة لأنك طلبتها في تطبيق {productName} على هاتفك.",
  "status.host.signalLost": "لا يمكن للأجهزة الأخرى الوصول إلى {productName} هذا الآن. سيتصل مرة أخرى.",
  "status.host.stopping": "جارٍ جعل {productName} هذا خاصًا…",
  "status.host.private": "{productName} هذا خاص.",
  "status.host.removed": "أُزيل {productName} هذا من حسابك. انشره مرة أخرى لمشاركته.",
} as const satisfies PartialTranslation<typeof source>;
