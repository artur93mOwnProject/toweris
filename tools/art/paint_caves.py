"""Maluje wnętrze korzenia Hanataki (sztolnia, przejście do Kohaku): słoje drewna, ziemię, ścieżkę i brzeg wody.

Wynik to pełny obraz mapy (assets/world/<mapa>_terrain.png); kolizje trzymają kafelki pod nim.

Uruchomienie: python3 tools/art/paint_caves.py [mapa...] (układ zapisują generatory map: CavePainting)
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

from paint_world import TILE, dither, noise, pick, rgb, rng

DIR = Path("art/pixellab/world/places")
OUTPUT = Path("assets/world")
MAPS = {"hollow": 23, "passage": 31}  # mapa → ziarno losowania
WALL = 27  # wysokość ściany nad podłogą w pikselach
WOOD = ["160807", "2a100b", "431a0e", "5f2a12", "7e411f", "a1623c", "bd8250"]
CORE = ["140809", "1f0d0b", "2d130e", "401b10", "592813", "74381b"]  # lite drewno widziane z góry
SOIL = ["2b1b13", "3e291b", "4f3624", "5e422c", "6e4f35", "805f42"]
TRAIL = ["5e4430", "775840", "8f6d4e", "a3805c", "b8966f"]
BANK = ["1c1514", "4d372b", "8a6d5a", "b79b7f"]


class CavePainter:
    def __init__(self, name: str) -> None:
        rng.bit_generator.state = np.random.default_rng(MAPS[name]).bit_generator.state
        layout = json.loads((DIR / f"{name}_layout.json").read_text())
        self.name = name
        self.cells = np.array([list(row) for row in layout["rows"]])
        self.shape = (self.cells.shape[0] * TILE, self.cells.shape[1] * TILE)
        self.soft = dither(self.shape)
        self.trail = np.zeros(self.shape)
        for x, y in layout["trail"]:  # wierzchołek leży na rogu kratki
            self.trail[max(y * TILE - 8, 0):y * TILE + 8, max(x * TILE - 8, 0):x * TILE + 8] = 1
        self.image = np.zeros((*self.shape, 3), int)

    def _smooth(self, area: np.ndarray, blur: float, ragged: float) -> np.ndarray:
        """Kratki albo wierzchołki zamienia w kształt bez schodków; pofalowany brzeg zostaje blisko kratek."""
        return ndimage.gaussian_filter(area.astype(float), blur, mode="nearest") + (noise(self.shape, 9) - 0.5) * ragged > 0.5

    def _upscale(self, cells: np.ndarray) -> np.ndarray:
        return cells.repeat(TILE, 0).repeat(TILE, 1)

    def _blend(self, area: np.ndarray, palette: list[str], value: np.ndarray, strength: float) -> None:
        self.image[area] = pick(palette, value.clip(0, 1), self.soft, strength)[area]

    def soil(self, floor: np.ndarray) -> None:
        value = 0.5 + (noise(self.shape, 26) - 0.5) * 0.5 + (noise(self.shape, 5) - 0.5) * 0.3
        wall_near = ndimage.distance_transform_edt(floor)
        value -= 0.34 * np.exp(-wall_near / 5)
        below = ndimage.gaussian_filter(np.roll(~floor, 7, 0).astype(float), 3)  # cień pod ścianą
        value -= below * 0.22
        self._blend(floor, SOIL, value, 0.7)
        self._pebbles(floor & (wall_near > 5), 0.0016, SOIL)

    def path(self, floor: np.ndarray) -> None:
        soft_edge = ndimage.gaussian_filter(self.trail, 5, mode="nearest") + (noise(self.shape, 7) - 0.5) * 0.35
        trail = (soft_edge + (self.soft - 0.5) * 0.16 > 0.5) & floor
        value = 0.25 + (soft_edge - 0.5) * 0.7 + (noise(self.shape, 18) - 0.5) * 0.3 + (noise(self.shape, 4) - 0.5) * 0.25
        self._blend(trail, TRAIL, value, 0.7)
        self._pebbles(trail, 0.0022, TRAIL)

    def _pebbles(self, area: np.ndarray, density: float, palette: list[str]) -> None:
        dark, light = rgb(palette)[0], rgb(palette)[-1]
        for y, x in zip(*np.nonzero(area & (rng.random(self.shape) < density))):
            w = int(rng.integers(2, 4))
            if y + 2 < self.shape[0] and x + w < self.shape[1] and area[y:y + 3, x:x + w].all():
                self.image[y, x:x + w] = light
                self.image[y + 1, x:x + w] = rgb(palette)[-2]
                self.image[y + 2, x:x + w] = dark

    def core(self, solid: np.ndarray) -> None:
        """Lite drewno: słoje biegną wokół wyciętych komór i gasną w głębi."""
        deep = ndimage.distance_transform_edt(solid)
        rings = np.sin(deep * 0.62 + noise(self.shape, 34) * 16 + noise(self.shape, 8) * 2.2)
        value = 0.16 + 0.60 * np.exp(-deep / 20) + rings * (0.07 + 0.16 * np.exp(-deep / 30))
        self._blend(solid, CORE, value, 0.5)
        lip = solid & (deep < 2.5)
        self.image[lip] = rgb(WOOD)[4]
        self.image[solid & (deep < 1.5)] = rgb(WOOD)[1]

    def wall(self, floor: np.ndarray) -> np.ndarray:
        """Ściana nad podłogą: pionowe włókna drewna, jasna krawędź u góry, ciemna stopa."""
        h, w = self.shape
        up = np.full(self.shape, 999)  # ile pikseli do podłogi w dół
        up[floor] = 0
        for y in range(h - 2, -1, -1):
            up[y] = np.where(floor[y], 0, np.minimum(up[y + 1] + 1, 999))
        height = WALL + np.round((noise(self.shape, 13)[0] - 0.5) * 9)
        face = (up > 0) & (up <= height)
        face = ndimage.binary_opening(face, np.ones((1, 5)))
        ys, xs = np.mgrid[0:h, 0:w]
        bend = (noise(self.shape, 16) - 0.5) * 7
        ribs = np.interp(xs + bend, np.arange(w), ndimage.gaussian_filter1d(rng.random(w), 1.6))
        ribs = (ribs - ribs.min()) / np.ptp(ribs)
        rise = up / height
        value = 0.12 + ribs * 0.62 + (rise - 0.5) * 0.34
        self._blend(face, WOOD, value, 0.45)
        self.image[face & (up > height - 2)] = rgb(WOOD)[5]
        self.image[face & (up <= 2)] = rgb(WOOD)[0]
        return face

    def water(self, floor: np.ndarray) -> None:
        cells = self.cells == "~"
        pool = np.zeros(self.shape, bool)
        if cells.any():
            pool = self._smooth(self._upscale(cells), 5, 0.18)
            around = ndimage.distance_transform_edt(~pool)
            bank = (around > 0) & (around < 3.5 + noise(self.shape, 6) * 3) & floor
            self._blend(bank, BANK, 1.0 - around / 6 + (noise(self.shape, 4) - 0.5) * 0.4, 0.5)
            self.image[bank & (around < 1.5)] = rgb(BANK)[0]
            Image.fromarray((pool * 255).astype(np.uint8)).save(DIR / f"{self.name}_water.png")

    def paint(self) -> None:
        floor = self._smooth(self._upscale(self.cells != "#"), 5, 0.16)
        self.soil(floor)
        self.path(floor)
        self.core(~floor)
        self.wall(floor)
        self.water(floor)
        Image.fromarray(self.image.clip(0, 255).astype(np.uint8)).save(OUTPUT / f"{self.name}_terrain.png", optimize=True)


if __name__ == "__main__":
    for map_name in sys.argv[1:] or MAPS:
        CavePainter(map_name).paint()
        print("Zapisano", map_name)
