"""Obóz kandydatów (tymczasowo, art/TODO.md): namioty, czerwony płatek, wycięta brama korzenia i portrety kandydatów.

Uruchomienie z katalogu projektu: python3 tools/art/make_camp.py
"""
import os
import random
from PIL import Image, ImageDraw
from make_capital import CANDIDATES, recolor

OBJECTS = "assets/objects/camp"
PORTRAITS = "assets/ui/portraits"
OUTLINE = (38, 24, 28, 255)
WOOD = (122, 78, 46, 255)
# Barwy płótna: światło, środek, cień, głęboki cień.
CANVAS = {
    "tent_sand": [(232, 207, 158), (209, 176, 124), (170, 133, 92), (118, 86, 66)],
    "tent_blue": [(126, 164, 190), (92, 130, 164), (66, 97, 133), (46, 66, 98)],
}
SIZE = (56, 48)
TOP, LEFT, RIGHT, FOOT, BACK = (22, 6), (4, 42), (38, 42), 42, 14  # tylny koniec kalenicy jest o BACK px w prawo

GATE_SOURCE = "art/pixellab/world/places/kohaku_gate.png"
GATE = "art/pixellab/world/places/camp_gate.png"
ARENA_GATE = "art/pixellab/world/places/arena_gate.png"  # ta sama brama nad ringiem w Wakabie
ARENA_EDGE, ARENA_BANK = 121, 104  # bez paska trawy na prawo od łuku, nad brzegiem łąki
CLEAR = (0, 0, 0, 0)
ARENA_CUT = 12  # tyle pustych rzędów u góry wystawałoby za mapę
GATE_CUT = [(50, 118), (50, 66), (60, 44), (74, 34), (92, 34), (106, 44), (116, 60), (122, 66), (122, 118), (102, 130), (74, 130)]
CAMPERS = ["violet_shirt", "blue_hood", "red_miner"]


def tent(name, tones):
    light, mid, dark, deep = [t + (255,) for t in tones]
    img = Image.new("RGBA", SIZE)
    d = ImageDraw.Draw(img)
    back = (TOP[0] + BACK, TOP[1] - 1)
    side = [TOP, back, (RIGHT[0] + BACK, FOOT - 5), RIGHT]
    d.polygon(side, fill=mid)
    for i, x in enumerate(range(4, BACK, 4)):  # fałdy płótna
        d.line([(TOP[0] + x, TOP[1]), (RIGHT[0] + x, FOOT - 1 - x // 3)], fill=dark if i % 2 else light)
    d.line([(TOP[0] + 1, TOP[1] + 1), (back[0], back[1] + 1)], fill=light)
    d.polygon([TOP, LEFT, RIGHT], fill=light)
    d.polygon([TOP, (TOP[0] + 3, FOOT), RIGHT], fill=mid)
    d.polygon([(TOP[0], 14), (15, FOOT), (28, FOOT)], fill=deep)  # wejście
    d.polygon([(TOP[0], 17), (18, FOOT), (25, FOOT)], fill=OUTLINE)
    d.line([(TOP[0], 14), (15, FOOT)], fill=dark)
    d.line([(LEFT[0] + 3, FOOT - 3), (13, FOOT - 3)], fill=mid)
    d.line([(29, FOOT - 3), (RIGHT[0] - 2, FOOT - 3)], fill=dark)
    d.line(side + [LEFT, TOP, RIGHT], fill=OUTLINE)
    d.line([LEFT, RIGHT], fill=OUTLINE)
    d.line([(TOP[0], 2), (TOP[0], 8)], fill=WOOD)
    rng = random.Random(name)
    for x in range(LEFT[0], RIGHT[0] + BACK, 3):  # trawa u podstawy, żeby namiot nie wisiał nad ziemią
        if not 14 <= x <= 28:
            y = FOOT if x < RIGHT[0] else FOOT - (x - RIGHT[0]) // 3
            d.line([(x, y), (x + rng.choice([-1, 0, 1]), y - rng.randint(1, 3))], fill=(70, 130, 52, 255))
    img.save(f"{OBJECTS}/{name}.png")


def petal():
    """Płatek czerwonej lilii pajęczej: wąski i odwinięty jak pazur."""
    rows = ["..............", ".........oo...", ".......ooRro..", "......oRRro...", ".....oRro.....", "....oRro......",
            "....oRo.......", "....oRro......", ".....oRroo....", "......ooRRo...", "........oo...."]
    colors = {"o": (74, 8, 24, 255), "R": (226, 34, 52, 255), "r": (158, 18, 40, 255)}
    img = Image.new("RGBA", (len(rows[0]), len(rows)))
    for y, row in enumerate(rows):
        for x, key in enumerate(row):
            if key in colors:
                img.putpixel((x, y), colors[key])
    img.save(f"{OBJECTS}/red_petal.png")


def gate():
    source = Image.open(GATE_SOURCE).convert("RGBA")
    mask = Image.new("L", source.size)
    ImageDraw.Draw(mask).polygon(GATE_CUT, fill=255)
    source.putalpha(mask)
    source.save(GATE)
    arena = source.copy()
    arena.paste(CLEAR, (ARENA_EDGE, 0, source.width, ARENA_BANK))
    arena.crop((0, ARENA_CUT, source.width, source.height)).save(ARENA_GATE)


def portraits():
    for name in CAMPERS:
        person, turn, saturation = CANDIDATES[name]
        img = Image.open(f"{PORTRAITS}/{person}.png").convert("RGBA")
        img.putdata([recolor(c, turn, saturation) for c in img.get_flattened_data()])
        img.save(f"{PORTRAITS}/candidate_{name}.png")


if __name__ == "__main__":
    os.makedirs(OBJECTS, exist_ok=True)
    for tent_name, tent_tones in CANVAS.items():
        tent(tent_name, tent_tones)
    petal()
    gate()
    portraits()
