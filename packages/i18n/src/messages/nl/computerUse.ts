import type { PartialTranslation } from "../../message";
import type { messages as source } from "../en/computerUse";

export const messages = {
  "computerUse.permission.screenRecording.title": "Schermopname",
  "computerUse.permission.screenRecording.description": "Laat {productName} appvensters zien.",
  "computerUse.permission.screenRecording.stillMissing":
    "Staat de schakelaar al aan? Verwijder {productName} dan met − uit Scherm- en systeemaudio-opname en voeg het opnieuw toe. Start {productName} daarna opnieuw.",
  "computerUse.permission.screenRecording.pane": "Scherm- en systeemaudio-opname",
  "computerUse.permission.accessibility.title": "Toegankelijkheid",
  "computerUse.permission.accessibility.description": "Laat {productName} klikken en typen.",
  "computerUse.permission.accessibility.stillMissing":
    "Staat de schakelaar al aan? Verwijder {productName} dan met − uit Toegankelijkheid en voeg het opnieuw toe.",
  "computerUse.permission.accessibility.pane": "Toegankelijkheid",
  "computerUse.permission.accessibility.newName":
    "In macOS 27 is de naam van ‘Toegankelijkheid’ ‘Opheffing systeem- en appbeveiliging’.",
  "computerUse.error.check": "{productName} kan Computerbesturing niet controleren.",
  "computerUse.error.openSettings": "{productName} kan Systeeminstellingen niet openen.",
  "computerUse.error.startDriver": "{productName} kan het stuurprogramma voor Computerbesturing niet starten.",
  "computerUse.checkAgain": "Opnieuw controleren",
  "computerUse.checking": "Computerbesturing controleren",
  "computerUse.unavailable.title": "Computerbesturing is nog niet beschikbaar",
  "computerUse.permissions.title": "Systeemmachtigingen",
  "computerUse.permissions.description": "macOS beheert de machtigingen.",
  "computerUse.browserProfileAccess.title": "Aangemelde browserprofielen gebruiken",
  "computerUse.browserProfileAccess.description":
    "Alle agents die deze computer mogen bedienen, kunnen via foutopsporing op afstand je accounts in Chrome en andere ondersteunde browsers gebruiken. Als je deze instelling wijzigt, start de computerbediening opnieuw.",
  "computerUse.ready.title": "Computerbesturing is klaar",
  "computerUse.ready.description":
    "{productName} kan apps op deze computer zien en bedienen. Dit systeem vraagt geen extra machtiging.",
  "computerUse.limited.title": "Computerbesturing is beperkt op dit bureaublad",
  "computerUse.openSettingsFailed.title": "Kan Systeeminstellingen niet openen",
  "computerUse.restartRequired.title": "Opnieuw starten nodig",
  "computerUse.restartRequired.description":
    "macOS blokkeert nog steeds klikken en typen. Gebeurt dit na een herstart weer, verwijder {productName} dan uit Toegankelijkheid en voeg het opnieuw toe.",
  "computerUse.restartRequired.action": "{productName} opnieuw starten",
  "computerUse.compact.title": "Computerbesturing inschakelen",
  "computerUse.compact.description": "Laat {productName} apps op deze computer zien en bedienen.",
  "computerUse.granted": "Verleend",
  "computerUse.opening": "Openen…",
  "computerUse.manage": "Beheren",
  "computerUse.grant": "Verlenen",
  "computerUse.manageLabel": "{permission} beheren",
  "computerUse.grantLabel": "{permission} verlenen",
  "computerUse.help.title": "Zet {permission} aan",
  "computerUse.help.enabled": "{permission} staat aan",
  "computerUse.help.enableApp": "Zet de schakelaar naast {name} aan.",
  "computerUse.help.ifMissing": "Staat de app er niet bij? Sleep hem naar de lijst.",
  "computerUse.help.select": "Druk op {shortcut} om een gebied te selecteren.",
  "computerUse.help.reopen": "Sluit {name} en open de app opnieuw als macOS daarom vraagt.",
  "computerUse.help.dragLabel": "Sleep {name} naar Systeeminstellingen, of druk om het in Finder te tonen",
  "computerUse.help.showInFinder": "Toon in Finder",
  "computerUse.help.revealFailed": "Kan de app niet tonen in Finder.",
  "computerUse.help.dragFailed": "Kan de app niet slepen.",
  "computerUse.highlight.working": "{productName} werkt in {title}",
} as const satisfies PartialTranslation<typeof source>;
