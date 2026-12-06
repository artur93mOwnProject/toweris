"""Rysuje ikonę obrony na karcie drużyny w walce (icon_shield) w pikselach (płatki kwiatu są z PixelLab).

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


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    for name, pattern in ICONS.items():
        icon(pattern).save(OUT / f"icon_{name}.png")


if __name__ == "__main__":
    main()
