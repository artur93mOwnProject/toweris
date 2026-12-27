"""Kwitnące drzewo (assets/objects/blossom/): dąb z huśtawką z PixelLab bez huśtawki, z koroną w różach ikony z mapy świata,
ze znakiem taty i kwiatkiem mamy na pniu, oraz płatki leżące na trawie i jeden spadający.

Uruchomienie: python3 tools/art/make_blossom.py, potem --import
"""
from pathlib import Path

import numpy as np
from PIL import Image

OUTPUT = Path("assets/objects/blossom")
PINKS = ["5a2340", "8f3a5c", "c2587c", "e07f9b", "f5a9bb", "ffd0d8", "fff0ee"]
PETALS = ["e07f9b", "f5a9bb", "ffd0d8"]
# Huśtawka: [x od, x do, y od, y do] deski z linami i kawałków lin nad konarem.
SWING = [(25, 39, 62, 106), (26, 29, 50, 62), (33, 36, 50, 55)]
MARK_AT = (48, 72)
CARVED, CUT_LIGHT = (62, 30, 18), (214, 150, 92)
FATHER_MARK = "assets/objects/hollow/father_mark.png"  # ten sam znak co w sercu korzenia
FLOWER = [".##.##.", "#..#..#", ".#.#.#.", "#..#..#", ".##.##.", "...#...", "...#.#.", "...##..", "...#..."]


def rgb(value: str) -> tuple[int, int, int]:
    return tuple(int(value[i:i + 2], 16) for i in (0, 2, 4))


def blossom_tree() -> Image.Image:
    tree = np.array(Image.open("assets/objects/village/swing_oak.png").convert("RGBA"))
    red, green, blue = (tree[..., i].astype(int) for i in range(3))
    leaves = (green > red + 8) & (green > blue) & (tree[..., 3] > 0)
    for left, right, top, bottom in SWING:
        tree[top:bottom, left:right][~leaves[top:bottom, left:right]] = 0
    level = np.interp(green, (20, 245), (0, len(PINKS) - 1)).round().astype(int)
    tree[leaves, :3] = np.array([rgb(c) for c in PINKS])[level[leaves]]
    leaf = np.array(Image.open(FATHER_MARK).convert("RGBA"))
    marks = [(leaf[..., 3] > 0) & (leaf[..., :3].sum(2) < 260), np.array([[dot == "#" for dot in row] for row in FLOWER])]
    for mark, (x, y) in zip(marks, (MARK_AT, (MARK_AT[0] + 11, MARK_AT[1] + 4))):
        for dy, color in ((1, CUT_LIGHT), (0, CARVED)):
            for row, column in zip(*np.nonzero(mark)):
                tree[y + row + dy, x + column, :3] = color
    return Image.fromarray(tree)


def fallen_petals(size=(176, 88), count=170) -> Image.Image:
    rng = np.random.default_rng(14)
    image = Image.new("RGBA", size)
    for _ in range(count):
        angle, far = rng.uniform(0, 2 * np.pi), rng.uniform(0.15, 1) ** 0.7
        x = int(size[0] / 2 + np.cos(angle) * far * (size[0] / 2 - 4))
        y = int(size[1] / 2 + np.sin(angle) * far * (size[1] / 2 - 3))
        color = rgb(PETALS[rng.integers(len(PETALS))]) + (255,)
        for dx, dy in ((0, 0), (1, 0)) if rng.random() < 0.6 else ((0, 0), (1, 0), (1, 1)):
            image.putpixel((x + dx, y + dy), color)
    return image


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    blossom_tree().save(OUTPUT / "blossom_oak.png")
    fallen_petals().save(OUTPUT / "fallen_petals.png")
    petal = Image.new("RGBA", (3, 2))
    for at in ((0, 0), (1, 0), (1, 1), (2, 1)):
        petal.putpixel(at, rgb("f5a9bb") + (255,))
    petal.save(OUTPUT / "petal.png")


if __name__ == "__main__":
    main()
