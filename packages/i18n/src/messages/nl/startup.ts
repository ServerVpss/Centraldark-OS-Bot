import type { PartialTranslation } from "../../message";
import type { messages as source } from "../en/startup";

export const messages = {
  "startup.failedTitle": "{productName} kan niet starten",
  "startup.failedBody":
    "{message}\n\nJe lokale gegevens zijn niet gereset of overschreven. Bekijk de handleiding voor probleemoplossing voor herstelstappen.",
  "startup.damagedDataBody":
    "De {productName}-gegevens op deze computer zijn beschadigd, en {productName} kan ze niet openen. Je lokale gegevens zijn niet teruggezet of overschreven.\n\nVerwijder de {productName}-gegevensmap niet. Maak er een kopie van voordat je het opnieuw probeert. Als {productName} na een paar pogingen niet opent, toont het een herstelvenster. Daar kun je de diagnose exporteren en het bestand meesturen met je melding.",
  "startup.archiveChangedTitle": "{productName}-bestanden zijn gewijzigd",
  "startup.archiveChangedBody":
    "Een ander programma heeft het {productName}-bestand app.asar gewijzigd. {productName} werkt nu, maar opent niet meer nadat je het afsluit.\n\nInstalleer {productName} opnieuw om het te herstellen. Je lokale gegevens blijven bewaard.",
  "startup.archiveChangedDownload": "{productName} downloaden",
  "startup.filesDamagedBody":
    "Sommige {productName}-bestanden zijn beschadigd of ontbreken.\n\nInstalleer {productName} opnieuw om het te herstellen. Je lokale gegevens blijven bewaard.",
  "startup.newerDataUpdatingTitle": "{productName} wordt bijgewerkt",
  "startup.newerDataUpdatingBody":
    "Een nieuwere versie van {productName} heeft je gegevens opgeslagen. {productName} installeert de nieuwste versie en opent daarna opnieuw.\n\nJe lokale gegevens zijn niet gereset of overschreven.",
  "startup.newerDataTitle": "Installeer de nieuwste {productName}",
  "startup.newerDataBody":
    "Een nieuwere versie van {productName} heeft je gegevens opgeslagen, en deze versie ({version}) kan ze niet openen. Installeer de nieuwste versie om je gegevens te openen.\n\nJe lokale gegevens zijn niet gereset of overschreven.",
  "startup.newerDataDownload": "{productName} downloaden",
  "startup.newerDataGuide": "Gids openen",
  "startup.newerDataQuit": "Stoppen",
  "startup.newerDataLoopTitle": "De nieuwste {productName} opende niet",
  "startup.newerDataLoopBody":
    "Een nieuwere versie van {productName} heeft je gegevens opgeslagen, en deze versie ({version}) kan ze niet openen. {productName} {loopVersion} stopte meerdere keren achter elkaar voordat het opende, dus het wordt niet opnieuw geïnstalleerd.\n\nInstalleer een versie nieuwer dan {loopVersion} zodra er een beschikbaar is. Open de gids voor hulp.\n\nJe lokale gegevens zijn niet gereset of overschreven.",
  "startup.newerDataReleases": "Versies tonen",
  "startup.windowBlockedTitle": "{productName} kon zijn venster niet openen",
  "startup.windowBlockedBody":
    "Beveiligingssoftware op deze computer heeft het {productName}-venster waarschijnlijk gestopt. Installeer de nieuwste versie van {productName} en start het daarna opnieuw. Opent {productName} dan nog steeds niet, voeg {productName}.exe dan in je beveiligingssoftware toe als vertrouwde toepassing. Slim app-beheer in Windows-beveiliging heeft hier geen instelling voor.\n\nJe lokale gegevens zijn niet gereset of overschreven.",
  "startup.windowBlockedUpdatingBody":
    "Beveiligingssoftware op deze computer heeft het {productName}-venster waarschijnlijk gestopt. {productName} installeert de nieuwste versie en opent daarna opnieuw.\n\nJe lokale gegevens zijn niet gereset of overschreven.",
  "startup.recoveryWindowTitle": "{productName}-herstel",
  "startup.recoveryTitle": "{productName} is niet geopend",
  "startup.recoveryBody": {
    one: "{productName} {version} stopte voordat het openging, {count} keer achter elkaar. Je lokale gegevens zijn niet gewist of overschreven.",
    other:
      "{productName} {version} stopte voordat het openging, {count} keer achter elkaar. Je lokale gegevens zijn niet gewist of overschreven.",
  },
  "startup.recoveryHint":
    "Probeer het opnieuw, of installeer de laatste versie die wel opende. Exporteer voor hulp de diagnose en stuur het bestand mee met je melding.",
  "startup.recoveryHintLatest":
    "{productName} vond geen eerdere versie die je gegevens kan openen. Probeer het opnieuw, of installeer de nieuwste versie. Exporteer voor hulp de diagnose en stuur het bestand mee met je melding.",
  "startup.recoveryHintDamagedData":
    "De {productName}-gegevens op deze computer zijn beschadigd. Een andere versie van {productName} kan ze ook niet openen. Verwijder de gegevensmap niet: open hem en maak een kopie. Exporteer daarna de diagnose en stuur het bestand mee met je melding.",
  "startup.recoveryRetry": "Opnieuw",
  "startup.recoveryPreviousVersion": "Vorige versie downloaden",
  "startup.recoveryLatestVersion": "Nieuwste versie downloaden",
  "startup.recoveryExportDiagnostics": "Diagnose exporteren",
  "startup.recoveryOpenDataFolder": "Gegevensmap openen",
  "startup.recoveryQuit": "Stoppen",
  "startup.recoveryDiagnosticsSaved": "Het diagnosebestand is opgeslagen.",
  "startup.recoveryActionFailed": "{productName} kon deze actie niet uitvoeren.",
  "startup.databaseCheckTitle": "Database controleren",
  "startup.databaseCheckBody":
    "{productName} controleert je gegevens voordat het opent. Bij een grote database kan dit een paar minuten duren.",
} as const satisfies PartialTranslation<typeof source>;
