# Multimedia: Wrap z kurczakiem

Aktualizacja 16.12.2026 (stan zgodny z `main`).

- Film instruktażowy jest w `CookBook/Resources/wrap_chicken.mp4` (ok. 6,4 MB).
- Plik jest częścią aplikacji, więc działa bez internetu.
- Przy tworzeniu nowej bazy seeder przypisuje każdemu z 15 przykładów ścieżki
  `bundle:wrap_chicken.mp4` i `bundle:wrap_chicken.wav`. Pliki NIE są kopiowane
  (wcześniej 15 kopii zajmowało ok. 126 MB w `Application Support`).
- **Fallback:** `BundledRecipeMedia.attachment(for:of:)` zwraca własny załącznik przepisu,
  a gdy go nie ma, wspólny plik z pakietu. Dzięki temu film i audio działają w każdym
  przepisie: w przykładach, w nowych przepisach użytkownika i w bazie z wcześniejszej
  instalacji. Fallback nie zapisuje niczego w bazie.
- Własny film lub nagranie dodane w edycji przepisu ma pierwszeństwo przed fallbackiem
  i jest kopiowane do `Application Support/CookBookMedia` (ścieżka względna w bazie).
- Migracje `wrapChickenBundledVideoV1` / `AudioV1` dla starszej bazy nadal działają
  i nie zastępują własnych załączników.
- Otwórz przepis i dotknij **Obejrzyj film**.

## Audio

Nagranie z instrukcją jest w `CookBook/Resources/wrap_chicken.wav`
(WAV, PCM 16-bit, mono, 48 kHz, ok. 22 s).
W szczegółach przepisu wybierz **Instrukcja audio**, a następnie **Odtwórz**.

Ścieżka w bazie to `bundle:wrap_chicken.wav`. Niezależna migracja
`wrapChickenBundledAudioV1` uzupełnia istniejący przepis także po wcześniejszym
dodaniu filmu. Nie zastępuje własnego nagrania ani nie przywraca później usuniętego audio.

## Weryfikacja

Oba pliki otwierają się i dekodują do końca bez błędów (sprawdzone w FFmpeg).
Testy obejmują migrację filmu, ochronę własnych załączników, niezależne dodanie audio,
media dla każdego z 15 przykładów (`testFreshSeedAttachesBundledMediaToEverySampleRecipe`),
fallback dla przepisu bez załączników (`testRecipeWithoutMediaFallsBackToBundledFilesButKeepsOwnAttachment`),
odtwarzanie przez AVPlayer/AVAudioPlayer (`MediaPlaybackTests`) oraz test UI
otwierający film i audio dla Tostu z awokado. Wyniki: [WERYFIKACJA.md](WERYFIKACJA.md).
