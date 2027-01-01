"""Malarz terenu map z układu kratek (używa go paint_places.py): korzenie z kory, łąka i droga w kształcie kolizji.

Mapę świata maluje osobno paint_world.py (tools/art/worldpaint/).
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.interpolate import CubicSpline
from scipy.spatial import cKDTree

PARTS = Path("art/pixellab/world/paint")
TILE = 16
SEA, ROOT, FOREST, CLIFF = 1, 2, 3, 4  # numery źródeł w TileSet
GRASS_TILE = (0, 3)
SEED = 21

BARK = ["1c0808", "3d0e0a", "571d0d", "6e2d0f", "8c4c29", "a1623c", "b27346", "cb9563"]  # kolory pnia Hanataki
MOSS = ["1d3f22", "23572d", "3d7e32", "4d9133", "5d9e33", "72ae32", "97c136", "b5cf3d"]
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 + 1 / 32


rng = np.random.default_rng(SEED)


def rgb(colors: list[str]) -> np.ndarray:
    return np.array([[int(c[i:i + 2], 16) for i in (0, 2, 4)] for c in colors])


def noise(shape: tuple[int, int], scale: float) -> np.ndarray:
    """Gładki szum 0–1 o plamach wielkości ok. `scale` pikseli."""
    small = rng.random((int(shape[0] / scale) + 4, int(shape[1] / scale) + 4))
    ys, xs = np.mgrid[0:shape[0], 0:shape[1]] / scale + 1
    return ndimage.map_coordinates(small, [ys, xs], order=2, mode="nearest").clip(0, 1)


def dither(shape: tuple[int, int]) -> np.ndarray:
    return np.tile(BAYER, (shape[0] // 4 + 1, shape[1] // 4 + 1))[:shape[0], :shape[1]]


def pick(palette: list[str], value: np.ndarray, soft: np.ndarray, strength: float) -> np.ndarray:
    """Kolor z palety dla jasności 0–1; `strength` = szerokość ditheringu między tonami."""
    level = value * len(palette) - 0.5 + (soft - 0.5) * strength
    return rgb(palette)[np.round(level).clip(0, len(palette) - 1).astype(int)]


def curve(points: list, step: float = 2.0) -> np.ndarray:
    """Gładka krzywa przez punkty w pikselach, próbkowana co ok. `step` px."""
    p = np.array(points, float)
    t = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(p, axis=0).T))])
    return CubicSpline(t, p)(np.arange(0, t[-1], step))


class Painter:
    GRAIN = 0.55  # im mniej, tym dłuższe słoje kory

    def __init__(self, layout: dict) -> None:
        w, h = layout["size"]
        self.solid = np.array(layout["solid"]).reshape(h, w)
        self.source = np.array([g[0] for g in layout["ground"]]).reshape(h, w)
        self.shape = (h * TILE, w * TILE)
        self.soft = dither(self.shape)
        self.layout = layout
        self.sheets = [np.array(Image.open(path).convert("RGB")).astype(int) for path in self.sheet_paths()]
        self.image = self._base()
        self.road_mask = np.zeros(self.shape, bool)
        self.base = self.image.copy()
        r, g, b = np.moveaxis(self.base, -1, 0)
        self.water = (b > 153) & (b > r + 38) & (b > g + 3)
        self.shore = ndimage.binary_dilation(self.water, iterations=6)
        self.grass = np.isin(self.source, [0, SEA, ROOT, FOREST, CLIFF]).repeat(TILE, 0).repeat(TILE, 1) \
            & (g > r + 12) & (g > b + 40)

    def sheet_paths(self) -> list[str]:
        return [f"assets/tiles/{name}.png" for name in self.layout["sheets"]]

    def _base(self) -> np.ndarray:
        """Kafelki jak w grze, ale droga, korzenie, lasy i góry są na razie trawą."""
        h, w = self.solid.shape
        image = np.zeros((*self.shape, 3), int)
        for y in range(h):
            for x in range(w):
                source, ax, ay = self.layout["ground"][y * w + x]
                if source in (0, ROOT, FOREST, CLIFF):
                    source, (ax, ay) = 0, GRASS_TILE
                image[y * TILE:(y + 1) * TILE, x * TILE:(x + 1) * TILE] = \
                    self.sheets[source][ay * TILE:(ay + 1) * TILE, ax * TILE:(ax + 1) * TILE]
        return image

    def area(self, terrain: int, smooth: float = 7.0, waves: float = 0.16) -> np.ndarray:
        """Zajęte kratki terenu jako kształt w pikselach o gładkim, lekko pofalowanym brzegu."""
        cells = (self.solid == terrain).astype(float).repeat(TILE, 0).repeat(TILE, 1)
        return ndimage.gaussian_filter(cells, smooth) + (noise(self.shape, 11) - 0.5) * waves > 0.46

    def darken(self, mask: np.ndarray, by: tuple[float, float, float]) -> None:
        self.image[mask] = (self.image[mask] * np.array(by)).astype(int)

    def roots(self) -> None:
        shape = self.area(ROOT)
        samples, along, half, side = [], [], [], []
        twigs = ([], [], [], [])
        thin = np.zeros(self.shape, bool)
        for points, start, end in self.layout["roots"]:
            line = curve([(x * TILE, y * TILE + TILE / 2) for x, y in points])
            tangent = np.gradient(line, axis=0)
            tangent /= np.hypot(*tangent.T)[:, None]
            width = np.linspace(start, end, len(line)) * TILE / 2 + 12
            self._add_curve(samples, along, half, side, line, tangent, width)
            thin |= self._rootlets(line, tangent, width, *twigs)
            thin |= self._tip(line, tangent, width, *twigs)
        thin &= ~shape
        trunks = len(np.concatenate(samples))
        shape = (shape | thin) & ~self.water
        samples, along, half, side = (np.concatenate(a + b) for a, b in zip((samples, along, half, side), twigs))
        self._shadow(shape, 9)
        ys, xs = np.nonzero(shape)
        pixels = np.stack([xs, ys], 1)
        _, i = cKDTree(samples[:trunks]).query(pixels)
        on_twig = thin[ys, xs]
        i[on_twig] = trunks + cKDTree(samples[trunks:]).query(pixels[on_twig])[1]  # kora odnogi biegnie wzdłuż odnogi
        offset = np.stack([xs, ys], 1) - samples[i]
        across = (offset * np.stack([-side[i][:, 1], side[i][:, 0]], 1)).sum(1)
        inside = ndimage.distance_transform_edt(shape)
        u = np.clip(inside[ys, xs] / (half[i] * 0.95), 0, 1)
        height = np.zeros(self.shape)
        height[ys, xs] = np.sqrt(1 - (1 - u) ** 2) * half[i]
        height = ndimage.gaussian_filter(height, 2.5)
        gy, gx = np.gradient(height)
        # bruzdy kory: szum rozciągnięty wzdłuż korzenia, zbiegający się ku końcowi razem z nim
        grain = noise((700, 4000), 7)
        lanes = across / np.maximum(half[i], 6)
        wobble = np.sin(along[i] / 37.0) * 0.10 + np.sin(along[i] / 13.0 + across / 9) * 0.03
        rows = ((lanes + wobble) * 7.5 * np.clip(half[i] / 40, 0.45, 1.6) * 7 + 350) % 699
        bark = ndimage.map_coordinates(grain, [rows, (along[i] * self.GRAIN) % 3990], order=1)
        normal = np.sqrt(1 + gx[ys, xs] ** 2 + gy[ys, xs] ** 2)
        shade = 0.50 + (gx[ys, xs] * 0.42 + gy[ys, xs] * 0.62) / normal * 0.55 + (1 / normal - 0.6) * 0.18
        groove = np.where(bark < 0.34, -0.24, np.where(bark > 0.66, 0.11, 0.0))
        value = (shade + groove).clip(0.02, 1)
        colors = pick(BARK, value, self.soft[ys, xs], 0.35)
        moss = noise(self.shape, 26)[ys, xs] * 0.7 + noise(self.shape, 7)[ys, xs] * 0.3
        mossy = moss + shade * 0.30 + u * 0.10 > 0.97  # mech na oświetlonym grzbiecie, nie wszędzie
        colors[mossy] = pick(MOSS, (shade + groove * 0.6 + 0.02).clip(0.02, 0.9), self.soft[ys, xs], 0.4)[mossy]
        self.image[ys, xs] = colors
        edge = shape & ~ndimage.binary_erosion(shape, border_value=1)
        self.image[edge] = rgb(["1c0808"])[0]
        self._tufts(shape)
        self.root_mask = shape

    @staticmethod
    def _add_curve(samples, along, half, side, line, tangent, width) -> None:
        samples.append(line)
        along.append(np.arange(len(line)) * 2.0 + rng.random() * 2000)
        half.append(width)
        side.append(tangent)

    def _rootlets(self, line, tangent, width, samples, along, half, side) -> np.ndarray:
        """Cienkie odnogi, które wychodzą z boków korzenia i znikają w trawie."""
        mask = np.zeros(self.shape, bool)
        i = int(rng.integers(20, 50))
        turn = 1
        while i < len(line) - 12:
            normal = np.array([-tangent[i][1], tangent[i][0]]) * turn
            start = line[i] + normal * width[i] * 0.7
            reach = rng.uniform(5, 12)  # krótkie: na wolnej kratce nie może leżeć coś, co wygląda na przeszkodę
            ahead = tangent[i]
            end = line[i] + normal * (width[i] + reach) + ahead * rng.uniform(18, 34)
            middle = line[i] + normal * (width[i] + reach * 0.35) + ahead * rng.uniform(4, 14)
            twig = curve([start, middle, end], 1.0)
            lean = np.gradient(twig, axis=0)
            lean /= np.hypot(*lean.T)[:, None]
            thick = np.linspace(min(8.0, width[i] * 0.3), 1.0, len(twig))
            self._brush(mask, twig, thick)
            self._add_curve(samples, along, half, side, twig, lean, np.maximum(thick, 1.5))
            i += int(rng.integers(26, 60))
            turn = -turn
        return mask & ~self.road_mask

    def _tip(self, line, tangent, width, samples, along, half, side) -> np.ndarray:
        """Koniec korzenia zwęża się w szpic zamiast urywać się na kratkach."""
        mask = np.zeros(self.shape, bool)
        length = np.arange(0, width[-1] * 0.8, 1.0)
        bend = np.array([-tangent[-1][1], tangent[-1][0]])
        tip = line[-1] + tangent[-1] * length[:, None] + bend * (length[:, None] ** 2) * 0.008
        thick = np.linspace(width[-1] * 0.8, 1.0, len(tip))
        self._brush(mask, tip, thick)
        self._add_curve(samples, along, half, side, tip, np.repeat(tangent[-1:], len(tip), 0), np.maximum(thick, 1.5))
        return mask & ~self.road_mask

    def _brush(self, mask: np.ndarray, line: np.ndarray, radius: np.ndarray) -> None:
        for (x, y), r in zip(line, radius):
            x0, y0, k = int(x), int(y), int(r) + 1
            if k < y0 < self.shape[0] - k - 1 and k < x0 < self.shape[1] - k - 1:
                yy, xx = np.mgrid[-k:k + 1, -k:k + 1]
                mask[y0 - k:y0 + k + 1, x0 - k:x0 + k + 1] |= xx ** 2 + yy ** 2 <= r * r

    def _shadow(self, shape: np.ndarray, length: int) -> None:
        """Miękki cień na ziemi w prawo i w dół."""
        shadow = np.zeros_like(shape)
        for step in range(1, length + 1):
            shadow |= np.roll(shape, (step, step // 2), (0, 1))
        far = np.roll(shape, (length + 3, length // 2 + 1), (0, 1)) & (self.soft > 0.5)
        self.darken((shadow | far) & ~shape & ~self.water, (0.62, 0.72, 0.80))

    def _tufts(self, shape: np.ndarray) -> None:
        """Kępki trawy zachodzą na dolny brzeg, żeby korzeń wyrastał z ziemi."""
        foot = shape & ~np.roll(shape, -1, 0)
        ys, xs = np.nonzero(foot)
        for y, x in zip(ys, xs):
            if rng.random() < 0.16 and 4 < y < self.shape[0] - 4 and self.grass[min(y + 2, self.shape[0] - 1), x]:
                tall = int(rng.integers(2, 5))
                self.image[y - tall + 2:y + 2, x] = rgb(["4d9133"])[0]
                self.image[y - tall + 2, x] = rgb(["97c136"])[0]

    def patch_mask(self, rects: list) -> np.ndarray:
        """Miękko zaokrąglony obszar, który PixelLab ma namalować na nowo."""
        area = np.zeros(self.shape)
        for x, y, w, h in rects:
            area[int(y * TILE):int((y + h) * TILE), int(x * TILE):int((x + w) * TILE)] = 1
        if not rects:
            area = (self.solid == CLIFF).repeat(TILE, 0).repeat(TILE, 1).astype(float)
            area = ndimage.binary_dilation(area > 0, iterations=5) | np.roll(area > 0, -14, 0)
        return ndimage.gaussian_filter(area.astype(float), 6) > 0.4
