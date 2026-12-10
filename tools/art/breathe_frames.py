"""Robi klatkę wdechu z postawy: głowa i barki 1 px w górę, stopy stoją (wydech = sama postawa).

Klasyczny oddech pixel art (decyzja projektanta 2026-12-10, zamiast szablonu PixelLab, który zmieniał
postać): wiersze nad linią klatki piersiowej idą 1 px w górę, a wiersz tuż nad linią zostaje
na miejscu, więc tułów i ręce wydłużają się o 1 px bez dziury.

Użycie:
    python3 tools/art/breathe_frames.py <wyjście_katalog> <kierunek>=<postawa.png> [...]
Np.:
    python3 tools/art/breathe_frames.py assets/sprites/hero/idle south=assets/sprites/hero/south.png
Wynik: <wyjście_katalog>/<kierunek>_inhale.png. Animacja idle w data/sprites/hero_frames.tres:
postawa i wdech na zmianę, po 0,8 s.
"""

import os
import sys

from PIL import Image

CHEST_Y = 25  # linia klatki piersiowej bohatera (płótno 48 px): wszystko nad nią unosi się
LIFT = 1  # o tyle pikseli unosi się góra postaci przy wdechu


def breathe(pose: Image.Image, lift: int) -> Image.Image:
    out = pose.copy()
    top = pose.crop((0, lift, pose.width, CHEST_Y))
    out.paste(top, (0, 0))
    return out


def main() -> None:
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(1)
    out_dir = sys.argv[1]
    os.makedirs(out_dir, exist_ok=True)
    for arg in sys.argv[2:]:
        direction, path = arg.split("=", 1)
        pose = Image.open(path).convert("RGBA")
        target = os.path.join(out_dir, f"{direction}_inhale.png")
        breathe(pose, LIFT).save(target)
        print("OK", target)


if __name__ == "__main__":
    main()
