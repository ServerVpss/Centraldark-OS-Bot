import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/update";

export const messages = {
  "error.update.unsupported": "Aktualisierungen sind in installierten Desktop-Versionen verfügbar.",
  "error.update.notReady": "Es ist keine Aktualisierung zur Installation bereit.",
  "error.update.restartFailed": "{productName} konnte zur Installation der Aktualisierung nicht neu starten.",
  "error.update.downloadStalled": "Der Download der Aktualisierung reagiert nicht mehr. Versuche es erneut.",
  "error.update.downloadStopped":
    "Der Download der Aktualisierung wurde unterbrochen. Prüfe die Internetverbindung und versuche es dann erneut.",
  "error.update.installFailed":
    "Die Aktualisierung konnte nicht installiert werden. Beende und öffne {productName} erneut und versuche es noch einmal.",
  "error.update.notInstalled":
    "Beim letzten Neustart wurde die Aktualisierung nicht installiert. Starte neu, um es noch einmal zu versuchen.",
  "error.update.notInstalledAgain":
    "Die Aktualisierung wurde wieder nicht installiert. Lade {productName} von openbot.run/download herunter und installiere es manuell.",
  "error.update.needsAdministrator":
    "{productName} konnte die Aktualisierung nicht selbst installieren, weil macOS ein Administratorpasswort verlangt, um {productName} zu ersetzen. Klicke auf diesem Computer auf „Neu starten“ und gib dann das Passwort ein.",
  "error.update.downloadFailed": "Die Aktualisierung konnte nicht heruntergeladen werden. Versuche es erneut.",
  "error.update.signatureNotConfirmed":
    "{productName} konnte die Aktualisierung nicht prüfen. Versuche es erneut. Wenn der Fehler bleibt, lade {productName} von openbot.run/download herunter.",
  "error.update.macSignatureRejected":
    "macOS konnte die Signatur des Updates nicht prüfen. Lade {productName} von openbot.run/download herunter und installiere es manuell.",
  "error.update.checkFailed": "Es konnte nicht nach Aktualisierungen gesucht werden. Versuche es erneut.",
  "error.update.checkStalled": "Die Suche nach Aktualisierungen reagiert nicht mehr. Versuche es erneut.",
  "error.update.checkOffline":
    "Der Aktualisierungsdienst konnte nicht erreicht werden. Prüfe deine Internetverbindung und versuche es erneut.",
  "error.update.checkUnavailable":
    "Der Aktualisierungsdienst hat nicht geantwortet. {productName} versucht es in einigen Minuten automatisch erneut.",
  "error.update.checkUnavailableLater":
    "Der Aktualisierungsdienst hat nicht geantwortet. {productName} versucht es in etwa einer Stunde automatisch erneut.",
  "error.update.checkNoRelease":
    "Für diese Plattform wurde keine veröffentlichte Aktualisierung gefunden. {productName} versucht es in einigen Minuten automatisch erneut.",
  "error.update.checkNoReleaseLater":
    "Für diese Plattform wurde keine veröffentlichte Aktualisierung gefunden. {productName} versucht es in etwa einer Stunde automatisch erneut.",
  "error.update.managedByNix":
    "Nix installiert Aktualisierungen für diese Kopie von {productName}. Aktualisiere sie mit Nix.",
  "error.update.managedByHost":
    "Aktualisierungen auf diesem Mac werden vom Host installiert. Die Aktualisierung bleibt bereit, bis die Host-Wartung ausgeführt wird.",
  "error.update.siblingSession":
    "Eine andere {productName}-Sitzung läuft noch aus dieser Anwendung. Stoppe {productName} zuerst in allen anderen macOS-Benutzerkonten und installiere die Aktualisierung erneut.",
  "error.update.siblingSessionSameAccount":
    "Ein anderer {productName}-Prozess läuft noch in diesem Benutzerkonto. Beende ihn und installiere die Aktualisierung erneut.",
  "error.update.siblingCheckFailed":
    "Andere {productName}-Sitzungen konnten nicht überprüft werden. Versuche es vor der Installation erneut.",
  "error.update.readOnlyLocation":
    "{productName} kann von diesem Ort aus keine Aktualisierungen installieren. Beende {productName}. Ziehe {productName} im Finder in den Ordner „Programme“ (wenn es schon dort ist, ziehe es heraus und wieder hinein). Öffne {productName} dann und installiere die Aktualisierung erneut.",
  "error.update.appImageMissing":
    "{productName} kann das Update nicht installieren, weil seine AppImage-Datei verschoben, umbenannt oder ersetzt wurde. Beende {productName} und öffne die AppImage-Datei dann erneut.",
  "error.update.appImageReadOnly":
    "{productName} kann im Ordner seiner AppImage-Datei keine Updates installieren. Beende {productName}, verschiebe die AppImage-Datei in einen Ordner in deinem Home-Ordner, öffne sie dann und installiere das Update erneut.",
  "error.update.remoteDisabled": "Aktualisierungen durch Serveradministratoren sind auf diesem Computer deaktiviert.",
  "error.update.restartStarted": "{productName} startet bereits zur Installation der Aktualisierung neu.",
  "error.update.alreadyRestarting": "{productName} startet bereits neu.",
} as const satisfies PartialTranslation<typeof source>;
