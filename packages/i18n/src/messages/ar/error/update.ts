import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/update";

export const messages = {
  "error.update.unsupported": "التحديثات متاحة في إصدارات سطح المكتب المثبّتة.",
  "error.update.notReady": "لا يوجد تحديث جاهز للتثبيت.",
  "error.update.restartFailed": "تعذّر على {productName} إعادة التشغيل لتثبيت التحديث.",
  "error.update.downloadStalled": "توقف تنزيل التحديث عن الاستجابة. حاول مرة أخرى.",
  "error.update.downloadStopped": "توقف تنزيل التحديث. تحقق من الاتصال بالإنترنت، ثم حاول مرة أخرى.",
  "error.update.installFailed": "تعذّر تثبيت التحديث. أغلق {productName} وأعد فتحه، ثم حاول مرة أخرى.",
  "error.update.notInstalled": "لم تُثبِّت إعادة التشغيل الأخيرة التحديث. أعد التشغيل للمحاولة مرة أخرى.",
  "error.update.notInstalledAgain": "لم يُثبَّت التحديث مرة أخرى. نزّل {productName} من openbot.run/download وثبّته يدويًا.",
  "error.update.needsAdministrator":
    "لم يتمكن {productName} من تثبيت التحديث بنفسه، لأن macOS يطلب كلمة مرور المسؤول لاستبدال {productName}. انقر على «إعادة التشغيل» على هذا الكمبيوتر، ثم أدخل كلمة المرور.",
  "error.update.downloadFailed": "تعذّر تنزيل التحديث. حاول مرة أخرى.",
  "error.update.signatureNotConfirmed":
    "تعذّر على {productName} التحقق من التحديث. حاول مرة أخرى. إذا استمر هذا الخطأ، نزّل {productName} من openbot.run/download.",
  "error.update.macSignatureRejected":
    "تعذّر على macOS التحقق من توقيع التحديث. نزّل {productName} من openbot.run/download وثبّته يدويًا.",
  "error.update.checkFailed": "تعذّر التحقق من وجود تحديثات. حاول مرة أخرى.",
  "error.update.checkStalled": "توقف التحقق من التحديثات عن الاستجابة. حاول مرة أخرى.",
  "error.update.checkOffline": "تعذّر الوصول إلى خدمة التحديث. تحقق من اتصالك بالإنترنت، ثم حاول مرة أخرى.",
  "error.update.checkUnavailable": "لم تستجب خدمة التحديث. سيحاول {productName} مرة أخرى تلقائيًا خلال بضع دقائق.",
  "error.update.checkUnavailableLater": "لم تستجب خدمة التحديث. سيحاول {productName} مرة أخرى تلقائيًا خلال ساعة تقريبًا.",
  "error.update.checkNoRelease": "لم يُعثر على تحديث منشور لهذه المنصة. سيحاول {productName} مرة أخرى تلقائيًا خلال بضع دقائق.",
  "error.update.checkNoReleaseLater":
    "لم يُعثر على تحديث منشور لهذه المنصة. سيحاول {productName} مرة أخرى تلقائيًا خلال ساعة تقريبًا.",
  "error.update.managedByNix": "يثبّت Nix التحديثات لهذه النسخة من {productName}. حدّثها باستخدام Nix.",
  "error.update.managedByHost": "يثبّت المضيف التحديثات على جهاز Mac هذا. يبقى التحديث جاهزًا حتى تُجرى صيانة المضيف.",
  "error.update.siblingSession":
    "لا تزال جلسة {productName} أخرى تعمل من هذا التطبيق. أوقف {productName} في كل حسابات مستخدمي macOS الأخرى أولًا، ثم ثبّت التحديث مرة أخرى.",
  "error.update.siblingSessionSameAccount":
    "لا تزال عملية {productName} أخرى تعمل في حساب المستخدم هذا. أغلقها، ثم ثبّت التحديث مرة أخرى.",
  "error.update.siblingCheckFailed": "تعذّر التحقق من جلسات {productName} الأخرى. حاول مرة أخرى قبل التثبيت.",
  "error.update.readOnlyLocation":
    "لا يمكن لـ {productName} تثبيت التحديثات من هذا الموقع. أغلق {productName}. في Finder، اسحب {productName} إلى مجلد التطبيقات (إذا كان موجودًا هناك بالفعل، فاسحبه خارجه ثم أعده إليه). ثم افتح {productName} وثبّت التحديث مرة أخرى.",
  "error.update.appImageMissing":
    "لا يستطيع {productName} تثبيت التحديث لأن ملف AppImage الخاص به نُقل أو أُعيدت تسميته أو استُبدل. أغلق {productName}، ثم افتح ملف AppImage مرة أخرى.",
  "error.update.appImageReadOnly":
    "لا يستطيع {productName} تثبيت التحديثات في مجلد ملف AppImage الخاص به. أغلق {productName}، وانقل ملف AppImage إلى مجلد داخل مجلدك الرئيسي، ثم افتحه وثبّت التحديث مرة أخرى.",
  "error.update.remoteDisabled": "التحديثات من مسؤولي الخوادم معطّلة على هذا الحاسوب.",
  "error.update.restartStarted": "يعيد {productName} التشغيل بالفعل لتثبيت التحديث.",
  "error.update.alreadyRestarting": "يعيد {productName} التشغيل بالفعل.",
} as const satisfies PartialTranslation<typeof source>;
