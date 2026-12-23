"""Składa kafelki piętrowych gór z zestawu PixelLab (art/pixellab/cliff_tall): dla każdego piętra i wariantu
osobny blok 4×15 kafelków obok siebie. Dokłada to, czego zestaw nie ma: jaśniejszą trawę na wyższych piętrach,
mech, pęknięcia, przerwane spoiny (żeby ściana nie była „palisadą”), światło od góry i cień u stóp.
Drugi plik to pnącza (nakładki 1×2 kratki na ścianę).

Uruchomienie: python3 tools/art/build_cliff_tiles.py   (potem godot --headless --path . --import)
"""
import json
import random

from PIL import Image

SOURCE = "art/pixellab/cliff_tall/cliff_tall"
TILES_OUT = "assets/tiles/cliff_tall.png"
VINES_OUT = "assets/tiles/cliff_vines.png"
TILE = 16
TIERS = 3
VARIANTS = 4
VINES = 4
SEED = 7
CORNERS = ("NW", "NE", "SW", "SE")

TIER_LIGHT = 0.08  # o ile jaśniejsza trawa na każdym piętrze
WALL_LIGHT = {"top": 1.12, "middle": 1.0, "foot": 0.84}  # światło pada z góry
SHADOW = 0.62
SHADOW_SOLID, SHADOW_DITHER = 3, 2  # piksele cienia pod ścianą: pełny, potem szachownica
MOSS = [(142, 168, 58), (96, 128, 46), (58, 84, 40)]  # światło, środek, cień (jak na skałach do wspinaczki)
VINE = [(120, 176, 56), (70, 122, 44), (36, 66, 36)]


def scale(color, factor):
    return tuple(min(255, max(0, round(c * factor))) for c in color)


def lit_grass(color, tier):
    return tuple(min(255, round(c * (1 + TIER_LIGHT * tier) + add * tier)) for c, add in zip(color, (6, 4, 0)))


def brightness(color):
    return sum(color) / 3


def wall_part(corners):
    if "upper" in corners:
        return "top"
    return "foot" if "lower" in corners else "middle"


def break_joints(pixels, wall, rng):
    """Zasypuje kawałki pionowych spoin i dodaje krótkie poziome pęknięcia."""
    for _ in range(3):
        x, y, run = rng.randrange(1, TILE - 1), rng.randrange(TILE), rng.randrange(4, 8)
        for j in range(y, min(y + run, TILE)):
            near = [(x + d, j) for d in (-1, 1) if (x + d, j) in wall]
            if (x, j) in wall and near:
                brightest = max((pixels[p] for p in near), key=brightness)
                if brightness(pixels[x, j]) < brightness(brightest) - 12:
                    pixels[x, j] = brightest
    if rng.random() < 0.75:
        x, y = rng.randrange(1, 9), rng.randrange(2, TILE - 3)
        for i in range(rng.randrange(4, 8)):
            p = (x + i, y + (i // 3) % 2)
            if p in wall and p[0] < TILE - 1:
                pixels[p] = scale(pixels[p], 0.6)
                below = (p[0], p[1] + 1)
                if below in wall:
                    pixels[below] = scale(pixels[below], 1.18)


def add_moss(pixels, wall, rng):
    x, y, width = rng.randrange(1, 9), rng.randrange(1, TILE - 5), rng.randrange(4, 8)
    for i in range(width):
        depth = 1 + rng.randrange(1, 4) - (1 if i in (0, width - 1) else 0)
        for j in range(depth):
            p = (x + i, y + j)
            if p in wall and p[0] < TILE - 1:
                pixels[p] = MOSS[0] if j == 0 and i % 3 else MOSS[2] if j == depth - 1 else MOSS[1]


def add_shadow(pixels, wall, ground):
    for x, y in ground:
        for step in range(1, SHADOW_SOLID + SHADOW_DITHER + 1):
            above, left = (x, y - step) in wall, step <= SHADOW_SOLID and (x - step, y) in wall
            if above or left:
                if step <= SHADOW_SOLID or (x + y) % 2:
                    pixels[x, y] = scale(pixels[x, y], SHADOW)
                break


def build_tile(tile, base, upper_colors, corners, tier, variant, rng):
    pixels = {(x, y): tile.getpixel((x, y)) for x in range(TILE) for y in range(TILE)}
    if set(corners) == {"lower"}:
        ground, top = set(pixels), set()
    elif set(corners) == {"upper"}:
        ground, top = set(), set(pixels)
    else:
        ground = {p for p, c in pixels.items() if "lower" in corners and c == base.getpixel(p)}
        top = {p for p, c in pixels.items() if p not in ground and "upper" in corners and c in upper_colors}
    wall = set(pixels) - ground - top
    if "transition" in corners:
        for p in wall:
            pixels[p] = scale(pixels[p], WALL_LIGHT[wall_part(corners)])
        break_joints(pixels, wall, rng)
        if variant % 2:
            add_moss(pixels, wall, rng)
    for p in ground:
        pixels[p] = lit_grass(base.getpixel(p), tier)
    for p in top:
        pixels[p] = lit_grass(base.getpixel(p), tier + 1)
    if "transition" in corners:
        add_shadow(pixels, wall, ground)
    result = Image.new("RGB", (TILE, TILE))
    for p, color in pixels.items():
        result.putpixel(p, color)
    return result


def build_tiles():
    sheet = Image.open(SOURCE + ".png").convert("RGB")
    tiles = {}
    for entry in json.load(open(SOURCE + ".json"))["tileset_data"]["tiles"]:
        box = entry["bounding_box"]
        at = (box["x"], box["y"])
        tiles[at] = (tuple(entry["corners"][c] for c in CORNERS), sheet.crop((*at, at[0] + TILE, at[1] + TILE)))
    base = next(t for c, t in tiles.values() if set(c) == {"lower"})
    top = next(t for c, t in tiles.values() if set(c) == {"upper"})
    upper_colors = {top.getpixel((x, y)) for x in range(TILE) for y in range(TILE)}
    result = Image.new("RGB", (sheet.width * TIERS * VARIANTS, sheet.height))
    for tier in range(TIERS):
        for variant in range(VARIANTS):
            offset = (tier * VARIANTS + variant) * sheet.width
            for at, (corners, tile) in tiles.items():
                rng = random.Random(f"{SEED}/{variant}/{at}")
                result.paste(build_tile(tile, base, upper_colors, corners, tier, variant, rng), (offset + at[0], at[1]))
    result.save(TILES_OUT)
    print(TILES_OUT, result.size)


def build_vines():
    result = Image.new("RGBA", (TILE * VINES, TILE * 2))
    for index in range(VINES):
        rng = random.Random(f"{SEED}/vine/{index}")
        for strand in range(2 + index % 2):
            x = 3 + strand * 5 + rng.randrange(2)
            for y in range(6, 6 + rng.randrange(10, 23)):
                if y % 4 == 0:
                    x = min(TILE - 3, max(2, x + rng.choice((-1, 0, 1))))
                at = index * TILE
                result.putpixel((at + x, y), (*VINE[2], 255))
                if y % 3 == 0:
                    side = 1 if (y // 3) % 2 else -1
                    result.putpixel((at + x + side, y), (*VINE[0], 255))
                    result.putpixel((at + x + side, y + 1), (*VINE[1], 255))
                    result.putpixel((at + x, y), (*VINE[1], 255))
    result.save(VINES_OUT)
    print(VINES_OUT, result.size)


if __name__ == "__main__":
    build_tiles()
    build_vines()
