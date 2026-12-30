"""Dymki znaków: ramki (assets/ui/bubble/) w kolorach okien gry i znaki nad postaciami na mapie (assets/ui/marker/).
Znaki zamiarów w walce (assets/ui/intent_*.png) zostają te same, dostają tylko ramkę.

Uruchomienie: python3 tools/art/make_bubbles.py, potem --import
"""
from pathlib import Path

from PIL import Image

SIZE, HEIGHT = 15, 17
FRAMES = {  # obrys, papier, cień przy dolnym brzegu
    "calm": ("164c2d", "f1e3bf", "d9c692"),
    "danger": ("8e1f1a", "ffd9c2", "f0a58c"),
    "broken": ("a8740c", "fff2b8", "f0d070"),
    "guard": ("1f4f86", "dcecf8", "aecbe6"),
}
COLORS = {"g": "2f5a34", "l": "6fae4a", "L": "a6d86a", "r": "c23b35", "R": "ef7a5e", "y": "e2a21f", "Y": "ffd95a",
          "k": "3a2a20", "w": "fff8e2", "s": "6d7888", "S": "aab6c4", "b": "7a4a26", "p": "d86a8b", "P": "ffb3c6"}
MARKERS = {
    "main": ["...rrr...", "..rrRrr..", "..rrRrr..", "..rrRrr..", "...rrr...", "...rrr...", ".........", "...rrr...", "...rrr..."],
    "side": [".........", ".....ggg.", "...ggllg.", "..gllLlg.", ".gllLllg.", ".glLllg..", ".ggllg...", ".gggg....", "g........"],
    "turn_in": ["..pp.pp..", ".pPPpPPp.", ".pPPyPPp.", "..pyYyp..", ".pPPyPPp.", ".pPPpPPp.", "..pp.pp..", "....g....", "..ggg...."],
    "fight": ["S.......S", "sS.....Ss", ".sS...Ss.", "..sS.Ss..", "...sSs...", "..sS.Ss..", "yy.....yy", ".by...yb.", "b..y.y..b"],
    "rest": ["....r....", "..r.rr...", "..rrRr.r.", ".rrRRrrr.", ".rRYYRrr.", ".rRYwYRr.", "..rYwYr..", ".bbbbbbb.", "........."],
    "news": [".........", ".........", ".........", "kk.kk.kk.", "kk.kk.kk.", ".........", ".........", ".........", "........."],
}


def rgba(value: str) -> tuple[int, int, int, int]:
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def bubble(edge: str, paper: str, shade: str) -> Image.Image:
    image = Image.new("RGBA", (SIZE, HEIGHT))
    last = SIZE - 1
    for y in range(SIZE):
        for x in range(SIZE):
            corner = min(x, last - x) + min(y, last - y)
            if corner < 2:
                continue
            on_edge = min(x, last - x, y, last - y) == 0 or corner == 2
            image.putpixel((x, y), rgba(edge if on_edge else shade if y == last - 1 else paper))
    for y, columns in ((last, (6, 7, 8)), (last + 1, (6, 7, 8)), (last + 2, (7,))):  # ogonek
        for x in columns:
            image.putpixel((x, y), rgba(paper if x == 7 and y < last + 2 else edge))
    return image


def marker(rows: list[str]) -> Image.Image:
    image = Image.new("RGBA", (len(rows[0]), len(rows)))
    for y, row in enumerate(rows):
        for x, dot in enumerate(row):
            if dot != ".":
                image.putpixel((x, y), rgba(COLORS[dot]))
    return image


def main() -> None:
    for folder, images in (("bubble", {k: bubble(*v) for k, v in FRAMES.items()}), ("marker", {k: marker(v) for k, v in MARKERS.items()})):
        output = Path("assets/ui") / folder
        output.mkdir(parents=True, exist_ok=True)
        for name, image in images.items():
            image.save(output / f"{name}.png")


if __name__ == "__main__":
    main()
