"""Ikony mapy świata z PixelLab (art/pixellab/world/icons) → assets/objects/world.

PixelLab rysuje je na „wyciętym kawałku ziemi” z brązowym brzegiem. Zdejmujemy ten brzeg, żeby ikona wrastała
w trawę mapy, a z gór zostawiamy samą skałę (w łańcuchu stoją jedna za drugą).

Uruchomienie: python3 tools/art/import_world_icons.py
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

SOURCE = Path("art/pixellab/world/icons")
TARGET = Path("assets/objects/world")
PAINT_PARTS = Path("art/pixellab/world/paint")  # części, które maluje paint_world.py, nie gra
LANDMARKS = {"ruins": "ruins", "blossom": "blossom_tree", "hills": "hills"}
MOUNTAINS = ["massif", "peak"]
MAP_GRASS = [(151, 193, 54), (114, 174, 50), (93, 158, 51)]  # odcienie trawy mapy świata (grass_path.png)
GROVE = [(1, 12, 29), (0, 0, 30), (4, 21, 32)]  # kępka na łące: [drzewo, x, dół pnia]
OUTLINE_GRASS = (61, 126, 50)
MIN_ROCK = 60  # mniejsze skrawki skały to kamyki z podstawki


def load(path: Path) -> np.ndarray:
    return np.array(Image.open(path).convert("RGBA")).astype(int)


def save(pixels: np.ndarray, path: Path) -> None:
    image = Image.fromarray(pixels.astype(np.uint8))
    image.crop(image.getbbox()).save(path)


def is_green(p: np.ndarray) -> np.ndarray:
    return (p[..., 3] > 0) & (p[..., 1] > p[..., 0] + 4) & (p[..., 1] > p[..., 2] + 25)


def without_rim(p: np.ndarray) -> np.ndarray:
    """W każdej kolumnie usuwa od dołu wszystko do pierwszego zielonego piksela (brzeg z ziemi i kontur)."""
    result = p.copy()
    green = is_green(p)
    for x in range(p.shape[1]):
        rows = np.nonzero(green[:, x])[0]
        last = rows.max() if rows.size else -1
        solid = np.nonzero(p[:, x, 3])[0]
        # kolumna bez trawy blisko dołu (np. korona obok podstawki) zostaje bez zmian
        if solid.size and (last < 0 or solid.max() - last > 9):
            continue
        result[last + 1:, x, 3] = 0
    return in_map_grass(result)


def in_map_grass(p: np.ndarray) -> np.ndarray:
    """Jasna, oliwkowa trawa podstawki dostaje odcienie trawy mapy (inaczej widać romb pod ikoną)."""
    result = p.copy()
    base = is_green(p) & (p[..., 0] > 100)
    light = p[..., 1]
    if base.any():
        high, low = np.percentile(light[base], [88, 25])
        for mask, color in [(light >= high, MAP_GRASS[0]), ((light < high) & (light > low), MAP_GRASS[1]), (light <= low, MAP_GRASS[2])]:
            result[base & mask, :3] = color
    # czarny kontur trawy pod ikoną zmienia się w ciemniejszą trawę
    solid = p[..., 3] > 0
    edge = solid & ndimage.binary_dilation(~solid, np.ones((3, 3)))
    near_grass = ndimage.binary_dilation(is_green(p), np.ones((5, 5)))
    low = np.arange(p.shape[0])[:, None] > p.shape[0] * 0.45
    result[edge & near_grass & low & (p[..., :3].max(axis=-1) < 75), :3] = OUTLINE_GRASS
    return result


def rock_only(p: np.ndarray) -> np.ndarray:
    r, g, b = p[..., 0], p[..., 1], p[..., 2]
    light = p[..., :3].max(axis=-1)
    solid = p[..., 3] > 0
    rock = solid & (light > 45) & (r - b < 48) & (g <= r + 6) & (g - b < 34)
    labels, count = ndimage.label(rock, np.ones((3, 3)))
    sizes = ndimage.sum(rock, labels, range(1, count + 1))
    rock = np.isin(labels, [i + 1 for i, s in enumerate(sizes) if s >= MIN_ROCK])
    outline = solid & (light <= 60) & ndimage.binary_dilation(rock, np.ones((3, 3)))
    keep = ndimage.binary_closing(rock | outline, np.ones((3, 3))) & solid
    result = p.copy()
    holes = ndimage.binary_fill_holes(keep) & ~keep  # krzaczek na zboczu: wypełniamy najbliższą skałą
    nearest = ndimage.distance_transform_edt(~keep, return_distances=False, return_indices=True)
    result[holes] = p[nearest[0][holes], nearest[1][holes]]
    keep |= holes
    result[~keep, 3] = 0
    return result


def main() -> None:
    PAINT_PARTS.mkdir(parents=True, exist_ok=True)
    for source, name in LANDMARKS.items():
        save(without_rim(load(SOURCE / f"{source}.png")), TARGET / f"{name}.png")
    for name in MOUNTAINS:
        save(rock_only(load(SOURCE / f"{name}.png")), PAINT_PARTS / f"{name}.png")
    trees = load(SOURCE / "trees.png")
    labels, count = ndimage.label(trees[..., 3] > 0, np.ones((3, 3)))
    parts = [box for i, box in enumerate(ndimage.find_objects(labels)) if (labels[box] == i + 1).sum() > 40]
    parts.sort(key=lambda box: (box[0].start // 32, box[1].start))
    for i, box in enumerate(parts):
        save(trees[box], PAINT_PARTS / f"tree_{i}.png")
    grove = Image.new("RGBA", (34, 34))
    for tree, x, foot in GROVE:
        part = Image.open(PAINT_PARTS / f"tree_{tree}.png")
        grove.alpha_composite(part, (x, foot - part.height))
    grove.save(TARGET / "grove.png")
    Image.open(PAINT_PARTS / "peak.png").save(TARGET / "mountain.png")
    print("drzewa:", len(parts))


main()
