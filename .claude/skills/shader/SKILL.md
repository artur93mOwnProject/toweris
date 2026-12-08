---
name: shader
description: Pisze i poprawia shadery Toweris (efekty na sprite'ach i ekranie: kołysanie, połysk, cienie, światło, błyski) tak, żeby zostały czystym pixel artem – ruch o całe piksele, dithering zamiast rozmycia, parametry w materiałach – i sprawdza je nagraniem w grze. Używaj przy każdym nowym lub zmienianym shaderze (.gdshader) i zanim zaproponujesz generowanie w PixelLab efektu, który da się zrobić w kodzie.
---

# /shader: efekty w pixel arcie

Shadery: `shaders/*.gdshader`, materiały: `data/materials/*.tres`. Gra rysuje w 480×270 (stretch mode viewport,
skala całkowita, filtr nearest), więc na ekranie nie ma pół pikseli.

## Zasady (zatwierdzone przez projektanta)
1. **Liczymy w pikselach tekstury.** `px = floor(UV / TEXTURE_PIXEL_SIZE)`, w świecie `floor(world_px)`.
   Przesunięcie zawsze o całe piksele (`ceil`/`floor`, potem `* TEXTURE_PIXEL_SIZE`). Ułamkowe przesunięcie
   i tak się nie wyświetli, a gładkie próbkowanie rozmywa pixel art.
2. **Ruszamy całe kształty, nie rzędy pikseli.** Fala liczona osobno dla każdego wiersza rozrywa grafikę na
   paski (tak „ucinało” korony drzew). Faza na obiekt (`MODEL_MATRIX`), jedno przesunięcie dla całej ruchomej
   części (np. korona nad `rooted_from`, pień stoi).
3. **Miękkie przejścia ditheringiem** (macierz Bayera 4×4 jak w `cloud_shadows.gdshader`), nie gradientem
   z półprzezroczystością na krawędzi.
4. **Parametry w materiale `.tres`** w `data/materials/` (np. `sway_tree.tres`, `guard_sheen.tres`), wspólnym dla
   wielu obiektów; w kodzie i scenach tylko odwołanie do materiału. Uniformy z komentarzem po polsku (jednostka:
   piksele, sekundy).
5. **Pauza:** `TIME` w shaderze płynie też w pauzie i dialogu. Przy każdym efekcie zdecyduj, czy to w porządku
   (wiatr może wiać w dialogu); jeśli nie, steruj uniformem z węzła, który się pauzuje.
6. **Najpierw shader, potem PixelLab.** Prosty efekt (połysk, błysk, odcień, kołysanie, oddech) robimy w kodzie
   za 0 generacji. Generowanie proponujemy dopiero, gdy shader nie wystarczy (nowy kształt, nowa poza).
7. **`COLOR` w `fragment` to już tekstura × modulate** (Godot 4). Zaczynamy od `vec4 base = COLOR;`, nigdy
   `texture(TEXTURE, UV) * COLOR`: to mnoży teksturę przez siebie i przyciemnia kolory (kwadrat; złapane 2026-12-05
   na połysku pancerza). `texture(TEXTURE, ...)` tylko przy próbkowaniu w innym miejscu (np. przesunięcie w
   `wind_sway`), wtedy razy modulate z wierzchołka, jeśli efekt ma go zachować. Sprawdzenie: kolor piksela sprite'a
   z shaderem = kolor z pliku PNG.

## Kroki
1. Napisz shader i materiał według zasad; podepnij materiał w scenie albo w kodzie (włączanie/wyłączanie efektu
   przez `material = ... / null`, jak połysk pancerza w `battle.gd`).
2. `/godot-check` (import łapie błędy kompilacji shadera).
3. **Sprawdź nagraniem, nie jednym zrzutem** (`/zagraj-test` z `film:nazwa,2000`): sklej kolejne klatki
   z wycinkiem wokół efektu w jeden pasek (najwyżej 6–8 klatek), powiększ 2× NEAREST i obejrzyj raz. Szukaj: rozjeżdżania na paski,
   półprzezroczystych krawędzi, skoków przy zapętleniu, efektu widocznego tam, gdzie nie powinien.
   Efekt cykliczny (np. połysk co kilka sekund) znajdź w nagraniu po zmianie jasności wycinka.
4. Pokaż projektantowi pasek klatek albo GIF (SendUserFile) z jednym zdaniem podpisu.

## Raport
- Co robi efekt, gdzie jest podpięty, jakie parametry można stroić w materiale.
- Wynik nagrania krótko po polsku; jeśli coś się rozjeżdża, najpierw sprawdź zasady 1–2.
