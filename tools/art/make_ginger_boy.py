"""Chłopiec z Kohaku, żeby nie był bohaterem w innych kolorach: bez szala (to znak bohatera), w kaszkiecie,
z rudymi włosami. Przerabia grafiki z PixelLab, tymczasowo do nowej postaci (art/TODO.md).

Uruchomienie z katalogu projektu: python3 tools/art/make_ginger_boy.py
Czyta oryginały z art/pixellab/kohaku/boy_original/ (przy pierwszym uruchomieniu odkłada je tam z gry).
"""
import os
import shutil
from glob import glob
from PIL import Image

SPRITES = "assets/sprites/npc_boy"
PORTRAIT = "assets/ui/portraits/boy.png"
ORIGINAL = "art/pixellab/kohaku/boy_original"
CLEAR = (0, 0, 0, 0)
BLACK = (0, 0, 0, 255)
MIDDLE = 32  # środek portretu
CAP = ((92, 66, 34), (150, 110, 48), (196, 150, 66))  # wełna: cień, środek, światło
HAIR = ((92, 40, 18), (158, 74, 28), (206, 110, 44))
SHIRT = ((53, 74, 109), (69, 100, 136), (77, 110, 144))
COLLAR = ((176, 160, 128), (222, 208, 174), (240, 230, 202))
SIDES = ((1, 0), (-1, 0), (0, 1), (0, -1))


def is_dark(c):
    return c[3] > 0 and max(c[:3]) <= 45


def is_scarf(c):
    return c[3] > 0 and c[0] >= 130 and c[1] < 62 and c[2] < 62


def is_hair(c):
    return c[3] > 0 and 45 < c[0] < 130 and c[1] < 30 and c[2] < 50


def is_red(c):
    """Każdy odcień szala razem z cieniem między fałdami (poniżej szyi nie ma już włosów)."""
    return c[3] > 0 and c[0] > 45 and c[1] < c[0] * 0.36 and c[2] < c[0] * 0.48


def shade(c, ramp, dark, light):
    """Kolor z `ramp` według jasności starego piksela."""
    return ramp[0 if c[0] < dark else 1 if c[0] < light else 2] + (255,)


def around(img, x, y):
    for dx, dy in SIDES:
        if 0 <= x + dx < img.width and 0 <= y + dy < img.height:
            yield img.getpixel((x + dx, y + dy))


def tidy(img):
    """Kontur bez postaci znika, a goły brzeg dostaje nowy."""
    for _ in range(3):
        src = img.copy()
        for y in range(img.height):
            for x in range(img.width):
                if is_dark(src.getpixel((x, y))) and not any(n[3] and not is_dark(n) for n in around(src, x, y)):
                    img.putpixel((x, y), CLEAR)
    src = img.copy()
    for y in range(img.height):
        for x in range(img.width):
            if src.getpixel((x, y))[3] == 0 and any(n[3] and not is_dark(n) for n in around(src, x, y)):
                img.putpixel((x, y), BLACK)


def sprite(path, out):
    img = Image.open(path).convert("RGBA")
    facing = os.path.basename(path).split(".")[0].split("_")[0]
    src = img.copy()
    hair = [(x, y) for y in range(24) for x in range(48) if is_hair(src.getpixel((x, y)))]
    crown = [y for x, y in hair if sum(1 for hx, hy in hair if hy == y) >= 6]
    top = min(crown)  # kosmyki nad czubkiem głowy znikają pod kaszkietem
    brim = top + 5
    neck = top + 13
    for y in range(48):
        body = [x for x in range(48) if src.getpixel((x, y))[3] and not is_dark(src.getpixel((x, y))) and not is_red(src.getpixel((x, y)))]
        for x in range(48):
            c = src.getpixel((x, y))
            if y < top and c[3]:
                img.putpixel((x, y), CLEAR)
            elif is_hair(c) and y <= brim:
                img.putpixel((x, y), shade(c, CAP, 80, 112))
            elif is_hair(c) and y < neck:
                img.putpixel((x, y), shade(c, HAIR, 80, 112))
            elif is_scarf(c) or (is_red(c) and y >= neck):
                inside = body and min(body) <= x <= max(body)
                if y <= neck + 2:
                    img.putpixel((x, y), shade(c, COLLAR, 150, 180))
                elif inside or (facing == "north" and 17 <= x <= 29):
                    img.putpixel((x, y), shade(c, SHIRT, 150, 180))
                else:
                    img.putpixel((x, y), CLEAR)
    cap = [x for x, y in hair if y == brim]
    left, right = min(cap), max(cap)
    if facing != "north":  # daszek w stronę, w którą patrzy
        if facing == "east":
            left, right = left + 6, right + 2
        elif facing == "west":
            left, right = left - 2, right - 6
        for x in range(left, right + 1):
            img.putpixel((x, brim), CAP[0] + (255,))
            img.putpixel((x, brim + 1), BLACK)
    tidy(img)
    img.save(out)


def portrait(path, out):
    img = Image.open(path).convert("RGBA")
    src = img.copy()
    skin = ((193, 111, 80), (215, 134, 92), (228, 158, 109))
    for y in range(64):
        cap = [x for x in range(64) if 7 <= y <= 19 and is_hair(src.getpixel((x, y)))]
        for x in range(64):
            c = src.getpixel((x, y))
            side = abs(x - MIDDLE)
            if y < 7:
                img.putpixel((x, y), CLEAR)
            elif y <= 19 and cap and min(cap) <= x <= max(cap):  # gładka wełna zamiast pasm włosów
                edge = min(x - min(cap), max(cap) - x)
                ramp = 0 if edge < 3 or y > 17 else 2 if y < 13 and x < MIDDLE + 4 else 1
                img.putpixel((x, y), CAP[ramp] + (255,))
            elif y >= 38 and (is_red(c) or (c[3] and c[0] > 25 and c[1] < c[0] * 0.3) or (is_dark(c) and y >= 42 and side < 22)):
                if side <= 7 and y < 50 - side // 3:
                    img.putpixel((x, y), skin[0 if y < 45 else 1] + (255,))
                elif y < 44 + max(side - 9, 0) * 0.6:
                    img.putpixel((x, y), CLEAR)
                elif y < 52 - side // 3 + 2 and side < 13:
                    img.putpixel((x, y), COLLAR[2 if y % 4 else 1] + (255,))
                else:
                    img.putpixel((x, y), (50, 61, 96, 255) if is_dark(c) else (82, 102, 140, 255))
            elif is_red(c) and y < 38:
                img.putpixel((x, y), shade(c, HAIR, 82, 125))
    row = [x for x in range(64) if is_hair(src.getpixel((x, 19)))]
    for x in range(min(row) - 1, max(row) + 2):  # daszek
        for y, color in ((19, CAP[1]), (20, CAP[0]), (21, CAP[0]), (22, BLACK[:3])):
            img.putpixel((x, y), color + (255,))
    tidy(img)
    img.save(out)


def main():
    if not os.path.isdir(ORIGINAL):
        os.makedirs(f"{ORIGINAL}/walk")
        for path in glob(f"{SPRITES}/*.png") + glob(f"{SPRITES}/walk/*.png"):
            shutil.copy(path, f"{ORIGINAL}/{os.path.relpath(path, SPRITES)}")
        shutil.copy(PORTRAIT, f"{ORIGINAL}/portrait.png")
    for path in glob(f"{ORIGINAL}/*.png") + glob(f"{ORIGINAL}/walk/*.png"):
        name = os.path.relpath(path, ORIGINAL)
        if name == "portrait.png":
            portrait(path, PORTRAIT)
        else:
            sprite(path, f"{SPRITES}/{name}")


if __name__ == "__main__":
    main()
