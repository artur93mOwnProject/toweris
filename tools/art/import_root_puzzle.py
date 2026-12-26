"""Grafika zagadek w sztolni: rzeczy z PixelLab (przycięte do podstawy), a kodem płomień, blask soczewki i znak ojca.

Użycie (z katalogu projektu): python3 tools/art/import_root_puzzle.py
"""

import math

from PIL import Image

RAW = "art/pixellab/hollow_puzzle/"
OUT = "assets/objects/hollow/"
FRAMES, WIDTH, HEIGHT = 4, 16, 20
FLAME = ((176, 58, 24), (240, 122, 32), (255, 190, 64), (255, 240, 176))  # od brzegu do środka


def trim(name: str) -> None:
    image = Image.open(RAW + name + ".png").convert("RGBA")
    image.crop(image.getbbox()).save(OUT + name + ".png")
    print(name, image.crop(image.getbbox()).size)


def pixels_of(image: Image.Image) -> list:
    return [image.getpixel((x, y)) for y in range(image.height) for x in range(image.width)]


def match_bark(name: str, model: str) -> None:
    """Kolory `name` zamienia na kolory `model` o tej samej jasności, żeby kępy były z jednego drzewa."""
    def light(c: tuple) -> float:
        return c[0] * 0.3 + c[1] * 0.59 + c[2] * 0.11

    image, wood = Image.open(OUT + name + ".png"), Image.open(OUT + model + ".png")
    shades = sorted((c for c in pixels_of(wood) if c[3]), key=light)
    drawn = sorted((light(c), i) for i, c in enumerate(pixels_of(image)) if c[3])
    pixels = [(0, 0, 0, 0)] * (image.width * image.height)
    for rank, (_, i) in enumerate(drawn):  # ten sam udział jasnych i ciemnych pikseli
        pixels[i] = shades[rank * len(shades) // len(drawn)]
    image.putdata(pixels)
    image.save(OUT + name + ".png")


def flame() -> None:
    sheet = Image.new("RGBA", (WIDTH * FRAMES, HEIGHT))
    for frame in range(FRAMES):
        phase = math.tau * frame / FRAMES
        tall = HEIGHT - 2 - (frame % 2) * 2
        for y in range(HEIGHT):
            up = (HEIGHT - 1 - y) / tall  # 0 u podstawy, 1 na czubku
            if up > 1:
                continue
            middle = WIDTH / 2 - 0.5 + math.sin(phase + up * 4) * 1.6 * up
            half = 5.5 * math.sin(math.pi * min(1, 0.32 + up * 0.68)) + 0.5
            for x in range(WIDTH):
                away = abs(x - middle) / half
                if away <= 1:
                    heat = (1 - away) * (1 - up * 0.65)
                    level = 3 if heat > 0.68 else 2 if heat > 0.42 else 1 if heat > 0.16 else 0
                    sheet.putpixel((frame * WIDTH + x, y), FLAME[level] + (255,))
    sheet.save(OUT + "ember_flame.png")


def shorten_post(name: str, top: int, rows: int) -> None:
    """Wycina `rows` wierszy słupka, żeby soczewka była na wysokości lustra."""
    image = Image.open(OUT + name + ".png")
    low = Image.new("RGBA", (image.width, image.height - rows))
    low.paste(image.crop((0, 0, image.width, top)), (0, 0))
    low.paste(image.crop((0, top + rows, image.width, image.height)), (0, top))
    low.save(OUT + name + ".png")


def lean(name: str, base: int, shift: int) -> None:
    """Pochyla bryłę nad podstawą (dolne `base` wierszy) w prawo, jak znak „/”: widać, dokąd odbije światło."""
    image = Image.open(OUT + name + ".png")
    body = image.height - base
    leaning = Image.new("RGBA", (image.width + shift * 2, image.height))  # symetrycznie, żeby odbicie nie przesuwało podstawy
    for y in range(image.height):
        move = round((body - y) / body * shift * 2) - shift if y < body else 0
        leaning.paste(image.crop((0, y, image.width, y + 1)), (shift + move, y))
    leaning.save(OUT + name + ".png")


def gleam() -> None:
    """Rozżarzona soczewka: jasne koło, które lekko pulsuje."""
    sheet = Image.new("RGBA", (WIDTH * FRAMES, WIDTH))
    for frame, radius in enumerate((5.2, 5.8, 6.4, 5.8)):
        for y in range(WIDTH):
            for x in range(WIDTH):
                away = math.hypot(x - WIDTH / 2 + 0.5, y - WIDTH / 2 + 0.5) / radius
                if away <= 1:
                    level = 3 if away < 0.45 else 2 if away < 0.8 else 1
                    sheet.putpixel((frame * WIDTH + x, y), FLAME[level] + (255,))
    sheet.save(OUT + "lens_gleam.png")


# Znak ojca wycięty w korzeniu: liść z pędem; c = cięcie, l = jasna krawędź drewna.
MARK = ("......c.......", ".....cl.......", "....c..c......", "...c.c..c.....", "...c.cl.c.....", "...c.cl.c..cc.",
        "....cc.c..c.l.", ".....cc..c....", "......c.cl....", "......ccl.....", "......cl......", "......cl......",
        "..cccccccccc..", "...llllllllll.")
MARK_COLORS = {"c": (30, 14, 12, 255), "l": (214, 158, 96, 255)}


def mark() -> None:
    image = Image.new("RGBA", (len(MARK[0]), len(MARK)))
    for y, row in enumerate(MARK):
        for x, letter in enumerate(row):
            if letter in MARK_COLORS:
                image.putpixel((x, y), MARK_COLORS[letter])
    image.save(OUT + "father_mark.png")


def light_lamp(glass: range) -> None:
    """Zapalona lampa górnika: szybki (wiersze `glass`) dostają kolory płomienia według swojej jasności."""
    image = Image.open(OUT + "miners_lamp.png")
    for y in glass:
        for x in range(1, image.width - 1):
            r, g, b, a = image.getpixel((x, y))
            if a and r > 0x50:
                level = 3 if r > 0x98 else 2 if r > 0x80 else 1
                image.putpixel((x, y), FLAME[level] + (255,))
    image.save(OUT + "miners_lamp_lit.png")


# Amulet Tomy: kropla bursztynu na rzemieniu; o = obrys, r = rzemień, a/b/c = bursztyn od ciemnego do jasnego.
CHARM = ("..oo..oo..", ".orroorro.", "oro....oro", "oro....oro", ".oro..oro.", "..orooro..", "...orro...", "...oaao...",
         "..oabbao..", ".oabccbao.", ".oabcbbao.", ".oaabbaao.", "..oaaaao..", "...oooo...")
CHARM_COLORS = {"o": (40, 20, 16, 255), "r": (134, 86, 52, 255), "a": (190, 92, 24, 255), "b": (240, 150, 44, 255), "c": (255, 226, 140, 255)}


def charm() -> None:
    image = Image.new("RGBA", (len(CHARM[0]), len(CHARM)))
    for y, row in enumerate(CHARM):
        for x, letter in enumerate(row):
            if letter in CHARM_COLORS:
                image.putpixel((x, y), CHARM_COLORS[letter])
    image.save("assets/items/toma_charm.png")


for part in ("roots_1", "roots_2", "ember_lamp", "sluice_lever", "shaft_down", "ladder_up", "amber_mirror", "lens_lamp",
             "iron_wedge", "mine_lift", "journal_chest", "miners_lamp"):
    trim(part)
shorten_post("lens_lamp", 27, 8)
lean("amber_mirror", 14, 5)
gleam()
mark()
light_lamp(range(9, 17))
charm()
match_bark("roots_1", "roots_2")
flame()
