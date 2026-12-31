"""Maluje zwykłe potwory labiryntu (Ćma Świetlna, Korzonek), korzenie oplotu strażnika, efekt Płonącego Ciernia i ikony.

Uruchomienie z katalogu projektu: python3 tools/art/paint_labyrinth_beasts.py, potem dwa razy --import.
Korzenie i bryły rysuje root_rig.py; skrzydła ćmy to wielokąty z żyłkami, zwężane przy machnięciu.
"""
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.interpolate import CubicSpline

sys.path.insert(0, str(Path(__file__).parent))
from root_rig import BARK, MOSS, OLD, Canvas, rgb, save_frames, table, write_sprite_frames  # noqa: E402

SPRITES = Path("assets/sprites")
WING = ["24355f", "35629a", "4f9fbd", "86d6cf", "c4f5dc", "f4fff0"]
FUR = ["6b4a34", "a57c52", "d9b983", "f3e2b6", "fffbe6"]
ROOT = ["5a2c18", "8a5226", "bd8238", "dfad58", "f5d589", "fff2c4"]  # jasny, młody korzeń
EMBER = ["5c120a", "a82a10", "e05a1a", "ff9a32", "ffd66a", "fff6d0"]
INK = "101830"

# --- Ćma ---

UPPER = [(1, 3), (8, 13), (17, 18), (22, 15), (20, 7), (13, 0), (5, -2)]  # od tułowia na zewnątrz, w górę
LOWER = [(1, 0), (8, 0), (15, -4), (16, -11), (10, -14), (4, -9)]


def wing(c: Canvas, cx: float, cy: float, side: int, shape: list, spread: float, raise_by: float, spot: tuple) -> None:
    """Skrzydło: ciemny brzeg, jasne wnętrze z żyłkami i bursztynowe oko; `spread` zwęża je przy machnięciu."""
    loop = np.array(shape + [shape[0]], float)
    smooth = CubicSpline(np.arange(len(loop)), loop, bc_type="periodic")(np.linspace(0, len(shape), 60))
    where = lambda u, v: (cx + side * u * spread, cy - v - u * raise_by)
    image = Image.new("1", (c.w, c.h))
    ImageDraw.Draw(image).polygon([where(u, v) for u, v in smooth], fill=1)
    mask = np.array(image)
    depth = ndimage.distance_transform_edt(mask)
    out = np.hypot((c.xs - cx) / max(spread, 0.2), c.ys - cy)
    tone = np.where(depth <= 1.5, 1, np.where(depth <= 3, 2, 3))
    tone[(depth > 3) & (out < 13)] = 4
    angle = np.arctan2(cy - c.ys, np.abs(c.xs - cx) / max(spread, 0.2))
    veins = (np.abs(np.sin(angle * 5.5)) < 0.16) & (depth > 1.5) & (out > 5)
    tone[veins] -= 1
    tone[(side > 0) & mask] -= 0
    c.color[mask] = table(WING)[tone.clip(0, 5)][mask]
    c.mask |= mask
    rim = mask & (depth <= 1) & ((np.roll(mask, 1, 0) == 0) | (np.roll(mask, -side, 1) == 0))
    c.color[rim & (c.ys < cy)] = rgb(WING[2])
    sx, sy = where(*spot)
    r = 3.2
    ring = ((c.xs - sx) / max(spread, 0.35)) ** 2 + (c.ys - sy) ** 2
    c.color[mask & (ring <= r * r)] = rgb("7a3a12")
    c.color[mask & (ring <= (r - 1) ** 2)] = rgb("ffb52e")
    c.color[mask & (ring <= 1.2)] = rgb("fff3b0")


def moth(spread: float = 1.0, lift: float = 0, tilt: float = 0, eyes: str = "open", glow: int = 0, x: float = 24) -> Image.Image:
    c = Canvas(48, 58)
    y = 31 - lift
    for side in (-1, 1):
        wing(c, x + side * 2, y + 3, side, LOWER, spread * 0.95, tilt * 0.5, (11, -7))
    for side in (-1, 1):
        wing(c, x + side * 2, y, side, UPPER, spread, tilt, (15, 11))
    for i, r in enumerate((4.8, 4.4, 3.4, 2.0)):  # odwłok w paskach
        c.blob(x, y + 5 + i * 2.6, r, 2.4, FUR if i % 2 == 0 else ["4a3020", "7c5534", "a87c48", "c69c62", "dcb87c"], edge=None, lift=-0.1)
    for side in (-1, 1):  # pierzaste czułki
        c.tube([(x + side * 2, y - 7, 0.8), (x + side * 5, y - 12, 0.8), (x + side * 9, y - 14, 0.7)], FUR, edge=None, grooves=0, lift=-1)
        c.dots(FUR[2], [(x + side * k, y - h) for k, h in ((4, 13), (6, 15), (8, 16), (7, 12), (9, 13))])
    c.blob(x, y + 1, 6.6, 4.6, FUR, edge="a57c52", lift=0.6)  # kołnierz
    c.dots(FUR[1], [(x - 5, y + 4), (x - 2, y + 5), (x + 1, y + 5), (x + 4, y + 4)])
    c.blob(x, y - 4, 5.4, 4.6, FUR, edge="6b4a34", lift=0.4)
    x0, y0 = round(x), round(y - 4)
    for side in (-1, 1):
        ex = x0 + side * 3 - (1 if side > 0 else 0)
        if eyes == "shut":
            c.dots(INK, [(ex, y0 + 1), (ex + 1, y0 + 1)])
            continue
        c.dots(INK, [(ex + i, y0 + j) for i in (0, 1) for j in (-1, 0, 1)])
        c.dots("ffffff", [(ex, y0 - 1)])
        c.dots("ffb52e", [(ex + 1, y0 + 1)])
    c.dots("d98a6a", [(x0 - 5, y0 + 2), (x0 + 4, y0 + 2)])
    image = c.finish(INK)
    spark(image, glow)
    return image


def spark(image: Image.Image, phase: int) -> None:
    """Świetlny pył dookoła ćmy: więcej, gdy trzepie skrzydłami (`phase` od 10)."""
    many = 16 if phase >= 10 else 5
    for i in range(many):
        x = (i * 17 + 5 + phase * (3 if many > 5 else 0)) % 46 + 1
        y = (i * 29 + 7 + phase * 5) % 54 + 2
        if image.getpixel((x, y))[3] == 0:
            image.putpixel((x, y), rgb("fffbe0" if (i + phase) % 2 else "ffd65a") + (255,))
            if many > 5 and i % 3 == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    if image.getpixel((x + dx, y + dy))[3] == 0:
                        image.putpixel((x + dx, y + dy), rgb("ffd65a") + (255,))


MOTH = {
    "idle": [moth(1, 0, 0.1, glow=0), moth(0.86, 1, 0.25, glow=1), moth(0.6, 2, 0.4, glow=2), moth(0.8, 1, 0.05, glow=3), moth(1, 0, -0.15, glow=4),
             moth(1.02, -1, -0.05, glow=5)],
    "flutter": [moth(1, 7, 0.25, glow=10), moth(0.6, 8, 0.45, glow=11), moth(0.95, 8, -0.1, glow=12), moth(0.6, 7, 0.4, glow=13)],
    "broken": [moth(0.7, -6, -0.45, "shut", 0), moth(0.72, -6, -0.4, "shut", 1)],
    "attack": [moth(0.7, 3, 0.4), moth(0.45, 5, 0.5), moth(1.02, 0, -0.2), moth(1.02, -3, -0.35), moth(0.9, -1, -0.1), moth(0.8, 0, 0.1)],
    "hurt": [moth(0.55, 1, 0.5, "shut", x=22), moth(0.6, -2, 0.4, "shut", x=23), moth(0.8, -1, 0.1, "shut"), moth(0.95, 0, 0.0)],
    "defeat": [moth(0.6, 1, 0.5, "shut"), moth(0.8, -2, 0.2, "shut"), moth(0.9, -5, -0.3, "shut"), moth(0.85, -7, -0.45, "shut"), moth(0.8, -8, -0.55, "shut")],
}

# --- Korzonek ---


def rootling(squash: float = 0, lean: float = 0, sink: float = 0, eyes: str = "open", sap: int = 0, arms: float = 0, dirt: bool = False) -> Image.Image:
    c = Canvas(48, 50)
    ground = 47
    x, y = 24 + lean, ground - 11 + squash + sink
    for side in (-1, 1):  # nóżki i ręce z korzonków
        if not dirt:
            c.tube([(x + side * 4, y + 6, 3), (24 + side * 6, ground - 3, 2.2), (24 + side * 9, ground - 0.5, 1.1)], ROOT, grooves=0, lift=-0.6)
        c.tube([(x + side * 7, y + 1, 2.4), (x + side * 13, y + 3 - arms * 0.6, 1.8), (x + side * 15, y - 1 - arms, 1.4), (x + side * 18, y - 3 - arms, 0.7)],
               ROOT, grooves=0, lift=0.1 if side < 0 else -0.4)
        c.tube([(x + side * 14, y + 1 - arms, 1), (x + side * 17, y + 2 - arms, 0.6)], ROOT, grooves=0, lift=-0.3)
    leaves(c, x, y - 9, sap, squash)
    c.tube([(x, y - 9, 2.6), (x, y - 5, 6.2), (x, y + 1, 9.2 + squash * 0.3), (x, y + 5, 7.2)], ROOT, edge="8a5226", grooves=0, lift=0.5)
    for dy, half in ((-7, 5), (7, 7)):  # zmarszczki korzenia
        c.dots(ROOT[1], [(x + i, y + dy + abs(i) // 3) for i in range(-half, half - 3)])
        c.dots(ROOT[1], [(x + half - 1, y + dy + 1)])
    face(c, round(x), round(y), eyes)
    c.mask[ground:] = False  # nic nie wystaje spod podłogi
    if dirt:
        for dx, r in ((-13, 2.4), (-7, 3.4), (0, 3.9), (7, 3.4), (13, 2.4)):
            c.blob(24 + dx, ground - 1, r + 2, r, ["241410", "3a2018", "56331f", "74492a", "946238", "b07c4a"], edge="241410", lift=-0.2)
    return c.finish("1c0d14")


def leaves(c: Canvas, x: float, y: float, sap: int, sway: float) -> None:
    """Dwa liście i zawinięty pęd; przy ciągnięciu soków świecą falą od dołu."""
    green = ["1d3f22", "2c6430", "4d9133", "72ae32", "a5cb3f"] if not sap else ["23572d", "4d9133", "8cc63a", "d2ee6a", "fbffc8"]
    c.tube([(x, y + 3, 1.7), (x + 1, y - 2, 1.4), (x + sway * 0.4, y - 6, 1.2)], green, edge=None, grooves=0, lift=-0.5)
    for side in (-1, 1):
        c.tube([(x, y, 1), (x + side * 5, y - 5 + sway * 0.5, 3.0), (x + side * 10, y - 6 + sway, 2.4), (x + side * 14, y - 3 + sway * 1.4, 0.5)],
               green, edge="1d3f22", grooves=0, lift=0.6 if side < 0 else 0)
        c.dots(green[1], [(x + side * k, y - 5 + sway * 0.7 + (k > 9)) for k in range(4, 12)])
    c.tube([(x + sway * 0.4, y - 5, 1.6), (x + 1, y - 9, 2.6), (x + 1.5, y - 12 - (sap % 2), 0.8)], ["7a2a4a", "c0507a", "f08aa6", "ffc2cc", "fff0ee"] if not sap
           else ["b5541a", "f08a1c", "ffcf4a", "fff0a0", "ffffff"], edge="7a2a4a" if not sap else "b5541a", grooves=0, lift=0.4)


def face(c: Canvas, x: int, y: int, eyes: str) -> None:
    for side in (-1, 1):
        ex = x + (3 if side > 0 else -5)
        if eyes == "shut":
            c.dots(INK, [(ex, y), (ex + 1, y + 1), (ex + 2, y)])
        else:
            c.dots(INK, [(ex + i, y + j) for i in (0, 1) for j in (-1, 0, 1)])
            c.dots("ffffff", [(ex + (0 if side < 0 else 0), y - 1)])
            brow = [(ex - 1, y - 4), (ex, y - 3), (ex + 1, y - 3), (ex + 2, y - 2)] if side < 0 else [(ex + 2, y - 4), (ex + 1, y - 3), (ex, y - 3), (ex - 1, y - 2)]
            c.dots(ROOT[0], brow if eyes == "open" else [(ex, y - 3), (ex + 1, y - 3)])
        c.dots("e8926a", [(ex + (-2 if side < 0 else 2), y + 3), (ex + (-1 if side < 0 else 3), y + 3)])
    c.dots(ROOT[0], [(x - 1, y + 4), (x, y + 3), (x + 1, y + 4)] if eyes != "sip" else [(x - 1, y + 4), (x, y + 4), (x, y + 5), (x - 1, y + 5)])


ROOTLING = {
    "idle": [rootling(0), rootling(1), rootling(2), rootling(1), rootling(-1), rootling(-1, arms=1)],
    "dig": [rootling(0, 0, 6, "sip", 1, dirt=True), rootling(1, 0, 6, "sip", 2, 1, dirt=True), rootling(2, 0, 6, "sip", 1, 2, dirt=True),
            rootling(1, 0, 6, "sip", 2, 1, dirt=True)],
    "broken": [rootling(3, -1, 0, "shut", arms=-4), rootling(3, 1, 0, "shut", arms=-4)],
    "attack": [rootling(3, -2, arms=-2), rootling(2, -3, arms=3), rootling(-3, 3, -2, arms=8), rootling(-2, 5, arms=6), rootling(2, 3, arms=0), rootling(1, 1)],
    "cast": [rootling(2, 0, 5, "sip", 1, dirt=True), rootling(-2, 0, 3, "sip", 2, 8, dirt=True), rootling(-3, 0, 2, "sip", 1, 10, dirt=True), rootling(0, 0, 2, "open", 2, 4)],
    "hurt": [rootling(1, -4, eyes="shut", arms=5), rootling(3, -3, eyes="shut", arms=2), rootling(1, -1, eyes="shut"), rootling(0)],
    "defeat": [rootling(1, -2, eyes="shut", arms=6), rootling(4, 0, eyes="shut", arms=2), rootling(5, 0, 1, eyes="shut", arms=-4), rootling(6, 0, 2, eyes="shut", arms=-6),
               rootling(6, 0, 2, eyes="shut", arms=-7)],
}

# --- Korzenie oplotu ---


def coil(pull: float, seed: int = 0) -> Image.Image:
    """Korzenie wyrastające z ziemi i owinięte wokół postaci (widać tylko te przed nią)."""
    c = Canvas(44, 46)
    x, ground = 22, 43
    c.tube([(x - 14, ground, 3.4), (x - 12 + pull, ground - 9, 2.8), (x - 10 + pull, ground - 17, 2.2), (x - 13 + pull, ground - 24, 1.5), (x - 9 + pull, ground - 28, 0.7)],
           BARK, grooves=0, lift=0.5)
    c.tube([(x + 14, ground, 3.4), (x + 12 - pull, ground - 11, 2.7), (x + 11 - pull, ground - 21, 2.0), (x + 14 - pull, ground - 29, 1.4), (x + 10 - pull, ground - 34, 0.6)],
           BARK, grooves=0, lift=-0.2)
    for i, (y0, y1, r) in enumerate(((-3, -8, 2.5), (-11, -16, 2.2), (-21, -17, 1.7))):
        c.tube([(x - 12 + pull, ground + y0, r), (x - 4, ground + (y0 + y1) / 2 + 2.5, r), (x + 5, ground + (y0 + y1) / 2 + 1, r - 0.3), (x + 12 - pull, ground + y1, r - 0.8)],
               BARK if i != 1 else OLD, grooves=0, lift=0.6 - 0.2 * i)
    for tx, ty, s in ((-12, -14, -1), (12, -19, 1), (-3, -7, -1), (4, -14, 1)):  # kolce
        c.tube([(x + tx + (pull if tx < 0 else -pull), ground + ty, 1.8), (x + tx + s * 5, ground + ty - 4, 0.6)], OLD, grooves=0, lift=0.8)
    for lx, ly in ((-14, -25), (13, -30)):
        c.dots(MOSS[3], [(x + lx, ground + ly), (x + lx + 1, ground + ly), (x + lx + 1, ground + ly - 1)])
    return c.finish()


ROOTS = {"idle": [coil(0), coil(1), coil(2), coil(1)], "hurt": [coil(-3), coil(-2), coil(1)], "defeat": [coil(-2), coil(-4), coil(-6)]}

# --- Płonący Cierń ---

FX_W, FX_H, FX_X, FX_Y = 104, 84, 52, 70


def grown(points: list, part: float) -> list:
    """Pierwsza `part` (0-1) korzenia, z cienkim końcem."""
    p = np.array(points, float)
    line = CubicSpline(np.arange(len(p)), p)(np.linspace(0, (len(p) - 1) * part, max(int(6 * part), 2) + 2))
    line[:, 2] = np.maximum(line[:, 2] * np.linspace(1, 0.35, len(line)), 0.6)
    return [tuple(q) for q in line]


def thorns(step: int) -> Image.Image:
    """Klatka efektu: ciernie wyskakują dookoła celu, rozżarzają się od dołu i pękają w żar i płatki."""
    c = Canvas(FX_W, FX_H)
    grow = min((step + 1) / 4, 1.0)
    heat = np.clip((step - 2) / 4, 0, 1)
    if step < 9:
        for i, (side, start, reach, height) in enumerate(((-1, 34, 13, 40), (1, 34, 12, 44), (-1, 24, -6, 58), (1, 22, -9, 54), (-1, 10, 16, 30), (1, 12, 14, 27))):
            path = [(FX_X + side * start, FX_Y + (i > 3) * 6, 4.2 - 0.3 * i), (FX_X + side * (start + 6), FX_Y - height * 0.4, 3.4),
                    (FX_X + side * (start - 2), FX_Y - height * 0.8, 2.6), (FX_X + side * reach, FX_Y - height, 1.4)]
            colors = EMBER if heat > 0.2 * i ** 0.5 else ["2a1230", "4a1f52", "6c3490", "9a56c0", "c48ae0", "ecd0ff"]
            lift = heat * 1.0 - 0.6
            c.tube(grown(path, grow), colors, edge=colors[0], grooves=0, lift=lift)
            for k in (0.35, 0.6, 0.85):
                if grow >= k:
                    q = CubicSpline(np.arange(4), np.array(path))(3 * k)
                    c.tube([(q[0], q[1], 1.9), (q[0] + side * 5, q[1] - 5, 0.6)], colors, edge=None, grooves=0, lift=lift + 0.6)
    image = c.finish("3a0c10" if heat > 0.5 else "1c0a24") if c.mask.any() else Image.new("RGBA", (FX_W, FX_H))
    if step >= 5:
        embers(image, step - 5)
    return image


def embers(image: Image.Image, age: int) -> None:
    rng = np.random.default_rng(3)
    pen = ImageDraw.Draw(image)
    for i in range(90):
        angle, speed = rng.uniform(-math.pi, 0.15), rng.uniform(2, 11)
        x = FX_X + math.cos(angle) * speed * (age + 1) * 0.9 + rng.uniform(-14, 14)
        y = FX_Y - 22 + math.sin(angle) * speed * (age + 1) * 0.62 + 0.45 * age ** 2 + rng.uniform(-12, 12)
        side = max((4 if i % 5 == 0 else 3) - age // 2 - i % 2, 0)
        if side:
            color = [EMBER[5], EMBER[4], EMBER[3], EMBER[2], "c48ae0", "ecd0ff"][(i + age // 2) % 6]
            pen.rectangle([round(x), round(y), round(x) + side - 1, round(y) + side - 1], fill=rgb(color) + (255,))


def burning_thorn() -> None:
    blast = Image.open("assets/effects/skills/ember_blast_behind.png").convert("RGBA")
    count, wide, foot = 12, blast.width // 12, (31, 51)  # klatki i punkt zaczepienia z data/effects/ember_blast.tres
    front, behind = (Image.new("RGBA", (FX_W * count, FX_H)) for _ in range(2))
    for i in range(count):
        front.paste(thorns(i), (i * FX_W, 0))
        if i >= 3:  # płomienie dopiero, gdy ciernie się rozżarzą
            behind.paste(blast.crop(((i - 3) * wide, 0, (i - 2) * wide, blast.height)), (i * FX_W + FX_X - foot[0], FX_Y - foot[1]))
    front.save("assets/effects/skills/burning_thorn_front.png")
    behind.save("assets/effects/skills/burning_thorn_behind.png")
    Path("data/effects/burning_thorn.tres").write_text("""[gd_resource type="Resource" script_class="BattleClip" format=3]

[ext_resource type="Script" path="res://scripts/battle/battle_clip.gd" id="1_clip"]
[ext_resource type="Texture2D" path="res://assets/effects/skills/burning_thorn_front.png" id="front"]
[ext_resource type="Texture2D" path="res://assets/effects/skills/burning_thorn_behind.png" id="behind"]

[resource]
script = ExtResource("1_clip")
front = ExtResource("front")
behind = ExtResource("behind")
frames = %d
fps = 14.0
anchor = Vector2i(%d, %d)
loops = 1
grounded = true
""" % (count, FX_X, FX_Y))


# --- Korzenie wybijające spod podłogi: zwykły cios, młot i chwyt strażnika ---

BURST_W, BURST_H, BURST_X, BURST_Y = 72, 64, 36, 56


def burst(step: int) -> Image.Image:
    """Klatka: szpikulce z korzeni wyskakują pod celem, stoją chwilę i cofają się pod ziemię; dookoła lecą grudki."""
    c = Canvas(BURST_W, BURST_H)
    part = [0.35, 0.85, 1.0, 1.0, 0.97, 0.8, 0.5, 0.22, 0.0][step]
    for x, height, bend, r in ((-20, 26, -6, 3.2), (19, 30, 7, 3.4), (-9, 40, -5, 3.8), (10, 44, 4, 4.0), (0, 30, -2, 4.4)):
        if part > 0:
            tall = height * part
            c.tube([(BURST_X + x, BURST_Y, r), (BURST_X + x + bend * 0.2, BURST_Y - tall * 0.5, r * 0.8), (BURST_X + x + bend, BURST_Y - tall, 0.6)],
                   BARK if x < 10 else OLD, grooves=0, lift=0.5 if x < 0 else 0.0)
            if part > 0.7:
                side = 1 if bend > 0 else -1
                c.tube([(BURST_X + x + bend * 0.3, BURST_Y - tall * 0.5, 1.6), (BURST_X + x + bend * 0.3 + side * 6, BURST_Y - tall * 0.5 - 5, 0.6)],
                       OLD, grooves=0, lift=0.8)
    c.mask[BURST_Y + 1:] = False
    if 0 < step < 8:
        for x, r in ((-20, 2.6), (-9, 3.4), (0, 3.8), (10, 3.4), (19, 2.6)):
            c.blob(BURST_X + x, BURST_Y, r + 2, r * min(step, 2) / 2, ["241410", "3a2018", "56331f", "74492a", "946238", "b07c4a"], edge="241410", lift=-0.2)
    image = c.finish() if c.mask.any() else Image.new("RGBA", (BURST_W, BURST_H))
    rng, pen = np.random.default_rng(6), ImageDraw.Draw(image)
    for i in range(18):
        speed, x0 = rng.uniform(-3.4, 3.4), rng.uniform(-20, 20)
        rise = rng.uniform(5, 10)
        x, y = round(BURST_X + x0 + speed * step), round(BURST_Y - rise * step + 1.25 * step ** 2)
        if y < BURST_Y:
            side = 1 + i % 3
            pen.rectangle([x, y, x + side - 1, y + side - 1], fill=rgb(["74492a", "56331f", "b07c4a"][i % 3]) + (255,))
    return image


def root_burst() -> None:
    frames = [burst(i) for i in range(9)]
    strip = Image.new("RGBA", (BURST_W * len(frames), BURST_H))
    for i, frame in enumerate(frames):
        strip.paste(frame, (i * BURST_W, 0))
    strip.save("assets/effects/skills/root_burst.png")
    Path("data/effects/root_burst.tres").write_text("""[gd_resource type="Resource" script_class="BattleClip" format=3]

[ext_resource type="Script" path="res://scripts/battle/battle_clip.gd" id="1_clip"]
[ext_resource type="Texture2D" path="res://assets/effects/skills/root_burst.png" id="front"]

[resource]
script = ExtResource("1_clip")
front = ExtResource("front")
frames = %d
fps = 15.0
anchor = Vector2i(%d, %d)
loops = 1
grounded = true
""" % (len(frames), BURST_X, BURST_Y))


# --- Bursztynowy rozbłysk strażnika ---

FLARE = 72


def flare(step: int) -> Image.Image:
    """Klatka rozbłysku: błysk, promienie i odłamki bursztynu; gaśnie szachownicą, bez przezroczystości."""
    image = Image.new("RGBA", (FLARE, FLARE))
    pen, mid, rng = ImageDraw.Draw(image), FLARE // 2, np.random.default_rng(8)
    reach = [10, 22, 31, 34, 35, 35, 35, 35, 35][step]
    inner = [0, 0, 3, 11, 19, 25, 30, 35, 35][step]
    for i in range(14):
        angle, long = i / 14 * math.tau + 0.2, reach * (1.0 if i % 2 else 0.72)
        if inner >= long:
            continue
        for wide, color in ((3.4, "c4560f"), (2.2, "ffbe3c"), (1.0, "fffbe0")):
            wide *= 1 - step * 0.09
            side = (math.cos(angle + math.pi / 2) * wide, math.sin(angle + math.pi / 2) * wide)
            foot = (mid + math.cos(angle) * inner, mid + math.sin(angle) * inner)
            tip = (mid + math.cos(angle) * long, mid + math.sin(angle) * long)
            pen.polygon([(foot[0] + side[0], foot[1] + side[1]), tip, (foot[0] - side[0], foot[1] - side[1])], fill=rgb(color) + (255,))
    ball = [7, 12, 14, 11, 6, 0, 0, 0, 0][step]
    for size, color in ((ball, "f08a1c"), (ball - 2, "ffe987"), (ball - 5, "fffbe0")):
        if size > 0:
            pen.polygon([(mid - size, mid), (mid, mid - size * 1.2), (mid + size, mid), (mid, mid + size * 1.2)], fill=rgb(color) + (255,))
    for i in range(22):
        angle, speed = rng.uniform(0, math.tau), rng.uniform(2.2, 4.6)
        x, y = round(mid + math.cos(angle) * speed * (step + 1)), round(mid + math.sin(angle) * speed * (step + 1) + 0.25 * step ** 2)
        side = max(3 - step // 3 - i % 2, 1)
        pen.rectangle([x, y, x + side - 1, y + side - 1], fill=rgb(["ffbe3c", "ffe987", "f08a1c"][i % 3]) + (255,))
    if step >= 5:
        for y in range(FLARE):
            for x in range(FLARE):
                if (x + y) % 2 == step % 2 or step >= 7 and y % 2:
                    image.putpixel((x, y), (0, 0, 0, 0))
    return image


def guardian_flare() -> None:
    frames = [flare(i) for i in range(9)]
    strip = Image.new("RGBA", (FLARE * len(frames), FLARE))
    for i, frame in enumerate(frames):
        strip.paste(frame, (i * FLARE, 0))
    strip.save("assets/effects/skills/guardian_flare.png")
    Path("data/effects/guardian_flare.tres").write_text("""[gd_resource type="Resource" script_class="BattleClip" format=3]

[ext_resource type="Script" path="res://scripts/battle/battle_clip.gd" id="1_clip"]
[ext_resource type="Texture2D" path="res://assets/effects/skills/guardian_flare.png" id="front"]

[resource]
script = ExtResource("1_clip")
front = ExtResource("front")
frames = %d
fps = 16.0
anchor = Vector2i(%d, %d)
loops = 1
""" % (len(frames), FLARE // 2, FLARE // 2))


# --- Ikony zamiarów 9×9 ---

GRIDS = {
    "intent_flare": "....a....|.a.aba.a.|..abcba..|.abcdcba.|abcdddcba|.abcdcba.|..abcba..|.a.aba.a.|....a....",
    "intent_sap": "...a.....|..aea.aa.|.aeeaaeea|.aeeeeeea|..aaeeaa.|...afa...|.aaafaaa.|afaafaafa|.a.afa.a.",
    "intent_dust": "a..a.a..a|aga...aga|aggaaagga|agdgagdga|.agghgga.|..aghga..|.agahaga.|.aa.a.aa.|.........",
    "intent_thorn": ".......aa|..a...aia|.aia.aiia|..aiaija.|...aijaa.|..aijaija|.aija.aa.|aija.....|aaa......",
}
INKS = {"a": INK, "b": "f08a1c", "c": "ffd65a", "d": "fffbe0", "e": "6ebe50", "f": "a06a38", "g": "86d6cf", "h": "f3e2b6", "i": "c48ae0", "j": "8a4ab0"}


def icons() -> None:
    for name, grid in GRIDS.items():
        rows = grid.split("|")
        image = Image.new("RGBA", (9, 9))
        for y, row in enumerate(rows):
            for x, mark in enumerate(row):
                if mark != ".":
                    image.putpixel((x, y), rgb(INKS[mark]) + (255,))
        image.save(f"assets/ui/{name}.png")


SPEEDS = {"idle": 7, "flutter": 14, "dig": 7, "broken": 4, "attack": 10, "cast": 8, "hurt": 10, "defeat": 9}
LOOPS = {"idle", "flutter", "dig", "broken"}


def main() -> None:
    for name, clips in (("glow_moth", MOTH), ("rootling", ROOTLING), ("guardian_roots", ROOTS)):
        folder = SPRITES / f"monster_{name}"
        save_frames(folder, clips)
        clips["idle"][0].save(folder / "south.png")
        write_sprite_frames(Path(f"data/sprites/{name}_frames.tres"), folder.name, clips, SPEEDS, LOOPS)
    burning_thorn()
    root_burst()
    guardian_flare()
    icons()


if __name__ == "__main__":
    main()
