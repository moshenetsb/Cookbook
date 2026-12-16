# CookBook

**CookBook** to natywna aplikacja iOS napisana w **SwiftUI** i **SwiftData**.
Umożliwia przeglądanie i tworzenie przepisów, zarządzanie składnikami i krokami
gotowania, filtrowanie wyników oraz zapisywanie ulubionych.

Projekt działa na iPhone. Dane są przechowywane lokalnie na urządzeniu;
nie wymaga serwera ani konta użytkownika.

## Główne funkcje

- pięć zakładek: Start, Szukaj, Ulubione, Dodaj i Ustawienia,
- 15 przykładów dodawanych jednorazowo przy pierwszym uruchomieniu,
- przepis dnia na ekranie Start,
- wyszukiwanie tekstowe oraz filtry kategorii, diety i czasu przygotowania,
- sortowanie według nazwy, czasu, daty oraz dostępnych filtrów,
- dodawanie i edycja przepisów bez utraty ich identyfikatora,
- składniki wraz z ilością, jednostką i kolejnością,
- kroki przygotowania z listą kontrolną podczas gotowania,
- ulubione zsynchronizowane na liście i w ekranie szczegółów,
- skalowanie ilości składników w zakresie od 1 do 100 bieżących porcji,
- osobne bazowe porcje przepisu i domyślna preferencja porcji,
- własne zdjęcie przepisu oraz film i nagranie instruktażowe,
- kaskadowe usuwanie przepisu wraz z jego składnikami i krokami,
- obsługa błędu otwarcia magazynu oraz jawny rollback błędnego zapisu,
- zgodne z ustawieniami systemowymi ograniczenie animacji ruchu.

## Technologie i wymagania

- Swift, SwiftUI i SwiftData,
- Xcode 27 lub zgodne nowsze wydanie,
- macOS z obsługiwanym symulatorem iOS do uruchomienia i testów,
- brak zewnętrznych zależności i bibliotek instalowanych przez menedżera pakietów.

Projekt nie używa iCloud ani synchronizacji z zewnętrzną bazą danych.

## Schemat bazy danych

Model danych SwiftData tworzą trzy modele przechowywane:
`Recipe`, `Ingredient` i `PreparationStep`. Załącznik multimedialny
`MediaAttachment` nie jest osobną encją; zastępuje względną ścieżkę i nazwę
pliku posiadane przez przepis obiektem dostępnym w interfejsie użytkownika.

Usunięcie przepisu usuwa kaskadowo wszystkie powiązane składniki i kroki.

```mermaid
erDiagram
    RECIPE ||--o{ INGREDIENT : "zawiera"
    RECIPE ||--o{ PREPARATION_STEP : "ma kroki"

    RECIPE {
        UUID id PK
        String title
        String summary
        RecipeCategory category
        Diet diet
        Int preparationTime
        Difficulty difficulty
        Int servings
        String imageName
        Data imageData "opcjonalne, externalStorage"
        Bool isFavorite
        Date createdAt
        String videoPath "opcjonalne"
        String videoFileName "opcjonalne"
        String audioPath "opcjonalne"
        String audioFileName "opcjonalne"
    }

    INGREDIENT {
        UUID id PK
        String name
        Double amount "opcjonalne"
        String unit
        Int order
        UUID recipe FK "opcjonalne po stronie modelu"
    }

    PREPARATION_STEP {
        UUID id PK
        String title
        String instruction
        Int order
        UUID recipe FK "opcjonalne po stronie modelu"
    }
```

### Szczegóły modeli

| Encja                   | Najważniejsze pola i relacje                                                                                     |
| ----------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `Recipe`                | identyfikator, tytuł, opis, kategoria, dieta, czas, poziom trudności, porcje bazowe, zdjęcie i status ulubionych |
| `Recipe.ingredients`    | lista składników; relacja `cascade` do `Ingredient.recipe`                                                       |
| `Recipe.steps`          | lista kroków; relacja `cascade` do `PreparationStep.recipe`                                                      |
| `Ingredient.amount`     | opcjonalna wartość `Double`; brak wartości oznacza składnik bez liczbowej ilości                                 |
| `Ingredient.order`      | kolejność składników w ekranie edycji i szczegółach                                                              |
| `PreparationStep.order` | kolejność kroków przygotowania i gotowania                                                                       |

Podczas edycji formularz przechowuje kopię danych. Zmiana pola nie zapisuje od razu
modelu. Po przejściu walidacji aplikacja aktualizuje ten sam obiekt `Recipe`, zachowując
jego identyfikator, datę utworzenia i status ulubionych.

## Przechowywanie i załączniki

- baza SwiftData: lokalny magazyn aplikacji,
- zdjęcie: nazwa zasobu lub `Data` ze SwiftData z atrybutem `externalStorage`,
- film i audio: względne identyfikatory typu `bundle:nazwa-pliku` lub nazwa własnego pliku
  w `Application Support`,
- preferencje i stan pierwszej inicjalizacji: `UserDefaults`,
- przepis dnia i jego data: `UserDefaults`,
- testy UI: osobna baza w pamięci i osobny zestaw `UserDefaults`,
- testy trwałości: tymczasowy katalog na dysku.

Wbudowany film i nagranie audio (`wrap_chicken.mp4` / `.wav`) są wspólne dla wszystkich
przepisów. Przykłady wskazują je ścieżką `bundle:` (bez kopiowania plików), a przepis bez
własnego załącznika korzysta z nich jako fallback, także nowy przepis użytkownika.
Własny film lub nagranie dodane w edycji ma pierwszeństwo. Szczegóły: [MULTIMEDIA.md](Docs/MULTIMEDIA.md).

## Struktura katalogów

```text
CookBook/
  App/       uruchomienie aplikacji i konfiguracja SwiftData
  Components wspólne widoki, motyw i kontrolki
  Core/      filtry, szkic formularza, porcje i reguły logiki
  Models/    modele SwiftData i encje pomocnicze; Seeder/ dane przykładowe i inicjalizacja
  Resources/ zasoby filmu i nagrania
  Services/  zapis, rollback i import multimediów
  Views/     ekrany, formularz i odtwarzacz
CookBookTests/ testy logiki i trwałości
CookBookUITests/ testy przepływu interfejsu
Docs/       dokumentacja audytu i weryfikacji
Scripts/    kontrola statyczna i skrypty testowe
```

## Testy i dokumentacja

Projekt zawiera 39 testów XCTest: 16 testów logiki, 15 testów trwałości SwiftData,
2 testy odtwarzania multimediów oraz 6 testów UI. Opis, sposób uruchomienia
i wyniki są w [WERYFIKACJA.md](Docs/WERYFIKACJA.md).
Testy interfejsu mogą być uruchamiane z izolowaną bazą w pamięci i osobnymi
`UserDefaults`, dzięki czemu nie usuwają prywatnych danych użytkownika.

- [Struktura i działanie projektu](Docs/STRUKTURA_PROJEKTU.md)
- [Audyt i lista poprawek](Docs/AUDYT.md)
- [Weryfikacja i raporty testów](Docs/WERYFIKACJA.md)
- [Multimedia](Docs/MULTIMEDIA.md)
- [Maszynowy raport kontroli statycznej](Docs/static-validation.json)
