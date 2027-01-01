"""Maluje zbliżenie szala ojca z pustym miejscem po Liściu (scena PinMoment) i duży Liść Hanataki.

Szal: trzy fałdy dzianiny w kolorach z portretu bohatera, na nim ciemniejszy ślad w kształcie liścia (tkanina pod dawnym
Liściem nie wyblakła), dziurki po szpilce i zerwana nitka. Liść: twarda, metaliczna blaszka ze złotym nerwem.

Wynik: assets/ui/licence/scarf.png, leaf.png, leaf_shadow.png. Uruchomienie z katalogu projektu: python3 tools/art/paint_scarf.py
"""
import math
import os

import numpy as np
from PIL import Image
from scipy import ndimage

from paint_world import dither, noise, pick, rgb, rng

W, H = 480, 270
CLOTH = ["2a0d12", "4a151a", "6e2220", "8f3026", "b0452c", "cc5b35", "de7a48", "eb9c63"]
COAT = ["0c1a1a", "13302b", "1d4636", "2c5f43", "417a50"]
LEAF = ["0e2b26", "16463a", "1f6647", "2f8a4e", "5cb054", "9ad05e", "d8ec86"]
GOLD = ["6a4318", "b67c2a", "f0c860", "fff2b8"]
CENTER = (240, 128)
OUT = "assets/ui/licence/"

ys, xs = np.mgrid[0:H, 0:W].astype(float)
soft = dither((H, W))


def leaf_sdf(x, y, length=92.0, half=29.0):
    """Współrzędne liścia: (t wzdłuż od czubka 0 do nasady 1, odległość od nerwu, połowa szerokości w tym miejscu)."""
    t = y / length + 0.5
    inside = np.clip(t, 0, 1)
    wide = half * np.sin(np.pi * inside ** 0.8) ** 0.85
    return t, x, np.where((t > 0) & (t < 1), wide, 0)


def scarf():
    bend = 0.00042 * (xs - 240) ** 2
    v = ys - bend * 1.0 + 5 * np.sin(xs / 90)
    edges = [-60, 22, 92 - 14, 196, 262]
    value = np.zeros((H, W))
    crease = np.zeros((H, W), bool)
    for top, bottom in zip(edges, edges[1:]):
        band = (v >= top) & (v < bottom)
        u = (v - top) / (bottom - top)
        body = 0.32 + 0.44 * np.sin(np.clip(u * 1.05 + 0.08, 0, 1) * np.pi) ** 0.8 - 0.20 * u ** 3
        value[band] = body[band]
        crease |= np.abs(v - bottom) < 1.6
    folds = noise((H, W), 60) * 0.22 + ndimage.gaussian_filter(rng.random((H, W)), (3, 26)) * 1.6 - 0.8
    value += folds * 0.9
    column = np.floor((xs + 0.18 * v) / 5)  # oczka dzianiny: rzędy małych V
    phase = ((xs + 0.18 * v) % 5) - 2.5
    stitch = ((v + np.abs(phase) * 1.2 + (column % 2) * 0) % 6)
    value += np.where(stitch < 1.3, -0.075, np.where(stitch < 2.6, 0.035, 0))
    value -= 0.22 * np.clip((np.hypot((xs - 240) / 300, (ys - 120) / 200)) - 0.45, 0, 1)
    colors = pick(CLOTH, value.clip(0.03, 0.97), soft, 0.35)
    colors[crease] = rgb(["1a080c"])[0]
    end = v > edges[-1]
    coat = 0.42 + noise((H, W), 26) * 0.2 - np.clip((v - 262) / 40, 0, 1) * 0.1
    coat -= 0.4 * np.exp(-(v - 262) / 7.0)
    colors[end] = pick(COAT, coat.clip(0, 1), soft, 0.4)[end]
    return colors, value


def empty_place(colors, value):
    t, side, wide = leaf_sdf(xs - CENTER[0], ys - CENTER[1])
    mark = np.abs(side) < wide
    rim = mark & ~ndimage.binary_erosion(mark, iterations=2)
    colors[mark] = pick(CLOTH, (value * 0.62 + 0.0).clip(0.03, 0.7), soft, 0.3)[mark]
    colors[rim & (soft > 0.35)] = rgb([CLOTH[1]])[0]
    light = np.roll(mark, 1, 0) & ~mark
    colors[light & (soft > 0.3)] = rgb([CLOTH[6]])[0]
    for dy in (-15, 13):  # dziurki po szpilce
        hole = np.hypot(xs - CENTER[0], (ys - CENTER[1] - dy) * 1.1) < 2.5
        colors[np.hypot(xs - CENTER[0], (ys - CENTER[1] - dy) * 1.1) < 3.8] = rgb([CLOTH[5]])[0]
        colors[hole] = rgb(["14060a"])[0]
    for i in range(20):  # zerwana nitka
        x, y = int(CENTER[0] + 3 + i * 0.75), int(CENTER[1] + 14 + 4 * math.sin(i / 3.4) + i * 0.35)
        colors[y, x] = rgb([CLOTH[7]])[0]
        colors[y + 1, x] = rgb([CLOTH[2]])[0]


def big_leaf():
    size = (120, 84)
    ly, lx = np.mgrid[0:size[0], 0:size[1]].astype(float)
    grain = dither(size)
    t, side, wide = leaf_sdf(lx - 41.5, ly - 52)
    teeth = 1.2 * (np.sin(ly * 0.9) > 0.2)
    blade = np.abs(side) < wide - teeth
    vein_pos = (ly + np.abs(side) * 0.78) % 13
    value = 0.50 - side / 92 + 0.16 * np.cos((vein_pos / 13) * 2 * np.pi) - 0.10 * (side > 0)
    value += 0.22 * np.exp(-((side + 11 - (ly - 52) * 0.1) / 6) ** 2) * (side < 0)
    pixels = np.zeros((*size, 4), int)
    pixels[blade, :3] = pick(LEAF, value.clip(0.05, 0.98), grain, 0.3)[blade]
    vein = blade & (vein_pos < 1.2) & (np.abs(side) > 1.5) & (np.abs(side) < wide * 0.86)
    pixels[vein, :3] = rgb([GOLD[1]])[0]
    stalk = (np.abs(side - np.where(ly > 98, (ly - 98) * 0.3, 0)) < 1.7) & (ly > 14) & (ly < 114)
    pixels[stalk, :3] = pick(GOLD, (0.75 - side * 0.2).clip(0, 1), grain, 0.2)[stalk]
    solid = blade | stalk
    outline = ndimage.binary_dilation(solid, iterations=1) & ~solid
    pixels[outline, :3] = rgb(["071512"])[0]
    pixels[solid | outline, 3] = 255
    Image.fromarray(pixels.clip(0, 255).astype(np.uint8)).save(OUT + "leaf.png", optimize=True)
    shadow = np.zeros((*size, 4), np.uint8)
    shadow[solid | outline] = (20, 6, 12, 255)
    Image.fromarray(shadow).save(OUT + "leaf_shadow.png", optimize=True)


def main():
    os.makedirs(OUT, exist_ok=True)
    colors, value = scarf()
    empty_place(colors, value)
    Image.fromarray(colors.clip(0, 255).astype(np.uint8)).save(OUT + "scarf.png", optimize=True)
    big_leaf()


if __name__ == "__main__":
    main()
