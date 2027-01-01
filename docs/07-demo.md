# Demo: co zostało do wydania (stan z 2027-01-01, gałąź `exam`)

Zakres: od nowej gry do licencji Cruxera, potem „Koniec dema” i napisy. [?]

## Zrobione
- [x] Cała fabuła od intra do końca rozdziału, z traktem między obozem a Wakabą [?]. Automat przeszedł od „Nowa gra” do napisów, a po dodaniu traktu od obozu do końca.
- [x] Testy 925/925, zapis i „Kontynuuj”, przegrane walki, oba warianty pary w labiryncie i trzy wybory przy Liściu.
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
   - Po założeniu strony wpisać jej adres w `scenes/intro/demo_end.tscn` (`feedback_url`) i zbudować paczki jeszcze raz.
8. [ ] Scalić `exam` z `main`.

## Znane braki, nie blokują
- Stolicy prawie nie widać z pierwszej krainy na mapie świata; na pustkowiu ostre zielone łaty.
- Zadania poboczne są tylko w Kohaku; w Wakabie ich nie ma.
- Grafiki tymczasowe: `art/TODO.md`.
- [x] Stara scenka w stolicy usunięta: jej kwestie `CAPITAL_*` grają teraz na trakcie do Wakaby (`scripts/world/road_meeting.gd`).
- Czas przejścia całego dema nie był mierzony.

## Balans do Twojej oceny (nic nie zmienione)
- Kandydat z młotem: automat na 5. poziomie przegrał 5 razy i wygrał dopiero na 7 (częściowo dlatego, że źle reaguje na zapowiedziany cios).
- Trzy nietoperze w drugiej sztolni potrafią zabić bohatera 4. poziomu; po przegranej wraca do autozapisu i traci część zagadki.
- Trakt daje najwyżej 29 PD, więc do Wakaby nadal wchodzi się na 5. poziomie.

## Poniedziałek: grafiki (PixelLab)
`art/TODO.md`, w tym punkt 13 (trakt).
