import type { PartialTranslation } from "../../../message";
import type { messages as source } from "../../en/error/auth";

export const messages = {
  "error.auth.serviceUnavailable":
    "{productName} nie może połączyć się z usługą kont. Sprawdź, czy API działa, i spróbuj ponownie.",
  "error.auth.sessionTimeout":
    "{productName} nie odpowiedział na czas. Sprawdź połączenie z internetem, a potem spróbuj ponownie.",
  "error.auth.networkBlocked":
    "Zapora lub serwer proxy w tej sieci blokuje połączenie {productName} z {host}. Poproś administratora sieci o zezwolenie na {host} i spróbuj ponownie.",
  "error.auth.signInFirst": "Najpierw zaloguj się do {productName}.",
  "error.auth.signInRequired": "Wymagane jest zalogowanie.",
  "error.auth.accountNotSaved": "{productName} nie mógł zapisać tego konta. Spróbuj zalogować się ponownie.",
  "error.auth.chatColorUnavailable": "Usługa kont nie obsługuje jeszcze kolorów czatu. Spróbuj ponownie później.",
  "error.auth.accountChangedDuringRegister": "Zalogowane konto zmieniło się podczas rejestrowania tego serwera.",
  "error.auth.hostCredentialUnavailable": "Poświadczenie zdalnego hosta jest niedostępne. Zarejestruj hosta ponownie.",
  "error.auth.codeNotVerified": "Nie udało się zweryfikować kodu logowania.",
  "error.auth.earlierCodeExpired": "Ten kod wygasł. Użyj kodu z najnowszego e-maila.",
  "error.auth.serviceError": "Usługa kont zwróciła błąd.",
  "error.auth.serviceUnreachable":
    "{productName} nie może połączyć się z usługą kont. Sprawdź połączenie i spróbuj ponownie.",
  "error.auth.serviceTimeout": "Usługa kont nie odpowiedziała na czas. Spróbuj ponownie.",
  "error.auth.serviceStatus": "Usługa kont zwróciła błąd ({status}). Spróbuj ponownie później.",
  "error.auth.invalidHostedServer": "Usługa kont zwróciła nieprawidłowy serwer hostowany.",
  "error.auth.invalidServerClaim": "Usługa kont zwróciła nieprawidłowy kod serwera.",
  "error.auth.invalidAccountDeletion": "Usługa kont zwróciła nieprawidłowy stan usuwania konta.",
  "error.auth.codeNotSent": "{productName} nie mógł wysłać kodu logowania.",
  "error.auth.computerLinkLimit": "Poproszono o tę wiadomość zbyt wiele razy. Spróbuj później.",
  "error.auth.computerLinkUnavailable": "Ta usługa kont nie może wysyłać e-maili.",
  "error.auth.computerLinkFailed": "{productName} nie mógł wysłać wiadomości. Spróbuj później.",
  "error.auth.emailUndeliverable": "E-mail na ten adres został odrzucony. Sprawdź adres lub użyj innego adresu e-mail.",
  "error.auth.hostedServerSessionProtected":
    "Nie można rozłączyć sesji tego serwera. Aby usunąć serwer, otwórz Rozliczenia.",
  "error.auth.deliveryTimeout":
    "{productName} nie zdołał na czas potwierdzić dostarczenia. Kod może jeszcze dotrzeć; sprawdź skrzynkę, zanim wyślesz go ponownie.",
  "error.auth.deliveryInterrupted":
    "Połączenie zakończyło się, zanim {productName} potwierdził dostarczenie. Sprawdź skrzynkę, aby nie wysyłać kolejnego kodu.",
  "error.auth.deliveryUnknown":
    "{productName} nie mógł potwierdzić, czy kod logowania został wysłany. Sprawdź skrzynkę, zanim wyślesz go ponownie.",
} as const satisfies PartialTranslation<typeof source>;
