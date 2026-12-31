# Demo: co zostało do wydania (stan z 2027-01-01, gałąź `exam`)

Zakres: od nowej gry do licencji Cruxera, potem „Koniec dema” i napisy. [?]

## Zrobione
- [x] Cała fabuła od intra do końca rozdziału, połączona (droga z obozu prowadzi do Wakaby).
- [x] Testy, przejścia w grze po kawałkach, zapis i „Kontynuuj”, przegrane walki.
- [x] Paczki Windows, macOS i Linux (`sh tools/export_demo.sh`, katalog `build/`); wersja na Maca startuje.
- [x] Szkic strony i zrzuty w `docs/itch/`.

## Przed wydaniem (projektant)
1. [ ] Przejść całą grę od „Nowa gra” do napisów jednym ciągiem, na prawdziwym sterowaniu. Automat sprawdził części, nie całość naraz.
2. [ ] Zatwierdzić albo poprawić propozycje `[?]` z egzaminu (`02-decyzje.md`).
3. [ ] Odsłuchać muzykę i efekty.
4. [ ] Uruchomić paczki na prawdziwym Windows i Linux.
5. [ ] Sprawdzić na prawdziwym padzie.
6. [ ] Zdecydować o numerze wersji (teraz 1.0) i czy wydać jako „Demo”.
7. [ ] Przejrzeć `docs/itch/page.md`, zrzuty i okładkę; opublikować.
8. [ ] Scalić `exam` z `main`.

## Znane braki, nie blokują
- Stolicy prawie nie widać z pierwszej krainy na mapie świata; na pustkowiu ostre zielone łaty.
- Zadania poboczne są tylko w Kohaku; w Wakabie ich nie ma.
- Grafiki tymczasowe: `art/TODO.md`.
- Nieużywana scenka w stolicy (`scenes/intro/capital.tscn`, `scripts/intro/capital_scene.gd`, klucze `CAPITAL_*`): usunąć albo wykorzystać.
- Czas przejścia całego dema nie był mierzony.
