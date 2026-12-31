"""Śnieżna kraina i pustkowie: własna faktura, a na granicy z łąką przejście łatami i ditheringiem."""
import numpy as np
from scipy import ndimage
from scipy.spatial import cKDTree

from .canvas import Canvas, rgb, smoothstep

SNOWS = ["8fb0d6", "b3cdea", "cfe1f4", "e4eff9", "f4f9fd", "ffffff"]
DUST = ["7a3f28", "a3582f", "bf713c", "d28a4c", "e0a262", "edbd80"]
GREEN_EDGE = 60.0  # tyle pikseli ma pas mieszania łąki z krainą


def _reach(canvas: Canvas, region: str, south: float) -> np.ndarray:
    """0–1: jak mocno kraina przykrywa łąkę; od `south` (kratki od góry) na dół wraca trawa."""
    inside = canvas.cells(canvas.in_region(region))
    ys = np.arange(canvas.shape[0])[:, None] / 16.0
    fade = 1 - smoothstep(south - 4, south + 4, ys + (canvas.noise(region + " edge", 80) - 0.5) * 9)
    patchy = (canvas.noise(region + " patches", 20) - 0.5) * 0.75 + (canvas.noise(region + " grit", 5) - 0.5) * 0.25
    amount = fade + patchy * (1 - np.abs(fade * 2 - 1)) * 1.3
    return inside * amount


def snow(canvas: Canvas) -> None:
    cover = _reach(canvas, "snow", 48.0)
    mask = (cover + (canvas.soft - 0.5) * 0.22 > 0.5) & ~canvas.water & ~canvas.blocked
    # zaspy: długie fale nawiane z zachodu, oświetlone z lewej góry, z niebieskim cieniem po zawietrznej
    drift = canvas.noise("drifts", 34, (0.75, 2.4)) * 15 + canvas.noise("snow hills", 150) * 55
    gy, gx = np.gradient(ndimage.gaussian_filter(drift, 2))
    light = 0.66 + (gx * 0.6 + gy * 0.7) * 0.62 + (canvas.noise("snow rag", 4) - 0.5) * 0.10
    canvas.image[mask] = canvas.pick(SNOWS, light.clip(0.05, 0.98), 0.18)[mask]
    rim = mask & ~np.roll(mask, -1, 0) & ~canvas.water
    canvas.image[rim] = rgb([SNOWS[1]])[0]
    canvas.snow = mask


def waste(canvas: Canvas) -> None:
    cover = _reach(canvas, "waste", 200.0) * (canvas.noise("oasis", 130) < 0.86)
    trunk = np.hypot(*(np.mgrid[0:canvas.shape[0], 0:canvas.shape[1]] - np.array([60 * 16, 80 * 16])[:, None, None]))
    near_tree = smoothstep(330, 190, trunk + (canvas.noise("waste tree", 40) - 0.5) * 160)  # przy pniu rosną trawy
    mask = (cover - near_tree + (canvas.soft - 0.5) * 0.25 > 0.5) & ~canvas.water & ~canvas.blocked
    dunes = canvas.noise("dust", 60, (0.7, 1.8)) * 20 + canvas.noise("dust hills", 170) * 55
    gy, gx = np.gradient(ndimage.gaussian_filter(dunes, 2))
    light = 0.60 + (gx * 0.6 + gy * 0.7) * 0.50 + (canvas.noise("dust rag", 5) - 0.5) * 0.14
    canvas.image[mask] = canvas.pick(DUST, light.clip(0.2, 0.95), 0.2)[mask]
    canvas.waste = mask
    cracks(canvas, mask & (canvas.noise("dry", 90) > 0.46))


def cracks(canvas: Canvas, where: np.ndarray) -> None:
    """Spękana ziemia: brzegi komórek Woronoja, pod każdą szczeliną jaśniejsza krawędź."""
    rng = canvas.rng("cracks")
    area = np.argwhere(where)
    if len(area) == 0:
        return
    low, high = area.min(0), area.max(0)
    seeds = rng.uniform(low, high, (int(np.prod(high - low) / 190), 2)) * [1.0, 1.0]
    near = cKDTree(seeds * [1.35, 1.0]).query(area * [1.35, 1.0], 2)[0]
    gap = np.zeros(canvas.shape, bool)
    thick = 0.75 + canvas.noise("crack width", 40)[where] * 1.1
    gap[where] = near[:, 1] - near[:, 0] < thick
    canvas.image[np.roll(gap, 1, 0) & where & ~gap] = rgb([DUST[5]])[0]
    canvas.image[gap] = rgb([DUST[1]])[0]
