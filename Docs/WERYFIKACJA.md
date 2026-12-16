# Weryfikacja i testy CookBook (etap 3)

Dokument opisuje przeprowadzone testy, sposób ich uruchomienia i uzyskane wyniki.
Wersja dokumentu: 16.12.2026, dopasowana do aktualnego kodu na `main`.

## Podsumowanie wyników

| Data       | Środowisko                 | Zakres                                                      | Wynik                      | Dowód                                                 |
| ---------- | -------------------------- | ----------------------------------------------------------- | -------------------------- | ----------------------------------------------------- |
| 24.11.2026 | Windows, analiza statyczna | Składnia Swift, projekt Xcode, zasoby, 15 unikatowych zdjęć | PASS                       | `static-validation.json`, `TestyEtap3/static-run.log` |
| 25.11.2026 | Mac, symulator iOS 27.0    | 4 testy UI (wersja sprzed zmian UI)                         | PASS, 0 błędów             | `TestyEtap3/log-testy-UI-2026-11-25.txt`              |
| 16.12.2026 | Windows, analiza statyczna | Składnia wszystkich plików Swift po poprawkach testów       | PASS (brak błędów parsera) | —                                                     |
| —          | Mac, symulator             | 33 testy logiki/bazy/multimediów                            | **do wykonania**           | `.xcresult`                                           |
| —          | Mac, symulator             | 6 testów UI (wersja dopasowana do nowego UI)                | **do wykonania**           | `.xcresult`                                           |
| —          | Fizyczny iPhone            | Uruchomienie i scenariusze ręczne                           | **do wykonania**           | zrzuty / nagranie                                     |

Kontrola statyczna nie zastępuje kompilacji i XCTest. Wiersze „do wykonania”
uzupełnij po uruchomieniu testów na Macu; nie wpisuj PASS bez logu lub `.xcresult`.

## Zmiany w testach po aktualizacji UI (16.12.2026)

Interfejs na `main` zmienił się po 25.11.2026, dlatego dwa testy UI przestały pasować:

| Test                                                                                                              | Przyczyna                                                                                                                   | Poprawka                                                                                                                                |
| ----------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------- |
| `testFavoriteSwipeActionDoesNotOpenRecipeAndSynchronizesWithFavorites` (dawniej `testFavoriteButtonDoesNotOpen…`) | Serce nie jest już osobnym przyciskiem w wierszu listy, tylko akcją przesunięcia (swipe action) i przyciskiem w szczegółach | Test przesuwa wiersz w prawo, polubia przepis, sprawdza brak nawigacji, stan serca w szczegółach i usunięcie z Ulubionych               |
| `testDetailServingsDoNotOverwriteDefaults`                                                                        | `Stepper` zastąpiono własnymi przyciskami −/+                                                                               | Test używa przycisku „Zwiększ porcje” i sprawdza przeskalowaną ilość składnika (Tost: 2 kromki na porcję → 6 przy 3 porcjach, 8 przy 4) |

Dodano również:

- `MediaPlaybackTests` (2 testy): odtwarzanie wbudowanego MP4 przez `AVPlayer`
  i WAV przez `AVAudioPlayer`, w tym ponowne uruchomienie nagrania,
- `testFreshSeedAttachesBundledMediaToEverySampleRecipe`: każdy z 15 przykładów
  ma film i audio po pierwszej inicjalizacji bazy,
- `testRecipeWithoutMediaFallsBackToBundledFilesButKeepsOwnAttachment`: przepis bez
  załączników dostaje wspólne pliki (fallback), a własny załącznik ma pierwszeństwo

## Błędy znalezione podczas przeglądu kodu (16.12.2026)

| Błąd                                                                                    | Przyczyna                                                       | Poprawka                                                             | Test                                       |
| --------------------------------------------------------------------------------------- | --------------------------------------------------------------- | -------------------------------------------------------------------- | ------------------------------------------ |
| Porcje w szczegółach wracały do domyślnych po zmianie zakładki lub powrocie z gotowania | `onAppear` uruchamia się przy każdym ponownym pojawieniu widoku | Flaga `hasAppeared` – porcje ustawiane tylko przy pierwszym otwarciu | `testDetailServingsDoNotOverwriteDefaults` |
| Domyślne porcje w Ustawieniach można było ustawić do 100, a aplikacja obcinała je do 12 | Użycie `recipeRange` (1–100) zamiast `defaultRange` (1–12)      | Zakres `defaultRange`                                                | `testDefaultServingsStopAtTwelve`          |
| Brak pliku wideo/audio w pakiecie blokował start aplikacji                              | Seeder rzucał błąd                                              | Seedowanie przepisów bez mediów                                      | —                                          |

## Zakres testów automatycznych (39)

| Plik                                         | Liczba | Scenariusze                                                                                                                                                                                                                                                                                                                                              |
| -------------------------------------------- | ------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `CookBookTests/RecipeLogicTests.swift`       | 16     | Ilości polskie, ułamki, niepoprawne zapisy, skalowanie, ochrona przed zerowym mianownikiem, domyślne/bazowe porcje, precyzja, niezależność szkicu, walidacja pól, filtry, sortowanie, 15 poprawnych przykładów                                                                                                                                           |
| `CookBookTests/RecipePersistenceTests.swift` | 15     | Wielokrotne polubienie, trwały zapis, edycja tego samego obiektu, brak osieroconych składników, kaskada usuwania, brak zapisu błędnego szkicu, jednokrotna inicjalizacja, media dla każdego przykładu, fallback mediów, istniejąca baza, ponowne otwarcie bazy na dysku, rollback po odmowie zapisu, migracje filmu/audio, stabilność ścieżki załącznika |
| `CookBookTests/MediaPlaybackTests.swift`     | 2      | Odtwarzanie wbudowanego filmu i nagrania audio                                                                                                                                                                                                                                                                                                           |
| `CookBookUITests/RecipeFlowUITests.swift`    | 6      | Serce (swipe) bez nawigacji i synchronizacja z Ulubionymi, bieżące porcje vs. preferencja (także po zmianie zakładki i powrocie z gotowania), limit 12 domyślnych porcji, zachowanie szkicu przy zmianie ustawień, multimedia, komunikat walidacji                                                                                                       |

Testy jednostkowe działają w aplikacji-gospodarzu (`TEST_HOST`), więc mają dostęp
do zasobów pakietu. Testy UI uruchamiają aplikację z `COOKBOOK_UI_TESTING=1`:
osobna baza w pamięci i osobne `UserDefaults`, bez naruszania danych użytkownika.
Testy UI sprawdzają stan i interakcje; nie oceniają jakości animacji ani dźwięku.

## Jak uruchomić testy na Macu

1. Otwórz `CookBook.xcodeproj` w Xcode 27 (lub nowszym).
2. Wybierz schemat **CookBook** i symulator z iOS 27.0.
3. **Cmd+B**: zbuduj aplikację. Zanotuj błędy i ostrzeżenia.
4. **Cmd+U**: uruchom oba targety testowe. Oczekiwane: 39 testów, 0 błędów, 0 pominiętych.
5. W Report Navigatorze (Cmd+9) wyeksportuj wynik lub zachowaj `.xcresult`.
6. Uruchom aplikację **Cmd+R** i wykonaj scenariusze ręczne poniżej.
7. Uruchom na fizycznym iPhonie (iOS 27), wybierając własny Team do podpisu.

Alternatywnie: `bash Scripts/verify_on_mac.sh UDID_SYMULATORA` (bez argumentu
wyświetla listę symulatorów). Wynik trafia do `TestResults/<czas>/`.

## Ręczna kontrola ulubionych i animacji

- [ ] Wyszukaj Curry warzywne. Przesuń wiersz w prawo i dotknij serca: wiersz zostaje
      na liście, ikona zmienia się płynnie, szczegóły się nie otwierają.
- [ ] Otwórz szczegóły, przełącz serce kilka razy i wróć do listy. Stan jest jednakowy.
- [ ] Otwórz Ulubione, usuń polubienie. Wiersz znika z animacją, licznik maleje.
      Usunięcie ostatniego pokazuje ekran „Brak ulubionych”.
- [ ] Zamknij proces aplikacji i otwórz ją ponownie. Polubienia pozostają.
- [ ] Zmień porcje w szczegółach: liczba zmienia się z animacją.
- [ ] Włącz Dostępność → Ruch → Ogranicz ruch. Animacje są wyłączone, funkcje działają.

## Ręczna kontrola porcji

- [ ] Ustaw domyślne porcje na 3. Otwórz Orzo: 180 g / 2 × 3 daje **270 g**.
- [ ] Zmień bieżące porcje na 4 (przycisk +): Orzo pokazuje **360 g**. Ustawienia nadal pokazują 3.
- [ ] Przejdź do gotowania: nagłówek pokazuje 4, ilość Orzo wynosi 360 g.
- [ ] Wróć do listy i ponownie otwórz przepis: zaczyna od 3 i 270 g.
- [ ] Edytuj Orzo: liczba bazowa nadal wynosi 2, ilość 180 g.
- [ ] Nowy formularz zaczyna od 3. Zmień tytuł, przejdź do ustawień i ustaw 4.
      Rozpoczęty formularz zachowuje 3. Po Wyczyść → Odrzuć zmiany pokazuje 4.
- [ ] W ustawieniach minus przy 1 i plus przy 12 są wyłączone; kliknięcie jednego
      przycisku nie uruchamia drugiego. W szczegółach przyciski −/+ działają w zakresie 1–100.
- [ ] Po ponownym uruchomieniu aplikacji preferencja pozostaje zapisana.

## Pozostałe scenariusze odbioru

- [ ] Dodaj kompletny przepis, przejdź do wyszukiwania, otwórz go i uruchom ponownie aplikację.
- [ ] Edytuj tytuł, składnik, liczbę porcji i krok. Sprawdź kolejność po ponownym uruchomieniu.
- [ ] Anuluj edycję: dane oryginalne nie ulegają zmianie. Sprawdź potwierdzenie odrzucenia zmian.
- [ ] Usuń składnik i krok, dodaj nowe, zapisz. Nie ma starych ani podwójnych elementów.
- [ ] Niepoprawne ilości, brak nazwy, czasu, składników i kroków blokują zapis i mają komunikaty.
- [ ] Wywołaj usuwanie gestem, anuluj. Wiersz zostaje. Potwierdzenie usuwa go ze wszystkich list.
- [ ] Na testowej instalacji usuń wszystkie przepisy. Restart pozostawia pustą książkę.
- [ ] Wyszukaj „losos”, „cytryna”, kilka słów; połącz filtry, sprawdź sortowania i puste wyniki.
- [ ] Anulowanie arkusza filtrów nie stosuje zmian. Pokaż wyniki je stosuje.
- [ ] Wybierz zdjęcie, zapisz, zamknij aplikację. Zdjęcie pozostaje i ma poprawną orientację.
- [ ] Przepis dnia jest stabilny w ciągu dnia; po jego usunięciu wybierany jest inny.
- [ ] Sprawdź checklistę i postęp gotowania, powrót z komunikatu Smacznego.
- [ ] Sprawdź mały i duży iPhone, iPad, obrót, duży rozmiar tekstu, VoiceOver i klawiaturę.
- [ ] Multimedia: w kilku przykładach (np. Wrap, Tost) otwórz film i audio; sprawdź obraz,
      dźwięk, pauzę, przewijanie, koniec nagrania, wyjście z odtwarzacza i ponowne otwarcie.
- [ ] Dodaj nowy przepis bez multimediów: przyciski filmu i audio odtwarzają wspólne pliki.
- [ ] Dodaj własny film/audio w edycji przepisu, zapisz, uruchom ponownie aplikację i odtwórz.

## Wyniki do uzupełnienia po wykonaniu

| Data / urządzenie / iOS / Xcode | Scenariusz                       | PASS / FAIL / niewykonany | Dowód lub opis błędu |
| ------------------------------- | -------------------------------- | ------------------------- | -------------------- |
| —                               | Budowanie Debug i Release        | niewykonany               | —                    |
| —                               | 33 testy logiki/bazy/multimediów | niewykonany               | plik .xcresult       |
| —                               | 6 testów UI                      | niewykonany               | plik .xcresult       |
| —                               | Animacje i Ogranicz ruch         | niewykonany               | obserwacja/nagranie  |
| —                               | Urządzenie fizyczne              | niewykonany               | —                    |
| —                               | Odtwarzanie audio/wideo          | niewykonany               | obserwacja/nagranie  |

## Powtórzenie kontroli statycznej

Zainstaluj `tree-sitter`, `tree-sitter-swift`, `openstep-parser` i `Pillow`,
a następnie wykonaj `python Scripts/verify_project.py`.
Skrypt zapisuje tylko wynik analizy statycznej; nie oznacza kompilacji i XCTest jako wykonanych.

Multimedia: patrz [MULTIMEDIA.md](MULTIMEDIA.md).
