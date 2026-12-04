"""Przemalowuje grafiki pixel art na wspólną paletę gry (najbliższy kolor w przestrzeni Lab).

Użycie:
    python3 tools/art/remap_to_palette.py <paleta.hex> <wyjście_katalog> <plik.png> [<plik.png> ...]

Paleta: plik z kolorami hex (jeden na linię, bez #), np. art/concepts/style/palette_48.hex.
Przezroczystość zostaje bez zmian; pliki wynikowe mają te same nazwy w katalogu wyjściowym.
"""

import os
import sys

from PIL import Image


def _srgb_to_linear(c: float) -> float:
    c /= 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def to_lab(rgb: tuple[int, int, int]) -> tuple[float, float, float]:
    r, g, b = (_srgb_to_linear(v) for v in rgb)
    x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
    y = 0.2126 * r + 0.7152 * g + 0.0722 * b
    z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883

    def f(t: float) -> float:
        return t ** (1 / 3) if t > 0.008856 else 7.787 * t + 16 / 116

    fx, fy, fz = f(x), f(y), f(z)
    return 116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)


def load_palette(path: str) -> list[tuple[int, int, int]]:
    with open(path) as handle:
        lines = [line.strip().lstrip("#") for line in handle if line.strip()]
    return [tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for h in lines]


def remap(image: Image.Image, palette: list[tuple[int, int, int]]) -> Image.Image:
    labs = [to_lab(c) for c in palette]
    cache: dict[tuple[int, int, int], tuple[int, int, int]] = {}
    out = image.convert("RGBA")
    pixels = out.load()
    for y in range(out.height):
        for x in range(out.width):
            r, g, b, a = pixels[x, y]
            if a == 0:
                continue
            key = (r, g, b)
            if key not in cache:
                lab = to_lab(key)
                best = min(range(len(palette)), key=lambda i: sum((p - q) ** 2 for p, q in zip(lab, labs[i])))
                cache[key] = palette[best]
            pixels[x, y] = (*cache[key], a)
    return out


def main() -> None:
    if len(sys.argv) < 4:
        print(__doc__)
        sys.exit(1)
    palette = load_palette(sys.argv[1])
    out_dir = sys.argv[2]
    os.makedirs(out_dir, exist_ok=True)
    for path in sys.argv[3:]:
        result = remap(Image.open(path), palette)
        result.save(os.path.join(out_dir, os.path.basename(path)))
        print("OK", path)


if __name__ == "__main__":
    main()
