"""Płótno mapy świata: układ kratek z generatora, obraz, maski i drobne narzędzia wspólne dla wszystkich modułów."""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.interpolate import CubicSpline

PARTS = Path("art/pixellab/world/paint")
PATCH_DIR = Path("art/pixellab/world/patches")
TILE = 16
SEA, ROOT, FOREST, CLIFF, SNOW, WASTE = 1, 2, 3, 4, 5, 6  # numery źródeł w TileSet
SEED = 21
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 + 1 / 32

GRASS = ["2f6a35", "3d7e32", "4d9133", "5d9e33", "72ae32", "86ba35", "9cc63b", "b5cf3d"]
ROCK = ["241f26", "3b3438", "5a5050", "7a6d66", "9a8c80", "bdb0a0", "ddd3c2"]
SAND = ["a9804a", "cda45f", "e6c481", "f3dca0", "fbeec4"]

# Krainy między korzeniami i ich kratka początkowa (ląd, z którego rozlewa się przynależność).
REGIONS = {"home": (40, 84), "capital": (115, 85), "snow": (80, 30), "waste": (130, 45), "north_west": (30, 46)}


def rgb(colors: list[str]) -> np.ndarray:
    return np.array([[int(c[i:i + 2], 16) for i in (0, 2, 4)] for c in colors])


def smoothstep(low: float, high: float, value: np.ndarray) -> np.ndarray:
    t = ((value - low) / (high - low)).clip(0, 1)
    return t * t * (3 - 2 * t)


def curve(points: list, step: float = 2.0) -> np.ndarray:
    """Gładka krzywa przez punkty w pikselach, próbkowana co ok. `step` px."""
    p = np.array(points, float)
    t = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])
    return CubicSpline(t, p)(np.arange(0, t[-1], step))


def tangents(line: np.ndarray) -> np.ndarray:
    lean = np.gradient(line, axis=0)
    return lean / np.maximum(np.hypot(*lean.T), 1e-6)[:, None]


def shift(mask: np.ndarray, dy: int, dx: int) -> np.ndarray:
    return np.roll(mask, (dy, dx), (0, 1))


class Canvas:
    def __init__(self, layout: dict) -> None:
        w, h = layout["size"]
        self.layout = layout
        self.solid = np.array(layout["solid"]).reshape(h, w)
        self.source = np.array([g[0] for g in layout["ground"]]).reshape(h, w)
        self.shape = (h * TILE, w * TILE)
        self.soft = np.tile(BAYER, (self.shape[0] // 4, self.shape[1] // 4))
        self.image = np.zeros((*self.shape, 3), int)
        self.water = np.zeros(self.shape, bool)  # tu gra rysuje żywą wodę
        self.road = np.zeros(self.shape, bool)
        self.highway = np.zeros(self.shape, bool)  # drogi bez wąskich ścieżek
        self.blocked = np.zeros(self.shape, bool)  # narysowane przeszkody (góry, lasy, korzenie, skały)
        self.region = self._regions()

    def rng(self, layer: str) -> np.random.Generator:
        """Osobne losowanie warstwy: zmiana jednej nie przestawia pozostałych."""
        return np.random.default_rng([SEED, *layer.encode()])

    def noise(self, layer: str, scale: float, stretch: tuple[float, float] = (1.0, 1.0)) -> np.ndarray:
        """Gładki szum 0–1 o plamach wielkości ok. `scale` pikseli (`stretch` = wydłużenie w y i x)."""
        sy, sx = scale * stretch[0], scale * stretch[1]
        small = self.rng(layer).random((int(self.shape[0] / sy) + 4, int(self.shape[1] / sx) + 4))
        ys, xs = np.arange(self.shape[0]) / sy + 1, np.arange(self.shape[1]) / sx + 1
        # szum jest rozdzielny, więc wystarczą dwa szybkie przejścia zamiast interpolacji dla każdego piksela
        rows = ndimage.map_coordinates(small, np.meshgrid(ys, np.arange(small.shape[1]), indexing="ij"), order=2, mode="nearest")
        return ndimage.map_coordinates(rows, np.meshgrid(np.arange(self.shape[0]), xs, indexing="ij"), order=2,
                                       mode="nearest").clip(0, 1)

    def pick(self, palette: list[str], value: np.ndarray, strength: float = 0.0, where: np.ndarray | None = None) -> np.ndarray:
        """Kolor z palety dla jasności 0–1; `strength` = szerokość ditheringu między tonami."""
        soft = self.soft if where is None else self.soft[where]
        level = value * len(palette) - 0.5 + (soft - 0.5) * strength
        return rgb(palette)[np.round(level).clip(0, len(palette) - 1).astype(int)]

    def fill(self, mask: np.ndarray, color: str) -> None:
        self.image[mask] = rgb([color])[0]

    def darken(self, mask: np.ndarray, by: tuple[float, float, float] = (0.66, 0.74, 0.84)) -> None:
        self.image[mask] = (self.image[mask] * np.array(by)).astype(int)

    def shadow(self, shape: np.ndarray, length: int) -> None:
        """Cień na ziemi w prawo i w dół (światło z lewej góry), z ditherowanym końcem."""
        near, far = np.zeros_like(shape), np.zeros_like(shape)
        for step in range(1, length + 1):
            near |= shift(shape, step, step // 2)
        for step in range(length + 1, length + 4):
            far |= shift(shape, step, step // 2)
        ground = ~shape & ~self.water
        self.darken((near | (far & (self.soft > 0.5))) & ground)
        self.darken((shift(shape, 1, 0) | shift(shape, 2, 1)) & ground, (0.7, 0.72, 0.8))  # styk z ziemią

    def cells(self, mask: np.ndarray) -> np.ndarray:
        """Maska kratek rozciągnięta na piksele."""
        return mask.repeat(TILE, 0).repeat(TILE, 1)

    def share(self, mask: np.ndarray) -> np.ndarray:
        """Jaką część każdej kratki zajmuje maska pikseli."""
        h, w = self.solid.shape
        return mask.reshape(h, TILE, w, TILE).mean((1, 3))

    def stamp(self, part: np.ndarray, x: int, foot: int, tint: float = 1.0) -> bool:
        """Wycinek z przezroczystością, środkiem w `x`, dolnym brzegiem w `foot`; zaznacza się jako przeszkoda."""
        h, w = part.shape[:2]
        x0, y0 = int(x) - w // 2, int(foot) - h
        if x0 < 0 or y0 < 0 or x0 + w > self.shape[1] or foot > self.shape[0]:
            return False
        seen = part[..., 3] > 0
        self.image[y0:y0 + h, x0:x0 + w][seen] = (part[seen][:, :3] * tint).clip(0, 255).astype(int)
        self.blocked[y0:y0 + h, x0:x0 + w] |= seen
        self.water[y0:y0 + h, x0:x0 + w] &= ~seen
        return True

    def brush(self, mask: np.ndarray, line: np.ndarray, radius: np.ndarray) -> None:
        for (x, y), r in zip(line, radius):
            x0, y0, k = int(round(x)), int(round(y)), int(r) + 1
            if k < y0 < self.shape[0] - k - 1 and k < x0 < self.shape[1] - k - 1:
                yy, xx = np.mgrid[-k:k + 1, -k:k + 1]
                mask[y0 - k:y0 + k + 1, x0 - k:x0 + k + 1] |= xx ** 2 + yy ** 2 <= r * r

    def _regions(self) -> np.ndarray:
        """Numer krainy (kolejność REGIONS) dla każdej kratki; morze i korzenie należą do najbliższej."""
        land, _ = ndimage.label(~np.isin(self.solid, [SEA, ROOT]))
        numbers = np.zeros_like(land)
        for i, (x, y) in enumerate(REGIONS.values()):
            numbers[land == land[y, x]] = i + 1
        near = ndimage.distance_transform_edt(numbers == 0, return_distances=False, return_indices=True)
        return numbers[tuple(near)] - 1

    def in_region(self, name: str) -> np.ndarray:
        return self.region == list(REGIONS).index(name)


def sprite(name: str) -> np.ndarray:
    return np.array(Image.open(PARTS / f"{name}.png").convert("RGBA")).astype(int)
