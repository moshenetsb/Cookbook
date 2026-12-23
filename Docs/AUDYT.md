# Przegląd kodu CookBook po scaleniu gałęzi

Data: 21.11.2026. Po scaleniu naszych gałęzi sprawdziliśmy kod na `main` pod kątem
wymagań kursu, a szczególnie ulubione, animacje i porcje. Audio i wideo dodaliśmy później
(patrz [MULTIMEDIA.md](MULTIMEDIA.md)).

## Znalezione problemy i wprowadzone poprawki

| Obszar | Jak było | Co zmieniliśmy |
| --- | --- | --- |
| Porcje w szczegółach | Stepper bezpośrednio zmieniał `@AppStorage`, czyli globalne ustawienie | Lokalny `@State`, początkowo z preferencji. Zakres szczegółów 1–100 odpowiada zakresowi przepisu |
| Domyślne porcje | Ograniczanie wartości było powielone, karty mogły pokazywać inną wartość niż szczegóły | Wspólna normalizacja 1–12, inicjalizacja przy starcie, zachowanie rozpoczętego szkicu |
| Ulubione | Osobny zapis z gestu, mała zmiana skali tylko w szczegółach, brak widocznego serca w wierszu | Wspólny zapis, serce obok linku, efekt bounce po udanym zapisie, animowane znikanie z Ulubionych |
| Edycja | Usuwanie modelu Recipe i wstawianie nowego z tym samym UUID | Aktualizacja tego samego obiektu oraz zachowanie identyfikatorów istniejących składników i kroków |
| Dokładność | Edytor wykorzystywał ilość zaokrągloną na potrzeby wyświetlania | Pełna wartość Double w formularzu, także bardzo małe liczby |
| Walidacja ilości | Nieprawidłowy zapis mógł zostać uznany za liczbę i jednostkę, np. `1/2/3` | Odrzucanie separatorów i błędnych ułamków; testy przypadków brzegowych |
| Baza startowa | Każda pusta baza otrzymywała ponownie 15 przykładów | Flaga udanej inicjalizacji w UserDefaults; brak odtwarzania po celowym wyczyszczeniu książki |
| Błąd startu bazy | `fatalError` kończył aplikację | Ekran błędu z ponowieniem, bez usuwania bazy i bez pozornego zapisu w pamięci |
| Usuwanie z listy | Destrukcyjna rola przycisku gestu już przed potwierdzeniem | Rola destrukcyjna dopiero w potwierdzeniu; brak optymistycznego znikania przy anulowaniu |
| Ustawienia | Dwa przyciski w wierszu Form z domyślnym stylem | Jawny styl borderless, niezależne cele dotyku i identyfikatory testów |
| Załączniki | Baza wskazywała pliki z katalogu tymczasowego i przechowywała ścieżkę kontenera | Application Support, względna nazwa własnego pliku, sprzątanie nieużywanych kopii po zapisie/anulowaniu/usunięciu |
| Tożsamość załącznika | Odczyt właściwości tworzył nowe UUID | Stabilny identyfikator na podstawie przepisu |
| Testy | Puste szablony XCTest | 26 testów logiki/bazy, 4 UI, wspólny schemat i skrypt uruchamiania |
| Teksty | Literówki „przypis/przypisy”, opis danych jako sesji | Poprawiona odmiana i opis trwałego zapisu na urządzeniu |

## Zgodność z wymaganiami kursu

Podstawa: `Aplikacje_mobilne_na_platformę_iOS_2026.pdf`.

| Wymaganie | Stan |
| --- | --- |
| Co najmniej 15 obrazów/zdjęć | 15 różnych plików zdjęć potraw, dodatkowo logo i 3 warianty ikony |
| Ekrany aplikacji | Start, wyszukiwanie, filtry, ulubione, formularz, szczegóły, gotowanie, ustawienia i odtwarzacz |
| Animacja | Efekt serca i przejście listy są w aplikacji |
| Film i audio | Dodane, opis w `MULTIMEDIA.md` |
| Opis struktury | `STRUKTURA_PROJEKTU.md` |
| Opis testów i wyniki | `WERYFIKACJA.md` |
| Uruchomienie na urządzeniu iOS | Do zrobienia przed oddaniem |

## Z czego korzystaliśmy

- [Apple: ModelContext i rollback](https://developer.apple.com/documentation/swiftdata/modelcontext)
- [Apple: symbolEffect z wartością wyzwalającą](https://developer.apple.com/documentation/swiftui/view/symboleffect(_:options:value:))
- [Swift: SE-0466, domyślna izolacja MainActor](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0466-control-default-actor-isolation.md)

Kopiowanie pliku jest funkcją `nonisolated`, ponieważ jest wywoływane w `Task.detached`;
modele i zapis SwiftData pozostają obsługiwane na MainActor.
