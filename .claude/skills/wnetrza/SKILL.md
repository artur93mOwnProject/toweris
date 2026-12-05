---
name: wnetrza
description: Pilnuje, żeby budynki i wnętrza Toweris miały sens jak w prawdziwym domu – ściany zamknięte (bez dziur), drzwi i przejścia tylko tam, gdzie prowadzą do innego pomieszczenia, schody między piętrami w tym samym miejscu domu i wyglądające jak prawdziwe schody, piętra i pokoje do siebie pasują – i sprawdza grafikę z dobrymi konturami. Używaj przy każdym nowym lub zmienianym wnętrzu, budynku, schodach i drzwiach (create_room, inpaint, mapy w scenes/world/), zanim pokażesz projektantowi, że gotowe.
---

# /wnetrza: dom, który ma sens

Gra jest pixel artem, ale budynki trzymają logikę prawdziwego świata. Gracz od razu widzi dziurę w ścianie,
schody donikąd albo drzwi, które nie pasują do domu z zewnątrz.

## Zasady (zatwierdzone przez projektanta)
1. **Ściany są zamknięte.** Żadnych dziur ani otwartych przejść do nikąd. Przejście w ścianie istnieje tylko
   wtedy, gdy prowadzi do innego pomieszczenia albo na zewnątrz i jest w grze przejściem (`MapExit`).
   Kontury ścian, rogów i futryn są ciągłe i domknięte.
2. **Schody wyglądają jak prawdziwe schody:** jeden prosty bieg (albo bieg z podestem) wzdłuż ściany,
   stopnie równej szerokości, poręcz po otwartej stronie. Nie łączymy kawałków różnych schodów.
3. **Schody są w tym samym miejscu domu na obu piętrach.** Na dole bieg w górę, na górze dokładnie nad nim
   otwór w podłodze z poręczą i stopniami w dół. Wchodzi się z tej strony, z której bieg naprawdę się zaczyna
   (dół biegu na parterze, górny stopień na piętrze); po przejściu bohater staje przy drugim końcu tych samych
   schodów, przodem od schodów.
4. **Piętra i pokoje do siebie pasują.** Pokoje jednego domu mają ten sam obrys co dom z zewnątrz (piętro nad
   parterem), drzwi między pokojami są po obu stronach w tym samym miejscu, a pokój za drzwiami istnieje.
   Drzwi wejściowe wnętrza pasują do drzwi domu na mapie zewnętrznej.
5. **Meble stoją sensownie:** przy ścianach, nie blokują drzwi ani schodów, palenisko ma komin, łóżko stoi
   wezgłowiem przy ścianie. Kolizje mebli według `/kolizje`.
6. **Grafika spójna:** ten sam styl, kontur i paleta (`style_room_id` dla pokoi jednego domu); poprawki robimy
   inpaintem z maską tylko na zmieniany fragment, żeby reszta została piksel w piksel (meble wycięte jako obiekty
   muszą dalej pasować do tła).
7. **Po schodach widać ruch i wiadomo, gdzie wejść.** Schody budujemy `MapBuilder.add_stairs`, nie `add_exit`:
   - `walk_in` to kroki po stopniach po wejściu na przejście; bohater idzie po nich, ciemnieje i znika w głębi
     schodów (`StairWalk`, `Hero.walk`),
   - `arrival_walk` to kroki na drugim piętrze, od końca tych samych schodów do kratki przybycia; bohater
     wyłania się ze stopni i z nich schodzi,
   - trasy idą po narysowanych stopniach (w dół biegu na górze, w górę biegu na dole), zgodnie z zasadą 3,
   - na kratce wejścia stoi strzałka (`StairHint`, `assets/ui/stair_arrow.png`) skierowana w pierwszy krok
     `walk_in`; `add_stairs` dodaje ją sama,
   - wejście ma być widać też na samym rysunku: otwarty górny stopień bez ramy i poręczy na drodze, dolny stopień
     dostępny z podłogi. Strzałka tylko podpowiada, nie zastępuje rysunku.

## Jak robimy schody (zatwierdzone przez projektanta 2026-12-05)
Wzór: dom w `assets/rooms/house_ground` i `hero_room`; plan z przekrojem pokazuj projektantowi przed generowaniem.
- **Jeden prosty bieg w poziomie wzdłuż tylnej ściany**, ok. 5 kratek długości (prawdziwe ~15 stopni, ~3,5 m),
  szeroki na 1 kratkę. Nie robimy biegu w pionie ekranu ani krótkich „doklejonych” schodków.
- **Parter:** widać cały bieg. Dolny stopień leży na podłodze, kolejne wznoszą się po ścianie, a górny koniec
  znika w ciemnym otworze w suficie. Z przodu widać bok biegu. Nad biegiem nie ma okien ani obrazów.
- **Piętro:** dokładnie nad biegiem otwór w podłodze tej samej długości. Stopnie ciemnieją w głąb, poręcz z przodu
  i na niższym końcu, a wyższy koniec jest otwarty na podest (wolna kratka podłogi za górnym stopniem).
- **Wejścia w osi biegu:** na dole od strony dolnego stopnia, na górze z podestu za górnym stopniem; przybycia to
  te same schody od drugiej strony (zasada 3).
- **Grafika:** najpierw z pokoju usuwamy stare schody i to, co wisi nad biegiem (skrypt: kopia sąsiednich desek
  podłogi i ściany, bez kredytów), potem `inpaint_image_pro_flash` z maską tylko na miejsce schodów (9 generacji
  za piętro). `create_map_object` w trybie dopasowania stylu dał schody z boku i czarną plamę zamiast otworu,
  więc go nie używamy.
- **Do ponownego użycia:** schody są wmalowane w tło pokoju (bohater idzie po nich, więc są pod nim), a
  dodatkowo wycinamy je z przezroczystym tłem do `assets/objects/stairs/` (`stairs_flight.png`,
  `stairwell_opening.png`). W innym domu wklejamy je w czysty pokój (bieg w drugą stronę = odbicie w poziomie)
  zamiast generować od nowa.
- **Kratki, trasy i wysokości w jednym miejscu:** klasa w stylu `tools/maps/house_stairs.gd` (`HouseStairs`) z
  kratkami biegu, otworu, wejść i przybyć dla obu pięter; trasy mają wysokości (`StairWalk.lifts`), żeby bohater
  szedł po stopniach: na dole każdy krok wyżej (`RISE` jak stopnie na obrazie), na górze w głąb otworu (`SINK`).
  `tests/maps/test_house_stairs.gd` sprawdza, że bieg i otwór są w tym samym miejscu domu.

## Kroki
1. Przed generowaniem narysuj plan domu w kratkach (piętra jedno pod drugim): gdzie ściany, drzwi, schody;
   sprawdź zasady 1–4 na planie, zanim wydasz kredyty.
2. Po generowaniu obejrzyj obraz z siatką 16 px: dziury w ścianach, przejścia, schody, kontury.
3. Zbuduj mapy (`tools/maps/build_*.gd`), potem `/kolizje` (mapa kolizji dla projektanta) i testy
   (`tests/maps/test_map_collisions.gd` sprawdza też, że każde wejście na mapę stawia bohatera na wolnej kratce).
4. `/zagraj-test`: przejdź drogą gracza (schody w górę i w dół, drzwi tam i z powrotem) i sprawdź, czy bohater
   staje tam, gdzie wynika z budynku.
   Przejście po schodach nagraj (`film:nazwa,ms`), żeby było widać wchodzenie i schodzenie po stopniach.
5. Pokaż projektantowi plan i zrzuty.
