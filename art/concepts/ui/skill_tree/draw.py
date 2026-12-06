"""Szkice ekranu drzewka umiejętności (A: kwiat od środka, B: roślina na łodydze), 480x270 ×3.

Uruchom: python3 art/concepts/ui/skill_tree/draw.py art/concepts/ui/skill_tree
"""
import math, sys
from PIL import Image, ImageDraw, ImageFont

OUT = sys.argv[1]
W, H = 480, 270
PAPER = (241, 227, 191); FRAME = (22, 76, 45); INK = (61, 43, 31); RED = (184, 54, 30)
DIS = (168, 148, 120); BG = (40, 52, 44); GOLD = (255, 210, 77); NAR = (110, 91, 73)
PETALS = [("Blade", (232, 80, 74)), ("Shield", (79, 143, 224)), ("Source", (92, 196, 106)),
          ("Thorn", (166, 92, 200)), ("Root", (176, 122, 69))]
STAGES = ["Seed", "Sprout", "Bud", "Bloom"]
font = ImageFont.load_default(size=9)
small = ImageFont.load_default(size=8)


def base():
    im = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(im)
    d.rectangle((6, 6, W - 7, H - 7), fill=PAPER, outline=FRAME, width=3)
    for x, y in ((6, 6), (W - 7, 6), (6, H - 7), (W - 7, H - 7)):
        d.ellipse((x - 5, y - 5, x + 5, y + 5), fill=RED, outline=FRAME)
    d.text((16, 12), "Bloom of Hero", font=font, fill=RED)
    d.text((16, 24), "Stage: Seed   Points: 3", font=font, fill=INK)
    return im, d


def node(d, x, y, color, state, rank=0, selected=False):
    """state: known / learnable / locked"""
    r = 6
    if state == "known":
        d.ellipse((x - r, y - r, x + r, y + r), fill=color, outline=INK)
        for i in range(3):  # kropki rangi
            cx = x - 4 + i * 4
            d.rectangle((cx - 1, y + r + 2, cx + 1, y + r + 4), fill=GOLD if i < rank else DIS)
    elif state == "learnable":
        d.ellipse((x - r, y - r, x + r, y + r), fill=PAPER, outline=color, width=2)
    else:
        d.ellipse((x - r + 2, y - r + 2, x + r - 2, y + r - 2), fill=DIS)
    if selected:
        d.ellipse((x - r - 3, y - r - 3, x + r + 3, y + r + 3), outline=GOLD, width=2)


def info_panel(d, x0):
    d.rectangle((x0, 40, W - 16, 212), fill=(233, 216, 172), outline=FRAME)
    y = 46
    d.text((x0 + 6, y), "Cleave", font=font, fill=RED); y += 12
    d.text((x0 + 6, y), "Blade  ·  Rank 1/3", font=small, fill=INK); y += 11
    d.text((x0 + 6, y), "Damage 12-16   4 SP", font=small, fill=INK); y += 11
    d.text((x0 + 6, y), "Breaks armour", font=small, fill=NAR); y += 16
    d.text((x0 + 6, y), "Next rank: 2 points", font=small, fill=INK); y += 11
    d.text((x0 + 6, y), "x2.0 -> x2.4 damage", font=small, fill=INK); y += 16
    d.text((x0 + 6, y), "Rank 3: bleeding", font=small, fill=NAR); y += 20
    d.text((x0 + 6, y), "Legend:", font=small, fill=INK); y += 12
    for label, st in (("known", "known"), ("teacher", "learnable"), ("locked", "locked")):
        node(d, x0 + 12, y + 4, PETALS[0][1], st, 1 if st == "known" else 0)
        d.text((x0 + 24, y), label, font=small, fill=INK)
        y += 16


def legend_bottom(d):
    d.rectangle((16, 222, W - 16, 256), fill=(233, 216, 172), outline=FRAME)
    d.text((22, 228), "Enter: raise rank   Arrows: move   Esc: back", font=small, fill=NAR)
    d.text((22, 240), "Grey rings open with the next bloom stage (Sprout, Bud, Bloom).", font=small, fill=NAR)


def sketch_a():
    im, d = base()
    cx, cy = 150, 128
    radii = [28, 46, 64, 82]
    for i, r in enumerate(radii):  # pierścienie etapów
        d.ellipse((cx - r, cy - r, cx + r, cy + r), outline=DIS if i else INK)
        d.text((cx + 60 + i * 0, 196 - 0 + i * 0) if False else (16, 150 + i * 12), f"ring {i + 1}: {STAGES[i]}", font=small, fill=DIS if i else INK)
    for p, (name, color) in enumerate(PETALS):
        ang = -math.pi / 2 + p * 2 * math.pi / 5
        # kształt płatka
        pts = []
        for t in range(0, 21):
            a = ang + math.sin(t / 20 * math.pi) * 0.42 * (1 if t < 21 else 1)
        tip = (cx + math.cos(ang) * 102, cy + math.sin(ang) * 102)
        left = (cx + math.cos(ang - 0.5) * 60, cy + math.sin(ang - 0.5) * 60)
        right = (cx + math.cos(ang + 0.5) * 60, cy + math.sin(ang + 0.5) * 60)
        tint = tuple(int(c * 0.25 + 241 * 0.75) for c in color)
        d.polygon([(cx, cy), left, tip, right], fill=tint, outline=color)
        lx, ly = cx + math.cos(ang) * 116, cy + math.sin(ang) * 112
        d.text((lx - 12, ly - 5), name, font=small, fill=color)
    for p, (name, color) in enumerate(PETALS):
        ang = -math.pi / 2 + p * 2 * math.pi / 5
        for i, r in enumerate(radii):
            for side in (-1, 1):
                dx, dy = math.cos(ang), math.sin(ang)
                x, y = cx + dx * (r + 4) - dy * side * 9, cy + dy * (r + 4) + dx * side * 9
                if i == 0:
                    st = "known" if (p == 0 and side == -1) else "learnable" if p in (1, 4) and side == 1 else "locked" if p == 3 else "learnable"
                    rank = 1 if st == "known" else 0
                else:
                    st, rank = "locked", 0
                node(d, x, y, color, st, rank, selected=(p == 0 and side == -1 and i == 0))
    d.ellipse((cx - 14, cy - 14, cx + 14, cy + 14), fill=(255, 170, 80), outline=INK)
    d.text((cx - 3, cy - 6), "?", font=font, fill=INK)
    d.text((cx - 22, cy + 16), "Fire?", font=small, fill=RED)
    info_panel(d, 300)
    legend_bottom(d)
    d.text((300, 28), "A: flower from the centre", font=small, fill=NAR)
    return im


def sketch_b():
    im, d = base()
    cx = 150
    rows = [196, 156, 116, 76]  # etapy od dołu
    cols = [-100, -50, 0, 50, 100]
    # korzenie i łodyga
    for dx in (-18, -8, 6, 16):
        d.line((cx, 206, cx + dx, 216), fill=(120, 84, 50), width=2)
    d.line((cx, 206, cx, 44), fill=FRAME, width=4)
    # kwiat na szczycie (cel: rozkwit)
    for k in range(5):
        a = -math.pi / 2 + k * 2 * math.pi / 5
        x, y = cx + math.cos(a) * 9, 40 + math.sin(a) * 9
        d.ellipse((x - 6, y - 6, x + 6, y + 6), fill=DIS, outline=INK)
    d.ellipse((cx - 5, 35, cx + 5, 45), fill=(255, 170, 80), outline=INK)
    for i, y in enumerate(rows):
        d.text((18, y - 5), STAGES[i], font=small, fill=INK if i == 0 else DIS)
        d.line((52, y, 250, y), fill=DIS if i else NAR)
        for c, (name, color) in enumerate(PETALS):
            x = cx + cols[c]
            d.line((cx, y + 10, x, y), fill=FRAME if i == 0 else DIS, width=2)  # gałązka od łodygi
            for side in (-1, 1):
                nx = x + side * 9
                if i == 0:
                    st = "known" if (c == 0 and side == -1) else "locked" if c == 3 else "learnable"
                else:
                    st = "locked"
                node(d, nx, y - 2, color, st, 1 if st == "known" else 0, selected=(c == 0 and side == -1 and i == 0))
    for c, (name, color) in enumerate(PETALS):
        x = cx + cols[c]
        d.text((x - 12, 212), name, font=small, fill=color)
    info_panel(d, 300)
    legend_bottom(d)
    d.text((300, 28), "B: plant on a stem", font=small, fill=NAR)
    return im


for name, fn in (("sketch_a", sketch_a), ("sketch_b", sketch_b)):
    img = fn()
    img.resize((W * 3, H * 3), Image.NEAREST).save(f"{OUT}/{name}.png")
