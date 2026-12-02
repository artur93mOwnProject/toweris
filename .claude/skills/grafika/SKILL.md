---
name: grafika
description: Pisze prompt do PixelLab (postacie, potwory, przedmioty, kafelki) w spójnym stylu Toweris i rejestruje pochodzenie grafiki w art/SOURCES.md. Używaj, gdy potrzebna jest nowa grafika albo projektant dodał wygenerowane pliki.
---

# /grafika: prompty PixelLab w stylu Toweris

## Styl gry (trzymaj się go w każdym prompcie)
- Jasne, pogodne, kolorowe pixel art w duchu klasycznych Final Fantasy (SNES), widok z góry (top-down, lekko z ukosa jak Ninja Adventure).
- Postacie i potwory: **32 px**, kafelki/przedmioty: **16 px** (pasują do Ninja Adventure).
- Czarny lub bardzo ciemny kontur, prosty cieniowanie (2–3 tony), bez antyaliasingu, przezroczyste tło.
- Klimat zależy od piętra Studni: niżej chłodniejsze, przygaszone światło z góry; wyżej cieplej i jaśniej.
- Przyjazne, trochę zabawne proporcje (chibi, duża głowa) – zgodnie z bohaterem w `assets/sprites/hero/` (podgląd: `art/pixellab/hero/preview_on_grass.png`). Przed pisaniem promptu obejrzyj ten podgląd.

## Kroki
1. Ustal z projektantem: co to jest, na którym piętrze występuje, rola (NPC, potwór, boss, przedmiot, kafelek), czy potrzebne kierunki (4 lub 8) i animacje.
2. Napisz prompt **po angielsku** (PixelLab lepiej rozumie angielski), w bloku tekstowym gotowym do skopiowania, plus parametry:
   - rozmiar (32×32 / 16×16 / boss np. 64×64),
   - kierunki (south, east, north, west [+ ukosy]),
   - widok: `low top-down`, kontur: `single color black outline`, cieniowanie: `basic shading`, detal: `medium detail`.
   - jeśli to wariant istniejącej postaci, wskaż ją jako referencję stylu.
3. Pod promptem krótko po polsku: co ma wyjść i na co zwrócić uwagę przy wyborze wariantu.
4. Oznacz prompt `[?]` – to propozycja do zatwierdzenia.

## Po wygenerowaniu (gdy projektant wrzuci pliki)
- Surowe pliki z PixelLab → `art/pixellab/<nazwa>/`, wersje używane w grze → `assets/sprites/<nazwa>/` (postacie) lub `assets/tiles/` (kafelki). Nazwy plików po angielsku, małe litery, kierunki jak `south.png`, `north-east.png`.
- Dopisz wiersz do tabeli w `art/SOURCES.md`: plik/wzorzec, źródło (PixelLab, nazwa postaci i id, jeśli jest), licencja („wygenerowane”, CC0 itd.).
- Grafika z zewnątrz (nie PixelLab/Ninja Adventure) – zawsze zapytaj o licencję i zapisz ją; bez licencji nie dodajemy.
