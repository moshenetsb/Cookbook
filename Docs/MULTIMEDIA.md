# Multimedia: Wrap z kurczakiem

Stan na 21.11.2026.

- Film instruktażowy jest w `CookBook/Resources/wrap_chicken.mp4` (ok. 6,4 MB).
- Plik jest częścią aplikacji, więc działa bez internetu.
- Przy tworzeniu nowej bazy seeder kopiuje film osobno do każdego z 15 przykładowych
  przepisów. Kopie trafiają do `Application Support/CookBookMedia`; ścieżki w bazie
  są względne, więc nie zależą od zmiennej ścieżki kontenera iOS. Zajmuje to ok. 96 MB
  przy rozmiarze filmu 6,4 MB.
- Tak samo seeder kopiuje audio osobno do każdego przykładowego przepisu. Przy pliku
  WAV o rozmiarze ok. 2,1 MB zajmuje to dodatkowo ok. 30 MB.
- W istniejącej bazie dotychczasowa migracja nadal przypina film tylko do przykładowego
  „Wrapa z kurczakiem”. Nie odtwarza usuniętego przepisu, nie zastępuje własnego
  załącznika i nie przywraca filmu po późniejszym usunięciu.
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
Testy obejmują migrację filmu, ochronę własnych załączników i niezależne dodanie audio.
