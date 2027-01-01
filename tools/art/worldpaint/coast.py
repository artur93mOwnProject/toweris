"""Woda i brzegi: linia brzegowa niezależna od siatki (ale zgodna z kolizjami), plaże, klify i skałki w morzu."""
import numpy as np
from scipy import ndimage

from .canvas import ROCK, SAND, SEA, Canvas, rgb, smoothstep

BLUR = 11.0  # im więcej, tym okrąglejszy brzeg
DRY = 0.22  # tyle wody najwyżej może mieć kratka, po której da się chodzić
WET = 0.62  # tyle wody (albo skał) musi mieć zajęta kratka morza
FIXES = 14
BEACH = (5, 17)  # szerokość piasku od–do
CLIFF = (9, 20)  # wysokość ściany nad morzem od–do
DEEP = ["2f9fe0", "1f86e0", "0f6cd2", "0757b4", "05489c"]  # morze na minimapie i pod żywą wodą


def carve(canvas: Canvas, sunken: np.ndarray) -> None:
    """Maska wody z kratek morza; `sunken` = kratki korzeni, które leżą już w morzu."""
    sea = (canvas.source == SEA) | sunken
    wet = canvas.cells(sea).astype(float)
    walkable = (canvas.solid == -1) & ~sea  # most to też morze
    ripple = (canvas.noise("coast", 46) - 0.5) * 0.42 + (canvas.noise("coast fine", 15) - 0.5) * 0.30 \
        + (canvas.noise("coast grit", 5) - 0.5) * 0.10
    field = ndimage.gaussian_filter(wet, BLUR) + ripple
    for _ in range(FIXES):  # dosuwa brzeg tam, gdzie rysunek kłamałby o przejściu
        water = field > 0.5
        share = canvas.share(water)
        push = np.where(walkable & (share > DRY), -1.0, np.where(sea & ~walkable & (share < WET), 1.0, 0.0))
        if not push.any():
            break
        field += ndimage.gaussian_filter(canvas.cells(push), 6) * 0.22
    water = _without_specks(field > 0.5, 60)
    canvas.water = ~_without_specks(~water, 90)
    canvas.bridge = canvas.cells(sea & (canvas.solid == -1))
    canvas.shore = ndimage.distance_transform_edt(~canvas.water)
    canvas.open_sea = smoothstep(0.34, 0.5, ndimage.gaussian_filter(canvas.water.astype(float), 44))


def _without_specks(mask: np.ndarray, size: int) -> np.ndarray:
    labels, count = ndimage.label(mask)
    sizes = np.bincount(labels.ravel(), minlength=count + 1)
    keep = sizes >= size
    keep[0] = False
    return keep[labels]


def paint_sea(canvas: Canvas) -> None:
    """Spokojne tony głębi; w grze przykrywa je żywa woda, zostają na minimapie."""
    depth = ndimage.distance_transform_edt(canvas.water)
    value = (depth / 150 + (canvas.noise("depth", 70) - 0.5) * 0.35).clip(0, 1)
    canvas.image[canvas.water] = canvas.pick(DEEP, value, 0.5)[canvas.water]


def beaches(canvas: Canvas) -> None:
    """Piasek przy otwartym morzu; nad rzeką tylko wąska skarpa z kamykami."""
    land = ~canvas.water
    wide = BEACH[0] + (BEACH[1] - BEACH[0]) * smoothstep(0.35, 0.7, canvas.noise("beach", 120))
    wide = wide * canvas.open_sea + 2.4 * (1 - canvas.open_sea) + (canvas.noise("beach edge", 9) - 0.5) * 6 * (0.4 + canvas.open_sea)
    sand = land & (canvas.shore < wide)
    canvas.sand = sand
    value = 0.42 + (canvas.shore / np.maximum(wide, 1)).clip(0, 1) * 0.35 + (canvas.noise("dunes", 13, (0.5, 1.6)) - 0.5) * 0.35
    canvas.image[sand] = canvas.pick(SAND, value, 0.35)[sand]
    canvas.image[sand & (canvas.shore < 2.3)] = rgb([SAND[1]])[0]  # mokry piasek
    canvas.image[sand & (canvas.shore < 1.2)] = rgb([SAND[0]])[0]
    fringe = land & ~sand & (canvas.shore < wide + 1.5)
    canvas.darken(fringe, (0.78, 0.86, 0.84))  # darń kończy się małym uskokiem
    rng = canvas.rng("shells")
    inside = np.argwhere(sand & (canvas.shore > 4) & (canvas.shore < wide - 2))
    for y, x in inside[rng.integers(0, len(inside), len(inside) // 160)]:
        kind = rng.random()
        if kind < 0.5:  # kamyk z cieniem
            canvas.image[y, x:x + 2] = rgb([ROCK[5]])[0]
            canvas.image[y + 1, x:x + 2] = rgb([ROCK[3]])[0]
        else:
            canvas.image[y, x] = rgb(["fff6e0" if kind < 0.8 else "e58a6a"])[0]


def cliffs(canvas: Canvas) -> None:
    """Klify: ściana skalna schodzi z krawędzi lądu na (zajętą) wodę pod nią."""
    steep = smoothstep(0.52, 0.6, canvas.noise("cliffs", 150)) * (canvas.open_sea > 0.75)
    height = (CLIFF[0] + (CLIFF[1] - CLIFF[0]) * canvas.noise("cliff height", 40) + (canvas.noise("cliff teeth", 5) - 0.5) * 6) * steep
    land = ~canvas.water
    below = np.full(canvas.shape, 99.0)  # ile pikseli nad tym miejscem kończy się ląd
    for step in range(1, CLIFF[1] + 6):
        edge = np.roll(land, step, 0) & (below > 90)
        edge[:step] = False
        below[edge] = step
    face = canvas.water & (below <= height)
    side = canvas.water & (ndimage.distance_transform_edt(~(face | (land & (steep > 0.5)))) < 2.6) & (steep > 0.5)
    rock = _without_specks(face | side, 120)
    face &= rock
    if not rock.any():
        return
    strata = canvas.noise("strata", 7, (1.8, 0.7))
    value = 0.74 - 0.50 * (below / np.maximum(height, 1)).clip(0, 1) + (strata - 0.5) * 0.75
    slope = np.gradient(ndimage.gaussian_filter(canvas.shore - below.clip(0, 20), 3), axis=1)
    value += (slope.clip(-1, 1)) * 0.12
    canvas.image[rock] = canvas.pick(ROCK, value, 0.25)[rock]
    canvas.image[face & (below <= 1)] = rgb(["2f6a35"])[0]
    canvas.image[face & (below > 1) & (below <= 2.5) & (strata > 0.4)] = rgb([ROCK[6]])[0]
    canvas.water &= ~rock
    canvas.image[rock & ndimage.binary_dilation(canvas.water)] = rgb([ROCK[0]])[0]
    canvas.blocked |= rock


def sea_rocks(canvas: Canvas) -> None:
    """Skałki i wysepki przy brzegu: wystają z wody, więc piana sama je opływa."""
    rng = canvas.rng("sea rocks")
    depth = ndimage.distance_transform_edt(canvas.water)
    chance = canvas.noise("reefs", 90)
    clear = ndimage.distance_transform_edt(~canvas.bridge) > 70
    spots = np.argwhere(clear & (depth > 9) & (depth < 58) & (chance > 0.62) & (canvas.open_sea > 0.8))
    placed: list[tuple[int, int]] = []
    for y, x in spots[rng.integers(0, len(spots), 330)]:
        if all((y - a) ** 2 + (x - b) ** 2 > 26 ** 2 for a, b in placed) or (placed and rng.random() < 0.02):
            placed.append((y, x))
            islet(canvas, int(x), int(y), float(rng.choice([3, 4, 5, 7, 10], p=[.3, .3, .2, .13, .07])), rng)


def islet(canvas: Canvas, x: int, y: int, size: float, rng: np.random.Generator, grassy: bool | None = None) -> None:
    """Jedna skała `size` px szeroka (pół), większa dostaje czapkę trawy."""
    k = int(size * 2.2) + 3
    if not (k < y < canvas.shape[0] - k and k < x < canvas.shape[1] - k):
        return
    yy, xx = np.mgrid[-k:k + 1, -k:k + 1].astype(float)
    angle = np.arctan2(yy, xx)
    wave = sum(np.sin(angle * n + rng.random() * 6.3) * a for n, a in ((2, .14), (3, .12), (5, .09)))
    top = np.hypot(xx, yy * 1.5) < size * (1 + wave)
    tall = max(3, int(size * 0.8))
    body = top.copy()
    for step in range(1, tall + 1):
        body |= np.roll(top, step, 0)
    box = (slice(y - k, y + k + 1), slice(x - k, x + k + 1))
    face = body & ~top
    grain = rng.random((k * 2 + 1, k // 2 + 2)).repeat(4, 1)[:, :k * 2 + 1]
    light = 0.62 - xx / size * 0.16 - yy / size * 0.12 + (grain - 0.5) * 0.3
    view = canvas.image[box]
    view[top] = canvas.pick(ROCK, light + 0.12, 0, box)[top]
    view[face] = canvas.pick(ROCK, light - 0.28, 0, box)[face]
    if grassy if grassy is not None else size >= 7:
        cap = ndimage.binary_erosion(top, iterations=1)
        view[cap] = canvas.pick(["4d9133", "5d9e33", "72ae32", "97c136"], light + (grain - 0.5) * 0.2, 0, box)[cap]
    edge = body & ~ndimage.binary_erosion(body)
    view[edge & (yy > 0)] = rgb([ROCK[0]])[0]
    view[edge & (yy <= 0) & (xx > 0)] = rgb([ROCK[1]])[0]
    canvas.water[box] &= ~body
    canvas.blocked[box] |= body

