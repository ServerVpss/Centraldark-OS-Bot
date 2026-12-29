import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/messaging";

export const messages = {
  "status.messaging.working": "עובד על זה…",
  "status.messaging.queued": "בהמתנה לסיום בקשה קודמת. התשובה תגיע לכאן.",
  "status.messaging.busy": "יותר מדי בקשות ממתינות. אפשר לנסות שוב מאוחר יותר.",
  "status.messaging.requestRefused":
    "הודעה מ־{name} לא הגיעה לסוכן כי יותר מדי בקשות המתינו. אפשר לשלוח אותה שוב כשהסוכן יתפנה.",
  "status.messaging.failed": "{productName} לא הצליח לסיים את הבקשה הזו. הפרטים נמצאים במארח {productName}.",
  "status.messaging.stalled": "הסוכן לא הראה התקדמות זמן רב, ולכן {productName} סיים את הבקשה הזו. שלח את ההודעה שוב.",
  "status.messaging.noAnswer": "{productName} סיים בלי תשובה כתובה.",
  "status.messaging.answerNotPosted":
    "הסוכן סיים, אבל {productName} לא הצליח לוודא שהתשובה פורסמה כאן. אם התשובה לא מופיעה, יש לשלוח את ההודעה שוב.",
  "status.messaging.answerNotConfirmed": "{productName} לא הצליח לוודא שהתשובה הזו פורסמה, ולכן ייתכן שהאדם לא קיבל אותה.",
  "status.messaging.noAgent": "עדיין אין סוכן שיכול לענות כאן. יש להוסיף את Slack Orchestrator ב-{productName}.",
  "status.messaging.delegated": "חבר צוות עובד על זה. התשובה תגיע לכאן.",
  "status.messaging.delegatedBehindOtherWork":
    "חבר צוות יתחיל לעבוד על זה אחרי שיסיים את העבודה הנוכחית. התשובה תגיע לכאן.",
  "status.messaging.delegatedTo": "חבר הצוות {agent} עובד על זה. התשובה תגיע לכאן.",
  "status.messaging.delegatedToBusy":
    "חבר הצוות {agent} יתחיל לעבוד על זה אחרי שיסיים את העבודה הנוכחית. התשובה תגיע לכאן.",
  "status.messaging.stopped": "נעצר.",
  "status.messaging.stop": "עצירה",
  "status.messaging.approvalTitle": "{productName} מבקש אישור כדי להמשיך.",
  "status.messaging.approvalTitleTeammate": "חבר הצוות {agent} מבקש אישור כדי להמשיך.",
  "status.messaging.approvalCommand": "הרצת פקודה",
  "status.messaging.approvalFileChange": "שינוי קבצים",
  "status.messaging.approvalPermissions": "קבלת הרשאות נוספות",
  "status.messaging.approve": "אישור",
  "status.messaging.deny": "דחייה",
  "status.messaging.approvedBy": "אושר על ידי {user}.",
  "status.messaging.deniedBy": "נדחה על ידי {user}.",
  "status.messaging.answeredOnHost": "נענה במארח {productName}.",
  "status.messaging.requestInactive": "הבקשה הזו כבר אינה פעילה.",
  "status.messaging.onlyRequester": "רק {user} יכול לבצע זאת. אפשר גם לענות במארח {productName}.",
  "status.messaging.hostOnly": "רק מארח {productName} יכול לענות על הבקשה הזו.",
  "status.messaging.filesSkipped": "חלק מהקבצים לא נשלחו: {names}.",
  "status.messaging.orchestratorName": "Slack Orchestrator",
  "status.messaging.orchestratorTitle": "עונה ב-Slack ושואל את הצוות",
  "status.messaging.discordNoAgent": "עדיין אין סוכן שיכול לענות כאן. יש להוסיף את Discord Orchestrator ב-{productName}.",
  "status.messaging.discordOrchestratorName": "Discord Orchestrator",
  "status.messaging.discordOrchestratorTitle": "עונה ב-Discord ושואל את הצוות",
  "status.messaging.integrationsSection": "שילובים",
  "status.messaging.signInReceived": "{productName} קיבל את התקנת Slack. אפשר לסגור את הלשונית הזו.",
  "status.messaging.signInUnknown": "{productName} לא התחיל את התקנת Slack הזו. יש להתחיל אותה שוב ב-{productName}.",
  "status.messaging.telegramNoAgent":
    "עדיין אין סוכן שיכול לענות כאן. ב-{productName}, יש לפתוח את חנות > אפליקציות > Telegram וללחוץ על הוספת סוכן.",
  "status.messaging.telegramLinked":
    "{productName} מחובר לצ'אט הזה. אפשר לתייג את {bot} או להשיב להודעה של {productName} כדי לשאול את הסוכנים.",
  "status.messaging.telegramNotLinked":
    "{productName} לא מחובר לצ'אט הזה. כדי לחבר אותו, יש לפתוח את אפליקציית {productName}, לעבור אל חנות ← אפליקציות ← Telegram. במחשב, יש לבחור קודם „חיבור Telegram”, או „קישור צ'אט” אם כבר יש צ'אטים מקושרים. לאחר מכן יש לבחור „הוספה לקבוצה” או „פתיחת צ'אט ישיר”.",
  "status.messaging.telegramLinkTaken":
    "חשבון {productName} אחר מחובר לצ'אט הזה. כדי לחבר אותו ל-{productName} שלך, קודם יש לנתק אותו בחשבון האחר: חנות ← אפליקציות ← Telegram ← „ניתוק”.",
  "status.messaging.telegramLinkLimit":
    "בשרת {productName} הזה יש את המספר המרבי של צ'אטים ב-Telegram. כדי לחבר את הצ'אט הזה, יש לנתק צ'אט אחר ב-{productName}: חנות ← אפליקציות ← Telegram.",
  "status.messaging.telegramLinkExpired":
    "תוקף הקישור הזה פג או שכבר השתמשו בו. ב-{productName} יש לעבור אל חנות ← אפליקציות ← Telegram. במחשב, יש לבחור קודם „חיבור Telegram”, או „קישור צ'אט” אם כבר יש צ'אטים מקושרים. לאחר מכן יש לבחור שוב „פתיחת צ'אט ישיר” או „הוספה לקבוצה”.",
  "status.messaging.telegramLinkFailed":
    "ל-{productName} לא הצליח לחבר את הצ'אט הזה. יש להמתין כמה דקות, ואז ב-{productName} לעבור אל חנות ← אפליקציות ← Telegram. במחשב, יש לבחור קודם „חיבור Telegram”, או „קישור צ'אט” אם כבר יש צ'אטים מקושרים. אחר כך יש לבחור שוב „הוספה לקבוצה” או „פתיחת צ'אט ישיר”.",
  "status.messaging.telegramLinkRefusedGroup":
    "ל-{productName} לא הצליח לחבר את הקבוצה הזו. סיבות אפשריות: תוקף הקישור פג, בשרת {productName} יש את המספר המרבי של צ'אטים, או שחשבון {productName} אחר מחובר לקבוצה הזו. ב-{productName} יש לעבור אל חנות ← אפליקציות ← Telegram. במחשב, יש לבחור קודם „חיבור Telegram”, או „קישור צ'אט” אם כבר יש צ'אטים מקושרים. לאחר מכן יש לבחור שוב „הוספה לקבוצה”.",
  "status.messaging.telegramOrchestratorName": "Telegram Orchestrator",
  "status.messaging.telegramOrchestratorTitle": "עונה ב-Telegram ושואל את הצוות",
  "status.messaging.whatsappGroupFailed": "לא הצלחתי להשלים את הבקשה שלך.",
  "status.messaging.whatsappNoAgent": "עדיין אין סוכן שיכול לענות כאן. יש להוסיף את WhatsApp Orchestrator ב-{productName}.",
  "status.messaging.whatsappApprovalMenu": "יש להשיב 1 לאישור או 2 לדחייה.",
  "status.messaging.whatsappStopMenu": "יש להשיב stop כדי לעצור.",
  "status.messaging.whatsappQuotedMedia": "קובץ מצורף",
  "status.messaging.whatsappPairingCode":
    "המספר הזה עונה רק לאנשים שהבעלים שלו אישר. יש לתת לבעלים את הקוד הזה: {code}",
  "status.messaging.whatsappPairingApproved": "אפשר לשלוח עכשיו בקשות למספר הזה.",
  "status.messaging.whatsappOwnChat": "הודעה לעצמך",
  "status.messaging.whatsappWelcomeOwn":
    "👋 *{productName} מחובר*\n\nאפשר לכתוב כאן כדי לשאול את הסוכנים. WhatsApp Orchestrator עונה, או מעביר את העבודה לסוכן המתאים.\n\nיש לשלוח *stop* כדי לעצור בקשה.",
  "status.messaging.whatsappWelcomeDedicated":
    "👋 *{productName} מחובר*\n\nהאנשים שאישרת ב-{productName} יכולים עכשיו לכתוב למספר הזה. אדם חדש מקבל קוד: יש לאשר אותו ב-{productName} תחת בקשות.\n\nיש לשלוח *stop* כדי לעצור בקשה.",
  "status.messaging.whatsappOtherOpenBot":
    "{productName} נוסף מקושר למספר הוואטסאפ הזה, ולכן ייתכן שיתקבלו שתי תשובות. כדי לתקן זאת, יש לפתוח את 'מכשירים מקושרים' בוואטסאפ בטלפון ולהתנתק מה-{productName} שאינו בשימוש.",
  "status.messaging.whatsappPaused":
    "{productName} הפסיק לענות כאן למשך 10 דקות: הגיעו יותר מדי הודעות בזמן קצר. אם {productName} נוסף מקושר למספר הזה, יש לפתוח את 'מכשירים מקושרים' בוואטסאפ בטלפון ולהתנתק מה-{productName} שאינו בשימוש.",
  "status.messaging.whatsappNotDelivered": "וואטסאפ לא קיבל את התשובה הזו, ולכן האדם לא קיבל אותה.",
  "status.messaging.whatsappPartlyDelivered": "וואטסאפ לא קיבל את כל התשובה הזו, ולכן האדם קיבל רק חלק ממנה.",
  "status.messaging.whatsappOrchestratorName": "WhatsApp Orchestrator",
  "status.messaging.whatsappOrchestratorTitle": "עונה ב-WhatsApp ושואל את הצוות",
} as const satisfies PartialTranslation<typeof source>;
