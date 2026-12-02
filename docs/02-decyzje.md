# Dziennik decyzji

## 2026-12-02
- Nowa gra zamiast Godsunder: jasna, weselsza, turowe RPG jak FF (projektant).
- Bohater zaczyna od poziomu 1 z mieczem i tarczą, tylko Atak; rozwój w klasy (projektant).
- Gra polega na wspinaczce z dna na powierzchnię, piętro = misje + boss (projektant).
- Widok: klasyczne 2D z góry, kafelki 16 px z Ninja Adventure (projektant).
- Bohater generowany w PixelLab, 32 px, pod kafelki 16 px (projektant).
- Nazwa gry: **Toweris** (tower + rise), wybrana przez projektanta; „Upwell” odpada, bo zajęte na Steamie.
- Świat jako gigantyczna wieża-Studnia w głąb ziemi [?] (propozycja AI).
- Ruch bohatera po kratkach (1 krok = 1 kafelek 16 px), klasycznie jak w FF (projektant).
- Kolejność budowy: chodzenie → kolizje i kamera → spotkanie z potworem → walka turowa → XP i poziom → strażnik i wyjście wyżej [?] (propozycja AI).
- Potwory widoczne na mapie zamiast losowych spotkań; gracz może je ominąć albo zaatakować (projektant).
- Potwory rosną z piętrami: piętro 1 klasyczne najsłabsze (slime), potem grzybek, na piętrze 2 np. wilk; później „szalejemy” z pomysłami (projektant).
- Ruch potworów: na start krążą losowo po kilku kratkach, później niektóre gonią lub uciekają [?] (propozycja AI).
- Drużyna: na razie bohater idzie sam, ale ekran walki ma od początku miejsce na maksymalnie 4 bohaterów jak w FF, w jednej prostej kolumnie po prawej (projektant).
- Pierwsza walka: tury po kolei (drużyna, potem potwory), jedna komenda Atak; wygrana usuwa potwora z mapy, przegrana wraca na start piętra z pełnym HP [?] (propozycja AI).
- Statystyki startowe: bohater 30 HP, atak 4–6; slime 12 HP, atak 1–3 [?] (propozycja AI).
- Wygląd okienek walki jest tymczasowy (prosty styl pierwszych FF); później własna ramka, pikselowa czcionka, kursor, tło piętra (projektant).
- PD i poziomy: łącznie 10 PD na poziom 2, 30 na 3, 60 na 4, 100 na 5 (5·(p−1)·p); slime daje 4 PD; bohater +6 max HP i +1 atak na poziom; awans leczy do pełna; PD dostają tylko żywi bohaterowie [?] (propozycja AI).
- Gra po angielsku; teksty przez klucze tłumaczeń (`locale/translations.csv`), polski od razu jako pierwsze tłumaczenie, kolejne języki później (projektant).
- Na razie język wymuszony na angielski (`locale/test="en"` w project.godot), wybór języka w menu później [?] (propozycja AI).
- Strażnik piętra 1: King Slime, wielki slime w koronie (projektant).
- Wyjście z piętra bez napisów: schody / pnącza / wejście do dużego drzewa, przejście prowadzi od razu na piętro 2 (projektant).
- King Slime: 36 HP, atak 2–5, 20 PD; stoi na drodze tuż przed wejściem do wielkiego drzewa u góry mapy [?] (propozycja AI).
- Piętro 2 na razie tymczasowe: ten sam układ lasu, cieplejsze światło, bez potworów; bohater pojawia się na dole drogi [?] (propozycja AI).
- Drużyna (HP, poziom, PD) przechodzi między piętrami w autoloadzie `Game` (projektant zatwierdził plan).

## Otwarte pytania
- Jak działa wybór klasy (w jednym momencie czy stopniowo)?
- Skąd dołączają kolejni bohaterowie drużyny (do 4)?
