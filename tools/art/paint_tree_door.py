"""Maluje drzwi Hanataki (mapa tree_door): podstawę pnia z fałdami kory, korzenie obejmujące plac i wielkie drzwi
w kształcie liścia. Paleta kory i mchu z mapy świata (paint_world.py), próg ze ściętego drewna (tree_rings.py).

Wynik: assets/world/tree_door_terrain.png (nakładka na trawę), światło drzwi w assets/objects/tree_door/ (dodawane do
obrazu, rozjaśnia je TreeDoor) i kratki zajęte przez pień (art/pixellab/world/places/tree_door_cells.json) dla
tools/maps/build_tree_door.gd.

Uruchomienie z katalogu projektu: python3 tools/art/paint_tree_door.py, potem dwa razy --import i generator mapy.
"""
import json
import math

import numpy as np
from PIL import Image
from scipy import ndimage

from paint_world import BARK, MOSS, dither, noise, pick, rgb, rng
from tree_rings import cut_wood

TILE = 16
SIZE = (33, 27)  # kratki; jak SIZE w build_tree_door.gd
W, H = SIZE[0] * TILE, SIZE[1] * TILE
CX = W / 2 - 0.5
SILL = 178  # dolny brzeg drzwi
SPRING = 96  # tu proste boki przechodzą w łuk
PEAK = 10  # czubek łuku
HALF = 50  # połowa szerokości drzwi
FRAME = 13  # szerokość rzeźbionej ramy
WOOD = ["2c120e", "4a2015", "6a3320", "8a4a2a", "a96438", "c4824c", "dba468"]
GOLD = ["5a3314", "95601f", "cf9636", "f2cd6b", "fff0b4"]
LIGHT = [(255, 226, 138), (255, 190, 84), (230, 130, 48)]
OUT = "assets/objects/tree_door/"

ys, xs = np.mgrid[0:H, 0:W].astype(float)
dx = xs - CX
soft = dither((H, W))


def door_half(y):
    """Połowa szerokości otworu na wysokości y: proste boki i łuk zbiegający się w czubek jak liść."""
    t = np.clip((SPRING - y) / (SPRING - PEAK), 0, 1)
    return HALF * (1 - t ** 1.9) ** 0.92


opening = (np.abs(dx) <= door_half(ys)) & (ys > PEAK) & (ys <= SILL)
from_door = ndimage.distance_transform_edt(~opening)
in_door = ndimage.distance_transform_edt(opening)


def trunk_foot():
    """Dolny brzeg pnia w każdej kolumnie: przy drzwiach wysoko, dalej korzenie schodzą ku brzegom mapy."""
    side = np.abs(np.arange(W) - CX)
    rise = np.clip((side - 104) / 160, 0, 1)
    foot = SILL + 2 + 128 * rise ** 1.35
    foot += 13 * np.exp(-((side - 76) / 13) ** 2)  # korzenie-filary po bokach drzwi
    knots = np.arange(0, W + 24, 12)
    bumps = np.interp(np.arange(W), knots, rng.uniform(-1, 1, len(knots)))
    lobes = 10 * np.abs(np.sin(side / 23.0 + 0.6)) + 5 * bumps
    return ndimage.gaussian_filter1d(foot + lobes * np.clip((side - 88) / 40, 0, 1), 2.0)


foot = trunk_foot()
trunk = ys < foot[None, :]


def field(across, along, scale_across, scale_along):
    """Szum rozciągnięty wzdłuż włókien drewna."""
    table = rng.random((900, 60))
    return ndimage.map_coordinates(table, [across / scale_across + 450, along / scale_along + 5], order=3, mode="wrap")


def bark():
    fan = 0.62 + 0.85 * (ys / 300) ** 2  # u góry włókna biegną pionowo, na dole rozchodzą się w korzenie
    push = 26 * np.exp(-np.maximum(from_door - FRAME, 0) / 30.0) * np.sign(dx)  # omijają drzwi
    fibre = (dx - push) / fan + 4 * np.sin(ys / 47 + dx / 60)
    big = field(fibre, ys, 26, 190)
    middle = field(fibre, ys, 9, 90)
    fine = field(fibre, ys, 3.2, 34)
    height = ndimage.gaussian_filter(big * 26 + middle * 8 + fine * 1.6, 0.6)
    slope = np.gradient(height, axis=1)
    value = 0.44 + slope * 0.19 + (big - 0.5) * 0.42 + (middle - 0.5) * 0.18
    value[(middle < 0.27) & (fine < 0.62)] -= 0.20  # głębokie szczeliny
    low = foot[None, :] - ys
    value += 0.10 * np.exp(-((low - 26) / 12) ** 2) - 0.34 * np.exp(-np.maximum(low, 0) / 5.0)  # zaokrąglone stopy korzeni
    value -= 0.26 * np.exp(-np.maximum(from_door - FRAME, 0) / 9.0)  # cień wokół ramy
    value += 0.20 * np.exp(-((dx / 150) ** 2 + ((ys - 150) / 110) ** 2)) * (from_door > FRAME)  # złoto świtu z drzwi
    value -= 0.10 * np.clip((60 - ys) / 60, 0, 1)
    colors = pick(BARK, value.clip(0.03, 0.97), soft, 0.42)
    patches = noise((H, W), 30) * 0.62 + noise((H, W), 8) * 0.38
    wet = np.clip(1 - low / 90, 0, 1) * 0.17 + np.clip(np.abs(dx) / 264, 0, 1) * 0.06
    mossy = (patches + wet + (value - 0.45) * 0.28 > 0.83) & (from_door > FRAME + 5)
    colors[mossy] = pick(MOSS, (value * 0.95).clip(0.05, 0.85), soft, 0.4)[mossy]
    return colors


def frame(image):
    """Rzeźbiona rama z żywego drewna: wałek oświetlony z lewej i listki co kilkanaście pikseli."""
    band = (from_door > 0) & (from_door <= FRAME) & (ys <= SILL + 4)
    u = from_door / FRAME
    round_light = np.sin(np.clip(u, 0, 1) * math.pi)
    lit = np.where(dx < 0, u, 1 - u)
    value = 0.30 + round_light * 0.34 + lit * 0.20 - 0.14 * (np.sin(ys * 0.55 + np.abs(dx) * 0.35) > 0.86)
    image[band] = pick(WOOD, value.clip(0.02, 0.98), soft, 0.3)[band]
    for near, far in ((0, 1.6), (FRAME - 1.2, FRAME + 1.5)):
        image[(from_door > near) & (from_door <= far) & (ys <= SILL + 4)] = rgb(["1c0808"])[0]
    middle = [(CX + s * (door_half(y) + FRAME * 0.52), y) for s in (-1, 1) for y in range(SPRING, SILL - 4, 15)]
    for t in np.linspace(0.12, 0.93, 6):
        y = SPRING - t * (SPRING - PEAK)
        half = float(door_half(np.array(y)))
        slope = float(door_half(np.array(y + 1)) - door_half(np.array(y - 1))) / 2
        size = math.hypot(1, slope)
        for s in (-1, 1):
            middle.append((CX + s * (half + FRAME * 0.52 / size), y - FRAME * 0.52 * slope / size))
    for x, y in middle:
        _carved_leaf(image, x, y, 1 if x > CX else -1)


def _carved_leaf(image, x, y, side):
    for i in range(-5, 6):
        width = 2.6 * (1 - (i / 5.5) ** 2) ** 0.7
        for j in range(-3, 4):
            if abs(j) <= width:
                tone = 1 if j == 0 else 3 if j * side < 0 else 2
                px, py = int(round(x + j + i * 0.35 * side)), int(round(y + i))
                if 0 <= px < W and 0 <= py < H:
                    image[py, px] = rgb(GOLD)[tone]


def emblem():
    """Liść Hanataki na obu skrzydłach: (obrys i żyłki, środek blaszki)."""
    top, bottom = 52.0, 148.0
    t = np.clip((ys - top) / (bottom - top), 0, 1)
    half = 33 * np.sin(np.pi * t ** 0.78) ** 0.9
    blade = (np.abs(dx) < half) & (ys > top) & (ys < bottom)
    edge = blade & ~ndimage.binary_erosion(blade, iterations=2)
    vein = blade & (((ys - np.abs(dx) * -0.75) % 15) < 1.7) & (np.abs(dx) > 2)
    stalk = (np.abs(dx) < 1.6) & (ys >= bottom - 4) & (ys < bottom + 13)
    return edge | vein | stalk, blade


def door(image):
    planks = np.floor((np.abs(dx) + 1) / 10)
    seam = ((np.abs(dx) + 1) % 10) < 1.2
    grain = field(np.abs(dx) + planks * 37, ys + planks * 90 + (dx > 0) * 400, 2.2, 46)
    value = 0.47 + (grain - 0.5) * 0.42 + (planks % 2) * 0.05 - (dx > 0) * 0.05
    value -= 0.34 * np.exp(-in_door / 6.0) + 0.16 * np.clip((SPRING - ys) / 90, 0, 1)
    value[seam] -= 0.22
    lines, blade = emblem()
    value[blade] += 0.07
    colors = pick(WOOD, value.clip(0.02, 0.98), soft, 0.35)
    for y in (70, 160):  # mosiężne okucia z zawiasami
        bar = (np.abs(ys - y) < 4) & (np.abs(dx) > 5) & ~blade
        shine = np.clip(0.55 - (ys - y) * 0.13 + 0.12 * np.sin(np.abs(dx) * 0.7), 0.05, 0.9)
        colors[bar] = pick(GOLD, shine, soft, 0.3)[bar]
        colors[(np.abs(ys - y) >= 3) & (np.abs(ys - y) < 4) & bar] = rgb(["2c120e"])[0]
        for s in (-1, 1):
            for x in (16, 30, 42):
                stud = (np.hypot(dx - s * x, ys - y) < 2.2) & ~blade
                colors[stud] = rgb(GOLD)[3]
    colors[ndimage.binary_dilation(lines, iterations=1) & blade] = rgb(["35170f"])[0]
    colors[lines] = pick(GOLD, np.clip(0.56 - dx / 90 + (soft - 0.5) * 0.2, 0, 1), soft, 0.2)[lines]
    colors[(np.abs(dx) < 1.2)] = rgb(["1c0808"])[0]
    for s in (-1, 1):  # kołatki-pierścienie
        ring = np.hypot(dx - s * 25, (ys - 144) * 0.95)
        colors[(ring > 4) & (ring < 6.4)] = rgb(GOLD)[3]
        colors[(ring >= 6.4) & (ring < 7.4)] = rgb(["35170f"])[0]
    image[opening] = colors[opening]


def ground(image, seen):
    """Cień pnia na trawie, próg ze ściętego korzenia i kępki trawy na stopach korzeni."""
    alpha = np.where(seen, 255, 0)
    below = ys - foot[None, :]
    shade = (below >= 0) & (below < 9) | (below >= 9) & (below < 13) & (soft > 0.5)
    image[shade] = (18, 26, 40)
    alpha[shade] = 96
    step = np.array(cut_wood(84, 21, side=6, seed=4, ring_gap=7.0))
    x0, y0 = int(CX + 0.5) - step.shape[1] // 2, SILL - 12
    on = np.zeros((H, W), bool)
    on[y0:y0 + step.shape[0], x0:x0 + step.shape[1]] = step[..., 3] > 0
    on &= ys > SILL
    view = np.zeros((H, W, 3), int)
    view[y0:y0 + step.shape[0], x0:x0 + step.shape[1]] = step[..., :3]
    image[on] = view[on]
    alpha[on] = 255
    under = np.roll(on, 4, 0) & ~on & ~seen
    image[under], alpha[under] = (18, 26, 40), 96
    for x in range(1, W - 1):
        if rng.random() < 0.5 and abs(x - CX) > HALF + 24:
            tall, y = int(rng.integers(2, 6)), int(foot[x])
            image[y - tall + 1:y + 3, x] = rgb(["4d9133"])[0]
            alpha[y - tall + 1:y + 3, x] = 255
            image[y - tall + 1, x] = rgb(["97c136"])[0]
    return alpha


def ivy(image):
    """Pnącza z młodymi liśćmi zwisają z góry i z ramy."""
    for x, start, length in ((40, 0, 120), (70, 0, 74), (118, 0, 96), (168, 0, 58), (352, 0, 66), (404, 0, 110), (446, 0, 70), (492, 0, 132)):
        for step in range(length):
            px, py = int(x + 3 * math.sin(step / 11 + x)), start + step
            image[py, px] = rgb(["23572d"])[0]
            if step % 5 == 2:
                turn = 1 if step % 10 == 2 else -1
                for a, b, tone in ((1, 0, 5), (2, 0, 6), (1, 1, 3), (2, 1, 5), (3, 0, 4), (2, -1, 7), (1, 2, 1), (2, 2, 1)):
                    if 0 <= px + a * turn < W and 0 <= py + b < H:
                        image[py + b, px + a * turn] = rgb(MOSS)[tone]


def save_light(name, strength, box=None):
    """Światło jako kilka stopni jasności z ditheringiem, na czarnym tle (rysowane przez dodawanie)."""
    level = np.floor(np.clip(strength, 0, 1) * 6 + soft * 0.9) / 6
    tone = np.where(level[..., None] > 0.66, LIGHT[0], np.where(level[..., None] > 0.33, LIGHT[1], LIGHT[2]))
    pixels = np.dstack([tone, np.clip(level, 0, 1) * 255]).astype(np.uint8)
    pixels[level <= 0] = 0
    Image.fromarray(pixels, "RGBA").crop(box).save(OUT + name + ".png", optimize=True)


def lights():
    lines, blade = emblem()
    seam = np.exp(-np.abs(dx) / 1.6) * (0.72 + 0.28 * np.sin(ys / 9)) + 0.35 * np.exp(-np.abs(dx) / 7)
    rim = np.exp(-np.maximum(in_door - 1, 0) / 1.8) * 0.75
    sill = np.exp(-np.abs(ys - SILL) / 3.0)
    save_light("seams", np.maximum.reduce([seam, rim, sill * 0.9]) * opening)
    glow = ndimage.gaussian_filter(lines.astype(float), 3.0) * 1.1
    save_light("leaf", np.maximum(lines * 1.0, glow) * opening)
    spread = 46 + (ys - SILL) * 0.62
    pool = np.clip(1 - np.abs(dx) / spread, 0, 1) ** 0.8 * np.exp(-(ys - SILL) / 62) * (ys > SILL)
    save_light("pool", pool * 0.75)


def falling_leaf():
    """Złoty listek, który spada z korony (cząsteczka klimatu)."""
    rows = ["..ab.", ".abb.", "abbc.", "bbc..", "d...."]
    tones = dict(zip("abcd", ["fff0b4", "f2cd6b", "cf9636", "7a4a1c"]))
    pixels = np.zeros((5, 5, 4), np.uint8)
    for y, row in enumerate(rows):
        for x, key in enumerate(row):
            if key in tones:
                pixels[y, x] = (*rgb([tones[key]])[0].astype(int), 255)
    Image.fromarray(pixels).save(OUT + "falling_leaf.png", optimize=True)


def blocked_cells():
    cover = (trunk | opening).reshape(SIZE[1], TILE, SIZE[0], TILE).mean((1, 3))
    return [[int(x), int(y)] for y, x in np.argwhere(cover > 0.42)]


def main():
    image = np.zeros((H, W, 3), int)
    colors = bark()
    image[trunk] = colors[trunk]
    frame(image)
    door(image)
    ivy(image)
    seen = trunk | opening | (from_door <= FRAME + 1.5) & (ys <= SILL + 4)
    edge = trunk & ~ndimage.binary_erosion(trunk, border_value=1)
    image[edge] = rgb(["1c0808"])[0]
    alpha = ground(image, seen)
    Image.fromarray(np.dstack([image.clip(0, 255), alpha]).astype(np.uint8)).save("assets/world/tree_door_terrain.png", optimize=True)
    lights()
    falling_leaf()
    with open("art/pixellab/world/places/tree_door_cells.json", "w") as file:
        json.dump(blocked_cells(), file)


if __name__ == "__main__":
    main()
