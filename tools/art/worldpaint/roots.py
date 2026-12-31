"""Korzenie Hanataki: wypukłe wałki kory, które na końcach rozwidlają się i nurkują w morze albo w ziemię."""
from dataclasses import dataclass, field

import numpy as np
from scipy import ndimage
from scipy.spatial import cKDTree

from .canvas import ROCK, ROOT, TILE, Canvas, curve, rgb, sprite, tangents

BARK = ["1c0808", "3d0e0a", "571d0d", "6e2d0f", "8c4c29", "a1623c", "b27346", "cb9563"]  # kolory pnia Hanataki
MOSS = ["1d3f22", "23572d", "3d7e32", "4d9133", "5d9e33", "72ae32", "97c136"]
MAIN = 5  # tyle pierwszych korzeni sięga morza, reszta to odnogi kończące się w ziemi
SEA_TAPER, LAND_TAPER = 200, 62  # piksele od końca, na których korzeń się zwęża
SUNKEN = 120  # tyle ostatnich pikseli osi leży już w morzu
GRAIN = 0.15  # im mniej, tym dłuższe słoje


@dataclass
class Strands:
    """Osie wszystkich korzeni i odnóg naraz: próbki, droga wzdłuż osi, pół szerokości, kierunek."""
    samples: list = field(default_factory=list)
    along: list = field(default_factory=list)
    half: list = field(default_factory=list)
    side: list = field(default_factory=list)

    def add(self, line: np.ndarray, half: np.ndarray, start: float, step: float) -> None:
        self.samples.append(line)
        self.along.append(np.arange(len(line)) * step + start)
        self.half.append(np.maximum(half, 2.0))
        self.side.append(tangents(line))

    def joined(self) -> tuple[np.ndarray, ...]:
        return tuple(np.concatenate(part) for part in (self.samples, self.along, self.half, self.side))


def axes(canvas: Canvas) -> list[tuple[np.ndarray, np.ndarray, bool]]:
    """[oś, pół szerokości bez zwężenia, czy kończy się w morzu]."""
    result = []
    for i, (points, start, end) in enumerate(canvas.layout["roots"]):
        line = curve([(x * TILE, y * TILE + TILE / 2) for x, y in points])
        result.append((line, np.linspace(start, end, len(line)) * TILE / 2 + 12, i < MAIN))
    return result


def sunken_cells(canvas: Canvas) -> np.ndarray:
    """Kratki korzeni przy samych czubkach: tam na obrazie jest już morze, z którego korzeń tylko wystaje."""
    cells = np.zeros(canvas.solid.shape, bool)
    ys, xs = np.nonzero(canvas.solid == ROOT)
    for line, _, to_sea in axes(canvas):
        if to_sea:
            distance, i = cKDTree(line).query(np.stack([xs, ys], 1) * TILE + TILE / 2)
            cells[ys, xs] |= (i * 2 > len(line) * 2 - SUNKEN) & (distance < TILE * 5)
    return cells


def paint(canvas: Canvas) -> None:
    rng = canvas.rng("roots")
    strands = Strands()
    body = _trunks(canvas, strands, rng)
    twigs = Strands()
    thin = _twigs(canvas, twigs, rng) & ~body & ~canvas.road
    shape = body | thin
    _shade(canvas, shape, thin, strands, twigs)
    canvas.root = shape
    canvas.water &= ~shape
    canvas.blocked |= body


def _trunks(canvas: Canvas, strands: Strands, rng: np.random.Generator) -> np.ndarray:
    cells = canvas.cells(canvas.solid == ROOT).astype(float)
    edge = ndimage.gaussian_filter(cells, 9) + (canvas.noise("root edge", 34) - 0.5) * 0.42 \
        + (canvas.noise("root bumps", 11) - 0.5) * 0.18
    free = canvas.solid == -1
    for _ in range(8):  # cofa korę z kratek, po których da się chodzić
        lying = free & (canvas.share(edge > 0.46) > 0.36)
        if not lying.any():
            break
        edge -= ndimage.gaussian_filter(canvas.cells(lying.astype(float)), 6) * 0.25
    full = edge > 0.46
    tapered = np.zeros(canvas.shape, bool)
    tips = np.zeros(canvas.shape, bool)
    grid = np.argwhere(full)[:, ::-1]
    for line, half, to_sea in axes(canvas):
        strands.add(line, half, rng.random() * 2000, 2.0)
        taper = (SEA_TAPER if to_sea else LAND_TAPER) // 2
        near, i = cKDTree(line).query(grid, distance_upper_bound=90)
        end = grid[(near < 90) & (i > len(line) - taper)]
        tips[end[:, 1], end[:, 0]] = True
        keep = np.linspace(1, 0, taper) ** (0.75 if to_sea else 0.55)
        radius = half[-taper:] * ((0.16 if to_sea else 0.42) + (0.84 if to_sea else 0.58) * keep) * 0.96
        canvas.brush(tapered, line[-taper:], radius)
        _fork(canvas, tapered, strands, line, half, to_sea, rng)
    inland = ndimage.distance_transform_edt(canvas.cells(free)) > 5 + canvas.noise("root bumps", 11) * 5
    return (full & ~tips) | (tapered & ~inland)


def _fork(canvas: Canvas, mask: np.ndarray, strands: Strands, line, half, to_sea: bool, rng) -> None:
    """Czubek dzieli się na palce: w morzu długie i podnoszące się jeszcze raz nad wodę, w ziemi krótkie."""
    back = 76 if to_sea else 22
    spots = [(back, 1, 1.0), (back - 16, -1, 0.85), (back - 40, 1, 0.6)] if to_sea else [(back, 1, 1.0), (back - 5, -1, 0.9)]
    for before, turn, size in spots:
        at = len(line) - before
        ahead = tangents(line)[at]
        aside = np.array([-ahead[1], ahead[0]]) * turn
        reach = (92 if to_sea else 26) * size
        bend = rng.uniform(0.75, 1.05)
        finger = curve([line[at] + aside * half[at] * 0.25, line[at] + aside * reach * 0.42 * bend + ahead * reach * 0.42,
                        line[at] + aside * reach * 0.62 * bend + ahead * reach], 1.5)
        thick = np.linspace(half[at] * (0.52 if to_sea else 0.42) * size, 2.0, len(finger))
        canvas.brush(mask, finger, thick)
        strands.add(finger, thick, rng.random() * 2000, 1.5)
        if to_sea:  # garb wynurza się jeszcze raz za końcem palca
            out = tangents(finger)[-1]
            hump = finger[-1] + out * np.linspace(13, 13 + 22 * size, 14)[:, None]
            arch = np.sin(np.linspace(0.25, np.pi - 0.25, 14)) * 4.6 * size
            canvas.brush(mask, hump, arch)
            strands.add(hump, arch, rng.random() * 2000, 1.5)


def _twigs(canvas: Canvas, twigs: Strands, rng: np.random.Generator) -> np.ndarray:
    """Cienkie odnogi z boków korzenia; krótkie, bo na wolnej kratce nie może leżeć nic, co wygląda na przeszkodę."""
    mask = np.zeros(canvas.shape, bool)
    for line, half, to_sea in axes(canvas):
        lean = tangents(line)
        i, turn = int(rng.integers(20, 40)), 1
        while i < len(line) - (110 if to_sea else 40):
            aside = np.array([-lean[i][1], lean[i][0]]) * turn
            reach, run = rng.uniform(4, 10), rng.uniform(20, 38)
            twig = curve([line[i] + aside * half[i] * 0.62, line[i] + aside * (half[i] + reach * 0.2) + lean[i] * run * 0.45,
                          line[i] + aside * (half[i] + reach) + lean[i] * run], 1.0)
            thick = np.linspace(min(9.0, half[i] * 0.3), 0.8, len(twig))
            canvas.brush(mask, twig, thick)
            twigs.add(twig, thick, rng.random() * 2000, 1.0)
            i += int(rng.integers(20, 46))
            turn = -turn
    return mask


def _shade(canvas: Canvas, shape: np.ndarray, thin: np.ndarray, strands: Strands, twigs: Strands) -> None:
    samples, along, half, side = strands.joined()
    t_samples, t_along, t_half, t_side = twigs.joined()
    canvas.shadow(shape, 11)
    ys, xs = np.nonzero(shape)
    pixels = np.stack([xs, ys], 1)
    i = cKDTree(samples).query(pixels)[1]
    on_twig = thin[ys, xs]
    i[on_twig] = len(samples) + cKDTree(t_samples).query(pixels[on_twig])[1]
    samples, along = np.concatenate([samples, t_samples]), np.concatenate([along, t_along])
    half, side = np.concatenate([half, t_half]), np.concatenate([side, t_side])
    across = ((pixels - samples[i]) * np.stack([-side[i][:, 1], side[i][:, 0]], 1)).sum(1)
    inside = ndimage.distance_transform_edt(shape)
    u = np.clip(inside[ys, xs] / (half[i] * 0.95), 0, 1)
    height = np.zeros(canvas.shape)
    height[ys, xs] = np.sqrt(1 - (1 - u) ** 2) * half[i]
    lanes = across / np.maximum(half[i], 5)
    wobble = np.sin(along[i] / 41.0) * 0.12 + np.sin(along[i] / 17.0 + lanes * 2) * 0.05
    ribs = np.sin((lanes + wobble) * 9.5)  # grube fałdy wzdłuż korzenia, jak u podstawy pnia
    height[ys, xs] += ribs * np.minimum(half[i] * 0.07, 3.2)
    height = ndimage.gaussian_filter(height, 1.8)
    gy, gx = np.gradient(height)
    grain = canvas.rng("bark").random((260, 1400))
    grain = ndimage.gaussian_filter(grain, (1.1, 1.6), mode="wrap")
    grain = (grain - grain.mean()) / grain.std()
    rows = ((lanes + wobble) * np.clip(half[i] / 40, 0.4, 1.7) * 19 + 130) % 259
    bark = ndimage.map_coordinates(grain, [rows, (along[i] * GRAIN * 1.6) % 1399], order=1)
    slope = np.sqrt(1 + gx[ys, xs] ** 2 + gy[ys, xs] ** 2)
    light = 0.55 + (gx[ys, xs] * 0.42 + gy[ys, xs] * 0.62) / slope * 0.52
    groove = np.where(bark < -1.0, -0.22, np.where(bark < -0.45, -0.09, np.where(bark > 1.05, 0.10, 0.0)))
    groove = groove - np.where(ribs < -0.90, 0.13, 0.0) + np.where(ribs > 0.93, 0.05, 0.0)  # szczeliny między fałdami
    colors = canvas.pick(BARK, (light + groove).clip(0.02, 1), 0.22, (ys, xs))
    colors = _moss(canvas, colors, (ys, xs), light, groove, lanes, along[i])
    canvas.image[ys, xs] = colors
    edge = shape & ~ndimage.binary_erosion(shape, border_value=1)
    canvas.image[edge] = rgb([BARK[0]])[0]
    _wet_feet(canvas, shape)
    _tufts(canvas, shape)


def _moss(canvas: Canvas, colors, place, light, groove, lanes, along) -> np.ndarray:
    """Mech w podłużnych smugach na oświetlonym grzbiecie: im gęstszy, tym jaśniejszy, na brzegu kępki."""
    patch = canvas.rng("moss").random((64, 900))
    broad = ndimage.map_coordinates(patch, [(lanes * 2.2 + 30) % 63, (along / 46) % 899], order=2, mode="wrap")
    fine = canvas.noise("moss fine", 5)[place]
    amount = broad * 0.62 + fine * 0.30 + light * 0.34 - np.abs(lanes) * 0.10
    mossy = amount > 0.80
    tone = (light * 0.72 + groove * 0.35 + (amount - 0.80) * 1.3 + (fine - 0.5) * 0.25).clip(0.05, 0.95)
    colors[mossy] = canvas.pick(MOSS, tone, 0.2, place)[mossy]
    return colors


def _wet_feet(canvas: Canvas, shape: np.ndarray) -> None:
    """Nad wodą kora przy lustrze jest ciemna i mokra."""
    near = shape & ndimage.binary_dilation(canvas.water & ~shape, iterations=4)
    canvas.darken(near, (0.62, 0.70, 0.82))


def _tufts(canvas: Canvas, shape: np.ndarray) -> None:
    """Trawa zachodzi na dolny brzeg, żeby korzeń wyrastał z ziemi."""
    rng = canvas.rng("root tufts")
    ys, xs = np.nonzero(shape & ~np.roll(shape, -1, 0))
    for y, x in zip(ys, xs):
        if rng.random() < 0.3 and 6 < y < canvas.shape[0] - 6:
            ground = canvas.image[y + 3, x]
            if canvas.water[y + 3, x] or canvas.road[y + 2, x] or not ground[1] > ground[2] + 25:
                continue
            tall = int(rng.integers(2, 6))
            canvas.image[y - tall + 2:y + 2, x] = rgb(["3d7e32"])[0]
            canvas.image[y - tall + 2, x] = rgb(["86ba35"])[0]


def bury(canvas: Canvas) -> None:
    """Zajęte kratki wokół zwężonych czubków na lądzie: rozkopana ziemia, a na niej głazy i krzaki, nie goła trawa."""
    rng = canvas.rng("bury")
    bushes = [sprite("tree_0")[:16], sprite("tree_4")]
    todo = canvas.cells(canvas.solid == ROOT) & ~canvas.water & ~canvas.blocked
    soil = ndimage.gaussian_filter(todo.astype(float), 5) + (canvas.noise("soil heap", 9) - 0.5) * 0.4 > 0.42
    soil &= ~canvas.water & ~canvas.blocked
    canvas.image[soil] = canvas.pick(["5b3a22", "7a4f2c", "96653a"], canvas.noise("heap", 6), 0.3)[soil]
    parts = []
    for _ in range(12):
        open_cells = np.argwhere((canvas.solid == ROOT) & (canvas.share(_covered(canvas, parts) | canvas.water) < 0.55))
        for y, x in open_cells:
            part = bushes[int(rng.random() < 0.2)] if rng.random() < 0.5 else boulder(rng, int(rng.choice([5, 7, 9, 11])))
            parts.append((y * TILE + int(rng.integers(8, 19)), x * TILE + int(rng.integers(1, 15)), part))
    before = canvas.blocked.copy()
    for foot, x, part in sorted(parts, key=lambda p: p[0]):
        canvas.stamp(part, x, foot)
    canvas.shadow(canvas.blocked & ~before, 2)


def _covered(canvas: Canvas, parts: list) -> np.ndarray:
    """Przeszkody razem z tymi, które dopiero staną."""
    mask = canvas.blocked.copy()
    for foot, x, part in parts:
        h, w = part.shape[:2]
        mask[foot - h:foot, x - w // 2:x - w // 2 + w] |= part[..., 3] > 0
    return mask


def boulder(rng: np.random.Generator, size: int) -> np.ndarray:
    """Głaz `size` px (pół szerokości) ze światłem z lewej góry i ciemnym konturem."""
    k = size + 2
    yy, xx = np.mgrid[-k:k + 1, -k:k + 1].astype(float)
    angle = np.arctan2(yy, xx)
    wave = sum(np.sin(angle * n + rng.random() * 6.3) * a for n, a in ((2, .10), (3, .08), (5, .05)))
    mask = np.hypot(xx, yy * 1.25) < size * (1 + wave)
    facets = np.sin(xx * 0.7 + yy * 0.9 + rng.random() * 6) * 0.07
    light = 0.60 - xx / size * 0.22 - yy / size * 0.30 + facets
    part = np.zeros((k * 2 + 1, k * 2 + 1, 4), int)
    part[..., :3] = rgb(ROCK)[np.round(light * 7 - 0.5).clip(1, 6).astype(int)]
    part[mask & ~ndimage.binary_erosion(mask)] = [*rgb([ROCK[0]])[0], 0]
    part[..., 3] = mask * 255
    return part[np.any(mask, 1)]

