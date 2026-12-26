"""Maluje ścianę korzenia Hanataki i skały na mapach miejsc (Kohaku, plac przed sztolnią) w stylu mapy świata.

Wynik to przezroczysta nakładka (assets/world/<mapa>_roots.png): kora z cieniem i kępkami trawy, a pod schodkowym
brzegiem dawnych kafelków zwykła trawa. Wejścia, źródło i skały są wmalowane przez PixelLab (PATCHES).

Uruchomienie: python3 tools/art/paint_roots.py [--crops] (układ zapisują generatory map: RootPainting)
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.spatial import cKDTree

from paint_world import GRASS_TILE, ROOT, TILE, Painter, noise, pick, rgb, rng

DIR = Path("art/pixellab/world/roots")
OUTPUT = Path("assets/world")
HILL_SHEET = "assets/tiles/cliff_tall.png"
ROCK = ["2b2622", "4a4139", "6b5f53", "8d8072", "ada08f", "cfc5b4"]  # szarobrązowy kamień pasm z mapy świata
# mapa: {nazwa: ([x, y, szer., wys.] wycinka w pikselach, maska w kratkach [x, y, szer., wys.] albo HILLS = zajęte kratki skał)}
HILLS = None
PATCHES = {
    "kohaku": {"gate": ([56, 100, 160, 152], [5.6, 7.6, 5.8, 6.6]),
               "rocks_north": ([688, 0, 208, 188], HILLS), "rocks_south": ([800, 460, 96, 148], HILLS)},
    "mine_yard": {
        "mine": ([296, 44, 160, 140], [20.4, 4.4, 6.2, 5.0]),
        "spring": ([112, 40, 128, 140], [8.6, 3.4, 4.8, 6.2]),
    },
}


# Źródła: [oczko, słup wody] jako prostokąty w pikselach mapy; oczko ożywia shader wody, słup ma własne klatki.
SPRINGS = {"mine_yard": ((176, 124, 40, 36), (186, 73, 18, 55))}
# Pasek trawy między wmalowaną ścieżką a drogą: [x, y, szerokość, wysokość], zasypany ziemią z rzędów poniżej.
TRODDEN = {"kohaku": (126, 222, 34, 14)}


class RootPainter(Painter):
    GRAIN = 0.16  # z bliska słoje są długie

    def __init__(self, name: str) -> None:
        self.name = name
        # Stan losowania, z którym wmalowano wejścia: słoje kory muszą się zgadzać na ich brzegach.
        rng.bit_generator.state = json.loads((DIR / f"{name}_rng.json").read_text())
        layout = json.loads((DIR / f"{name}_layout.json").read_text())
        ids = sorted(int(i) for i in layout["sheets"])  # numery źródeł → kolejne arkusze
        for tile in layout["ground"]:
            tile[0] = ids.index(tile[0]) if tile[0] in ids else -1
        layout["sheets"] = [layout["sheets"][str(i)] for i in ids]
        self.hill = layout["sheets"].index(HILL_SHEET) if HILL_SHEET in layout["sheets"] else -2
        super().__init__(layout)

    def sheet_paths(self) -> list[str]:
        return self.layout["sheets"]

    def _base(self) -> np.ndarray:
        """Podłoże mapy z drogą i wodą; tylko korzeń jest na razie trawą."""
        h, w = self.solid.shape
        self.source = self.source.copy()
        image = np.zeros((*self.shape, 3), int)
        for y in range(h):
            for x in range(w):
                source, ax, ay = self.layout["ground"][y * w + x]
                if source in (-1, ROOT, self.hill):
                    source, (ax, ay) = 0, GRASS_TILE
                image[y * TILE:(y + 1) * TILE, x * TILE:(x + 1) * TILE] = \
                    self.sheets[source][ay * TILE:(ay + 1) * TILE, ax * TILE:(ax + 1) * TILE]
        return image

    def _add_curve(self, samples, along, half, side, line, tangent, width) -> None:
        """Kolejne osie nie losują, żeby kora wokół wmalowanych wejść zostawała ta sama."""
        if not samples:
            super()._add_curve(samples, along, half, side, line, tangent, width)
            return
        samples.append(line)
        along.append(np.arange(len(line)) * 2.0 + 700 * len(samples))
        half.append(width)
        side.append(tangent)

    def rocks(self) -> np.ndarray:
        """Szkic skał na ich zajętych kratkach (właściwe maluje PixelLab); zwraca kształt."""
        cells = (self.source == self.hill).repeat(TILE, 0).repeat(TILE, 1)
        if not cells.any():
            return cells
        shape = ndimage.gaussian_filter(cells.astype(float), 6) + (noise(self.shape, 11) - 0.5) * 0.16 > 0.46
        self._shadow(shape, 7)
        seeds = np.array([(x + rng.integers(-6, 7), y + rng.integers(-5, 6))
                for row, y in enumerate(range(0, self.shape[0], 20)) for x in range(row % 2 * 12, self.shape[1], 24)])
        ys, xs = np.mgrid[0:self.shape[0], 0:self.shape[1]]
        bend = (noise(self.shape, 9) - 0.5) * 9
        near, which = cKDTree(seeds).query(np.dstack([xs + bend, ys - bend]), k=2)
        dx, dy = xs - seeds[which[..., 0], 0], ys - seeds[which[..., 0], 1]
        value = 0.56 - (dx * 0.018 + dy * 0.026)  # każdy głaz oświetlony z lewej góry
        value[near[..., 1] - near[..., 0] < 2.2] = 0.02  # szczeliny
        self.image[shape] = pick(ROCK, value.clip(0.02, 1), self.soft, 0.4)[shape]
        self.image[shape & ~ndimage.binary_erosion(shape, border_value=1)] = rgb(ROCK)[0]
        return shape

    def _rootlets(self, *_args) -> np.ndarray:
        """Bez odnóg: na drodze i trawie miasteczka wyglądałyby na przeszkody."""
        return np.zeros(self.shape, bool)

    def paint(self) -> None:
        self.solid = np.where(self.source == ROOT, ROOT, -1)  # razem z wylotem tunelu, który nie blokuje
        self.roots()
        rocks = self.rocks()
        seen = (self.image != self.base).any(axis=-1) | self.root_mask
        seen |= np.isin(self.source, [ROOT, self.hill]).repeat(TILE, 0).repeat(TILE, 1)
        for name, ((x, y, w, h), rect) in PATCHES[self.name].items():
            box = (slice(y, y + h), slice(x, x + w))
            mask = (self.patch_mask([rect]) if rect else ndimage.binary_dilation(rocks, iterations=4))[box]
            file = DIR / f"{self.name}_{name}.png"
            if "--crops" in sys.argv:
                Image.fromarray(self.image[box].clip(0, 255).astype(np.uint8)).save(DIR / f"{self.name}_{name}_crop.png")
                Image.fromarray(mask.astype(np.uint8) * 255).convert("RGB").save(DIR / f"{self.name}_{name}_mask.png")
            elif file.exists():
                self.image[box][mask] = np.array(Image.open(file).convert("RGB")).astype(int)[mask]
                seen[box] |= mask
        if self.name in TRODDEN and "--crops" not in sys.argv:
            self._tread(*TRODDEN[self.name], seen)
        if self.name in SPRINGS:
            self._save_water(*SPRINGS[self.name])
        pixels = np.dstack([self.image.clip(0, 255), seen * 255]).astype(np.uint8)
        pixels[~seen] = 0
        Image.fromarray(pixels).save(OUTPUT / f"{self.name}_roots.png", optimize=True)


    def _tread(self, x: int, y: int, w: int, h: int, seen: np.ndarray) -> None:
        part = self.image[y:y + h, x:x + w]
        soil = self.image[y + h:y + h * 2, x:x + w][::-1]  # droga tuż poniżej, odbita, żeby nie było szwu
        ys, xs = np.mgrid[0:h, 0:w]
        ragged = 2 + (ys * 7 + ys // 3) % 3  # nierówny brzeg
        grass = (part[..., 1] > part[..., 0]) & (soil[..., 0] > soil[..., 1]) & (xs >= ragged) & (xs < w - ragged)
        part[grass] = soil[grass]
        seen[y:y + h, x:x + w] |= grass

    def _save_water(self, pool: tuple, fall: tuple) -> None:
        x, y, w, h = pool
        water = self.water & ~self.root_mask
        water[y:y + h, x:x + w] = self._is_blue(self.image[y:y + h, x:x + w])
        Image.fromarray((water * 255).astype(np.uint8)).save(DIR / f"{self.name}_water.png")
        self.save_fall(fall, OUTPUT / f"{self.name}_fall.png")


for map_name in PATCHES:
    RootPainter(map_name).paint()
    print("Zapisano", map_name)
