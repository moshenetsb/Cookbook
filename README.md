# Cookbook

Natywna książka kucharska w SwiftUI ze stałym lokalnym zapisem SwiftData.
Projekt zachowuje konfigurację z main: Xcode 27, deployment target iOS 27.0, iPhone i iPad.

## Stan po naprawie mediów 25.11.2026

Log dostarczony z Maca potwierdza 4 zaliczone testy UI poprzedniej wersji.
Poprawiona wersja zawiera 31 testów logiki/integracji i 5 testów UI (łącznie 36).
Kontrole statyczne i dekodowanie plików mediów na Windows przeszły poprawnie.
**Kompilacja, nowe testy i odtwarzanie na iOS po tej poprawce wymagają weryfikacji na Macu.**

- [Naprawa mediów, aktualne wyniki i kroki przed oddaniem](Docs/NAPRAWA_MEDIA_2026-11-25.md)

- [Audyt i lista poprawek](Docs/AUDYT.md)
- [Struktura i działanie projektu](Docs/STRUKTURA_PROJEKTU.md)
- [Procedura testów i miejsce na wyniki z Maca](Docs/WERYFIKACJA.md)
- [Maszynowy raport kontroli statycznej](Docs/static-validation.json)

## Najważniejsze zachowania

- **Porcje:** ustawienie 1–12 określa początkową liczbę porcji w nowym przepisie
  i po otwarciu szczegółów. W szczegółach można wybrać 1–100 porcji na potrzeby
  bieżącego gotowania. Ta zmiana nie nadpisuje preferencji ani bazowych ilości w bazie.
  Edycja przepisu pokazuje jego własną bazową liczbę porcji.
- **Ulubione:** serce działa na liście i w szczegółach; zapis jest jawny, a przy
  błędzie stan jest cofany. Animacja uwzględnia ustawienie systemowe Ogranicz ruch.
- **Edycja i usuwanie:** przeciągnij wiersz w prawo. Usuwanie wymaga potwierdzenia.
  Edycja zachowuje tożsamość przepisu, datę utworzenia i polubienie.
- **Dane startowe:** 15 przykładowych przepisów dodaje się raz. Usunięcie całej
  książki nie powoduje odtworzenia przykładów przy kolejnym starcie.
- **Multimedia:** wybór własnego zdjęcia i załączników jest dostępny.
  Przyciski odtwarzania w każdej potrawie zawsze uruchamiają te same pliki
  `wrap_chicken.mp4` i `wrap_chicken.wav` z pakietu aplikacji, także offline.
  Szczegóły: [Multimedia](Docs/MULTIMEDIA.md).

Do końcowego zaliczenia pozostaje uruchomienie na urządzeniu iOS, udokumentowanie
wyników testów oraz sprawdzenie odtwarzania dołączonego filmu i audio.

## Pochodzenie

Baza robocza Main: `moshenetsb/Cookbook`.
Kontekst porównania: [scalenie SwiftData](https://github.com/moshenetsb/Cookbook/commit/25e1b3faa478107ca0e612b5994bc161e2fc8b11)
oraz [wcześniejsza integracja interfejsu](https://github.com/moshenetsb/Cookbook/commit/a52c75570b559d15fba37181c06e445f7b92a3f0).

## Schemat bazy danych

Dane przepisów są przechowywane lokalnie przez `SwiftData`. Usunięcie przepisu usuwa również powiązane składniki i kroki przygotowania.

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
        Data imageData
        Bool isFavorite
        Date createdAt
        String videoPath
        String videoFileName
        String audioPath
        String audioFileName
    }

    INGREDIENT {
        UUID id PK
        String name
        Double amount
        String unit
        Int order
        UUID recipe FK
    }

    PREPARATION_STEP {
        UUID id PK
        String title
        String instruction
        Int order
        UUID recipe FK
    }
```

##Wynik testów z 2.12.2026:

    t =     0.50s Set Up
    t =     0.51s Open moshenets-majerczak.CookBook
    t =     0.51s     Launch moshenets-majerczak.CookBook
    t =     1.14s         Setting up automation session
    t =     4.25s         Wait for moshenets-majerczak.CookBook to idle
    t =     7.87s Waiting 10.0s for "Szukaj" Button to exist
    t =     8.89s     Checking `Expect predicate `existsNoRetry == 1` for object "Szukaj" Button`
    t =     8.89s         Checking existence of `"Szukaj" Button`
    t =     9.18s Tap "Ustawienia" Button
    t =     9.18s     Wait for moshenets-majerczak.CookBook to idle
    t =     9.19s     Find the "Ustawienia" Button
    t =     9.27s     Check for interrupting elements affecting "Ustawienia" Button
    t =     9.40s     Synthesize event
    t =     9.95s     Wait for moshenets-majerczak.CookBook to idle
    t =    11.93s Tap "increaseDefaultServings" Button
    t =    11.93s     Wait for moshenets-majerczak.CookBook to idle
    t =    11.93s     Find the "increaseDefaultServings" Button
    t =    12.19s     Check for interrupting elements affecting "increaseDefaultServings" Button
    t =    12.32s     Synthesize event
    t =    12.62s     Wait for moshenets-majerczak.CookBook to idle
    t =    12.63s Tap "increaseDefaultServings" Button
    t =    12.63s     Wait for moshenets-majerczak.CookBook to idle
    t =    12.63s     Find the "increaseDefaultServings" Button
    t =    12.78s     Check for interrupting elements affecting "increaseDefaultServings" Button
    t =    12.90s     Synthesize event
    t =    13.20s     Wait for moshenets-majerczak.CookBook to idle
    t =    13.20s Tap "Dodaj" Button
    t =    13.20s     Wait for moshenets-majerczak.CookBook to idle
    t =    13.21s     Find the "Dodaj" Button
    t =    13.34s     Check for interrupting elements affecting "Dodaj" Button
    t =    13.45s     Synthesize event
    t =    13.75s     Wait for moshenets-majerczak.CookBook to idle
    t =    16.31s Tap "recipeTitle" TextField
    t =    16.31s     Wait for moshenets-majerczak.CookBook to idle
    t =    16.32s     Find the "recipeTitle" TextField
    t =    16.71s     Check for interrupting elements affecting "recipeTitle" TextField
    t =    16.85s     Synthesize event
    t =    17.15s     Wait for moshenets-majerczak.CookBook to idle
    t =    18.39s Type 'Mój szkic' into "recipeTitle" TextField
    t =    18.39s     Wait for moshenets-majerczak.CookBook to idle
    t =    18.41s     Find the "recipeTitle" TextField
    t =    18.62s     Check for interrupting elements affecting "recipeTitle" TextField
    t =    18.80s     Synthesize event
    t =    19.15s     Wait for moshenets-majerczak.CookBook to idle
    t =    19.15s Tap "Ustawienia" Button
    t =    19.15s     Wait for moshenets-majerczak.CookBook to idle
    t =    19.16s     Find the "Ustawienia" Button
    t =    19.36s     Check for interrupting elements affecting "gearshape" Button
    t =    19.54s     Synthesize event
    t =    19.84s     Wait for moshenets-majerczak.CookBook to idle
    t =    21.62s Tap "increaseDefaultServings" Button
    t =    21.62s     Wait for moshenets-majerczak.CookBook to idle
    t =    21.63s     Find the "increaseDefaultServings" Button
    t =    21.77s     Check for interrupting elements affecting "increaseDefaultServings" Button
    t =    21.88s     Synthesize event
    t =    22.19s     Wait for moshenets-majerczak.CookBook to idle
    t =    22.19s Tap "Dodaj" Button
    t =    22.19s     Wait for moshenets-majerczak.CookBook to idle
    t =    22.20s     Find the "Dodaj" Button
    t =    22.33s     Check for interrupting elements affecting "plus.circle" Button
    t =    22.44s     Synthesize event
    t =    22.75s     Wait for moshenets-majerczak.CookBook to idle
    t =    24.56s Find the "recipeTitle" TextField
    t =    24.77s Find the "recipeServings" TextField
    t =    24.96s Tap "Wyczyść" Button
    t =    24.96s     Wait for moshenets-majerczak.CookBook to idle
    t =    24.97s     Find the "Wyczyść" Button
    t =    25.16s     Check for interrupting elements affecting "Wyczyść" Button
    t =    25.35s     Synthesize event
    t =    25.66s     Wait for moshenets-majerczak.CookBook to idle
    t =    26.82s Tap "Odrzuć zmiany" Button
    t =    26.82s     Wait for moshenets-majerczak.CookBook to idle
    t =    26.84s     Find the "Odrzuć zmiany" Button
    t =    27.08s     Check for interrupting elements affecting "Odrzuć zmiany" Button
    t =    27.30s     Synthesize event
    t =    27.60s     Wait for moshenets-majerczak.CookBook to idle
    t =    28.01s Find the "recipeServings" TextField
/Users/stud/Downloads/Cookbook-final_v1.1/CookBookUITests/RecipeFlowUITests.swift:98: error: -[CookBookUITests.RecipeFlowUITests testDefaultsDoNotOverwriteAnInProgressDraft] : XCTAssertEqual failed: ("Optional("3")") is not equal to ("Optional("4")")
    t =    28.38s Tear Down
Test Case '-[CookBookUITests.RecipeFlowUITests testDefaultsDoNotOverwriteAnInProgressDraft]' failed (28.625 seconds).
Test Case '-[CookBookUITests.RecipeFlowUITests testDetailServingsDoNotOverwriteDefaults]' started.
    t =     0.00s Start Test at 2026-12-02 17:56:04.528
    t =     0.03s Set Up
    t =     0.03s Open moshenets-majerczak.CookBook
    t =     0.03s     Launch moshenets-majerczak.CookBook
    t =     0.03s         Terminate moshenets-majerczak.CookBook:3357
    t =     1.48s         Setting up automation session
    t =     4.45s         Wait for moshenets-majerczak.CookBook to idle
    t =     8.02s Waiting 10.0s for "Szukaj" Button to exist
    t =     9.05s     Checking `Expect predicate `existsNoRetry == 1` for object "Szukaj" Button`
    t =     9.05s         Checking existence of `"Szukaj" Button`
    t =     9.25s Tap "Ustawienia" Button
    t =     9.25s     Wait for moshenets-majerczak.CookBook to idle
    t =     9.25s     Find the "Ustawienia" Button
    t =     9.33s     Check for interrupting elements affecting "gearshape" Button
    t =     9.39s     Synthesize event
    t =     9.73s     Wait for moshenets-majerczak.CookBook to idle
    t =    11.57s Tap "increaseDefaultServings" Button
    t =    11.57s     Wait for moshenets-majerczak.CookBook to idle
    t =    11.58s     Find the "increaseDefaultServings" Button
    t =    11.78s     Check for interrupting elements affecting "increaseDefaultServings" Button
    t =    11.89s     Synthesize event
    t =    12.19s     Wait for moshenets-majerczak.CookBook to idle
    t =    12.19s Tap "increaseDefaultServings" Button
    t =    12.19s     Wait for moshenets-majerczak.CookBook to idle
    t =    12.20s     Find the "increaseDefaultServings" Button
    t =    12.32s     Check for interrupting elements affecting "increaseDefaultServings" Button
    t =    12.43s     Synthesize event
    t =    12.73s     Wait for moshenets-majerczak.CookBook to idle
    t =    12.73s Find the "defaultServingsValue" StaticText
    t =    12.87s Tap "Szukaj" Button
    t =    12.88s     Wait for moshenets-majerczak.CookBook to idle
    t =    12.88s     Find the "Szukaj" Button
    t =    13.00s     Check for interrupting elements affecting "magnifyingglass" Button
    t =    13.11s     Synthesize event
    t =    13.41s     Wait for moshenets-majerczak.CookBook to idle
    t =    15.40s Waiting 5.0s for "recipeSearch" TextField to exist
    t =    16.42s     Checking `Expect predicate `existsNoRetry == 1` for object "recipeSearch" TextField`
    t =    16.43s         Checking existence of `"recipeSearch" TextField`
    t =    16.68s Tap "recipeSearch" TextField
    t =    16.68s     Wait for moshenets-majerczak.CookBook to idle
    t =    16.69s     Find the "recipeSearch" TextField
    t =    16.81s     Check for interrupting elements affecting "recipeSearch" TextField
    t =    16.93s     Synthesize event
    t =    17.23s     Wait for moshenets-majerczak.CookBook to idle
    t =    17.58s Type 'Tost z awokado' into "recipeSearch" TextField
    t =    17.58s     Wait for moshenets-majerczak.CookBook to idle
    t =    17.59s     Find the "recipeSearch" TextField
    t =    17.81s     Check for interrupting elements affecting "recipeSearch" TextField
    t =    17.96s     Synthesize event
    t =    18.40s     Wait for moshenets-majerczak.CookBook to idle
    t =    18.40s Tap Button (First Match)
    t =    18.41s     Wait for moshenets-majerczak.CookBook to idle
    t =    18.41s     Find the Button (First Match)
    t =    18.53s     Check for interrupting elements affecting "recipe-71F80ACF-F701-4639-8927-040343DB3C5F" Button
    t =    18.65s     Synthesize event
    t =    18.95s     Wait for moshenets-majerczak.CookBook to idle
    t =    19.36s Find the "servingsStepper" Stepper
    t =    19.77s Find the "servingsStepper" Stepper
    t =    20.06s Tap Button (Element at index 1)
    t =    20.06s     Wait for moshenets-majerczak.CookBook to idle
    t =    20.08s     Find the Button (Element at index 1)
    t =    20.26s     Check for interrupting elements affecting "servingsStepper-Increment" Button
    t =    20.42s     Synthesize event
    t =    20.72s     Wait for moshenets-majerczak.CookBook to idle
    t =    20.73s Find the "servingsStepper" Stepper
    t =    20.92s Tap "Ustawienia" Button
    t =    20.92s     Wait for moshenets-majerczak.CookBook to idle
    t =    20.93s     Find the "Ustawienia" Button
    t =    21.10s     Check for interrupting elements affecting "gearshape" Button
    t =    21.27s     Synthesize event
    t =    21.57s     Wait for moshenets-majerczak.CookBook to idle
    t =    23.28s Find the "defaultServingsValue" StaticText
    t =    23.43s Tap "Szukaj" Button
    t =    23.43s     Wait for moshenets-majerczak.CookBook to idle
    t =    23.43s     Find the "Szukaj" Button
    t =    23.55s     Check for interrupting elements affecting "magnifyingglass" Button
    t =    23.67s     Synthesize event
    t =    23.96s     Wait for moshenets-majerczak.CookBook to idle
    t =    25.65s Find the "servingsStepper" Stepper
    t =    25.83s Tap Button (Element at index 0)
    t =    25.83s     Wait for moshenets-majerczak.CookBook to idle
    t =    25.83s     Find the Button (Element at index 0)
    t =    26.00s     Check for interrupting elements affecting "BackButton" Button
    t =    26.16s     Synthesize event
    t =    26.48s     Wait for moshenets-majerczak.CookBook to idle
    t =    27.04s Tap Button (First Match)
    t =    27.04s     Wait for moshenets-majerczak.CookBook to idle
    t =    27.05s     Find the Button (First Match)
    t =    27.17s     Check for interrupting elements affecting "recipe-71F80ACF-F701-4639-8927-040343DB3C5F" Button
    t =    27.30s     Synthesize event
    t =    27.60s     Wait for moshenets-majerczak.CookBook to idle
    t =    28.06s Find the "servingsStepper" Stepper
    t =    28.24s Tear Down
Test Case '-[CookBookUITests.RecipeFlowUITests testDetailServingsDoNotOverwriteDefaults]' passed (28.504 seconds).
Test Case '-[CookBookUITests.RecipeFlowUITests testEmptyRecipeShowsValidationInsteadOfSaving]' started.
    t =     0.00s Start Test at 2026-12-02 17:56:33.034
    t =     0.04s Set Up
    t =     0.04s Open moshenets-majerczak.CookBook
    t =     0.04s     Launch moshenets-majerczak.CookBook
    t =     0.04s         Terminate moshenets-majerczak.CookBook:3395
    t =     1.55s         Setting up automation session
    t =     4.49s         Wait for moshenets-majerczak.CookBook to idle
    t =     8.01s Waiting 10.0s for "Szukaj" Button to exist
    t =     9.04s     Checking `Expect predicate `existsNoRetry == 1` for object "Szukaj" Button`
    t =     9.04s         Checking existence of `"Szukaj" Button`
    t =     9.22s Tap "Dodaj" Button
    t =     9.22s     Wait for moshenets-majerczak.CookBook to idle
    t =     9.22s     Find the "Dodaj" Button
    t =     9.31s     Check for interrupting elements affecting "plus.circle" Button
    t =     9.38s     Synthesize event
    t =     9.73s     Wait for moshenets-majerczak.CookBook to idle
    t =    11.95s Find the "saveRecipe" Button
    t =    13.24s     Find the "saveRecipe" Button (retry 1)
    t =    14.39s     Find the "saveRecipe" Button (retry 2)
    t =    14.58s Swipe up Target Application 'moshenets-majerczak.CookBook'
    t =    14.58s     Wait for moshenets-majerczak.CookBook to idle
    t =    14.58s     Find the Target Application 'moshenets-majerczak.CookBook'
    t =    14.71s     Check for interrupting elements affecting "CookBook" Application
    t =    14.86s     Synthesize event
    t =    15.28s     Wait for moshenets-majerczak.CookBook to idle
    t =    17.37s Find the "saveRecipe" Button
    t =    17.58s Find the "saveRecipe" Button
    t =    17.77s Tap "saveRecipe" Button
    t =    17.77s     Wait for moshenets-majerczak.CookBook to idle
    t =    17.77s     Find the "saveRecipe" Button
    t =    17.94s     Check for interrupting elements affecting "saveRecipe" Button
    t =    18.10s     Synthesize event
    t =    18.41s     Wait for moshenets-majerczak.CookBook to idle
    t =    18.41s Waiting 5.0s for "recipeValidationSummary" Any to exist
    t =    19.42s     Checking `Expect predicate `existsNoRetry == 1` for object "recipeValidationSummary" Any`
    t =    19.43s         Checking existence of `"recipeValidationSummary" Any`
    t =    19.62s Checking existence of `"Dodaj przepis" NavigationBar`
    t =    19.79s Tear Down
Test Case '-[CookBookUITests.RecipeFlowUITests testEmptyRecipeShowsValidationInsteadOfSaving]' passed (20.043 seconds).
Test Case '-[CookBookUITests.RecipeFlowUITests testFavoriteButtonDoesNotOpenRecipeAndSynchronizesWithFavorites]' started.
    t =     0.00s Start Test at 2026-12-02 17:56:53.079
    t =     0.04s Set Up
    t =     0.04s Open moshenets-majerczak.CookBook
    t =     0.04s     Launch moshenets-majerczak.CookBook
    t =     0.04s         Terminate moshenets-majerczak.CookBook:3424
    t =     1.55s         Setting up automation session
    t =     4.50s         Wait for moshenets-majerczak.CookBook to idle
    t =     8.09s Waiting 10.0s for "Szukaj" Button to exist
    t =     9.10s     Checking `Expect predicate `existsNoRetry == 1` for object "Szukaj" Button`
    t =     9.11s         Checking existence of `"Szukaj" Button`
    t =     9.30s Tap "Szukaj" Button
    t =     9.30s     Wait for moshenets-majerczak.CookBook to idle
    t =     9.31s     Find the "Szukaj" Button
    t =     9.38s     Check for interrupting elements affecting "Szukaj" Button
    t =     9.45s     Synthesize event
    t =     9.79s     Wait for moshenets-majerczak.CookBook to idle
    t =    11.79s Waiting 5.0s for "recipeSearch" TextField to exist
    t =    12.81s     Checking `Expect predicate `existsNoRetry == 1` for object "recipeSearch" TextField`
    t =    12.81s         Checking existence of `"recipeSearch" TextField`
    t =    13.04s Tap "recipeSearch" TextField
    t =    13.04s     Wait for moshenets-majerczak.CookBook to idle
    t =    13.04s     Find the "recipeSearch" TextField
    t =    13.16s     Check for interrupting elements affecting "recipeSearch" TextField
    t =    13.28s     Synthesize event
    t =    13.57s     Wait for moshenets-majerczak.CookBook to idle
    t =    13.96s Type 'Curry warzywne' into "recipeSearch" TextField
    t =    13.96s     Wait for moshenets-majerczak.CookBook to idle
    t =    13.97s     Find the "recipeSearch" TextField
    t =    14.19s     Check for interrupting elements affecting "recipeSearch" TextField
    t =    14.34s     Synthesize event
    t =    14.78s     Wait for moshenets-majerczak.CookBook to idle
    t =    14.78s Waiting 5.0s for Button (First Match) to exist
    t =    15.81s     Checking `Expect predicate `existsNoRetry == 1` for object Button (First Match)`
    t =    15.81s         Checking existence of `Button (First Match)`
    t =    15.96s         Capturing element debug description
    t =    16.78s     Checking `Expect predicate `existsNoRetry == 1` for object Button (First Match)`
    t =    16.79s         Checking existence of `Button (First Match)`
    t =    16.92s         Capturing element debug description
    t =    17.85s     Checking `Expect predicate `existsNoRetry == 1` for object Button (First Match)`
    t =    17.85s         Checking existence of `Button (First Match)`
    t =    18.00s         Capturing element debug description
    t =    18.81s     Checking `Expect predicate `existsNoRetry == 1` for object Button (First Match)`
    t =    18.81s         Checking existence of `Button (First Match)`
    t =    18.95s         Capturing element debug description
    t =    19.79s     Checking `Expect predicate `existsNoRetry == 1` for object Button (First Match)`
    t =    19.79s         Checking existence of `Button (First Match)`
    t =    19.93s         Capturing element debug description
    t =    19.93s     Checking existence of `Button (First Match)`
    t =    20.03s Collecting debug information to assist test failure triage
    t =    20.03s     Requesting snapshot of accessibility hierarchy for app with pid 3449
/Users/stud/Downloads/Cookbook-final_v1.1/CookBookUITests/RecipeFlowUITests.swift:39: error: -[CookBookUITests.RecipeFlowUITests testFavoriteButtonDoesNotOpenRecipeAndSynchronizesWithFavorites] : XCTAssertTrue failed
    t =    20.21s Tear Down
Test Case '-[CookBookUITests.RecipeFlowUITests testFavoriteButtonDoesNotOpenRecipeAndSynchronizesWithFavorites]' failed (20.446 seconds).
Test Case '-[CookBookUITests.RecipeFlowUITests testMediaOpensForRecipeWithoutStoredAttachmentsAndReopens]' started.
    t =     0.00s Start Test at 2026-12-02 17:57:13.527
    t =     0.04s Set Up
    t =     0.04s Open moshenets-majerczak.CookBook
    t =     0.04s     Launch moshenets-majerczak.CookBook
    t =     0.05s         Terminate moshenets-majerczak.CookBook:3449
    t =     1.57s         Setting up automation session
    t =     4.48s         Wait for moshenets-majerczak.CookBook to idle
    t =     7.95s Waiting 10.0s for "Szukaj" Button to exist
    t =     8.96s     Checking `Expect predicate `existsNoRetry == 1` for object "Szukaj" Button`
    t =     8.97s         Checking existence of `"Szukaj" Button`
    t =     9.16s Tap "Szukaj" Button
    t =     9.16s     Wait for moshenets-majerczak.CookBook to idle
    t =     9.16s     Find the "Szukaj" Button
    t =     9.24s     Check for interrupting elements affecting "Szukaj" Button
    t =     9.31s     Synthesize event
    t =     9.65s     Wait for moshenets-majerczak.CookBook to idle
    t =    11.74s Waiting 5.0s for "recipeSearch" TextField to exist
    t =    12.76s     Checking `Expect predicate `existsNoRetry == 1` for object "recipeSearch" TextField`
    t =    12.76s         Checking existence of `"recipeSearch" TextField`
    t =    12.99s Tap "recipeSearch" TextField
    t =    12.99s     Wait for moshenets-majerczak.CookBook to idle
    t =    13.00s     Find the "recipeSearch" TextField
    t =    13.13s     Check for interrupting elements affecting "recipeSearch" TextField
    t =    13.24s     Synthesize event
    t =    13.54s     Wait for moshenets-majerczak.CookBook to idle
    t =    14.04s Type 'Tost z awokado' into "recipeSearch" TextField
    t =    14.04s     Wait for moshenets-majerczak.CookBook to idle
    t =    14.05s     Find the "recipeSearch" TextField
    t =    14.27s     Check for interrupting elements affecting "recipeSearch" TextField
    t =    14.42s     Synthesize event
    t =    14.86s     Wait for moshenets-majerczak.CookBook to idle
    t =    14.87s Tap Button (First Match)
    t =    14.87s     Wait for moshenets-majerczak.CookBook to idle
    t =    14.87s     Find the Button (First Match)
    t =    14.99s     Check for interrupting elements affecting "recipe-4AC26C86-45F8-404E-BBDE-2965B65E171F" Button
    t =    15.12s     Synthesize event
    t =    15.42s     Wait for moshenets-majerczak.CookBook to idle
    t =    15.71s Find the "Obejrzyj film" Button
    t =    16.06s Find the "Obejrzyj film" Button
    t =    16.38s Tap "Obejrzyj film" Button
    t =    16.38s     Wait for moshenets-majerczak.CookBook to idle
    t =    16.38s     Find the "Obejrzyj film" Button
    t =    16.56s     Check for interrupting elements affecting "Obejrzyj film" Button
    t =    16.72s     Synthesize event
    t =    17.02s     Wait for moshenets-majerczak.CookBook to idle
    t =    17.51s Waiting 10.0s for "videoPlayer" Any to exist
    t =    18.53s     Checking `Expect predicate `existsNoRetry == 1` for object "videoPlayer" Any`
    t =    18.53s         Checking existence of `"videoPlayer" Any`
    t =    18.79s Checking existence of `"Brak filmu" StaticText`
    t =    19.00s Tap "Gotowe" Button
    t =    19.00s     Wait for moshenets-majerczak.CookBook to idle
    t =    19.00s     Find the "Gotowe" Button
    t =    19.21s     Check for interrupting elements affecting "Gotowe" Button
    t =    19.41s     Synthesize event
    t =    19.72s     Wait for moshenets-majerczak.CookBook to idle
    t =    20.17s Tap "Instrukcja audio" Button
    t =    20.17s     Wait for moshenets-majerczak.CookBook to idle
    t =    20.18s     Find the "Instrukcja audio" Button
    t =    20.35s     Check for interrupting elements affecting "Instrukcja audio" Button
    t =    20.54s     Synthesize event
    t =    20.83s     Wait for moshenets-majerczak.CookBook to idle
<unknown>:0: warning: -[CookBookUITests.RecipeFlowUITests testMediaOpensForRecipeWithoutStoredAttachmentsAndReopens] :     AVAudioSession_iOS.mm:978   This method can lead to UI unresponsiveness if called on the main thread. Consider using the asynchronous activate/deactivate API instead for calls from the main thread.
    t =    20.89s Waiting 5.0s for "wrap_chicken.wav" StaticText to exist
    t =    21.91s     Checking `Expect predicate `existsNoRetry == 1` for object "wrap_chicken.wav" StaticText`
    t =    21.92s         Checking existence of `"wrap_chicken.wav" StaticText`
    t =    22.17s Waiting 10.0s for "Pauza" Button to exist
    t =    23.18s     Checking `Expect predicate `existsNoRetry == 1` for object "Pauza" Button`
    t =    23.18s         Checking existence of `"Pauza" Button`
    t =    23.43s Tap "Pauza" Button
    t =    23.43s     Wait for moshenets-majerczak.CookBook to idle
    t =    23.44s     Find the "Pauza" Button
    t =    23.65s     Check for interrupting elements affecting "Pauza" Button
    t =    23.84s     Synthesize event
    t =    24.13s     Wait for moshenets-majerczak.CookBook to idle
    t =    24.42s Tap "Odtwórz" Button
    t =    24.42s     Wait for moshenets-majerczak.CookBook to idle
    t =    24.43s     Find the "Odtwórz" Button
    t =    24.77s     Check for interrupting elements affecting "Odtwórz" Button
    t =    24.97s     Synthesize event
    t =    25.27s     Wait for moshenets-majerczak.CookBook to idle
    t =    25.27s Waiting 5.0s for "Pauza" Button to exist
    t =    26.30s     Checking `Expect predicate `existsNoRetry == 1` for object "Pauza" Button`
    t =    26.30s         Checking existence of `"Pauza" Button`
    t =    26.53s Tap "Gotowe" Button
    t =    26.53s     Wait for moshenets-majerczak.CookBook to idle
    t =    26.53s     Find the "Gotowe" Button
    t =    26.75s     Check for interrupting elements affecting "Gotowe" Button
    t =    26.96s     Synthesize event
    t =    27.27s     Wait for moshenets-majerczak.CookBook to idle
    t =    27.69s Find the "Obejrzyj film" Button
    t =    27.89s Find the "Obejrzyj film" Button
    t =    28.08s Tap "Obejrzyj film" Button
    t =    28.08s     Wait for moshenets-majerczak.CookBook to idle
    t =    28.08s     Find the "Obejrzyj film" Button
    t =    28.25s     Check for interrupting elements affecting "Obejrzyj film" Button
    t =    28.41s     Synthesize event
    t =    28.71s     Wait for moshenets-majerczak.CookBook to idle
    t =    29.13s Waiting 10.0s for "videoPlayer" Any to exist
    t =    30.14s     Checking `Expect predicate `existsNoRetry == 1` for object "videoPlayer" Any`
    t =    30.14s         Checking existence of `"videoPlayer" Any`
    t =    30.41s Checking existence of `"Brak filmu" StaticText`
    t =    30.61s Tap "Gotowe" Button
    t =    30.61s     Wait for moshenets-majerczak.CookBook to idle
    t =    30.61s     Find the "Gotowe" Button
    t =    30.83s     Check for interrupting elements affecting "Gotowe" Button
    t =    31.04s     Synthesize event
    t =    31.34s     Wait for moshenets-majerczak.CookBook to idle
    t =    31.77s Tap "Instrukcja audio" Button
    t =    31.77s     Wait for moshenets-majerczak.CookBook to idle
    t =    31.77s     Find the "Instrukcja audio" Button
    t =    31.94s     Check for interrupting elements affecting "Instrukcja audio" Button
    t =    32.10s     Synthesize event
    t =    32.40s     Wait for moshenets-majerczak.CookBook to idle
    t =    32.83s Waiting 5.0s for "wrap_chicken.wav" StaticText to exist
    t =    33.86s     Checking `Expect predicate `existsNoRetry == 1` for object "wrap_chicken.wav" StaticText`
    t =    33.87s         Checking existence of `"wrap_chicken.wav" StaticText`
    t =    34.12s Waiting 10.0s for "Pauza" Button to exist
    t =    35.13s     Checking `Expect predicate `existsNoRetry == 1` for object "Pauza" Button`
    t =    35.13s         Checking existence of `"Pauza" Button`
    t =    35.38s Tap "Pauza" Button
    t =    35.38s     Wait for moshenets-majerczak.CookBook to idle
    t =    35.38s     Find the "Pauza" Button
    t =    35.59s     Check for interrupting elements affecting "Pauza" Button
    t =    35.79s     Synthesize event
    t =    36.08s     Wait for moshenets-majerczak.CookBook to idle
    t =    36.10s Tap "Odtwórz" Button
    t =    36.10s     Wait for moshenets-majerczak.CookBook to idle
    t =    36.10s     Find the "Odtwórz" Button
    t =    36.34s     Check for interrupting elements affecting "Odtwórz" Button
    t =    36.53s     Synthesize event
    t =    36.82s     Wait for moshenets-majerczak.CookBook to idle
    t =    36.83s Waiting 5.0s for "Pauza" Button to exist
    t =    37.85s     Checking `Expect predicate `existsNoRetry == 1` for object "Pauza" Button`
    t =    37.85s         Checking existence of `"Pauza" Button`
    t =    38.09s Tap "Gotowe" Button
    t =    38.09s     Wait for moshenets-majerczak.CookBook to idle
    t =    38.10s     Find the "Gotowe" Button
    t =    38.30s     Check for interrupting elements affecting "Gotowe" Button
    t =    38.50s     Synthesize event
    t =    38.80s     Wait for moshenets-majerczak.CookBook to idle
    t =    39.22s Tear Down
Test Case '-[CookBookUITests.RecipeFlowUITests testMediaOpensForRecipeWithoutStoredAttachmentsAndReopens]' passed (39.546 seconds).
Test Suite 'RecipeFlowUITests' failed at 2026-12-02 17:57:53.072.
	 Executed 5 tests, with 2 failures (0 unexpected) in 137.165 (137.199) seconds
Test Suite 'CookBookUITests.xctest' failed at 2026-12-02 17:57:53.079.
	 Executed 5 tests, with 2 failures (0 unexpected) in 137.165 (137.206) seconds
Test Suite 'All tests' failed at 2026-12-02 17:57:53.080.
	 Executed 5 tests, with 2 failures (0 unexpected) in 137.165 (137.207) seconds

   
