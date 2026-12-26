"""Grafika zagadki w sztolni: korzenie i latarnia z PixelLab (przycięte do podstawy) oraz płomień rysowany kodem.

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


for part in ("roots_1", "roots_2", "ember_lamp"):
    trim(part)
match_bark("roots_1", "roots_2")
flame()
