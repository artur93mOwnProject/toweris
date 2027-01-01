"""Osoby z egzaminu z grafik, które już mamy, do nowych z PixelLab (art/TODO.md): Asebi z chłopca w czapce
(czarne, rozczochrane włosy z białym pasmem, fioletowy płaszcz, białe dzwonki przy szalu), boki i plecy Higana
z włosami w kolorze z make_higan_stage2.py oraz portrety: Asebi, Suzu
(chłopak w czapce, bez plam po dawnym przemalowaniu) i kandydat z młotem w zielonej koszuli.

Uruchomienie z katalogu projektu: python3 tools/art/make_exam_people.py, potem --import
"""
import colorsys
from pathlib import Path

from PIL import Image

from make_higan_stage2 import cut, outline, tint

SIDES = ("south", "east", "north", "west")
BOY = "assets/sprites/candidates/teal_boy_%s.png"
SPIKES = {"south": (17, 20, 24, 28, 31), "east": (16, 19, 23, 27), "north": (17, 21, 25, 29), "west": (20, 24, 28, 31)}
STREAK = {"south": 21, "east": 25, "north": 20, "west": 22}
BELL = (250, 250, 255, 255)
BLACK_LINE = (24, 16, 40, 255)
COAT = 268 / 360


def hls(c):
    return colorsys.rgb_to_hls(*[v / 255 for v in c[:3]])


def rgb(h, l, s):
    return tuple(round(v * 255) for v in colorsys.hls_to_rgb(h, min(max(l, 0), 1), s)) + (255,)


def is_cap(c, y, top):
    h, l, s = hls(c)
    return y < top + 11 and (25 < h * 360 < 60 and s > 0.3 or y < top + 8)


def is_hair(c, y, top):
    h, l, s = hls(c)
    return y < top + 17 and h * 360 < 27 and s > 0.45 and l < 0.44


def asebi(side):
    img = Image.open(BOY % side).convert("RGBA")
    top = img.getbbox()[1]
    out = img.copy()
    hair = set()
    for y in range(img.height):
        for x in range(img.width):
            c = img.getpixel((x, y))
            if not c[3] or max(c[:3]) < 30:
                continue
            h, l, s = hls(c)
            if is_cap(c, y, top) or is_hair(c, y, top):
                hair.add((x, y))
                out.putpixel((x, y), rgb(0.66, 0.1 + l * 0.32, 0.22))
            elif 130 < h * 360 < 185:
                out.putpixel((x, y), rgb(COAT, l * 0.98, 0.34))
    if hair:
        for i, x in enumerate(SPIKES[side]):  # kosmyki nad głową
            rows = [y for (cx, y) in hair if cx == x]
            if rows:
                for k in range(1 + i % 2 + 1):
                    out.putpixel((x, min(rows) - 1 - k), rgb(0.66, 0.17, 0.22))
        rows = sorted(y for (cx, y) in hair if cx == STREAK[side])
        for y in rows[1:7]:
            for dx in (0, 1):
                if (STREAK[side] + dx, y) in hair:
                    out.putpixel((STREAK[side] + dx, y), (232, 232, 244, 255) if dx == 0 else (188, 188, 212, 255))
    outline(out)
    collar = [(x, y) for y in range(top + 14, top + 22) for x in range(img.width)
              if img.getpixel((x, y))[3] and min(img.getpixel((x, y))[:3]) > 150]
    if collar:
        low = max(y for _x, y in collar)
        xs = sorted(x for x, y in collar if y == low)
        for x in {xs[0], xs[len(xs) // 2], xs[-1]}:
            out.putpixel((x, low + 1), BELL)
    return out


def higan(side):
    img = Image.open("assets/sprites/npc_swordsman/%s.png" % side).convert("RGBA")
    cut(img, lambda x, y: y < 8)
    for y in range(img.height):
        for x in range(img.width):
            c = img.getpixel((x, y))
            if y < 30 or c[0] > 240:
                img.putpixel((x, y), tint(c))
    outline(img)
    return img


def green_shirt():
    img = Image.open("assets/ui/portraits/candidate_violet_shirt.png").convert("RGBA")
    for y in range(img.height):
        for x in range(img.width):
            c = img.getpixel((x, y))
            h, l, s = hls(c)
            if y >= 42 and c[3] and 235 < h * 360 < 320 and s > 0.15:
                img.putpixel((x, y), rgb(0.36, l, s * 0.8))
    return img


def asebi_portrait():
    """Jasne, sterczące włosy na czarne z białym pasmem, pomarańczowa koszulka na fioletowy płaszcz z białymi dzwonkami."""
    img = Image.open("assets/ui/portraits/child.png").convert("RGBA")
    out = img.copy()
    for y in range(img.height):
        for x in range(img.width):
            c = img.getpixel((x, y))
            if not c[3] or max(c[:3]) < 30:
                continue
            h, l, s = hls(c)
            if y >= 48 and 12 < h * 360 < 45 and s > 0.6 and not (l > 0.62):
                out.putpixel((x, y), rgb(COAT, l * 0.72, 0.36))
            elif 34 < h * 360 < 62 and s > 0.35 and y < 44:
                streak = 21 <= x - (y // 6) <= 24 and 4 < y < 27
                out.putpixel((x, y), rgb(0.66, 0.42 + l * 0.6, 0.25) if streak else rgb(0.66, l * 0.42, 0.24))
    for x, y in ((20, 53), (26, 56), (32, 57), (38, 56), (44, 53)):  # dzwonki pieris przy kołnierzu
        for dx, dy, color in ((0, -1, (70, 120, 70, 255)), (0, 0, BELL), (1, 0, BELL), (0, 1, BELL), (1, 1, (206, 206, 226, 255)),
                              (-1, 1, BELL), (-1, 0, (226, 226, 240, 255)), (0, 2, BLACK_LINE), (-1, 2, BLACK_LINE), (1, 2, BLACK_LINE)):
            out.putpixel((x + dx, y + dy), color)
    return out


def suzu_portrait():
    img = Image.open("assets/ui/portraits/boy.png").convert("RGBA")
    for y in range(40, img.height):
        for x in range(img.width):
            c = img.getpixel((x, y))
            h, l, s = hls(c)
            if c[3] and 195 < h * 360 < 260 and s > 0.12:
                img.putpixel((x, y), rgb(0.44, l, s))
    return img


def main():
    folder = Path("assets/sprites/asebi")
    folder.mkdir(parents=True, exist_ok=True)
    for side in SIDES:
        asebi(side).save(folder / f"{side}.png")
        if side != "south":
            higan(side).save(f"assets/sprites/higan_2/{side}.png")
    asebi_portrait().save("assets/ui/portraits/asebi.png")
    suzu_portrait().save("assets/ui/portraits/suzu.png")
    suzu_portrait().save("assets/ui/portraits/wakaba/nervous.png")  # to on, zanim się przedstawi
    green_shirt().save("assets/ui/portraits/candidate_green_shirt.png")


if __name__ == "__main__":
    main()
