"""Higan po przemianie, etap 2 (stolica): z grafik szermierza z Kohaku robi zgaszone, rozpuszczone włosy, szarą cerę,
cienie pod oczami, jedno czerwone oko i czerwoną żyłkę na dłoni. Tymczasowe do nowej grafiki z PixelLab (art/TODO.md).

Uruchomienie z katalogu projektu: python3 tools/art/make_higan_stage2.py
"""
import colorsys
import os
from PIL import Image

SPRITE = "assets/sprites/npc_swordsman/south.png"
OUT = "assets/sprites/higan_2"
PORTRAIT = "assets/ui/portraits/swordsman.png"
PORTRAIT_OUT = "assets/ui/portraits/higan_2.png"
CLEAR = (0, 0, 0, 0)
BLACK = (0, 0, 0, 255)
RED = (226, 28, 46, 255)
DARK_RED = (140, 10, 34, 255)
SHADOW = (134, 104, 128, 255)
SIDES = ((1, 0), (-1, 0), (0, 1), (0, -1))


def is_warm(c):
    return c[3] > 0 and c[0] > c[2] + 25 and max(c[:3]) > 45


def tint(c):
    """Włosy tracą złoto, skóra krew."""
    if not is_warm(c):
        return c
    h, l, s = colorsys.rgb_to_hls(*[v / 255 for v in c[:3]])
    if h * 360 < 28 and l > 0.6:  # skóra
        h, s = 0.03, s * 0.34
    else:  # włosy, także brązowe kreski między pasmami
        h, l, s = 0.11, min(l * 1.1 + 0.08, 0.92), s * 0.22
    return tuple(round(v * 255) for v in colorsys.hls_to_rgb(h, l, s)) + (c[3],)


def neighbours(img, x, y):
    for dx, dy in SIDES:
        if 0 <= x + dx < img.width and 0 <= y + dy < img.height:
            yield img.getpixel((x + dx, y + dy))


def cut(img, inside):
    """Wycina włosy z obszaru `inside`, razem z ich starym konturem."""
    area = [(x, y) for y in range(img.height) for x in range(img.width) if inside(x, y)]
    for at in area:
        if is_warm(img.getpixel(at)):
            img.putpixel(at, CLEAR)
    for at in area:
        c = img.getpixel(at)
        if c[3] and max(c[:3]) <= 45 and not any(n[3] and max(n[:3]) > 45 for n in neighbours(img, *at)):
            img.putpixel(at, CLEAR)


def outline(img):
    """Czarny kontur tam, gdzie po wycięciu został goły brzeg."""
    src = img.copy()
    for y in range(img.height):
        for x in range(img.width):
            if src.getpixel((x, y))[3] == 0 and any(n[3] and max(n[:3]) > 45 for n in neighbours(src, x, y)):
                img.putpixel((x, y), BLACK)


def lengthen(img, left, source, ends):
    """Pasmo rośnie w dół: powtarza swoje rzędy `source`, a każda kolumna kończy się gdzie indziej (`ends`)."""
    src = img.copy()
    first, last = source
    drawn = set()
    for i, end in enumerate(ends):
        for y in range(last, end):
            img.putpixel((left + i, y), src.getpixel((left + i, first + (y - last) % (last - first))))
            drawn.add((left + i, y))
    for x, y in drawn:
        for dx, dy in SIDES:
            at = (x + dx, y + dy)
            if at not in drawn and at[1] >= last and 0 <= at[0] < img.width and at[1] < img.height:
                img.putpixel(at, BLACK)


def portrait():
    img = Image.open(PORTRAIT).convert("RGBA")
    cut(img, lambda x, y: y < 8 or (x >= 45 and y >= 24))
    for y in range(11):  # resztki koka nad głową
        for x in range(64):
            if y < 8 or x >= 37:
                img.putpixel((x, y), CLEAR)
    for y in range(64):
        for x in range(64):
            img.putpixel((x, y), tint(img.getpixel((x, y))))
    outline(img)
    lengthen(img, 16, (26, 38), (49, 54, 57, 52, 47))
    lengthen(img, 38, (24, 36), (46, 52, 58, 61, 56, 50))
    for x, y in [(21, 33), (22, 33), (23, 33), (24, 33), (25, 33), (32, 33), (33, 33), (34, 33), (35, 33), (36, 33), (22, 34), (35, 34)]:
        img.putpixel((x, y), SHADOW)
    for y in range(28, 33):  # oko po prawej: czerwone
        for x in range(32, 38):
            r, g, b, _a = img.getpixel((x, y))
            if b > 150 and r < 120:
                img.putpixel((x, y), RED if g > 90 else DARK_RED)
    img.save(PORTRAIT_OUT)


def body():
    img = Image.open(SPRITE).convert("RGBA")
    cut(img, lambda x, y: y < 8 or (x >= 28 and 14 <= y < 25))
    for y in range(48):  # od pasa w dół ciepłe są też pasek i pochwa miecza: tam blednie tylko skóra
        for x in range(48):
            c = img.getpixel((x, y))
            if y < 28 or c[0] > 240:
                img.putpixel((x, y), tint(c))
    outline(img)
    lengthen(img, 18, (13, 18), (26, 24))
    lengthen(img, 26, (13, 18), (25, 27))
    eye = max(x for x in range(48) if img.getpixel((x, 16))[:3] == (0x47, 0x70, 0xAE))
    img.putpixel((eye, 16), RED)
    for at, color in (((16, 31), RED), ((17, 32), RED), ((15, 30), RED), ((16, 29), RED), ((15, 28), DARK_RED), ((16, 27), RED)):
        img.putpixel(at, color)
    return img


def step(img, foot):
    """Klatka kroku: jeden but uniesiony; reszta postaci i miecz bez zmian."""
    out = img.copy()
    top, bottom = 38, 48
    left, right = ((15, 24), (24, 32))[foot]
    boot = img.crop((left, top, right, bottom))
    out.paste(Image.new("RGBA", boot.size, CLEAR), (left, top))
    out.alpha_composite(boot, (left, top - 2))
    return out


def main():
    portrait()
    os.makedirs(OUT, exist_ok=True)
    img = body()
    img.save(f"{OUT}/south.png")
    for foot in (0, 1):
        step(img, foot).save(f"{OUT}/south_step_{foot}.png")


if __name__ == "__main__":
    main()
