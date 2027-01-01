"""Rzeczy z fabuły labiryntu: gruby korzeń, który trzyma Gora za nogę, i torba z bułkami Suzu.

Uruchomienie z katalogu projektu: python3 tools/art/make_labyrinth_props.py
"""
import math
from PIL import Image

OUT = "assets/objects/labyrinth"
BARK = ["1c0808", "3d0e0a", "571d0d", "6e2d0f", "8c4c29", "a1623c", "b27346"]  # jak w paint_world.py
MOSS = ["23572d", "4d9133", "72ae32"]
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def rgb(code):
    return tuple(int(code[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def root():
    """Wygięty pień korzenia z dwiema odnogami wbitymi w ziemię; światło z lewej góry."""
    img = Image.new("RGBA", (52, 30))
    for x in range(52):
        t = x / 51
        middle = 21 - 11 * math.sin(math.pi * t) ** 0.7 + 1.5 * math.sin(t * 13)
        half = 1.2 + 6.4 * math.sin(math.pi * t) ** 0.6
        for y in range(30):
            across = (y - middle) / half
            if abs(across) > 1:
                continue
            grain = math.sin(across * 9 + t * 17 + math.sin(t * 40) * 0.7)
            value = 0.62 - across * 0.42 - t * 0.12 + grain * 0.13 + (BAYER[y % 4][x % 4] / 16 - 0.5) * 0.12
            color = BARK[max(1, min(6, round(value * 6)))]
            if abs(across) > 1 - 1 / half:
                color = BARK[0]
            elif across + 0.25 * math.sin(x * 2.3) < -0.45 and math.sin(t * 21) + math.sin(t * 9 + 2) + 0.4 * math.sin(x * 1.9 + y * 2.7) > 0.7:
                color = MOSS[max(0, min(2, round(1.2 - across - t)))]
            img.putpixel((x, y), rgb(color))
    for start, lean in ((9, -1), (42, 1)):  # odnogi
        for step in range(11):
            for dx in range(-2, 3):
                x, y = round(start + lean * step * 0.45) + dx, 17 + step
                wide = 2 if step < 6 else 1
                if abs(dx) <= wide and 0 <= x < 52 and y < 29:
                    img.putpixel((x, y), rgb(BARK[0] if abs(dx) == wide else BARK[4 if dx * lean < 0 else 3]))
    img.save(f"{OUT}/trap_root.png")


def bag():
    rows = [
        "...oooo.........", "..obbBBoo.ooo...", ".obBBBdbooBBdo..", ".obBddooBBBddo..", "oooooopPoddoooo.", "opPPPPPPPPPPpdo.",
        "opPPPPPPPPPppdo.", "opPPlPPPPPPppdo.", ".oPPPlPPPPppdo..", ".opPPPPlPPppdo..", ".opPPPPPPpppdo..", "..oooooooooooo..",
    ]
    colors = {"o": "3a2114", "b": "f2c879", "B": "dc9a4a", "d": "a8622c", "p": "cda678", "P": "e9cfa3", "l": "b78d5f"}
    img = Image.new("RGBA", (len(rows[0]), len(rows)))
    for y, row in enumerate(rows):
        for x, key in enumerate(row):
            if key in colors:
                img.putpixel((x, y), rgb(colors[key]))
    img.save(f"{OUT}/bun_bag.png")


root()
bag()
