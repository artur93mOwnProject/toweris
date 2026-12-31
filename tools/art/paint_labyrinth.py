"""Maluje labirynt w korzeniach Hanataki nocą: żywe drewno, mech, jasny sok w ścianach i prześwity z gwiazdami.

Ten sam sposób i układ co w paint_caves.py (CavePainter), inne kolory i to, co rośnie.
Uruchomienie: python3 tools/art/paint_labyrinth.py [mapa...] (układ zapisują generatory build_labyrinth_*.gd)
"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

import paint_caves
from paint_caves import OUTPUT, CavePainter
from paint_world import TILE, noise, pick, rgb, rng

paint_caves.MAPS = {"labyrinth_1": 71, "labyrinth_2": 83, "labyrinth_3": 97}  # mapa → ziarno losowania
paint_caves.WALL = 31
paint_caves.WOOD = ["150c14", "2c1a20", "4a2c2a", "6b4433", "8e6242", "b58a5a", "d9b67c"]
paint_caves.CORE = ["0e0a15", "181120", "251a2b", "352533", "4a333c", "644a48"]
paint_caves.SOIL = ["1b1a26", "272734", "353541", "454650", "57595e", "6a6c6c"]
paint_caves.TRAIL = ["4b4a50", "605d5c", "77716a", "8f8678", "a89c88"]
paint_caves.BANK = ["2a1a12", "6b4318", "b8812a", "f0c65c"]

MOSS = ["15291f", "1d3b28", "29512f", "3a6a37", "528440"]
LEAVES = ["1f5230", "357c3a", "5fae45", "a2d957"]
SAP = ["8a5a1a", "d99a2c", "ffd866", "fff6c4"]
SKY = ["070914", "0c1022", "131a36", "1e2a50", "2f4270"]
STARS = ["7f93c9", "cdd8ff", "ffffff"]
MOONLIGHT = np.array([48, 62, 88])
SAPLIGHT = np.array([88, 66, 18])
## Prześwity, którymi wpada blask nocy: środek i promień w kratkach.
LIGHTS = {
    "labyrinth_1": [(17, 48, 7), (43, 31, 8), (43, 10, 8)],
    "labyrinth_2": [(46, 60, 7), (46, 43, 9), (76, 62, 8), (46, 16, 8), (77, 14, 7), (63, 28, 5)],
    "labyrinth_3": [(32, 61, 10), (32, 41, 9), (32, 15, 12)],
}


class LabyrinthPainter(CavePainter):
    def soil(self, floor: np.ndarray) -> None:
        super().soil(floor)
        self._moss(floor)
        self._ridges(floor)

    def _moss(self, floor: np.ndarray) -> None:
        near = np.exp(-ndimage.distance_transform_edt(floor) / 14)
        value = noise(self.shape, 38) * 0.75 + noise(self.shape, 7) * 0.3 + near * 0.32
        moss = floor & (value + (self.soft - 0.5) * 0.12 > 0.62)
        self._blend(moss, MOSS, 0.2 + (value - 0.62) * 1.7 + (noise(self.shape, 4) - 0.5) * 0.5, 0.8)
        tips = moss & (rng.random(self.shape) < 0.012)
        self.image[tips] = rgb(MOSS)[4]
        self.image[np.roll(tips, 1, 0) & moss] = rgb(MOSS)[1]

    def _ridges(self, floor: np.ndarray) -> None:
        """Cienkie korzenie pod mchem: jasny grzbiet, ciemny spód."""
        field = noise(self.shape, 74) + (noise(self.shape, 17) - 0.5) * 0.1
        ridge = floor & (np.abs(field - 0.5) < 0.0085) & (noise(self.shape, 50) > 0.42)
        ridge = ndimage.binary_opening(ridge, np.ones((2, 2)))
        lit = ridge & ~np.roll(ridge, 1, 0)
        shade = np.roll(ridge, 2, 0) & floor & ~ridge
        self.image[shade] = (self.image[shade] * 0.62).astype(int)
        self.image[ridge] = rgb(paint_caves.WOOD)[3]
        self.image[lit] = rgb(paint_caves.WOOD)[5]

    def path(self, floor: np.ndarray) -> None:
        super().path(floor)
        fallen = floor & (rng.random(self.shape) < 0.0011)
        for y, x in zip(*np.nonzero(fallen)):
            if y + 2 < self.shape[0] and x + 3 < self.shape[1] and floor[y:y + 2, x:x + 3].all():
                tone = rng.integers(1, 4)
                self.image[y, x:x + 2] = rgb(LEAVES)[tone]
                self.image[y + 1, x + 1:x + 3] = rgb(LEAVES)[tone - 1]

    def core(self, solid: np.ndarray) -> None:
        super().core(solid)
        deep = ndimage.distance_transform_edt(np.pad(solid, 40, mode="edge"))[40:-40, 40:-40]
        self._sky(solid & (deep > 30 + noise(self.shape, 12) * 14) & (noise(self.shape, 58) > 0.47))

    def _sky(self, gap: np.ndarray) -> None:
        """Między korzeniami widać noc: ciemna krawędź drewna, granat i gwiazdy."""
        gap = ndimage.binary_opening(gap, np.ones((9, 9)))
        inside = ndimage.distance_transform_edt(gap)
        value = 0.12 + 0.5 * noise(self.shape, 46) + 0.18 * (inside / 40).clip(0, 1)
        self._blend(gap, SKY, value, 0.9)
        rim = ndimage.binary_dilation(gap, iterations=3) & ~gap
        self.image[rim] = rgb(paint_caves.CORE)[5]
        self.image[ndimage.binary_dilation(gap) & ~gap] = rgb(paint_caves.WOOD)[4]
        self.image[gap & (np.roll(~gap, 4, 0))] = rgb(SKY)[0]  # cień górnej krawędzi
        for y, x in zip(*np.nonzero((inside > 5) & (rng.random(self.shape) < 0.0045))):
            size = rng.random()
            self.image[y, x] = rgb(STARS)[0 if size < 0.55 else 1]
            if size > 0.93 and inside[y, x] > 8:
                self.image[y, x] = rgb(STARS)[2]
                for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
                    self.image[min(y + dy, self.shape[0] - 1), min(x + dx, self.shape[1] - 1)] = rgb(STARS)[0]

    def wall(self, floor: np.ndarray) -> np.ndarray:
        face = super().wall(floor)
        seams = self._sap(face)
        self._leafy_lip(face)
        self._shine(floor, seams)
        return face

    def _sap(self, face: np.ndarray) -> np.ndarray:
        """Strużki jasnego soku spływające po ścianie."""
        seams = np.zeros(self.shape, bool)
        tops = face & ~np.roll(face, 1, 0)
        for y, x in zip(*np.nonzero(tops)):
            if rng.random() > 0.020 or x < 3 or x > self.shape[1] - 4:
                continue
            at, length = x, int(rng.integers(13, 34))
            for step in range(3, length):
                if y + step >= self.shape[0] or not face[y + step, at]:
                    break
                if rng.random() < 0.22:
                    at += int(rng.integers(-1, 2))
                fade = step / length
                self.image[y + step, at] = rgb(SAP)[2 if fade < 0.6 else 1]
                self.image[y + step, at + 1] = rgb(SAP)[0]
                seams[y + step, at] = True
            self.image[y + step - 1:y + step + 1, at:at + 2] = rgb(SAP)[3]
        return seams

    def _leafy_lip(self, face: np.ndarray) -> None:
        """Młode listki wyrastające z górnej krawędzi ściany."""
        lip = face & ~np.roll(face, 1, 0) & (noise(self.shape, 30) > 0.5)
        for y, x in zip(*np.nonzero(lip)):
            if rng.random() > 0.17 or not 4 < y < self.shape[0] - 8 or not 4 < x < self.shape[1] - 5:
                continue
            tone, drop = int(rng.integers(1, 4)), int(rng.integers(-3, 5))
            y += drop
            self.image[y, x - 1:x + 2] = rgb(LEAVES)[tone]
            self.image[y + 1, x - 2:x + 2] = rgb(LEAVES)[tone - 1]
            self.image[y + 2, x - 1:x + 1] = rgb(LEAVES)[0]

    def _shine(self, floor: np.ndarray, seams: np.ndarray) -> None:
        """Ciepły odblask soku pod ścianą i chłodne plamy światła nocy na podłodze, z ditherowanymi progami."""
        warm = ndimage.gaussian_filter(seams.astype(float), 11) * 26
        cold = np.zeros(self.shape)
        ys, xs = np.mgrid[0:self.shape[0], 0:self.shape[1]] / TILE
        for x, y, radius in LIGHTS[self.name]:
            spread = np.hypot(xs - x, (ys - y) * 1.35) / radius + (noise(self.shape, 26) - 0.5) * 0.35
            cold = np.maximum(cold, 1 - spread)
        for light, color in ((warm.clip(0, 1), SAPLIGHT), (cold.clip(0, 1), MOONLIGHT)):
            steps = np.floor(light * 5 + self.soft) / 5
            self.image = self.image + np.where(floor[..., None], steps[..., None] * color, 0).astype(int)


if __name__ == "__main__":
    for map_name in sys.argv[1:] or paint_caves.MAPS:
        LabyrinthPainter(map_name).paint()
        print("Zapisano", map_name)
