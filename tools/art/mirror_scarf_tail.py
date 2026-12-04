"""Dorysowuje prawy koniec szalika w klatkach chodu bohatera w dół (PixelLab zgubił go w animacji).

Szalik bohatera ma dwa końce po obu stronach pleców (art/concepts/hero/hero_A1.jpeg). Prawy koniec
w klatce i = odbity lewy koniec z klatki w przeciwnej fazie kroku, więc końce kołyszą się na zmianę.
Rysuje tylko na przezroczystych pikselach (szalik jest za postacią).

Użycie:
    python3 tools/art/mirror_scarf_tail.py <wyjście_katalog> <klatka_0.png> ... <klatka_5.png>
Np. z surowych klatek:
    python3 tools/art/mirror_scarf_tail.py assets/sprites/hero/walk art/pixellab/hero_a/walk/south/frame_00{0..5}.png
Wyniki: <wyjście_katalog>/south_0.png ... south_5.png
"""

import os
import sys

from PIL import Image

MIRROR_SUM = 48  # x' = 48 - x: kontury końców szalika w postawie są w kolumnach 15 i 33
MIN_Y = 30  # lewy koniec szalika: poniżej pasa...
MAX_X = 16  # ...i na lewo od nóg


def main() -> None:
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(1)
    out_dir, paths = sys.argv[1], sys.argv[2:]
    frames = [Image.open(p).convert("RGBA") for p in paths]
    half = len(frames) // 2
    for i, frame in enumerate(frames):
        out = frame.copy()
        px, other = out.load(), frames[(i + half) % len(frames)].load()
        for y in range(MIN_Y, out.height):
            for x in range(MAX_X + 1):
                tx = MIRROR_SUM - x
                if other[x, y][3] and 0 <= tx < out.width and px[tx, y][3] == 0:
                    px[tx, y] = other[x, y]
        target = os.path.join(out_dir, f"south_{i}.png")
        out.save(target)
        print("OK", target)


if __name__ == "__main__":
    main()
