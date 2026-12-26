"""Maluje ścianę korzenia Hanataki na mapach miejsc (Kohaku, plac przed sztolnią) tą samą korą co na mapie świata.

Wynik to przezroczysta nakładka (assets/world/<mapa>_roots.png): kora z cieniem i kępkami trawy, a pod schodkowym
brzegiem dawnych kafelków zwykła trawa. Wejścia i źródło są wmalowane przez PixelLab (PATCHES).

Uruchomienie: python3 tools/art/paint_roots.py [--crops] (układ zapisują generatory map: RootPainting)
"""
import json
import sys
from pathlib import Path

import numpy as np
from PIL import Image

from paint_world import GRASS_TILE, ROOT, TILE, Painter

DIR = Path("art/pixellab/world/roots")
OUTPUT = Path("assets/world")
# mapa: {nazwa: ([x, y, szer., wys.] wycinka w pikselach, maska w kratkach [x, y, szer., wys.])}
PATCHES = {
    "kohaku": {"gate": ([56, 100, 160, 152], [5.6, 7.6, 5.8, 6.6])},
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
        layout = json.loads((DIR / f"{name}_layout.json").read_text())
        ids = sorted(int(i) for i in layout["sheets"])  # numery źródeł → kolejne arkusze
        for tile in layout["ground"]:
            tile[0] = ids.index(tile[0]) if tile[0] in ids else -1
        layout["sheets"] = [layout["sheets"][str(i)] for i in ids]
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
                if source in (-1, ROOT):
                    source, (ax, ay) = 0, GRASS_TILE
                image[y * TILE:(y + 1) * TILE, x * TILE:(x + 1) * TILE] = \
                    self.sheets[source][ay * TILE:(ay + 1) * TILE, ax * TILE:(ax + 1) * TILE]
        return image

    def _rootlets(self, *_args) -> np.ndarray:
        """Bez odnóg: na drodze i trawie miasteczka wyglądałyby na przeszkody."""
        return np.zeros(self.shape, bool)

    def paint(self) -> None:
        self.solid = np.where(self.source == ROOT, ROOT, -1)  # razem z wylotem tunelu, który nie blokuje
        self.roots()
        seen = (self.image != self.base).any(axis=-1) | self.root_mask
        seen |= (self.source == ROOT).repeat(TILE, 0).repeat(TILE, 1)
        for name, ((x, y, w, h), rect) in PATCHES[self.name].items():
            box = (slice(y, y + h), slice(x, x + w))
            mask = self.patch_mask([rect])[box]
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
