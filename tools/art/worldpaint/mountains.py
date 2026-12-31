"""Góry: pasma krainy 1 na swoich miejscach, a w pozostałych krainach te same bryły w barwach śniegu i pustkowia,
do tego mesy: płaskie góry o warstwowych ścianach."""
import numpy as np
from scipy import ndimage

from .canvas import TILE, Canvas, rgb
from .cutouts import RANGES, flipped, home_range, load, scorched, snowed

# [wycinek, x środka i dolny brzeg w kratkach, odbicie]; od najdalszych do najbliższych
SNOWY = [
    ("range_middle", 66.0, 21.5, True), ("range_west", 75.5, 19.5, False), ("range_middle", 88.5, 19.0, False),
    ("range_east", 97.0, 27.0, True) , ("range_west", 69.0, 27.5, True), ("range_middle", 82.0, 27.0, True),
]
SCORCHED = [
    ("range_west", 118.0, 33.5, False), ("range_east", 128.5, 38.0, False), ("range_middle", 124.0, 24.0, True),
    ("range_west", 135.0, 46.0, True), ("range_middle", 117.0, 41.0, False),
]
GREEN = [
    ("range_middle", 36.0, 41.5, True), ("range_west", 47.0, 38.0, True), ("range_east", 137.0, 77.5, True), ("range_middle", 131.0, 91.5, False),
]
# Mesy: [x, y środka wierzchołka, półosie w kratkach, wysokość ściany w px]
MESAS = [(110.5, 45.5, 3.0, 1.5, 26), (125.0, 48.0, 2.2, 1.2, 20), (117.0, 21.0, 2.0, 1.2, 22), (133.0, 52.5, 2.2, 1.1, 20), (106.5, 52.0, 1.7, 1.0, 18)]
STRATA = ["4a1f1c", "8a4530", "b5663c", "9a5034", "d08a52", "b5663c", "e0a262"]


def home(canvas: Canvas) -> None:
    for name in RANGES:
        home_range(canvas, name)


def distant(canvas: Canvas) -> None:
    for x, y, rx, ry, tall in sorted(MESAS, key=lambda m: m[1]):
        _mesa(canvas, x, y, rx, ry, tall)
    for specs, look in ((SNOWY, snowed), (SCORCHED, scorched), (GREEN, lambda part: part)):
        for name, x, y, turned in sorted(specs, key=lambda s: s[2]):
            part = look(load(name))
            before = canvas.blocked.copy()
            canvas.stamp(flipped(part) if turned else part, int(x * TILE), int(y * TILE))
            canvas.shadow(canvas.blocked & ~before, 6)


def _mesa(canvas: Canvas, x: float, y: float, rx: float, ry: float, tall: int) -> None:
    ys, xs = np.mgrid[0:canvas.shape[0], 0:canvas.shape[1]]
    wave = (canvas.noise("mesa", 22) - 0.5) * 0.8 + (canvas.noise("mesa grit", 7) - 0.5) * 0.35
    top = np.hypot((xs - x * TILE) / (rx * TILE), (ys - y * TILE) / (ry * TILE)) + wave < 1
    top &= ~canvas.blocked
    if not top.any():
        return
    before = canvas.blocked.copy()
    below = np.full(canvas.shape, 999)
    for step in range(tall, 0, -1):
        below[np.roll(top, step, 0)] = step
    height = tall + (canvas.noise("mesa foot", 9) - 0.5) * 9
    face = (below < height) & ~top
    gully = canvas.noise("gully", 6, (3.0, 0.8))
    side = np.gradient(ndimage.gaussian_filter(top.astype(float), 7), axis=1)
    layer = (below + (gully - 0.5) * 5).clip(0, 60) / 5
    colors = rgb(STRATA)[(layer.astype(int) % (len(STRATA) - 1)) + 1]
    shade = (1.02 + side * 7 - below / tall * 0.22 - (gully < 0.36) * 0.22).clip(0.55, 1.15)
    canvas.image[face] = (colors * shade[..., None]).clip(0, 255).astype(int)[face]
    light = 0.72 + (canvas.noise("mesa top", 12) - 0.5) * 0.4
    canvas.image[top] = canvas.pick(["c97a4a", "d99658", "e9b375", "f3cd94"], light, 0.3)[top]
    body = top | face
    canvas.image[top & ~ndimage.binary_erosion(top)] = rgb(["f7dcaa"])[0]
    canvas.image[body & ~ndimage.binary_erosion(body)] = rgb([STRATA[0]])[0]
    canvas.blocked |= body
    canvas.water &= ~body
    canvas.shadow(canvas.blocked & ~before, 8)
