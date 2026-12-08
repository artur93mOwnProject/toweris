---
name: grafika
description: Tworzy grafiki do Toweris w PixelLab (postacie, potwory, przedmioty, kafelki) w spójnym stylu – przez MCP pixellab (generuje, pobiera, podpina w grze) albo jako prompt do ręcznego wklejenia – i rejestruje pochodzenie w art/SOURCES.md. Używaj, gdy potrzebna jest nowa grafika, podmiana grafiki tymczasowej albo projektant dodał wygenerowane pliki.
---

# /grafika: grafiki PixelLab w stylu Toweris

## Styl gry (trzymaj się go w każdym prompcie)
- Jasne, pogodne, kolorowe pixel art w duchu klasycznych Final Fantasy (SNES), widok z góry (top-down, lekko z ukosa jak Ninja Adventure).
- Postacie: płótno **48 px**, postać ok. **39 px** wzrostu (skala bohatera „Toweris Hero A”, projektant 2026-12-04); kafelki/przedmioty: **16 px**.
- Czarny lub bardzo ciemny kontur, proste cieniowanie (2–3 tony), bez antyaliasingu, przezroczyste tło.
- Klimat zależy od piętra Studni: niżej chłodniejsze, przygaszone światło z góry; wyżej cieplej i jaśniej.
- Proporcje lekko chibi, ale smuklejsze, w duchu Octopath / Sea of Stars – zgodnie z bohaterem w `assets/sprites/hero/` (podgląd: `art/pixellab/hero_a/preview_sheet.png`). Przed pisaniem promptu obejrzyj ten podgląd.
- Wzorzec stylu w PixelLab: postać „Toweris Hero A” (id w `art/SOURCES.md`). Postacie w trybie `pro` z `style_character_id` tego bohatera; jeśli narzędzie pozwala podać referencję/obraz stylu, podawaj ją.

## Kroki
1. Ustal z projektantem: co to jest, na którym piętrze występuje, rola (NPC, potwór, boss, przedmiot, kafelek), czy potrzebne kierunki (4 lub 8) i animacje.
2. Napisz prompt **po angielsku** (PixelLab lepiej rozumie angielski) plus parametry:
   - rozmiar (postać 48×48 / kafelek 16×16 / boss np. 64×64 lub większy),
   - kierunki (south, east, north, west [+ ukosy]),
   - widok: `low top-down`, kontur: `single color black outline`, cieniowanie: `basic shading`, detal: `medium detail`.
3. Pod promptem krótko po polsku: co ma wyjść i na co zwrócić uwagę. Oznacz `[?]`.

## Generowanie przez MCP (gdy dostępne są narzędzia `mcp__pixellab__*`)
**Generowanie kosztuje kredyty projektanta – nigdy nie uruchamiaj bez jego wyraźnej zgody na konkretną grafikę.**
1. Sprawdź saldo (`get_balance`) i koszt narzędzia (w jego opisie). Pokaż projektantowi: prompt, parametry, koszt, saldo. Czekaj na „tak”.
2. Uruchom (postać/potwór: `create_character`; obiekt: `create_*_object`; kafelki: `create_topdown_tileset`). Zadania są w kolejce – czekaj narzędziem do czekania (`wait_for_jobs` / `get_character`), nie odpytuj w pętli co sekundę.
3. Pobierz wynik (linki z `get_character` itp.) przez `curl -sSfL -o` do `art/pixellab/<nazwa>/` (surowe, + `preview.png` jeśli jest). Sprawdź rozmiary PNG.
4. Sklej wszystkie kierunki w jeden arkusz, powiększ 2–3× NEAREST i obejrzyj go jednym Read (nie każdy kierunek osobno). Jeśli coś jest nie tak (zły kierunek, ucięte, inny styl), powiedz projektantowi, zanim użyjesz – kolejna próba to kolejne kredyty.
5. Skopiuj wersje do gry do `assets/sprites/<nazwa>/` (`south.png`, `east.png`, `north.png`, `west.png`) i podepnij je (np. podmień `placeholder.png` w scenie potwora; potwór ma jedną teksturę – na razie `south.png`, chyba że skrypt obsługuje kierunki).
6. `/godot-check`, potem krótki `/zagraj-test` z `start:x,y` obok nowej grafiki i zrzutem ekranu dla projektanta.
7. Zapisz id postaci/zadania z PixelLab w `art/SOURCES.md` (przyda się do animacji i wariantów).
8. W `art/TODO.md` (plan grafiki): grafika tymczasowa albo tania wersja → dopisz wiersz w swoim kroku (co, teraz, co zrobić, narzędzie, koszt); podmieniona → przenieś ją do „Gotowe”. Przed generowaniem sprawdź w planie, czy kolejność się zgadza (najpierw bohater jako wzorzec stylu).

## Bez MCP
Podaj prompt i parametry w bloku tekstowym do skopiowania; projektant wrzuca pliki do `art/pixellab/<nazwa>/`, dalej jak w krokach 4–7 powyżej.

## Porządek w plikach
- Surowe pliki z PixelLab → `art/pixellab/<nazwa>/`, wersje używane w grze → `assets/sprites/<nazwa>/` (postacie) lub `assets/tiles/` (kafelki). Nazwy po angielsku, małe litery, kierunki jak `south.png`, `north-east.png`.
- Wiersz w `art/SOURCES.md`: plik/wzorzec, źródło (PixelLab, nazwa i id), licencja („wygenerowane”, CC0 itd.). Grafikę tymczasową po podmianie usuń wraz z jej wierszem.
- Grafika z zewnątrz (nie PixelLab/Ninja Adventure) – zawsze zapytaj o licencję i zapisz ją; bez licencji nie dodajemy.
