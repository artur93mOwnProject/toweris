"""Rysuje drobiazgi sztolni bursztynu pikselami: pustą żyłę, grzybki, ikonę bursztynu i kręgi światła.
Kafelki, żyła, ludzie i potwory są z PixelLab (art/SOURCES.md).

Użycie (z katalogu projektu): python3 tools/art/build_hollow_art.py
"""

import os

from PIL import Image

OBJECTS = "assets/objects/hollow/"

AMBER_DARK, AMBER, AMBER_LIGHT = (200, 106, 24), (246, 164, 38), (255, 224, 120)

STUMP_HEIGHT = 9  # tyle dolnych pikseli kryształów zostaje po wydobyciu
STUMP_SHADE = (0.55, 0.45, 0.5)
SHROOM = [
    "................", "................", "................", "................", "................",
    "................", "................", "....oooo........", "...ocwcco.......", "..occcccwo..oo..",
    "..obbbbbbo.ocwo.", "...oottoo..obbo.", ".....tt.....tt..", "....ottto..otto.", ".....oo.....oo..",
    "................",
]
AMBER_ITEM = [
    "...ooooo...", "..ollhmmo..", ".ollhmmmmo.", "olhhmmmmmdo", "olhmmkmkmdo", "olmmmmkmmdo", "olmmmkkkmdo", "ommmmmkmddo",
    ".ommmmmddo.", "..omddddo..", "...ooooo...",
]
INK = {
    "o": (74, 34, 26), "l": AMBER_LIGHT, "m": AMBER, "d": AMBER_DARK, "h": (255, 250, 214), "k": (120, 58, 24),
    "s": (58, 42, 48), "S": (96, 74, 78), "c": (92, 214, 204), "w": (214, 255, 244), "b": (38, 128, 140),
    "t": (232, 214, 190),
}


def rgb(code: str) -> tuple[int, int, int]:
    return tuple(int(code[i:i + 2], 16) for i in (0, 2, 4))




def draw(rows: list[str], path: str) -> None:
    image = Image.new("RGBA", (len(rows[0]), len(rows)))
    for y, row in enumerate(rows):
        assert len(row) == len(rows[0]), (path, row)
        for x, key in enumerate(row):
            if key in INK:
                image.putpixel((x, y), INK[key] + (255,))
    image.save(path)


def draw_mined(source: str, target: str) -> None:
    """Wydobyta żyła: same nasady kryształów, przygaszone."""
    image = Image.open(source).convert("RGBA")
    bottom = image.getbbox()[3]
    result = Image.new("RGBA", image.size)
    for y in range(bottom - STUMP_HEIGHT, bottom):
        for x in range(image.width):
            r, g, b, a = image.getpixel((x, y))
            result.putpixel((x, y), tuple(int(v * s) for v, s in zip((r, g, b), STUMP_SHADE)) + (a,))
    result.save(target)


def draw_glow(path: str, size: int, color: tuple[int, int, int]) -> None:
    """Krąg światła w trzech stopniach z ditheringiem na granicach (dodawany do obrazu, bez rozmycia)."""
    image = Image.new("RGBA", (size, size), (0, 0, 0, 255))
    bayer = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]
    for y in range(size):
        for x in range(size):
            distance = ((x - size / 2 + 0.5) ** 2 + (y - size / 2 + 0.5) ** 2) ** 0.5 / (size / 2)
            level = max(0.0, 1.0 - distance) * 3
            step = min(int(level) + (1 if level % 1 > (bayer[y % 4][x % 4] + 0.5) / 16 else 0), 3)
            image.putpixel((x, y), tuple(v * step // 3 for v in color) + (255,))
    image.save(path)



def main() -> None:
    os.makedirs(OBJECTS, exist_ok=True)
    draw_mined(OBJECTS + "amber_vein.png", OBJECTS + "amber_vein_empty.png")
    draw(SHROOM, OBJECTS + "glow_shroom.png")
    draw(AMBER_ITEM, "assets/items/amber.png")
    draw_glow(OBJECTS + "glow_warm.png", 128, (92, 58, 26))
    draw_glow(OBJECTS + "glow_cool.png", 64, (14, 60, 62))


if __name__ == "__main__":
    main()
