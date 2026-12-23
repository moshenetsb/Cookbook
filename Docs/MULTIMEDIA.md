# Multimedia: Wrap z kurczakiem

- Film instruktażowy jest w `CookBook/Resources/wrap_chicken.mp4` (ok. 6,4 MB).
- Plik jest częścią aplikacji, więc działa bez internetu.
- Przy tworzeniu nowej bazy seeder kopiuje film osobno do każdego z 15 przykładowych przepisów. Kopie trafiają do `Application Support/CookBookMedia`; ścieżki w bazie są względne, więc nie zależą od zmiennej ścieżki kontenera iOS. Zajmuje to ok. 96 MB przy rozmiarze filmu 6,4 MB.
- Tak samo seeder kopiuje audio osobno do każdego przykładowego przepisu. Przy pliku WAV o rozmiarze ok. 2,1 MB zajmuje to dodatkowo ok. 30 MB.
- Otwórz przepis i dotknij **Obejrzyj film**.

## Audio

Nagranie z instrukcją jest w `CookBook/Resources/wrap_chicken.wav` (WAV, ok. 22 s).
W szczegółach przepisu wybierz **Instrukcja audio**, a następnie **Odtwórz**.

Ścieżka w bazie to `bundle:wrap_chicken.wav`. Własne nagranie pozostaje bez zmian, a dodanie lub usunięcie audio nie wpływa na przypisany film.

## Weryfikacja

Oba pliki otwierają się i dekodują do końca bez błędów (sprawdzone w FFmpeg).
Testy obejmują migrację filmu, ochronę własnych załączników i niezależne dodanie audio.
