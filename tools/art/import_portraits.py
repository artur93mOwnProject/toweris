"""Portrety z PixelLab do gry: popiersie dosunięte do dołu ramki 64×64, bez białego paska pod nim.

Użycie (z katalogu projektu): python3 tools/art/import_portraits.py woman man ...
Surowe: art/pixellab/portraits/<nazwa>.png → assets/ui/portraits/<nazwa>.png
"""
import sys

from PIL import Image

SIZE = 64
WHITE = 215
PUPIL = (55, 33, 28, 255)
PUPILS = {"man": [(24, 29), (25, 29), (38, 29), (39, 29)]}  # źrenice, których generator nie narysował


def is_blank(image: Image.Image, y: int) -> bool:
    """Rząd pusty albo cały biały (resztka tła)."""
    row = [image.getpixel((x, y)) for x in range(image.width)]
    return all(p[3] == 0 or min(p[:3]) > WHITE for p in row)


for name in sys.argv[1:]:
    image = Image.open(f"art/pixellab/portraits/{name}.png").convert("RGBA")
    for spot in PUPILS.get(name, []):
        image.putpixel(spot, PUPIL)
    bottom = SIZE
    while is_blank(image, bottom - 1):
        bottom -= 1
    out = Image.new("RGBA", (SIZE, SIZE))
    out.paste(image.crop((0, 0, SIZE, bottom)), (0, SIZE - bottom))
    out.save(f"assets/ui/portraits/{name}.png")
    print(name, SIZE - bottom)
