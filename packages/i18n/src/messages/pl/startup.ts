import type { PartialTranslation } from "../../message";
import type { messages as source } from "../en/startup";

export const messages = {
  "startup.failedTitle": "Nie udało się uruchomić {productName}",
  "startup.failedBody":
    "{message}\n\nTwoje lokalne dane nie zostały zresetowane ani nadpisane. Kroki przywracania znajdziesz w przewodniku rozwiązywania problemów.",
  "startup.damagedDataBody":
    "Dane {productName} na tym komputerze są uszkodzone i {productName} nie może ich otworzyć. Twoje lokalne dane nie zostały zresetowane ani nadpisane.\n\nNie usuwaj folderu danych {productName}. Zrób jego kopię, zanim spróbujesz ponownie. Jeśli {productName} nie otworzy się po kilku próbach, pokaże okno odzyskiwania. Tam możesz wyeksportować diagnostykę i wysłać plik ze zgłoszeniem.",
  "startup.archiveChangedTitle": "Pliki {productName} zostały zmienione",
  "startup.archiveChangedBody":
    "Inny program zmienił plik app.asar {productName}. {productName} działa teraz, ale nie uruchomi się po zamknięciu.\n\nAby naprawić {productName}, zainstaluj go ponownie. Twoje lokalne dane zostaną zachowane.",
  "startup.archiveChangedDownload": "Pobierz {productName}",
  "startup.filesDamagedBody":
    "Niektóre pliki {productName} są uszkodzone lub ich brakuje.\n\nAby naprawić {productName}, zainstaluj go ponownie. Twoje lokalne dane zostaną zachowane.",
  "startup.newerDataUpdatingTitle": "Aktualizowanie {productName}",
  "startup.newerDataUpdatingBody":
    "Nowsza wersja {productName} zapisała Twoje dane. {productName} instaluje najnowszą wersję, a potem uruchomi się ponownie.\n\nTwoje lokalne dane nie zostały zresetowane ani nadpisane.",
  "startup.newerDataTitle": "Zainstaluj najnowszy {productName}",
  "startup.newerDataBody":
    "Nowsza wersja {productName} zapisała Twoje dane, a ta wersja ({version}) nie może ich otworzyć. Zainstaluj najnowszą wersję, aby otworzyć swoje dane.\n\nTwoje lokalne dane nie zostały zresetowane ani nadpisane.",
  "startup.newerDataDownload": "Pobierz {productName}",
  "startup.newerDataGuide": "Otwórz przewodnik",
  "startup.newerDataQuit": "Zakończ",
  "startup.newerDataLoopTitle": "Najnowszy {productName} się nie otworzył",
  "startup.newerDataLoopBody":
    "Nowsza wersja {productName} zapisała Twoje dane, a ta wersja ({version}) nie może ich otworzyć. {productName} {loopVersion} kilka razy z rzędu zatrzymał się przed otwarciem, więc nie zostanie zainstalowany ponownie.\n\nZainstaluj wersję nowszą niż {loopVersion}, gdy będzie dostępna. Aby uzyskać pomoc, otwórz przewodnik.\n\nTwoje lokalne dane nie zostały zresetowane ani nadpisane.",
  "startup.newerDataReleases": "Pokaż wydania",
  "startup.windowBlockedTitle": "{productName} nie mógł otworzyć okna",
  "startup.windowBlockedBody":
    "Oprogramowanie zabezpieczające na tym komputerze prawdopodobnie zatrzymało okno {productName}. Zainstaluj najnowszą wersję {productName}, a następnie uruchom go ponownie. Jeśli {productName} nadal się nie otwiera, dodaj {productName}.exe jako zaufaną aplikację w oprogramowaniu zabezpieczającym. Inteligentna kontrola aplikacji w Zabezpieczeniach Windows nie ma takiego ustawienia.\n\nTwoje lokalne dane nie zostały zresetowane ani nadpisane.",
  "startup.windowBlockedUpdatingBody":
    "Oprogramowanie zabezpieczające na tym komputerze prawdopodobnie zatrzymało okno {productName}. {productName} instaluje najnowszą wersję, a potem uruchomi się ponownie.\n\nTwoje lokalne dane nie zostały zresetowane ani nadpisane.",
  "startup.recoveryWindowTitle": "Odzyskiwanie {productName}",
  "startup.recoveryTitle": "{productName} się nie otworzył",
  "startup.recoveryBody": {
    one: "{productName} {version} zatrzymał się przed otwarciem {count} raz z rzędu. Twoje lokalne dane nie zostały zresetowane ani nadpisane.",
    few: "{productName} {version} zatrzymał się przed otwarciem {count} razy z rzędu. Twoje lokalne dane nie zostały zresetowane ani nadpisane.",
    many: "{productName} {version} zatrzymał się przed otwarciem {count} razy z rzędu. Twoje lokalne dane nie zostały zresetowane ani nadpisane.",
    other:
      "{productName} {version} zatrzymał się przed otwarciem {count} razy z rzędu. Twoje lokalne dane nie zostały zresetowane ani nadpisane.",
  },
  "startup.recoveryHint":
    "Spróbuj ponownie albo zainstaluj ostatnią wersję, która się otwierała. Aby uzyskać pomoc, wyeksportuj diagnostykę i wyślij plik ze zgłoszeniem.",
  "startup.recoveryHintLatest":
    "{productName} nie znalazł wcześniejszej wersji, która może otworzyć Twoje dane. Spróbuj ponownie albo zainstaluj najnowszą wersję. Aby uzyskać pomoc, wyeksportuj diagnostykę i wyślij plik ze zgłoszeniem.",
  "startup.recoveryHintDamagedData":
    "Dane {productName} na tym komputerze są uszkodzone. Inna wersja {productName} też ich nie otworzy. Nie usuwaj folderu danych: otwórz go i zrób kopię. Potem wyeksportuj diagnostykę i wyślij plik ze zgłoszeniem.",
  "startup.recoveryRetry": "Spróbuj ponownie",
  "startup.recoveryPreviousVersion": "Pobierz poprzednią wersję",
  "startup.recoveryLatestVersion": "Pobierz najnowszą wersję",
  "startup.recoveryExportDiagnostics": "Eksportuj diagnostykę",
  "startup.recoveryOpenDataFolder": "Otwórz folder danych",
  "startup.recoveryQuit": "Zakończ",
  "startup.recoveryDiagnosticsSaved": "Plik diagnostyki został zapisany.",
  "startup.recoveryActionFailed": "{productName} nie mógł wykonać tej czynności.",
  "startup.databaseCheckTitle": "Sprawdzanie bazy danych",
  "startup.databaseCheckBody":
    "{productName} sprawdza Twoje dane przed otwarciem. Przy dużej bazie danych może to potrwać kilka minut.",
} as const satisfies PartialTranslation<typeof source>;
