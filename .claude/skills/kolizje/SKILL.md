---
name: kolizje
description: Pilnuje kolizji na mapach Toweris – footprinty obiektów dopasowane do grafiki, szczelny brzeg mapy (wyjście tylko przejściami), dojście do każdego przejścia – i pokazuje projektantowi mapę z nałożonymi kolizjami. Używaj przy każdej zmianie mapy, obiektu na mapie (dom, drzewo, NPC) albo jego footprintu, zanim powiesz, że mapa jest gotowa.
---

# /kolizje: kolizje map pod kontrolą

## Zasady (zatwierdzone przez projektanta)
1. **Wyjście tylko przejściami.** Brzeg mapy jest szczelny: żadnych przerw między drzewami, krzakami czy ścianami;
   z mapy wychodzi się wyłącznie przez `MapExit` (ścieżki na brzegu, drzwi).
2. **Kolizja nie wystaje poza grafikę.** Footprint obiektu (`MapObject.footprint`) obejmuje tylko to, co stoi na ziemi
   (ściany, pień), nie dach ani koronę drzewa. Za budynek i za drzewa da się wejść; postać chowa się za nimi
   dzięki sortowaniu po Y.
3. **Do każdego przejścia da się dojść** ze startu bohatera, a start stoi na wolnej kratce.
4. **Każda blokada jest widoczna.** Zablokowana kratka ma na sobie coś, co widać (drzewo, krzak, ściana); żadnych
   niewidzialnych ścian na pustej trawie. Polany i podwórka nie wchodzą na pas brzegu (`WangMapBuilder.reserve`
   przycina je do środka mapy), a ścieżka bez wyjścia kończy się kilka kratek przed brzegiem, żeby zmieścił się las.

## Co pilnuje automatycznie
- Test `tests/maps/test_map_collisions.gd` (w `/godot-check` i `/testy`) sprawdza zasady 1 i 3 dla **każdej**
  mapy `scenes/world/*.tscn` z bohaterem. Czerwony test = mapa łamie zasadę; napraw mapę, nie test.
- Logika: `MapCollision` (`tools/maps/map_collision.gd`, odczyt kolizji ze sceny) i `MapReach` (zasięg, dziury w brzegu).
- Generatory plenerów (`WangMapBuilder` i pochodne): `seal_border()` zatyka brzeg krzakami, `report_leaks()` wypisuje dziury już przy budowie.

## Kroki przy zmianie mapy
1. Zmień mapę przez jej builder w `tools/maps/build_*.gd` (nie ręcznie w `.tscn`, jeśli mapa ma builder), przebuduj z `-- --force`.
   Nowa mapa plenerowa: `HillMapBuilder` (wzór: `build_forest.gd`): ścieżki, `settle_paths()`, `keep_clear()`, góry,
   `paint_ground()`, obiekty, `plant_south_edge()`, potem `fill_thicket()` albo `fill_woods()`, `seal_border(1)`, `report_leaks()`.
   Bez `forest_border()`, bo robi równą ramkę z drzew. Korona ma ok. 5 kratek wysokości: drzewo tuż pod kłodą,
   potworem albo drzwiami je zasłania, więc zostaw tam wolne miejsce (`OPEN_AREAS` w `build_forest.gd`).
2. Nowy obiekt: footprint tylko pod częścią stojącą na ziemi; otwory (`openings`) np. na drzwi z `MapExit`.
3. Wyrenderuj mapę kolizji (z oknem, wynik do scratchpadu; nakładka leży na grafice mapy, więc zwykły podgląd jest zbędny):
   ```bash
   godot --path . --script res://tools/render_map.gd -- res://scenes/world/<mapa>.tscn "<scratchpad>/map_collisions.png" --collisions
   godot --path . --script res://tools/render_map.gd -- res://scenes/world/<mapa>.tscn "<scratchpad>/map_collisions_2x.png" --collisions --scale=2
   ```
   Sam oglądam wersję 1× (mniej tokenów), projektantowi wysyłam 2× bez czytania jej.
   Czerwone = zablokowane, niebieskie = przejścia, żółte = dziury w brzegu. Konsola wypisuje `Dziury w brzegu` i `Przejścia bez dojścia`.
4. Najpierw przeczytaj konsolę (dziury, przejścia bez dojścia), potem obejrzyj mapę kolizji 1×: czy czerwone nie wystaje poza grafikę, czy da się obejść budynki, czy nie ma żółtych kratek
   i czy pod każdą czerwoną kratką coś widać (zasada 4; tego test nie sprawdzi, tylko oko).
5. Uruchom testy (`/godot-check`) i krótki `/zagraj-test` przy zmienionym miejscu (np. obejście domu, dojście do wyjścia).
6. **Zawsze** wyślij projektantowi mapę kolizji 2× (`SendUserFile`) z jednym zdaniem podpisu.

## Raport
- Co zmieniono w kolizjach, wynik testu `test_map_collisions`, dziury (powinno być: brak), oba obrazy.
