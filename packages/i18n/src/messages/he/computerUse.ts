import type { PartialTranslation } from "../../message";
import type { messages as source } from "../en/computerUse";

export const messages = {
  "computerUse.permission.screenRecording.title": "הקלטת מסך",
  "computerUse.permission.screenRecording.description": "מאפשרת ל-{productName} לראות חלונות של אפליקציות.",
  "computerUse.permission.screenRecording.stillMissing":
    "אם המתג כבר פועל, יש להסיר את {productName} מ״Screen & System Audio Recording״ עם − ולהוסיף אותו שוב. אחר כך יש להפעיל מחדש את {productName}.",
  "computerUse.permission.screenRecording.pane": "Screen & System Audio Recording",
  "computerUse.permission.accessibility.title": "נגישות",
  "computerUse.permission.accessibility.description": "מאפשרת ל-{productName} ללחוץ ולהקליד.",
  "computerUse.permission.accessibility.stillMissing":
    "אם המתג כבר פועל, יש להסיר את {productName} מ״נגישות״ עם − ולהוסיף אותו שוב.",
  "computerUse.permission.accessibility.pane": "Accessibility",
  "computerUse.permission.accessibility.newName":
    "ב-macOS 27, העמוד „Accessibility” נקרא „עקיפת הגנות המערכת והיישומים”.",
  "computerUse.error.check": "{productName} לא הצליח לבדוק את שליטה במחשב.",
  "computerUse.error.openSettings": "{productName} לא הצליח לפתוח את System Settings.",
  "computerUse.error.startDriver": "{productName} לא הצליח להפעיל את מנהל ההתקן של שליטה במחשב.",
  "computerUse.checkAgain": "בדיקה חוזרת",
  "computerUse.checking": "בודק את שליטה במחשב",
  "computerUse.unavailable.title": "שליטה במחשב עדיין אינה זמינה",
  "computerUse.permissions.title": "הרשאות מערכת",
  "computerUse.permissions.description": "ההרשאות מנוהלות על ידי macOS.",
  "computerUse.browserProfileAccess.title": "שימוש בפרופילי דפדפן מחוברים",
  "computerUse.browserProfileAccess.description":
    "כל הסוכנים שמורשים להשתמש במחשב הזה יכולים לגשת לחשבונות שלך ב-Chrome ובדפדפנים נתמכים אחרים באמצעות ניפוי באגים מרחוק. שינוי ההגדרה מפעיל מחדש את השימוש במחשב.",
  "computerUse.ready.title": "שליטה במחשב מוכנה",
  "computerUse.ready.description":
    "{productName} יכול לראות אפליקציות במחשב הזה ולפעול בהן. המערכת הזו אינה דורשת הרשאה נוספת.",
  "computerUse.limited.title": "שליטה במחשב מוגבלת בשולחן העבודה הזה",
  "computerUse.openSettingsFailed.title": "לא ניתן היה לפתוח את System Settings",
  "computerUse.restartRequired.title": "נדרשת הפעלה מחדש",
  "computerUse.restartRequired.description":
    "macOS עדיין חוסם לחיצות והקלדה. אם זה חוזר אחרי הפעלה מחדש, יש להסיר את {productName} מ״נגישות״ ולהוסיף אותו שוב.",
  "computerUse.restartRequired.action": "הפעלה מחדש של {productName}",
  "computerUse.compact.title": "הפעלת שליטה במחשב",
  "computerUse.compact.description": "מאפשר ל-{productName} לראות אפליקציות במחשב הזה ולפעול בהן.",
  "computerUse.granted": "ניתנה",
  "computerUse.opening": "פותח…",
  "computerUse.manage": "ניהול",
  "computerUse.grant": "מתן הרשאה",
  "computerUse.manageLabel": "ניהול {permission}",
  "computerUse.grantLabel": "מתן הרשאה ל-{permission}",
  "computerUse.help.title": "הפעלת {permission}",
  "computerUse.help.enabled": "ההרשאה ״{permission}״ פעילה",
  "computerUse.help.enableApp": "יש להפעיל את המתג ליד {name}.",
  "computerUse.help.ifMissing": "אם היישום חסר, יש לגרור אותו לרשימה.",
  "computerUse.help.select": "לבחירת אזור, יש ללחוץ על {shortcut}.",
  "computerUse.help.reopen": "אם macOS מבקש זאת, יש לסגור את {name} ולפתוח אותו שוב.",
  "computerUse.help.dragLabel": "יש לגרור את {name} אל System Settings, או ללחוץ כדי להציג ב-Finder",
  "computerUse.help.showInFinder": "הצגה ב-Finder",
  "computerUse.help.revealFailed": "לא ניתן היה להציג את האפליקציה ב-Finder.",
  "computerUse.help.dragFailed": "לא ניתן היה לגרור את האפליקציה.",
  "computerUse.highlight.working": "{productName} עובד ב-{title}",
} as const satisfies PartialTranslation<typeof source>;
