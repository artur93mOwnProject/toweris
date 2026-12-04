# Toweris: jasne turowe RPG 2D (wspinaczka z dna Studni na powierzchnię)

## Git
Projektant **sam robi commity i push**. AI nie commituje ani nie pushuje. Po pracy AI podaje gotowe komendy (git add z konkretnymi plikami, treść commita po angielsku w trybie rozkazującym) i sprawdza, czy nie ma danych wrażliwych.

Role: użytkownik jest **głównym projektantem**. AI proponuje opcje, pisze kod, prompty graficzne, liczy balans. Propozycje AI oznaczamy `[?]` dopóki projektant ich nie zatwierdzi. Komunikacja po polsku. Pracujemy małymi krokami.

## Dokumenty
- `docs/00-canon.md` — krótki kanon: tylko najważniejsze zatwierdzone decyzje (mało tekstu; aktualizuj, gdy zmienia się coś kluczowego)
- `docs/01-one-pager.md` — wizja, świat, bohater
- `docs/02-decyzje.md` — dziennik decyzji i otwarte pytania (aktualizuj po każdej decyzji)
- `docs/03-swiat.md` — szczegóły świata, fabuły i systemu bloom
- `docs/04-roadmap.md` — kolejność budowy (odhaczaj zrobione kroki)

## Struktura
- `assets/tiles/` kafelki 16 px z Ninja Adventure (CC0), `assets/sprites/` postacie
- `art/SOURCES.md` rejestr pochodzenia grafik
- Nazwy plików po angielsku. Gra jest po angielsku: teksty w grze tylko przez klucze z `locale/translations.csv` (`tr("KLUCZ")`, nazwy postaci w `.tres` też jako klucze); kolumna `en` główna, `pl` i kolejne języki to tłumaczenia. Nowy tekst = nowy wiersz w CSV (en + pl).
- Komentarze w kodzie i dokumenty projektowe po polsku.

## Stack
Godot 4.7 (GDScript). Rozdzielczość 480×270, skalowanie całkowite, filtr nearest.
