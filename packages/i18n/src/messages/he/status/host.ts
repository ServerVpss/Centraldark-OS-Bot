import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/status/host";

export const messages = {
  "status.host.registered": "ה-{productName} הזה נרשם לגישת WebRTC.",
  "status.host.keyRotated": "מפתח השרת השתנה. המכשירים המותאמים נשארים מותאמים.",
  "status.host.identityUpdated": "זהות השרת עודכנה.",
  "status.host.starting": "מפעיל את מארח ה-WebRTC…",
  "status.host.ready": "ה-{productName} הזה מוכן לחיבורי WebRTC.",
  "status.host.readyEmailSubject": "שרת {productName} שלך מוכן",
  "status.host.readyEmailTitle": "השרת שלך מוכן",
  "status.host.readyEmailInstructions":
    "יש להיכנס ל-{productName} עם כתובת האימייל הזו. לאחר מכן יש לבחור את {name} ברשימת השרתים שלך.",
  "status.host.readyEmailOpen": "מעבר ל-{productName}",
  "status.host.readyEmailHelp": "צריך עזרה? אפשר להשיב להודעה הזו.",
  "status.host.readyEmailFooter": "הודעה זו נשלחה אליך כי הזמנת שרת בהתאמה אישית.",
  "status.host.computerLinkEmailSubject": "הגדרת {productName} במחשב שלך",
  "status.host.computerLinkEmailIntro": "יש לפתוח את המייל הזה במחשב. הטלפון שלך ממתין לו.",
  "status.host.computerLinkEmailStepInstall": "יש להוריד ולהתקין את {productName}.",
  "status.host.computerLinkEmailStepSignIn": "יש להתחבר עם כתובת האימייל הזו.",
  "status.host.computerLinkEmailStepPhone": "יש לחזור לטלפון. הוא מתחבר מעצמו.",
  "status.host.computerLinkEmailDownload": "הורדת {productName}",
  "status.host.computerLinkEmailFooter": "קיבלת את המייל הזה כי ביקשת אותו באפליקציית {productName} בטלפון שלך.",
  "status.host.signalLost": "מכשירים אחרים לא יכולים להגיע ל-{productName} הזה כרגע. הוא מתחבר שוב.",
  "status.host.stopping": "הופך את ה-{productName} הזה לפרטי…",
  "status.host.private": "ה-{productName} הזה פרטי.",
  "status.host.removed": "ה-{productName} הזה הוסר מהחשבון שלך. יש לפרסם אותו שוב כדי לשתף אותו.",
} as const satisfies PartialTranslation<typeof source>;
