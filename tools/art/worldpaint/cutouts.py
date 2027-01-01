"""Wycinki z obrazów wmalowanych przez PixelLab (wioski, źródło, pasma gór): bez ich własnej trawy na brzegach,
więc pasują do każdej łąki. Gotowe pasma można stawiać także gdzie indziej (odbite, ośnieżone, w barwach pustkowia)."""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

from .canvas import PATCH_DIR, Canvas, curve, rgb

# Miejsce wycinka na mapie: [x, y] lewego górnego rogu w pikselach.
SPOTS = {
    "spring": (840, 1004), "village": (568, 1224), "kohaku": (1392, 1264),
    "range_west": (460, 1076), "range_middle": (1000, 1292), "range_east": (1184, 1312),
}
RANGES = ("range_west", "range_middle", "range_east")
TOWNS = ("village", "kohaku")  # tu korony drzewek są tak jasne jak trawa, więc szczeliny w ich konturach się zamyka
SHADOW_GREEN = 112  # ciemniejsza zieleń to drzewa i krzewy, nie trawa
BARE = 0.7  # taka część trawy na kratce góry = kratka wolna


def is_grass(p: np.ndarray) -> np.ndarray:
    return (p[..., 1] > p[..., 0] + 12) & (p[..., 1] > p[..., 2] + 38)


def load(name: str, keep_grass: bool = False) -> np.ndarray:
    """Wycinek z przezroczystością: trawa połączona z brzegiem maski znika."""
    patch = np.array(Image.open(PATCH_DIR / f"{name}.png").convert("RGB")).astype(int)
    mask = np.array(Image.open(PATCH_DIR / f"{name}_mask.png").convert("L")) > 0
    if not keep_grass:
        green = is_grass(patch) & (patch[..., 1] > SHADOW_GREEN)
        if name in TOWNS:
            green &= ~ndimage.binary_closing(~green & mask, iterations=3)
        labels, _ = ndimage.label(~mask | (mask & green))
        outside = labels == labels[0, 0]
        mask &= ~outside
        mask = _without_crumbs(mask, 34)
    return np.dstack([patch, mask * 255])


def _without_crumbs(mask: np.ndarray, size: int) -> np.ndarray:
    labels, count = ndimage.label(mask, np.ones((3, 3)))
    sizes = np.bincount(labels.ravel(), minlength=count + 1)
    return mask & (sizes >= size)[labels]


def place(canvas: Canvas, name: str) -> None:
    """Osada albo źródło na swoim miejscu, z krótkim cieniem (nie na drodze, która tu wchodzi)."""
    x, y = SPOTS[name]
    part = load(name)
    before = canvas.blocked.copy()
    canvas.stamp(part, x + part.shape[1] // 2, y + part.shape[0])
    road = canvas.image[canvas.road].copy()
    canvas.shadow(canvas.blocked & ~before, 2)
    canvas.image[canvas.road] = road


def home_range(canvas: Canvas, name: str) -> None:
    """Pasmo krainy 1 dokładnie tam, gdzie stało: jego kratki są zajęte od początku."""
    x, y = SPOTS[name]
    part = load(name)
    before = canvas.blocked.copy()
    canvas.stamp(part, x + part.shape[1] // 2, y + part.shape[0])
    canvas.shadow(canvas.blocked & ~before, 5)


def bare_cells(canvas: Canvas, cliff: int) -> list[list[int]]:
    """Kratki gór, na których została sama ziemia: generator je otwiera. W krainie 1 liczą się kolory samych pasm,
    więc zmiana palety łąki nigdy nie przestawia kolizji."""
    rock = np.zeros(canvas.shape, bool)
    for name in RANGES:
        x, y = SPOTS[name]
        part = load(name, keep_grass=True)
        h, w = part.shape[:2]
        rock[y:y + h, x:x + w] |= (part[..., 3] > 0) & ~is_grass(part)
    home = canvas.in_region("home")
    share = np.where(home, canvas.share(rock), canvas.share(canvas.blocked))
    return [[int(x), int(y)] for y, x in np.argwhere((canvas.solid == cliff) & (share < 1 - BARE))]


def snowed(part: np.ndarray) -> np.ndarray:
    """Pasmo pod śniegiem: jasne ściany i szczyty białe, cienie niebieskie, zieleń znika."""
    result = part.copy()
    p = part[..., :3]
    light = p @ np.array([0.35, 0.5, 0.15]) / 255
    green = is_grass(p)
    cold = np.array([[52, 58, 92], [88, 104, 146], [132, 156, 196], [186, 208, 234], [232, 242, 251], [255, 255, 255]])
    level = np.digitize(light, [0.16, 0.28, 0.40, 0.52, 0.72])
    tone = cold[level]
    result[..., :3] = np.where((light > 0.40)[..., None], tone, (p * 0.55 + tone * 0.45).astype(int))
    result[green] = [*rgb(["cfe1f4"])[0], 0]
    result[..., 3] = np.where(green, 0, part[..., 3])
    return result


def scorched(part: np.ndarray) -> np.ndarray:
    """Pasmo w barwach pustkowia, bez śniegu na szczytach."""
    result = part.copy()
    p = part[..., :3]
    light = p @ np.array([0.35, 0.5, 0.15]) / 255
    warm = rgb(["2e1518", "56282a", "7e3f30", "a5593a", "c97a4a", "e3a066", "f0c088"])
    result[..., :3] = warm[np.digitize(light, [0.13, 0.24, 0.36, 0.48, 0.60, 0.76])]
    result[..., 3] = np.where(is_grass(p), 0, part[..., 3])
    return result


def flipped(part: np.ndarray) -> np.ndarray:
    """Odbicie z zachowaniem światła z lewej nie jest możliwe wprost, więc cała bryła trochę ciemnieje z prawej."""
    turned = part[:, ::-1].copy()
    fade = np.linspace(1.06, 0.92, turned.shape[1])[None, :, None]
    turned[..., :3] = (turned[..., :3] * fade).clip(0, 255)
    return turned


# Słup wody pod korzeniem jest animowany: [x, y, szerokość, wysokość] w pikselach mapy.
FALL = (886, 1044, 16, 44)
FALL_FRAMES, FALL_STEP = 4, 3  # klatki i o ile pikseli opada smuga w każdej
SPRING_FLOW = [(893, 1094), (887, 1103), (884, 1116)]  # oczko pod wodospadem spływa do początku rzeki


def spring(canvas: Canvas, sheet: Path) -> None:
    """Źródło: woda oczka też jest żywa i łączy się z rzeką, a klatki wodospadu idą do osobnego arkusza."""
    place(canvas, "spring")
    flow = np.zeros(canvas.shape, bool)
    line = curve(SPRING_FLOW, 1.0)
    canvas.brush(flow, line, np.linspace(6.5, 9, len(line)))
    x, y = SPOTS["spring"]
    box = (slice(y + 82, y + 128), slice(x + 20, x + 76))
    flow[box] |= _is_blue(canvas.image[box]) | is_sand(canvas.image[box])
    flow = ndimage.binary_closing(flow, iterations=2)
    canvas.water |= flow
    canvas.image[flow] = rgb(["2f9fe0"])[0]
    canvas.blocked &= ~canvas.water
    _save_fall(canvas, sheet)


def is_sand(p: np.ndarray) -> np.ndarray:
    """Pomarańczowy brzeg starej rzeki z wycinka."""
    return (p[..., 0] > 200) & (p[..., 2] < 150) & (p[..., 1] > 120)


def _is_blue(p: np.ndarray) -> np.ndarray:
    return (p[..., 2] > 150) & (p[..., 2] > p[..., 0] + 38)


def _save_fall(canvas: Canvas, path: Path) -> None:
    """Klatki spadającej wody z wycinka obrazu: jasne smugi przesuwają się w dół."""
    x, y, w, h = FALL
    part = canvas.image[y:y + h, x:x + w]
    wet = ndimage.binary_closing(_is_blue(part) | (part.min(axis=-1) > 170))
    ys, xs = np.mgrid[0:h, 0:w]
    sheet = np.zeros((h, w * FALL_FRAMES, 4), int)
    for frame in range(FALL_FRAMES):
        streak = (ys - frame * FALL_STEP + xs * 5) % (FALL_FRAMES * FALL_STEP)
        tone = np.where(streak < 3, 1.35, np.where(streak > 8, 0.86, 1.0))[..., None]
        cell = sheet[:, frame * w:(frame + 1) * w]
        cell[..., :3] = (part * tone).clip(0, 255)
        cell[..., 3] = wet * 255
    Image.fromarray(sheet.astype(np.uint8)).save(path)
