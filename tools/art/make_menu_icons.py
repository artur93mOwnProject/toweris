"""Ikony menu: brakujące przedmioty (assets/items/, bez tła) i wiersze zakładki System (assets/ui/system/, kafelek 16×16
jak ikony umiejętności). Uruchomienie z katalogu projektu: python3 tools/art/make_menu_icons.py, potem --import
"""
from pathlib import Path

from PIL import Image

from make_skill_icons import (BARK, DARK, FIRE, GOLD, LEAF, LIME, PALE, PETALS, RED, STEEL, SUN, WHITE, WOOD, Glyph, rgb)

ITEMS = Path("assets/items")
SYSTEM = Path("assets/ui/system")
PETALS["system"] = ("182848", "2f4a74", "4a6ca0", "8fb0dc")


def bare(glyph):
    """Znak z ciemnym obrysem, bez kafelka."""
    base = Image.new("RGBA", glyph.img.size)
    for y in range(16):
        for x in range(16):
            near = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= x + dx < 16 and 0 <= y + dy < 16]
            if any(glyph.img.getpixel(p)[3] for p in near):
                base.putpixel((x, y), rgb(DARK))
    base.alpha_composite(glyph.img)
    return base.crop(base.getbbox())


def potion(g):
    g.shape(WOOD, 7, 2, 8, 2, 8, 3, 7, 3)
    g.line(PALE, 6, 4, 9, 4)
    g.line(PALE, 7, 5, 8, 5)
    g.pen.ellipse((4, 6, 11, 13), fill=rgb(RED))
    g.line(PALE, 6, 6, 9, 6)
    g.line(FIRE, 5, 8, 10, 8)
    g.dots(WHITE, (6, 9), (6, 10), (7, 11))


def throwing_stone(g):
    g.shape("7d8794", 4, 6, 7, 4, 11, 5, 12, 9, 10, 12, 5, 12, 3, 9)
    g.shape(STEEL, 5, 6, 7, 5, 10, 6, 8, 8, 5, 9)
    g.dots(WHITE, (6, 6), (7, 6))
    g.line("5b6370", 6, 11, 10, 11)


def firewood(g):
    for x, y in ((3, 9), (8, 9), (5, 4)):
        g.pen.ellipse((x, y, x + 4, y + 4), fill=rgb(WOOD), outline=rgb(BARK))
        g.dots("f0d0a0", (x + 2, y + 2), (x + 1, y + 2))
    g.line(LEAF, 10, 5, 12, 3)
    g.dots(LIME, (12, 3), (12, 4))


def needles(g):
    for x in (3, 6, 9):
        g.line(PALE, x, 13, x + 3, 4)
        g.dots(WHITE, (x + 3, 3))
        g.dots("a65cc8", (x, 13), (x, 12))


def save(g):
    g.shape(PALE, 3, 3, 11, 3, 13, 5, 13, 13, 3, 13)
    g.shape(STEEL, 5, 3, 10, 3, 10, 6, 5, 6)
    g.shape(WHITE, 5, 9, 11, 9, 11, 13, 5, 13)
    g.line(LEAF, 6, 11, 10, 11)


def language(g):
    g.shape(WHITE, 3, 3, 12, 3, 12, 10, 8, 10, 5, 13, 5, 10, 3, 10)
    g.line(RED, 5, 5, 10, 5)
    g.line("4a6ca0", 5, 7, 8, 7)


def screen(g):
    g.shape(PALE, 2, 3, 13, 3, 13, 10, 2, 10)
    g.shape("2c84c8", 3, 4, 12, 4, 12, 9, 3, 9)
    g.line("9ae0ff", 4, 8, 7, 5)
    g.line(STEEL, 7, 11, 8, 11)
    g.line(PALE, 5, 12, 10, 12)


def battles(g):
    for a, b in (((3, 3), (12, 12)), ((12, 3), (3, 12))):
        g.line(WHITE, *a, *b)
    for x, y in ((9, 12), (12, 9), (3, 9), (6, 12)):
        g.dots(GOLD, (x, y))
    g.dots(WOOD, (12, 12), (3, 12), (13, 13), (2, 13))


def music(g):
    g.line(WHITE, 6, 3, 6, 11)
    g.line(WHITE, 11, 3, 11, 10)
    g.line(WHITE, 6, 3, 11, 3, width=2)
    g.shape(GOLD, 4, 10, 6, 10, 6, 12, 4, 12)
    g.shape(GOLD, 9, 9, 11, 9, 11, 11, 9, 11)


def effects(g):
    g.shape(PALE, 2, 6, 4, 6, 7, 3, 7, 12, 4, 9, 2, 9)
    g.line(GOLD, 9, 6, 9, 9)
    g.line(SUN, 11, 4, 11, 11)
    g.line(WHITE, 13, 3, 13, 12)


def controls(g):
    g.shape(PALE, 3, 5, 12, 5, 14, 11, 11, 11, 10, 9, 5, 9, 4, 11, 1, 11)
    g.line(DARK, 4, 7, 6, 7)
    g.line(DARK, 5, 6, 5, 8)
    g.dots(RED, (11, 6))
    g.dots(LEAF, (10, 7))


def title(g):
    g.shape(RED, 7, 2, 8, 2, 13, 7, 2, 7)
    g.shape(PALE, 4, 8, 11, 8, 11, 13, 4, 13)
    g.shape(WOOD, 7, 10, 8, 10, 8, 13, 7, 13)


def quit_game(g):
    g.shape(WOOD, 3, 2, 9, 2, 9, 13, 3, 13)
    g.line(BARK, 3, 13, 9, 13)
    g.dots(GOLD, (8, 8))
    g.line(WHITE, 9, 8, 13, 8)
    g.dots(WHITE, (12, 7), (12, 9), (11, 6), (11, 10))


def main():
    SYSTEM.mkdir(parents=True, exist_ok=True)
    for draw in (potion, throwing_stone, firewood, needles):
        glyph = Glyph()
        draw(glyph)
        bare(glyph).save(ITEMS / f"{draw.__name__}.png")
    for draw in (save, language, screen, battles, music, effects, controls, title, quit_game):
        glyph = Glyph()
        draw(glyph)
        glyph.on("system").save(SYSTEM / f"{draw.__name__}.png")


if __name__ == "__main__":
    main()
