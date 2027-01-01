"""Lasy z pojedynczych drzew: bór i las liściasty przechodzą w siebie, brzeg jest niższy, w środku jest ciemno."""
import numpy as np
from scipy import ndimage

from .canvas import FOREST, TILE, Canvas, rgb, sprite

LEAFY = ([0, 2, 3, 5], [0.36, 0.16, 0.38, 0.10])
EDGE = 15  # piksele: na tym pasie rosną krzaki i niskie drzewa


def paint(canvas: Canvas) -> None:
    cells = canvas.cells(canvas.solid == FOREST).astype(float)
    area = ndimage.gaussian_filter(cells, 6) + (canvas.noise("wood edge", 13) - 0.5) * 0.30 > 0.47
    area &= ~canvas.blocked & ~canvas.water & ~canvas.road
    before = canvas.blocked.copy()
    canvas.image[area] = canvas.pick(["17351f", "1f4a28", "2b5f2e"], canvas.noise("wood floor", 9), 0.3)[area]
    deep = ndimage.distance_transform_edt(area)
    rng = canvas.rng("trees")
    trees = [sprite(f"tree_{i}") for i in range(6)]
    kind, hue = canvas.noise("wood kind", 105), canvas.noise("wood hue", 60)
    snowy = canvas.cells(canvas.in_region("snow"))
    spots = [(y + int(rng.integers(-2, 3)), x + int(rng.integers(-3, 4)))
             for row, y in enumerate(range(24, canvas.shape[0] - 4, 8)) for x in range((row % 2) * 7 + 8, canvas.shape[1] - 16, 13)]
    for y, x in sorted(spots):
        if not area[y, x]:
            continue
        fir = snowy[y, x] or kind[y, x] + rng.random() * 0.22 > 0.66
        if deep[y, x] < EDGE * 0.45:
            tree = trees[4] if fir else trees[0][:-3]
        elif fir:
            tree = trees[int(rng.choice([1, 4], p=[0.72, 0.28]))]
        else:
            tree = trees[int(rng.choice(LEAFY[0], p=LEAFY[1]))]
        if not area[y - int(tree.shape[0] * 0.7), x]:  # korona nie wchodzi na wolne kratki nad lasem
            continue
        canvas.stamp(_tinted(tree, hue[y, x], rng, bool(snowy[y, x])), x, y + 1)
    _fill(canvas, trees, rng, snowy)
    canvas.blocked |= area
    canvas.shadow(canvas.blocked & ~before, 6)


def _tinted(tree: np.ndarray, hue: float, rng: np.random.Generator, snowy: bool) -> np.ndarray:
    """Odcień zmienia się plamami (młoda zieleń, chłodna zieleń) i lekko z drzewa na drzewo."""
    part = tree.copy()
    warm = (hue - 0.5) * 0.34 + rng.normal(0, 0.03)
    light = rng.choice([0.92, 1.0, 1.0, 1.08])
    part[..., :3] = (part[..., :3] * light * [1 + warm, 1 + warm * 0.35, 1 - warm * 0.8]).clip(0, 255)
    if snowy:  # czapy śniegu na górnych, lewych piętrach gałęzi
        solid = part[..., 3] > 0
        lit = part[..., 1] > np.percentile(part[..., 1][solid], 58)
        top = solid & ~np.roll(solid, 2, 0)
        part[(lit | top) & solid, :3] = rgb(["eef6fd"])[0]
        part[np.roll(lit, 1, 0) & solid & ~lit & ~top, :3] = rgb(["a9c4e2"])[0]
    return part


def _fill(canvas: Canvas, trees: list, rng: np.random.Generator, snowy: np.ndarray) -> None:
    """Każda zajęta kratka lasu ma coś, co widać: nic nie blokuje na pustej trawie."""
    share = canvas.share(canvas.blocked)
    for y, x in np.argwhere((canvas.solid == FOREST) & (share < 0.55)):
        cold = bool(snowy[y * TILE, x * TILE])
        part = _tinted(trees[4] if cold else trees[0], 0.5, rng, cold)
        canvas.stamp(part, x * TILE + 8 + int(rng.integers(-3, 4)), y * TILE + 15)
