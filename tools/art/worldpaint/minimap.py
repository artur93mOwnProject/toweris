"""Świat w pomniejszeniu z malowanego obrazu (minimapa) i ławica chmur, która zakrywa nieodkryte krainy."""
from pathlib import Path

import numpy as np
from PIL import Image

from .canvas import TILE, Canvas, rgb

FOLDER = Path("assets/world")
OBJECTS = Path("assets/objects/world")
STEP = 32  # piksel minimapy to 2×2 kratki (WorldChart.MINI_STEP)
CHART = (243, 182)  # chmury na zakładce Mapa; minimapa dostaje własną, drobniejszą ławicę
TREE = (1288, 968)  # punkt Hanataki na mapie; przesunięcia jak w hanataka.tscn
TRUNK_OFFSET = (-158, -292)
CROWN = [(-70, -306), (56, -310), (-6, -318), (-118, -284), (104, -288), (-44, -276), (34, -278), (-4, -262)]
CLOUD = ["9dbade", "bcd2eb", "d6e4f4", "ebf3fb", "ffffff"]


def save(canvas: Canvas) -> None:
    _picture(canvas).save(FOLDER / "world_mini.png")
    h, w = canvas.shape
    _bank(canvas, CHART, 12.0).save(FOLDER / "world_clouds.png")
    _bank(canvas, (w // STEP, h // STEP), 5.0).save(FOLDER / "world_clouds_mini.png")


def _picture(canvas: Canvas) -> Image.Image:
    """Średni kolor pola, ale korzeń, droga i brzeg wygrywają, żeby na 80 pikselach było je widać."""
    image = Image.fromarray(canvas.image.clip(0, 255).astype(np.uint8)).convert("RGBA")
    trunk = Image.open(OBJECTS / "hanataka.png").convert("RGBA")
    image.alpha_composite(trunk, (TREE[0] + TRUNK_OFFSET[0], TREE[1] + TRUNK_OFFSET[1]))
    cloud = Image.open(OBJECTS / "cloud.png").convert("RGBA")
    for x, y in CROWN:
        image.alpha_composite(cloud, (TREE[0] + x - cloud.width // 2, TREE[1] + y - cloud.height // 2))
    h, w = canvas.shape[0] // STEP, canvas.shape[1] // STEP
    blocks = np.array(image)[..., :3].reshape(h, STEP, w, STEP, 3).astype(float)
    mini = blocks.mean((1, 3))

    def share(mask: np.ndarray) -> np.ndarray:
        return mask.reshape(h, STEP, w, STEP).mean((1, 3))

    wet = share(canvas.water)
    shore = (wet > 0.15) & (wet < 0.6) & (share(canvas.sand) > 0.06)
    mini[shore] = rgb(["efd796"])[0]
    trunk_here = np.zeros((h, w), bool)
    trunk_here[(TREE[1] - 370) // STEP:TREE[1] // STEP + 1, (TREE[0] - 170) // STEP:(TREE[0] + 170) // STEP] = True
    road = (share(canvas.highway) > 0.16) & ~trunk_here
    mini[road] = rgb(["ecc07c"])[0]
    grey = mini.mean(-1, keepdims=True)
    mini = (grey + (mini - grey) * 1.05 - 128) * 1.06 + 132
    return Image.fromarray(mini.clip(0, 255).astype(np.uint8)).quantize(72, dither=0).convert("RGB")


def _bank(canvas: Canvas, size: tuple[int, int], radius: float) -> Image.Image:
    """Kłęby chmur od góry do dołu, każdy z jasnym lewym górnym bokiem; przezroczystość niesie wypukłość kłębu
    (WorldClouds robi z niej poszarpany brzeg ławicy)."""
    w, h = size
    rng = canvas.rng(f"clouds {w}")
    tone, bulge = np.full((h, w), 1.0), np.zeros((h, w))
    ys, xs = np.mgrid[0:h, 0:w].astype(float)
    count = int(w * h / (radius * radius) * 1.1)
    puffs = sorted(zip(rng.uniform(-radius, h + radius, count), rng.uniform(0, w, count), rng.uniform(0.6, 1.35, count) * radius))
    for y, x, r in puffs:
        far = np.hypot(xs - x, (ys - y) * 1.35) / r
        inside = far < 1
        dome = np.sqrt(np.clip(1 - far ** 2, 0, 1))
        light = 0.34 + dome * 0.42 - (xs - x) / r * 0.14 - (ys - y) / r * 0.40
        tone[inside] = light[inside]
        bulge = np.where(inside, dome, bulge * 0.999)
    colors = rgb(CLOUD)[np.round(tone * 5 - 0.5).clip(0, 4).astype(int)]
    alpha = (128 + bulge * 127).astype(int)
    return Image.fromarray(np.dstack([colors, alpha]).astype(np.uint8))


assert STEP == TILE * 2
