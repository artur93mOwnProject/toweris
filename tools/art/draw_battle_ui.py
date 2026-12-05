"""Rysuje grafiki kwiatu walki (płatki, pąk, pierścień wyboru) i ikony komend w pikselach.

Uruchom z katalogu projektu: python3 tools/art/draw_battle_ui.py
Ikony są wzorami 9x9 ('x' biały, 'g' szary), skrypt dodaje ciemny kontur 1 px (płótno 11x11).
"""
from pathlib import Path
from PIL import Image

OUT = Path("assets/ui/flower")
OUTLINE = (16, 24, 48, 255)
WHITE = (255, 255, 255, 255)
GRAY = (176, 186, 214, 255)

ICONS = {
    "sword": """
.......xx
......xxx
.....xxx.
....xxx..
x..xxx...
.xxxx....
..xx.....
.xxxx....
xx..x....""",
    "star": """
....x....
....x....
...xxx...
..xxxxx..
xxxxxxxxx
..xxxxx..
...xxx...
....x....
....x....""",
    "shield": """
xxxxxxxxx
xxxxgxxxx
xxxxgxxxx
xxxxgxxxx
xxxxgxxxx
.xxxgxxx.
.xxxgxxx.
..xxxxx..
....x....""",
    "bag": """
...xxx...
..x...x..
...xxx...
.xxxxxxx.
xxxxxxxxx
xxxxgxxxx
xxxxxxxxx
xxxxxxxxx
.xxxxxxx.""",
    "flee": """
.........
....x....
....xx...
xxxxxxx..
xxxxxxxx.
xxxxxxx..
....xx...
....x....
.........""",
    "flame": """
....x....
...xx....
...xxx...
..xxxx.x.
.xxxgxxx.
.xxgggxx.
.xxgggxx.
..xxgxx..
...xxx...""",
    "drop": """
....x....
....x....
...xxx...
..xxxxx..
.xxxxxxx.
.xgxxxxx.
.xgxxxxx.
..xxxxx..
...xxx...""",
    "wind": """
..xxxxx..
.x.....x.
.....xx..
xxxxx....
.........
xxxxxxx..
.......x.
.....xx..
.........""",
}


def icon(pattern: str) -> Image.Image:
    rows = pattern.strip("\n").split("\n")
    img = Image.new("RGBA", (11, 11), (0, 0, 0, 0))
    filled = set()
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            if ch in "xg":
                img.putpixel((x + 1, y + 1), WHITE if ch == "x" else GRAY)
                filled.add((x + 1, y + 1))
    for x, y in list(filled):
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            n = (x + dx, y + dy)
            if n not in filled and 0 <= n[0] < 11 and 0 <= n[1] < 11:
                img.putpixel(n, OUTLINE)
    return img


def disc(size: int, radius: float, shade) -> Image.Image:
    """Krąg z konturem; `shade(dx, dy)` daje kolor wnętrza względem środka."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    c = (size - 1) / 2
    for y in range(size):
        for x in range(size):
            d = ((x - c) ** 2 + (y - c) ** 2) ** 0.5
            if d <= radius - 1:
                img.putpixel((x, y), shade(x - c, y - c))
            elif d <= radius:
                img.putpixel((x, y), OUTLINE)
    return img


def petal_shade(dx: float, dy: float):
    if dx + dy > 6:
        v = 160  # cień z prawej u dołu
    elif (dx + 4) ** 2 + (dy + 4) ** 2 < 8:
        v = 255  # odblask z lewej u góry
    else:
        v = 215
    return (v, v, v, 255)


def bud_shade(dx: float, dy: float):
    return (96, 122, 92, 255) if dx + dy > 3 else (126, 156, 116, 255)


def ring() -> Image.Image:
    size = 30
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    c = (size - 1) / 2
    for y in range(size):
        for x in range(size):
            d = ((x - c) ** 2 + (y - c) ** 2) ** 0.5
            if 12.5 <= d <= 14.0:
                img.putpixel((x, y), (255, 224, 102, 255))
            elif 11.5 <= d < 12.5 or 14.0 < d <= 14.9:
                img.putpixel((x, y), OUTLINE)
    return img


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    disc(24, 11.5, petal_shade).save(OUT / "petal_big.png")
    disc(24, 8.0, bud_shade).save(OUT / "bud_big.png")
    ring().save(OUT / "select_big.png")
    for name, pattern in ICONS.items():
        icon(pattern).save(OUT / f"icon_{name}.png")


if __name__ == "__main__":
    main()
