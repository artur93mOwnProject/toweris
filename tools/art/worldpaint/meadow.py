"""Łąka: rzeźba terenu w plamach zieleni, kępki trawy, kwiaty; do tego pola wokół osad i ścieżki."""
import numpy as np
from scipy import ndimage

from .canvas import GRASS, TILE, Canvas, curve, rgb

FLOWERS = ["fbf6e6", "f6d860", "f2a3b8", "c9a6ee"]
TUFTS = [["l.l", "dld", ".d."], ["l..l", "dl.d", ".dd."], [".l.", "ldl", "dd."], ["l.", "dl", ".d"], ["l.l.l", "dldld", ".d.d."]]
# Pola: [x, y, szerokość, wysokość] w kratkach i rodzaj uprawy; płaskie, bo da się po nich chodzić.
FIELDS = [
    (32.6, 85.5, 3.1, 1.7, "wheat"), (35.9, 85.6, 2.3, 1.6, "cabbage"), (32.8, 87.4, 2.4, 1.6, "soil"), (35.4, 87.4, 2.9, 1.7, "wheat"),
    (43.0, 82.6, 2.4, 1.5, "wheat"), (43.1, 84.3, 2.6, 1.5, "cabbage"),
    (94.6, 87.0, 2.5, 1.6, "wheat"), (94.4, 88.8, 2.9, 1.6, "soil"), (86.6, 88.0, 2.6, 1.6, "cabbage"),
]
CROPS = {"wheat": ("a87a2c", "f3dc83", "d9b04a"), "cabbage": ("6b4a2c", "4d9133", "80552f"), "soil": ("6b4128", "a87548", "8c5a35")}


def grass(canvas: Canvas) -> None:
    """Światło z lewej góry na łagodnych pagórkach daje plamy pięciu zieleni o ręcznie malowanych brzegach."""
    height = canvas.noise("hills", 190) * 62 + canvas.noise("knolls", 74) * 22
    gy, gx = np.gradient(ndimage.gaussian_filter(height, 3))
    ragged = (canvas.noise("ragged", 9) - 0.5) * 0.15 + (canvas.noise("ragged fine", 4) - 0.5) * 0.05
    light = 0.56 + (gx * 0.5 + gy * 0.65) * 0.46 + ragged
    light = np.where(light > 0.5, 0.5 + (light - 0.5) * 0.8, light)
    canvas.image[:] = canvas.pick(GRASS, light.clip(0.32, 0.88))
    canvas.light = light


def plants(canvas: Canvas) -> None:
    """Kępki trawy gęsto w bujnych miejscach i kwiaty w łanach jednego koloru; tylko na odsłoniętej trawie."""
    rng = canvas.rng("tufts")
    r, g, b = np.moveaxis(canvas.image, -1, 0)
    free = (g > r + 12) & (g > b + 40) & ~canvas.blocked & ~canvas.water & ~canvas.road & ~canvas.crops
    free = ndimage.binary_erosion(free, iterations=2)
    lush = canvas.noise("lush", 48)
    ramp = rgb(GRASS)
    count = canvas.shape[0] * canvas.shape[1] // 60
    for y, x in zip(rng.integers(6, canvas.shape[0] - 6, count), rng.integers(6, canvas.shape[1] - 6, count)):
        if not free[y, x] or rng.random() > (lush[y, x] - 0.30) * 2.6:
            continue
        tone = int(np.abs(ramp - canvas.image[y, x]).sum(1).argmin())
        for dy, row in enumerate(TUFTS[rng.integers(len(TUFTS))]):
            for dx, mark in enumerate(row):
                if mark != "." and free[y + dy, x + dx]:
                    canvas.image[y + dy, x + dx] = ramp[min(tone + 1, 7) if mark == "l" else max(tone - 2, 1)]
    _flowers(canvas, free, rng)


def _flowers(canvas: Canvas, free: np.ndarray, rng: np.random.Generator) -> None:
    """Łany kwiatów: w środku gęsto, na brzegu pojedyncze; większe kwiaty mają cztery płatki i środek."""
    beds, kinds = canvas.noise("beds", 58), canvas.noise("bed kinds", 170)
    stem = rgb([GRASS[1]])[0]
    count = canvas.shape[0] * canvas.shape[1] // 70
    for y, x in zip(rng.integers(6, canvas.shape[0] - 6, count), rng.integers(6, canvas.shape[1] - 6, count)):
        if rng.random() > (beds[y, x] - 0.60) * 5 or not free[y - 2:y + 3, x - 2:x + 3].all():
            continue
        color = rgb([FLOWERS[int(kinds[y, x] * 7.99) % 4]])[0]
        if rng.random() < 0.4:
            for dy, dx in ((-1, 0), (0, -1), (0, 1), (1, 0)):
                canvas.image[y + dy, x + dx] = color if dy < 1 else (color * 0.86).astype(int)
            canvas.image[y, x] = rgb(["f0b030"])[0]
            canvas.image[y + 2, x] = stem
        else:
            canvas.image[y, x:x + 2] = color
            canvas.image[y + 1, x] = stem
        free[y - 1:y + 2, x - 1:x + 2] = False


def fields(canvas: Canvas) -> None:
    """Zagony w lekko nierównych prostokątach z miedzą; bez płotów, bo nic tu nie zagradza drogi."""
    canvas.crops = np.zeros(canvas.shape, bool)
    wobble = (canvas.noise("field edge", 12) - 0.5) * 7
    ys, xs = np.mgrid[0:canvas.shape[0], 0:canvas.shape[1]]
    for x, y, w, h, crop in FIELDS + canvas.layout.get("fields", []):
        cx, cy = (x + w / 2) * TILE, (y + h / 2) * TILE
        tilt = ((x * 7 + y * 3) % 5 - 2) * 0.06
        u, v = xs - cx + (ys - cy) * tilt + wobble * 0.5, ys - cy - (xs - cx) * tilt + wobble * 0.5
        plot = (np.abs(u) < w * 8) & (np.abs(v) < h * 8) & ~canvas.water & ~canvas.road & ~canvas.blocked & ~canvas.sand
        dark, light, middle = (rgb([c])[0] for c in CROPS[crop])
        line = v.astype(int) + 400
        row, along = line % 5, u.astype(int) + 400 + line // 5 % 2 * 3  # co drugi rząd przesunięty
        clump = canvas.noise("crop clumps", 3)
        canvas.image[plot] = middle
        canvas.image[plot & (row >= 3)] = dark
        ears = {"wheat": (row < 3) & (clump > 0.52), "cabbage": (row < 3) & (along % 6 < 4), "soil": (row == 0) & (clump > 0.35)}[crop]
        canvas.image[plot & ears] = light
        if crop == "cabbage":
            canvas.image[plot & (row == 0) & (along % 6 < 3)] = rgb(["9cc63b"])[0]  # główki łapią światło
        canvas.darken(plot & (canvas.noise("crop light", 22) < 0.42), (0.90, 0.90, 0.94))
        rim = plot & ~ndimage.binary_erosion(plot, iterations=2)
        canvas.image[rim & (clump > 0.40)] = rgb(["5d9e33"])[0]  # trawiasta miedza zachodzi na zagon
        canvas.image[rim & (clump > 0.62)] = rgb(["3d7e32"])[0]
        canvas.crops |= plot


def roads(canvas: Canvas, lines: list, width: float, trail: bool = False) -> None:
    """Droga (albo wąska ścieżka) po gładkiej krzywej: jasny środek, koleiny, wystrzępiona darń na brzegu."""
    palette = ["9a6233", "b0743d", "c68a4a", "d59d58", "e2b26e"]
    axis = np.ones(canvas.shape, bool)
    for points in lines:
        for x, y in curve([(x * TILE, y * TILE) for x, y in points], 1.0).round().astype(int):
            if 0 <= y < canvas.shape[0] and 0 <= x < canvas.shape[1]:
                axis[y, x] = False
    distance = ndimage.distance_transform_edt(axis)
    reach = width + (canvas.noise("road", 16) - 0.5) * width * 0.6 + (canvas.noise("road edge", 4) - 0.5) * 3.2
    mask = (distance < reach) & ~canvas.water & ~canvas.blocked
    if trail:  # rzadko uczęszczana: na brzegach prześwituje trawa
        mask &= (distance < reach * 0.55) | ((canvas.noise("trail gaps", 5) > 0.42) & (canvas.soft > 0.35))
    ruts = np.abs(distance - width * 0.42) < 1.0
    value = 0.62 - (distance / width) * 0.10 + (canvas.noise("soil", 7) - 0.5) * 0.55 - ruts * 0.10
    canvas.image[mask] = canvas.pick(palette, value, 0.3)[mask]
    canvas.road |= mask
    if trail:
        packed = mask & canvas.snow  # w śniegu ścieżka jest wydeptana, nie ziemna
        canvas.image[packed] = canvas.pick(["93b2d8", "a9c5e6", "bfd6ee"], value, 0.3)[packed]
        return
    canvas.highway |= mask
    top = mask & ~np.roll(mask, 1, 0)
    canvas.image[top] = rgb(["7d4d2a"])[0]  # darń nad drogą rzuca cień
    canvas.image[mask & ~np.roll(mask, 1, 1) & ~top] = rgb(["8f5a30"])[0]
