"""Ikona gry: Hanataka z ostatniego kadru intro, w ciemnozielonej obwódce okienek (UiStyle.COLOR_BORDER).

Użycie (z katalogu projektu): python3 tools/art/make_icon.py
"""

from PIL import Image, ImageDraw

SOURCE = "assets/intro/intro_07.jpg"
CROP = (1010, 60, 1690, 740)
SIZE = 512
BORDER = 18
RADIUS = 96
GREEN = (22, 76, 45, 255)

picture = Image.open(SOURCE).convert("RGBA").crop(CROP).resize((SIZE, SIZE), Image.LANCZOS)
mask = Image.new("L", (SIZE * 2, SIZE * 2))
ImageDraw.Draw(mask).rounded_rectangle((0, 0, SIZE * 2 - 1, SIZE * 2 - 1), RADIUS * 2, fill=255)
ImageDraw.Draw(picture).rounded_rectangle((0, 0, SIZE - 1, SIZE - 1), RADIUS, outline=GREEN, width=BORDER)
picture.putalpha(mask.resize((SIZE, SIZE), Image.LANCZOS))
picture.save("assets/ui/icon.png", optimize=True)
