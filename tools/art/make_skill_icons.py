"""Ikony umiejętności 16×16 (assets/ui/skills/): znak na kafelku w kolorze płatka. Duża wersja na kartę
i scenę nauki to ta sama ikona powiększona o całe piksele. Nowa umiejętność = nowa funkcja w ICONS.

Uruchomienie z katalogu projektu: python3 tools/art/make_skill_icons.py, potem --import
"""
from pathlib import Path

from PIL import Image, ImageDraw

SIZE = 16
OUT = Path("assets/ui/skills")
PETALS = {  # brzeg, dół, góra, blask na górnej krawędzi (kolory płatków z petal.gd)
    "blade": ("5a1418", "a02a2c", "d8463e", "f58a70"),
    "shield": ("142c5e", "2a58a6", "4a86d8", "8ec0f5"),
    "source": ("124a2a", "2a8244", "4cb45c", "9ae29a"),
    "thorn": ("3a1656", "6c3490", "9a56c0", "d09cec"),
    "root": ("3e2210", "74481f", "a87040", "dcae78"),
}
WHITE, PALE, STEEL, DARK = "fffdf0", "d9e2ee", "9fb0c6", "1c1626"
GOLD, SUN, FIRE, RED = "ffd24d", "fff0a0", "ff8c32", "e23c28"
LEAF, LIME, WOOD, BARK = "5cc44a", "b6ec74", "c89058", "6a3e1e"
VIOLET, PINK = "e6b4ff", "ff9ac0"


def rgb(value):
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def tile(petal):
    edge, low, high, shine = (rgb(c) for c in PETALS[petal])
    img = Image.new("RGBA", (SIZE, SIZE))
    for y in range(SIZE):
        for x in range(SIZE):
            corner = min(x, 15 - x) + min(y, 15 - y)
            if corner < 2:
                continue
            border = min(x, 15 - x, y, 15 - y) == 0 or corner == 2
            inner = high if y + (x % 2) * (y in (7, 8)) < 8 else low
            img.putpixel((x, y), edge if border else shine if y == 1 else inner)
    return img


class Glyph:
    """Znak rysowany osobno, żeby dostał ciemny obrys, a potem położony na kafelku."""

    def __init__(self):
        self.img = Image.new("RGBA", (SIZE, SIZE))
        self.pen = ImageDraw.Draw(self.img)

    def line(self, color, *points, width=1):
        self.pen.line(points, fill=rgb(color), width=width)

    def shape(self, color, *points):
        self.pen.polygon(points, fill=rgb(color))

    def dots(self, color, *points):
        self.pen.point(points, fill=rgb(color))

    def rows(self, x, y, text, colors):
        for dy, row in enumerate(text.split()):
            for dx, c in enumerate(row):
                if c != ".":
                    self.img.putpixel((x + dx, y + dy), rgb(colors[c]))

    def on(self, petal):
        base = tile(petal)
        for y in range(1, 15):
            for x in range(1, 15):
                if self.img.getpixel((x, y))[3]:
                    continue
                near = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
                if any(self.img.getpixel(p)[3] for p in near):
                    base.putpixel((x, y), rgb(DARK))
        base.alpha_composite(self.img)
        return base


FLAME = """...r..
..rr..
..rrr.
.rrfr.
rrffrr
rffyfr
rfyyfr
.rfyr."""
FLAME_COLORS = {"r": RED, "f": FIRE, "y": SUN}
SHIELD = """bbbbbbbbb
bhhhhlllb
bhhhhlllb
bhhhhlllb
bhhhhlllb
.bhhhllb.
.bhhhllb.
..bhhlb..
...bbb..."""


def shield(g, x, y, high, low, edge):
    g.rows(x, y, SHIELD, {"b": edge, "h": high, "l": low})


def cleave(g):
    g.line(WOOD, 3, 13, 10, 6, width=1)
    g.line(BARK, 4, 13, 11, 6)
    g.shape(STEEL, 7, 3, 12, 2, 13, 8, 10, 9)
    g.shape(WHITE, 9, 3, 12, 2, 13, 7, 11, 5)
    g.dots(WHITE, (3, 5), (4, 3), (2, 8))


def twin_cut(g):
    for start in (0, 5):
        g.line(WHITE, 2 + start, 12, 8 + start, 3)
        g.line(PALE, 3 + start, 12, 8 + start, 5)
    g.dots(GOLD, (12, 12), (3, 4))


def ember_slash(g):
    g.line(SUN, 2, 13, 13, 2)
    g.line(FIRE, 3, 13, 13, 3)
    g.line(RED, 4, 13, 13, 4)
    g.rows(2, 2, FLAME, FLAME_COLORS)


def crux_strike(g):
    for x, y in ((3, 3), (12, 3), (2, 7), (13, 7), (4, 11), (11, 11)):
        g.line(GOLD, 7.5, 6.5, x, y)
    g.shape(WHITE, 7, 2, 8, 2, 9, 10, 6, 10)
    g.line(STEEL, 8, 3, 8, 10)
    g.line(GOLD, 5, 11, 10, 11)
    g.line(WOOD, 7, 12, 7, 13)
    g.line(BARK, 8, 12, 8, 13)


def guard_stance(g):
    shield(g, 3, 3, WHITE, PALE, STEEL)
    g.line(GOLD, 7, 5, 7, 9)
    g.line(GOLD, 5, 7, 9, 7)


def counter(g):
    shield(g, 2, 4, PALE, STEEL, WHITE)
    g.line(GOLD, 6, 11, 12, 5)
    g.shape(GOLD, 9, 3, 13, 3, 13, 7)
    g.dots(SUN, (12, 4), (11, 5), (10, 6))


def flame_shield(g):
    shield(g, 3, 4, PALE, STEEL, WHITE)
    g.rows(5, 2, FLAME, FLAME_COLORS)


def mend(g):
    g.shape(WHITE, 6, 3, 9, 3, 9, 6, 12, 6, 12, 9, 9, 9, 9, 12, 6, 12, 6, 9, 3, 9, 3, 6, 6, 6)
    g.line(LIME, 7, 10, 8, 10)
    g.dots(LEAF, (12, 3), (13, 3), (12, 4), (13, 2))
    g.dots(PINK, (3, 12), (2, 12))


def bloom_aura(g):
    for x, y in ((7, 3), (11, 6), (10, 11), (5, 11), (3, 6)):
        g.shape(PINK, x, y - 1, x + 2, y, x + 1, y + 2, x - 1, y + 1)
        g.dots(WHITE, (x, y))
    g.shape(GOLD, 6, 7, 9, 7, 9, 9, 6, 9)
    g.dots(SUN, (7, 7), (7, 8))


def thorn_mark(g):
    g.pen.ellipse((3, 3, 12, 12), outline=rgb(VIOLET))
    for x, y in ((7, 1), (8, 1), (7, 14), (8, 14), (1, 7), (1, 8), (14, 7), (14, 8)):
        g.dots(WHITE, (x, y))
    g.shape(RED, 7, 5, 8, 5, 10, 8, 8, 10, 7, 10, 5, 8)
    g.dots(WHITE, (7, 6), (6, 7))


def numbing_needles(g):
    for x, y in ((2, 9), (5, 11), (8, 13)):
        g.line(WHITE, x, y, x + 5, y - 6)
        g.dots(GOLD, (x + 5, y - 6))
        g.dots(LIME, (x, y))
    g.dots(LIME, (3, 12), (6, 13))


def smoulder(g):
    g.rows(5, 5, FLAME, {"r": "8a3cb0", "f": FIRE, "y": SUN})
    g.line(PALE, 4, 6, 4, 4)
    g.dots(PALE, (5, 3), (5, 2), (11, 5), (12, 4), (11, 3))


def weaken(g):
    g.shape(PALE, 6, 2, 9, 2, 9, 7, 6, 7)
    g.shape(VIOLET, 3, 8, 12, 8, 8, 13, 7, 13)
    g.line(DARK, 5, 5, 7, 4)
    g.line(DARK, 7, 4, 8, 6)
    g.line(DARK, 8, 6, 10, 5)


def snare(g):
    g.pen.ellipse((3, 7, 12, 12), outline=rgb(WOOD))
    g.line(LIME, 5, 7, 4, 3)
    g.line(WOOD, 8, 7, 8, 3)
    g.line(LIME, 10, 7, 12, 3)
    g.dots(WHITE, (4, 2), (8, 2), (12, 2))
    g.dots(LEAF, (6, 5), (10, 4), (3, 10), (12, 11))


def sapling(g):
    g.line(LEAF, 7, 12, 7, 6)
    g.shape(LIME, 7, 6, 3, 5, 3, 3, 6, 3)
    g.shape(LEAF, 8, 7, 12, 6, 12, 3, 9, 4)
    g.dots(WHITE, (4, 4), (11, 4))
    g.shape(BARK, 4, 13, 5, 12, 10, 12, 11, 13)


def burning_thorn(g):
    g.rows(5, 7, FLAME, {"r": RED, "f": FIRE, "y": SUN})
    for side, x in ((1, 2), (-1, 13)):  # dwa ciernie splecione nad płomieniem
        g.line(VIOLET, x, 12, x + side, 7, x + side * 3, 4, x + side * 7, 2)
        g.line(WHITE, x + side * 3, 4, x + side * 5, 3)
        g.dots(VIOLET, (x - side + side, 6), (x + side * 2, 2))
    g.dots(SUN, (7, 5), (8, 5))


def reset_points(g):
    g.pen.arc((3, 3, 12, 12), 40, 320, fill=rgb(SUN), width=2)
    g.shape(SUN, 10, 2, 14, 6, 9, 7)
    g.dots(WHITE, (7, 7), (8, 7), (7, 8), (8, 8))


ICONS = {
    "reset_points": ("source", reset_points),  # nie umiejętność: „Cofnij punkty” u nauczyciela
    "cleave": ("blade", cleave), "twin_cut": ("blade", twin_cut), "ember_slash": ("blade", ember_slash),
    "crux_strike": ("blade", crux_strike), "guard_stance": ("shield", guard_stance), "counter": ("shield", counter),
    "flame_shield": ("shield", flame_shield), "mend": ("source", mend), "bloom_aura": ("source", bloom_aura),
    "thorn_mark": ("thorn", thorn_mark), "numbing_needles": ("thorn", numbing_needles), "smoulder": ("thorn", smoulder),
    "weaken": ("thorn", weaken), "burning_thorn": ("thorn", burning_thorn), "snare": ("root", snare), "sapling": ("root", sapling),
}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (petal, draw) in ICONS.items():
        glyph = Glyph()
        draw(glyph)
        glyph.on(petal).save(OUT / f"{name}.png")


if __name__ == "__main__":
    main()
