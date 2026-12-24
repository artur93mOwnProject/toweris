"""Składa grafikę sztolni bursztynu bez generowania: przemalowuje kafelki pleneru (trawa -> ubita ziemia,
korzeń -> ciemne drewno z żyłami bursztynu), rysuje kryształy, grzybki i ikonę bursztynu
i przebarwia dwie postacie z wioski oraz dzika.

Użycie (z katalogu projektu): python3 tools/art/build_hollow_art.py
"""

import colorsys
import os

from PIL import Image

TILES = "assets/tiles/"
OBJECTS = "assets/objects/hollow/"
SPRITES = "assets/sprites/"

# Trawa -> ziemia, od najciemniejszej do najjaśniejszej.
FLOOR = {
    "23572d": "5b3a30", "3d7e32": "6d4738", "449f46": "7a5140", "4d9133": "7a5140", "5d9e33": "7f5643",
    "72ae32": "875d48", "97c136": "946851", "b5cf3d": "a3765b", "9c991d": "7a5140", "737d18": "6d4738",
}
# Woda zostaje niebieska, piasek brzegu robi się ciemnym kamieniem.
SHORE = {"f6b01a": "5f4a4e", "fbbd24": "6d575a", "fdc833": "7d6668", "e0ae1f": "54414a", "b4a21e": "54414a"}
AMBER_DARK, AMBER, AMBER_LIGHT = (200, 106, 24), (246, 164, 38), (255, 224, 120)
WALL_MAX = 78  # ciemniejsze piksele (suma jasności / 3) to ściana korzenia
TOP_SHADE = (0.52, 0.47, 0.55)  # wierzch korzenia: tło, nie droga

CRYSTAL = [
    "......oo........",
    ".....olmo.......",
    ".....olmo..oo...",
    "....ollmo.olmo..",
    "....olmmo.olmo..",
    ".oo.olmmoollmo..",
    "olmoolmmdolmmo..",
    "olmmolmmdolmdo..",
    "ollmdlmmdlmmdoo.",
    ".olmdlmddlmmdlmo",
    ".olmdlmddlmddlmo",
    "ssllmdmddmddlmds",
    "sSslmddmddddmdSs",
    ".sSSsdddsddsSSs.",
    "..ssSSSSSSSSss..",
    "....ssssssss....",
]
EMPTY = [
    "................", "................", "................", "................", "................",
    "................", "................", "................", "................", ".......o........",
    "..o...odo...o...", "ssdo.odddo.odoss", "sSsdoddsddodsSSs", ".sSSsddSsddsSSs.", "..ssSSSSSSSSss..",
    "....ssssssss....",
]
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


def recolor(name: str, target: str, table: dict[str, str], wood: bool) -> None:
    source = Image.open(TILES + name).convert("RGBA")
    result = source.copy()
    swap = {rgb(k): rgb(v) for k, v in table.items()}
    pixels = source.load()
    is_wall = lambda x, y: sum(pixels[x, y][:3]) / 3 < WALL_MAX and pixels[x, y][:3] not in swap
    for y in range(source.height):
        for x in range(source.width):
            color = pixels[x, y]
            if color[:3] in swap:
                result.putpixel((x, y), swap[color[:3]] + (color[3],))
                continue
            r, g, b, a = color
            hue, sat, _ = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if sat > 0.35 and 0.22 < hue < 0.45:  # rzadkie odcienie zieleni
                result.putpixel((x, y), rgb("5b3a30") + (a,))
                continue
            if not wood:
                if sat > 0.35 and 0.08 < hue < 0.22 and SHORE.items() <= table.items():  # resztki piasku
                    result.putpixel((x, y), rgb("6d575a") + (a,))
                continue
            if is_wall(x, y):
                continue
            # Jasna kreska wśród ciemnej ściany to żyła; reszta drewna to wierzch korzenia.
            tile_x, tile_y = x // 16 * 16, y // 16 * 16
            near = [(i, j) for j in range(max(y - 2, tile_y), min(y + 3, tile_y + 16))
                    for i in range(max(x - 2, tile_x), min(x + 3, tile_x + 16))]
            if sum(is_wall(i, j) for i, j in near) > len(near) * 0.45:
                result.putpixel((x, y), (AMBER if r > 150 else AMBER_DARK) + (a,))
            else:
                result.putpixel((x, y), tuple(int(v * s) for v, s in zip((r, g, b), TOP_SHADE)) + (a,))
    result.save(TILES + target)


def draw(rows: list[str], path: str) -> None:
    image = Image.new("RGBA", (len(rows[0]), len(rows)))
    for y, row in enumerate(rows):
        assert len(row) == len(rows[0]), (path, row)
        for x, key in enumerate(row):
            if key in INK:
                image.putpixel((x, y), INK[key] + (255,))
    image.save(path)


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


def shift_hues(source: str, target: str, rule) -> None:
    """Przebarwia sprite: `rule(h, s, v)` zwraca nową barwę piksela albo None (bez zmian)."""
    for folder, _, files in os.walk(source):
        for file in files:
            if not file.endswith(".png"):
                continue
            image = Image.open(os.path.join(folder, file)).convert("RGBA")
            for y in range(image.height):
                for x in range(image.width):
                    r, g, b, a = image.getpixel((x, y))
                    new = rule(*colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)) if a else None
                    if new:
                        image.putpixel((x, y), tuple(int(c * 255) for c in colorsys.hsv_to_rgb(*new)) + (a,))
            out = os.path.join(target, os.path.relpath(folder, source))
            os.makedirs(out, exist_ok=True)
            image.save(os.path.join(out, file))


def main() -> None:
    os.makedirs(OBJECTS, exist_ok=True)
    recolor("root_grass.png", "hollow_root.png", FLOOR, True)
    recolor("grass_path.png", "hollow_path.png", FLOOR, False)
    recolor("sea_grass.png", "hollow_water.png", FLOOR | SHORE, False)
    draw(CRYSTAL, OBJECTS + "amber_vein.png")
    draw(EMPTY, OBJECTS + "amber_vein_empty.png")
    draw(SHROOM, OBJECTS + "glow_shroom.png")
    draw(AMBER_ITEM, "assets/items/amber.png")
    draw_glow(OBJECTS + "glow_warm.png", 128, (92, 58, 26))
    draw_glow(OBJECTS + "glow_cool.png", 64, (14, 60, 62))
    # Suknia -> bursztyn, koszula -> zieleń, dzik ciemny i siwy (stary odyniec).
    shift_hues(SPRITES + "npc_woman", SPRITES + "npc_amber_keeper",
               lambda h, s, v: (0.07, 0.8, min(v * 1.02, 1)) if s > 0.2 and 0.45 < h < 0.7 else None)
    shift_hues(SPRITES + "npc_man", SPRITES + "npc_woodcutter",
               lambda h, s, v: (0.36, s * 0.75, v * 0.85) if s > 0.62 and (h < 0.04 or h > 0.94) else None)
    shift_hues(SPRITES + "monster_boar", SPRITES + "monster_old_boar",
               lambda h, s, v: (0.72, 0.16, v * 0.62) if s > 0.25 and 0.03 < h < 0.13 else None)


if __name__ == "__main__":
    main()
