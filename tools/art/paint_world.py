"""Maluje cały teren mapy świata na jednym obrazie (assets/world/painting.png) z układu kratek generatora.

Kształty zostają takie jak kolizje: korzenie, lasy i góry wypełniają dokładnie swoje zajęte kratki (z wygładzonym
brzegiem). Korzeń to wypukły wałek z korą wzdłuż osi, światłem z lewej góry, mchem i cieniem; las to pojedyncze
drzewa; góry to łańcuch szczytów; trawa ma odcienie i kwiaty; droga idzie po gładkiej krzywej.

Uruchomienie: python3 tools/art/paint_world.py (układ zapisuje tools/maps/build_world.gd -- --force)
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
PATCH_DIR = Path("art/pixellab/world/patches")
OUTPUT = Path("assets/world/painting.png")
TILE = 16
SEA, ROOT, FOREST, CLIFF = 1, 2, 3, 4  # numery źródeł w TileSet
GRASS_TILE = (0, 3)
SEED = 21

BARK = ["1c0808", "3d0e0a", "571d0d", "6e2d0f", "8c4c29", "a1623c", "b27346", "cb9563"]  # kolory pnia Hanataki
MOSS = ["1d3f22", "23572d", "3d7e32", "4d9133", "5d9e33", "72ae32", "97c136", "b5cf3d"]
ROAD = ["8e582d", "a66735", "c68442", "c68442", "d99b4d"]
FLOWERS = ["fbf6e6", "f6d860", "f2a3b8", "c9a6ee"]
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 + 1 / 32

# Wycinki do wmalowania: ([x, y, szerokość, wysokość] w pikselach mapy, [prostokąty maski w kratkach: x, y, szer., wys.]).
# Pusta maska = zajęte kratki gór z zapasem na szczyty nad nimi.
PATCHES = {
    "spring": ((840, 1004, 128, 128), [(53.4, 64.4, 4.2, 5.4)]),
    "village": ((568, 1224, 160, 136), [(37, 78, 7, 5)]),
    "kohaku": ((1392, 1264, 160, 136), [(88.6, 80.6, 7.2, 5.9)]),
    "range_west": ((460, 1076, 200, 164), []),
    "range_middle": ((1000, 1292, 160, 136), []),
    "range_east": ((1184, 1312, 200, 196), []),
}

# Źródło w korzeniu (piksele mapy): oczko pod wodospadem spływa do początku rzeki, a słup wody jest animowany.
SPRING_FLOW = [(893, 1094), (887, 1103), (883, 1114)]
SPRING_POOL = (882, 1088, 26, 16)  # x, y, szerokość, wysokość: tu niebieskie piksele to woda, nie śnieg
FALL = (886, 1044, 16, 44)
FALL_FRAMES = 4
FALL_STEP = 3  # o tyle pikseli opada smuga w jednej klatce
WATER_BLUE = (0, 119, 230)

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

    def meadow(self) -> None:
        """Odcienie trawy, spokojniejsze polany bez kępek i kwiaty."""
        plain = rgb(["72ae32"])[0]
        dark_tufts = self.grass & (self.image[..., 1] < 150)
        lush = noise(self.shape, 60) * 0.55 + noise(self.shape, 9) * 0.45  # kępki tylko gdzieniegdzie, nie w rzędach
        self.image[dark_tufts & (lush < 0.6)] = plain
        tone = noise(self.shape, 110) * 0.65 + noise(self.shape, 34) * 0.35 + (self.soft - 0.5) * 0.05
        self.darken(self.grass & (tone < 0.44), (0.88, 0.94, 0.98))
        self.darken(self.grass & (tone < 0.36), (0.88, 0.94, 0.98))
        light = self.grass & (tone > 0.57)
        self.image[light] = (self.image[light] * [1.12, 1.05, 1.0]).clip(0, 255).astype(int)
        beds = noise(self.shape, 70)
        colors = rgb(FLOWERS)
        free = self.grass & (self.solid == -1).repeat(TILE, 0).repeat(TILE, 1)
        for y, x in zip(rng.integers(4, self.shape[0] - 4, 26000), rng.integers(4, self.shape[1] - 4, 26000)):
            if beds[y, x] > 0.64 and free[y - 2:y + 3, x - 2:x + 3].all():
                color = colors[int(beds[y // 90 * 90, x // 90 * 90] * 97) % len(colors)]
                self.image[y + 1, x] = rgb(["3d7e32"])[0]
                self.image[y, x] = color
                if rng.random() < 0.5:
                    self.image[y, x + 1] = color

    def road(self) -> None:
        points = curve([(x * TILE, y * TILE) for x, y in self.layout["road"]], 1.0)
        ys, xs = np.mgrid[0:self.shape[0], 0:self.shape[1]]
        near = np.zeros(self.shape, bool)
        for x, y in points[::8].astype(int):
            near[max(0, y - 30):y + 30, max(0, x - 30):x + 30] = True
        distance = np.full(self.shape, 99.0)
        distance[near] = cKDTree(points).query(np.stack([xs[near], ys[near]], 1))[0]
        width = 10.5 + (noise(self.shape, 14) - 0.5) * 7 + (noise(self.shape, 4) - 0.5) * 3
        mask = (distance < width) & ~self.water
        rim = mask & ~ndimage.binary_erosion(mask, iterations=1)
        ruts = np.abs(distance - 4.5) < 1.2
        value = 0.62 + (noise(self.shape, 6) - 0.5) * 0.7 - ruts * 0.12
        self.image[mask] = pick(ROAD, value, self.soft, 0.6)[mask]
        self.image[rim] = rgb(["794a29"])[0]
        self.road_mask = mask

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

    def sprite(self, name: str) -> np.ndarray:
        return np.array(Image.open(PARTS / f"{name}.png")).astype(int)

    def stamp(self, part: np.ndarray, x: int, foot: int, tint: float = 1.0) -> None:
        h, w = part.shape[:2]
        x0, y0 = x - w // 2, foot - h
        if x0 < 0 or y0 < 0 or x0 + w > self.shape[1] or foot > self.shape[0]:
            return
        view = self.image[y0:foot, x0:x0 + w]
        seen = part[..., 3] > 0
        view[seen] = (part[seen][:, :3] * tint).clip(0, 255).astype(int)

    def ground_shadow(self, before: np.ndarray, length: int) -> None:
        """Cień dokładnie pod tym, co narysowano od `before`, żeby nie powstawał uskok w trawie."""
        drawn = (self.image != before).any(axis=-1)
        self._shadow(ndimage.binary_closing(drawn, iterations=3), length)

    def fill_gaps(self, terrain: int, before: np.ndarray, parts: list[np.ndarray]) -> None:
        """Każda zajęta kratka ma coś, co widać (krzak, głaz): nic nie blokuje na pustej trawie."""
        drawn = (self.image != before).any(axis=-1)
        for y, x in np.argwhere(self.solid == terrain):
            if drawn[y * TILE:(y + 1) * TILE, x * TILE:(x + 1) * TILE].mean() < 0.55:
                part = parts[int(rng.integers(len(parts)))]
                self.stamp(part, x * TILE + 8 + int(rng.integers(-2, 3)), y * TILE + 15)

    def forests(self) -> None:
        mask = self.area(FOREST, 5, 0.25)
        before = self.image.copy()
        trees = [self.sprite(f"tree_{i}") for i in range(6)]
        kind = noise(self.shape, 80)  # gdzie bór, a gdzie las liściasty
        spots = []
        for row, y in enumerate(range(0, self.shape[0], 8)):
            for x in range((row % 2) * 7, self.shape[1], 14):
                spots.append((y + int(rng.integers(-2, 3)), x + int(rng.integers(-3, 4))))
        for y, x in sorted(spots):
            fir = kind[min(max(y, 0), self.shape[0] - 1), min(max(x, 0), self.shape[1] - 1)] + rng.random() * 0.24 > 0.66
            tree = trees[int(rng.choice([1, 1, 4]))] if fir else trees[int(rng.choice([0, 0, 2, 3, 3, 5], p=[.24, .2, .14, .2, .16, .06]))]
            top = y - int(tree.shape[0] * 0.75)
            if 0 <= top and y < self.shape[0] and x < self.shape[1] and mask[y, x] and mask[top, x]:
                self.stamp(tree, x, y + 1, float(rng.choice([0.92, 1.0, 1.06])))
        self.fill_gaps(FOREST, before, [trees[0], trees[4]])
        self.ground_shadow(before, 5)

    def mountains(self) -> None:
        """Szczyty poza krainą 1; w krainie 1 całe pasma są wmalowane (PATCHES)."""
        mask = self.area(CLIFF, 5, 0.15)
        before = self.image.copy()
        parts = [self.sprite("massif"), self.sprite("peak"), self.sprite("peak")[:, ::-1]]
        spots = []
        for row, y in enumerate(range(0, self.shape[0], 21)):
            for x in range((row % 2) * 21, self.shape[1], 42):
                spots.append((y + int(rng.integers(-2, 3)), x + int(rng.integers(-5, 6))))
        for y, x in sorted(spots):
            part = parts[int(rng.integers(3))]
            half = part.shape[1] // 2 - 12
            top = y - int(part.shape[0] * 0.6)
            if top >= 0 and y < self.shape[0] and half < x < self.shape[1] - half and mask[y, x - half] \
                    and mask[y, x + half] and mask[top, x]:
                self.stamp(part, x, y + 1)
        self.fill_gaps(CLIFF, before, [parts[1][-20:, 20:]])
        self.ground_shadow(before, 5)

    def patch_mask(self, rects: list) -> np.ndarray:
        """Miękko zaokrąglony obszar, który PixelLab ma namalować na nowo."""
        area = np.zeros(self.shape)
        for x, y, w, h in rects:
            area[int(y * TILE):int((y + h) * TILE), int(x * TILE):int((x + w) * TILE)] = 1
        if not rects:
            area = (self.solid == CLIFF).repeat(TILE, 0).repeat(TILE, 1).astype(float)
            area = ndimage.binary_dilation(area > 0, iterations=5) | np.roll(area > 0, -14, 0)
        return ndimage.gaussian_filter(area.astype(float), 6) > 0.4

    def patches(self) -> None:
        """Miejsca wmalowane w teren przez PixelLab (inpaint na wycinku obrazu): źródło, wioska, Kohaku, pasma gór.
        `--crops` zapisuje wycinki i maski do wysłania, zamiast wklejać gotowe."""
        for name, ((x, y, w, h), rects) in PATCHES.items():
            box = (slice(y, y + h), slice(x, x + w))
            if "--crops" in sys.argv:
                Image.fromarray(self.patch_mask(rects)[box].astype(np.uint8) * 255).convert("RGB").save(PATCH_DIR / f"{name}_mask.png")
                Image.fromarray(self.image[box].clip(0, 255).astype(np.uint8)).save(PATCH_DIR / f"{name}_crop.png")
            elif (PATCH_DIR / f"{name}.png").exists():
                patch = np.array(Image.open(PATCH_DIR / f"{name}.png").convert("RGB")).astype(int)
                mask = np.array(Image.open(PATCH_DIR / f"{name}_mask.png").convert("L")) > 0
                self.image[box][mask] = patch[mask]

    def spring(self) -> None:
        """Łączy oczko z rzeką (bez piasku w poprzek) i zapisuje klatki spadającej wody."""
        flow = np.zeros(self.shape, bool)
        line = curve(SPRING_FLOW, 1.0)
        self._brush(flow, line, np.full(len(line), 6.5))
        self.image[flow] = WATER_BLUE
        x, y, w, h = SPRING_POOL
        pool = np.zeros(self.shape, bool)
        pool[y:y + h, x:x + w] = self._is_blue(self.image[y:y + h, x:x + w])
        Image.fromarray(((self.water | flow | pool) * 255).astype(np.uint8)).save(PARTS / "water.png")
        self.save_fall(FALL, OUTPUT.parent / "spring_fall.png")

    def save_fall(self, rect: tuple[int, int, int, int], path: Path) -> None:
        """Klatki spadającej wody z wycinka obrazu: jasne smugi przesuwają się w dół."""
        x, y, w, h = rect
        part = self.image[y:y + h, x:x + w]
        wet = ndimage.binary_closing(self._is_blue(part) | (part.min(axis=-1) > 170))
        ys, xs = np.mgrid[0:h, 0:w]
        sheet = np.zeros((h, w * FALL_FRAMES, 4), int)
        for frame in range(FALL_FRAMES):
            streak = (ys - frame * FALL_STEP + xs * 5) % (FALL_FRAMES * FALL_STEP)
            tone = np.where(streak < 3, 1.35, np.where(streak > 8, 0.86, 1.0))[..., None]
            cell = sheet[:, frame * w:(frame + 1) * w]
            cell[..., :3] = (part * tone).clip(0, 255)
            cell[..., 3] = wet * 255
        Image.fromarray(sheet.astype(np.uint8)).save(path)

    @staticmethod
    def _is_blue(p: np.ndarray) -> np.ndarray:
        return (p[..., 2] > 150) & (p[..., 2] > p[..., 0] + 38)

    def paint(self) -> None:
        self.meadow()
        self.road()
        self.mountains()
        self.forests()
        self.roots()
        self.patches()
        OUTPUT.parent.mkdir(exist_ok=True)
        self.spring()
        Image.fromarray(self.image.clip(0, 255).astype(np.uint8)).save(OUTPUT, optimize=True)


if __name__ == "__main__":  # klasy Painter używa też paint_places.py
    Painter(json.loads((PARTS / "layout.json").read_text())).paint()
    print("Zapisano", OUTPUT)
