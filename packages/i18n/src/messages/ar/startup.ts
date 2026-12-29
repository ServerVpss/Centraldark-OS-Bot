import type { PartialTranslation } from "../../message";
import type { messages as source } from "../en/startup";

export const messages = {
  "startup.failedTitle": "تعذّر بدء تشغيل {productName}",
  "startup.failedBody":
    "{message}\n\nلم تُعَد تعيين بياناتك المحلية ولم يُكتب فوقها. راجع دليل استكشاف الأخطاء وإصلاحها لمعرفة خطوات الاسترداد.",
  "startup.damagedDataBody":
    "بيانات {productName} على هذا الكمبيوتر تالفة، ولا يستطيع {productName} فتحها. لم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.\n\nلا تحذف مجلد بيانات {productName}. أنشئ نسخة منه قبل أن تعيد المحاولة. إذا لم يُفتح {productName} بعد عدة محاولات، فسيعرض نافذة الاسترداد. هناك يمكنك تصدير بيانات التشخيص وإرسال الملف مع بلاغك.",
  "startup.archiveChangedTitle": "تم تغيير ملفات {productName}",
  "startup.archiveChangedBody":
    "غيّر برنامج آخر ملف {productName} المسمى app.asar. يعمل {productName} الآن، لكنه لن يفتح بعد إنهائه.\n\nلإصلاح {productName}، ثبّته من جديد. تبقى بياناتك المحلية.",
  "startup.archiveChangedDownload": "تنزيل {productName}",
  "startup.filesDamagedBody":
    "بعض ملفات {productName} تالفة أو مفقودة.\n\nلإصلاح {productName}، ثبّته من جديد. تبقى بياناتك المحلية.",
  "startup.newerDataUpdatingTitle": "جارٍ تحديث {productName}",
  "startup.newerDataUpdatingBody":
    "حفظ إصدار أحدث من {productName} بياناتك. يثبّت {productName} أحدث إصدار ثم يفتح مرة أخرى.\n\nلم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.",
  "startup.newerDataTitle": "ثبّت أحدث إصدار من {productName}",
  "startup.newerDataBody":
    "حفظ إصدار أحدث من {productName} بياناتك، ولا يستطيع هذا الإصدار ({version}) فتحها. ثبّت أحدث إصدار لفتح بياناتك.\n\nلم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.",
  "startup.newerDataDownload": "تنزيل {productName}",
  "startup.newerDataGuide": "فتح الدليل",
  "startup.newerDataQuit": "إنهاء",
  "startup.newerDataLoopTitle": "لم يُفتح أحدث إصدار من {productName}",
  "startup.newerDataLoopBody":
    "حفظ إصدار أحدث من {productName} بياناتك، ولا يستطيع هذا الإصدار ({version}) فتحها. توقف {productName} {loopVersion} قبل أن يُفتح عدة مرات متتالية، لذلك لن يُثبَّت مرة أخرى.\n\nثبّت إصدارًا أحدث من {loopVersion} عندما يتوفر. للحصول على المساعدة، افتح الدليل.\n\nلم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.",
  "startup.newerDataReleases": "عرض الإصدارات",
  "startup.windowBlockedTitle": "تعذّر على {productName} فتح نافذته",
  "startup.windowBlockedBody":
    "من المحتمل أن برنامج الحماية على هذا الكمبيوتر أوقف نافذة {productName}. ثبّت أحدث إصدار من {productName}، ثم شغّله مرة أخرى. إذا لم يفتح {productName} بعد ذلك، فأضف {productName}.exe كتطبيق موثوق في برنامج الحماية. لا يحتوي التحكم الذكي في التطبيقات في أمان Windows على إعداد لذلك.\n\nلم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.",
  "startup.windowBlockedUpdatingBody":
    "من المحتمل أن برنامج الحماية على هذا الكمبيوتر أوقف نافذة {productName}. يثبّت {productName} أحدث إصدار ثم يفتح مرة أخرى.\n\nلم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.",
  "startup.recoveryWindowTitle": "استرداد {productName}",
  "startup.recoveryTitle": "لم يُفتح {productName}",
  "startup.recoveryBody": {
    zero: "توقف {productName} {version} قبل أن يُفتح {count} مرة متتالية. لم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.",
    one: "توقف {productName} {version} قبل أن يُفتح مرة واحدة ({count}). لم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.",
    two: "توقف {productName} {version} قبل أن يُفتح مرتين متتاليتين ({count}). لم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.",
    few: "توقف {productName} {version} قبل أن يُفتح {count} مرات متتالية. لم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.",
    many: "توقف {productName} {version} قبل أن يُفتح {count} مرة متتالية. لم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.",
    other:
      "توقف {productName} {version} قبل أن يُفتح {count} مرة متتالية. لم تتم إعادة تعيين بياناتك المحلية أو الكتابة فوقها.",
  },
  "startup.recoveryHint":
    "أعد المحاولة، أو ثبّت آخر إصدار فُتح. للحصول على المساعدة، صدّر بيانات التشخيص وأرسل الملف مع بلاغك.",
  "startup.recoveryHintLatest":
    "لم يجد {productName} إصدارًا سابقًا يستطيع فتح بياناتك. أعد المحاولة، أو ثبّت أحدث إصدار. للحصول على المساعدة، صدّر بيانات التشخيص وأرسل الملف مع بلاغك.",
  "startup.recoveryHintDamagedData":
    "بيانات {productName} على هذا الكمبيوتر تالفة. لا يستطيع إصدار آخر من {productName} فتحها. لا تحذف مجلد البيانات: افتحه وأنشئ نسخة منه. ثم صدّر بيانات التشخيص وأرسل الملف مع بلاغك.",
  "startup.recoveryRetry": "إعادة المحاولة",
  "startup.recoveryPreviousVersion": "تنزيل الإصدار السابق",
  "startup.recoveryLatestVersion": "تنزيل أحدث إصدار",
  "startup.recoveryExportDiagnostics": "تصدير التشخيص",
  "startup.recoveryOpenDataFolder": "فتح مجلد البيانات",
  "startup.recoveryQuit": "إنهاء",
  "startup.recoveryDiagnosticsSaved": "تم حفظ ملف التشخيص.",
  "startup.recoveryActionFailed": "تعذّر على {productName} تنفيذ هذا الإجراء.",
  "startup.databaseCheckTitle": "جارٍ فحص قاعدة البيانات",
  "startup.databaseCheckBody": "يفحص {productName} بياناتك قبل أن يفتح. مع قاعدة بيانات كبيرة، قد يستغرق ذلك بضع دقائق.",
} as const satisfies PartialTranslation<typeof source>;
