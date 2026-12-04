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

## Kroki
1. Przed generowaniem narysuj plan domu w kratkach (piętra jedno pod drugim): gdzie ściany, drzwi, schody;
   sprawdź zasady 1–4 na planie, zanim wydasz kredyty.
2. Po generowaniu obejrzyj obraz z siatką 16 px: dziury w ścianach, przejścia, schody, kontury.
3. Zbuduj mapy (`tools/maps/build_*.gd`), potem `/kolizje` (mapa kolizji dla projektanta) i testy
   (`tests/maps/test_map_collisions.gd` sprawdza też, że każde wejście na mapę stawia bohatera na wolnej kratce).
4. `/zagraj-test`: przejdź drogą gracza (schody w górę i w dół, drzwi tam i z powrotem) i sprawdź, czy bohater
   staje tam, gdzie wynika z budynku.
5. Pokaż projektantowi plan i zrzuty.
