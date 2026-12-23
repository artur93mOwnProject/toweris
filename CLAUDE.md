# Toweris: jasne turowe RPG 2D (wspinaczka na szczyt Wielkiego Drzewa)

## Git
Projektant **sam robi commity i push**. AI nie commituje ani nie pushuje. Po pracy AI podaje gotowe komendy (git add z konkretnymi plikami, treść commita po angielsku w trybie rozkazującym) i sprawdza, czy nie ma danych wrażliwych.

Role: użytkownik jest **głównym projektantem**. AI proponuje opcje, pisze kod, prompty graficzne, liczy balans. Propozycje AI oznaczamy `[?]` dopóki projektant ich nie zatwierdzi. Komunikacja po polsku. Pracujemy małymi krokami.

## Dokumenty
- `docs/00-canon.md` — krótki kanon: tylko najważniejsze zatwierdzone decyzje (mało tekstu; aktualizuj, gdy zmienia się coś kluczowego)
- `docs/01-one-pager.md` — wizja, świat, bohater
- `docs/02-decyzje.md` — dziennik decyzji i otwarte pytania (aktualizuj po każdej decyzji)
- `docs/03-swiat.md` — szczegóły świata, fabuły i systemu bloom
- `docs/04-roadmap.md` — kolejność budowy (odhaczaj zrobione kroki)
- `docs/05-zasady-projektu.md` — zasady mechaniki (sety, bestiariusz), grafiki (80/20) i promocji

## Struktura
- `assets/tiles/` kafelki 16 px z Ninja Adventure (CC0), `assets/sprites/` postacie
- `art/SOURCES.md` rejestr pochodzenia grafik, `art/TODO.md` plan grafiki: co generujemy na nowo i w jakiej kolejności (nowa grafika tymczasowa = nowy wiersz)
- Nazwy plików po angielsku. Gra jest po angielsku: teksty w grze tylko przez klucze z `locale/translations.csv` (`tr("KLUCZ")`, nazwy postaci w `.tres` też jako klucze); kolumna `en` główna, `pl` i kolejne języki to tłumaczenia. Nowy tekst = nowy wiersz w CSV (en + pl).
- Komentarze w kodzie i dokumenty projektowe po polsku.
- Start od środka fabuły (tylko wersja deweloperska): `godot --path . -- --boss` wczytuje `data/dev_starts/boss.tres` (mapa, flagi, przedmioty, PD). Nowy punkt startu = nowy plik `.tres` w tym katalogu. Od razu w walce: `-- --fight` (slime, grzybek i dzik, wszystkie umiejętności) albo `-- --king`.

## Stack
Godot 4.7 (GDScript). Rozdzielczość 480×270, skalowanie całkowite, filtr nearest.

## Jakość kodu (piszemy jak profesjonaliści)
- **Jedna odpowiedzialność na plik/klasę** (SOLID). Lepiej więcej małych plików niż jeden duży. Logika gry
  (reguły, obliczenia, stan) w klasach `RefCounted`/`Resource` bez węzłów, żeby dało się ją testować;
  węzły i sceny tylko wyświetlają i przekazują wejście.
- **DRY:** powtarzający się kod (np. budowa okienek UI, kolory) trafia do wspólnej klasy (`scripts/ui/ui_style.gd`).
- **Dane w zasobach** (`.tres` w `data/`), nie w kodzie: statystyki, dialogi, przedmioty.
- **Luźne powiązania:** sygnały zamiast sięgania w głąb cudzych węzłów; autoloady tylko do stanu i usług
  globalnych (`Game`, `DialogueService`).
- **Typy statyczne** wszędzie (`var x: int`, `-> void`), `class_name` dla klas używanych w innych plikach,
  stałe zamiast magicznych liczb, nazwy po angielsku, komentarze `##` po polsku.
- **Testy:** każda nowa logika ma testy jednostkowe w `tests/` (skill `/testy`); widok sprawdza `/zagraj-test`, kolizje map `/kolizje` (wyjście z mapy tylko przejściami), shadery `/shader` (ruch o całe piksele, dithering, nagranie w grze), wnętrza i budynki `/wnetrza` (logika prawdziwego domu: zamknięte ściany, schody w tym samym miejscu na obu piętrach).
  Przed oddaniem pracy: `/godot-check` (uruchamia też testy). Przegląd zmian (`/code-review` na poziomie `low`, `/simplify`)
  tylko przy dużej zmianie (nowy system, wiele plików) albo na prośbę projektanta, bo uruchamia kilku podagentów.
- Gdy przy okazji widzę bałagan w starym kodzie, naprawiam go w małym kroku albo zgłaszam projektantowi.

## Oszczędzanie tokenów (limity dzienne i tygodniowe)
- Czytam fragmenty plików (`offset`/`limit`, `grep -n`), nie całe pliki; nie czytam ponownie tego, co już znam z rozmowy.
- Nie przeszukuję globalnie `*.tscn`, `.godot/`, `*.import`, `*.uid` ani `art/concepts/`; szukam w `scripts/`, `data/`, `tests/`.
- Długie wyjście (testy, import, logi gry) zapisuję do pliku w scratchpadzie i wyciągam `grep`/`tail` tylko błędy i podsumowanie.
- Zrzuty ekranu: najpierw sprawdzam tekstem (pozycje, logi, asercje), obraz na końcu; najwyżej 1–2 zrzuty na sprawdzenie,
  oglądam w skali 1× (bez powiększania); projektantowi wysyłam plik (`SendUserFile`) bez ponownego czytania.
- Podagentów i równoległych sesji używam tylko na wyraźną prośbę projektanta.
- Raporty krótkie: co zrobione, wynik testów, komendy git. Bez streszczania kodu i wklejania długich logów.
- Jedno zadanie = jedna sesja; po skończonym kroku proponuję projektantowi `/clear` albo nową sesję.
