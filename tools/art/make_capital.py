"""Stolica w zakończeniu dema (tymczasowo, art/TODO.md): bruk z kafelków trawa ↔ ścieżka i kandydaci w innych
kolorach niż mieszkańcy Erabary i Kohaku.

Uruchomienie z katalogu projektu: python3 tools/art/make_capital.py
"""
import colorsys
import os
from PIL import Image

GROUND = "assets/tiles/grass_path.png"
PAVING = "assets/tiles/grass_paving.png"
OUT = "assets/sprites/candidates"
TILE = 16
STONES = [(196, 186, 172), (184, 175, 164), (205, 196, 180), (177, 167, 158)]
JOINT = (158, 148, 142)
EDGE = (112, 102, 104)
# Nazwa: (postać, przesunięcie barwy ubrania, nasycenie).
CANDIDATES = {
    "red_hood": ("hunter", 230, 1.3),
    "green_shirt": ("man", 130, 0.8),
    "teal_boy": ("boy", 300, 1.0),
    "blue_hood": ("hunter", 75, 1.3),
    "red_miner": ("miner_woman", 180, 1.2),
    "violet_shirt": ("man", 270, 0.8),
    "blue_bard": ("bard", 110, 0.9),
}


def stone(x, y):
    """Bruk 8×4 px w cegiełkę; wzór powtarza się co kafelek."""
    row = (y % TILE) // 4
    shifted = (x + (4 if row % 2 else 0)) % TILE
    if y % 4 == 3 or shifted % 8 == 7:
        return JOINT
    base = STONES[(shifted // 8 + row * 3) % len(STONES)]
    return tuple(min(c + 12, 255) for c in base) if y % 4 == 0 else base


def paving():
    img = Image.open(GROUND).convert("RGBA")
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = img.getpixel((x, y))
            if a and r >= g:  # ziemia; zieleń zostaje trawą
                img.putpixel((x, y), (EDGE if r < 125 else stone(x, y)) + (a,))
    img.save(PAVING)


def recolor(c, turn, saturation):
    h, l, s = colorsys.rgb_to_hls(*[v / 255 for v in c[:3]])
    if c[3] == 0 or s < 0.15 or l < 0.08 or (12 <= h * 360 <= 52):  # skóra, włosy, skóry i metal bez zmian
        return c
    rgb = colorsys.hls_to_rgb((h + turn / 360) % 1, l, min(s * saturation, 1))
    return tuple(round(v * 255) for v in rgb) + (c[3],)


def main():
    paving()
    os.makedirs(OUT, exist_ok=True)
    for name, (person, turn, saturation) in CANDIDATES.items():
        for direction in ("south", "north", "east", "west"):
            img = Image.open(f"assets/sprites/npc_{person}/{direction}.png").convert("RGBA")
            img.putdata([recolor(c, turn, saturation) for c in img.get_flattened_data()])
            img.save(f"{OUT}/{name}_{direction}.png")


if __name__ == "__main__":
    main()
