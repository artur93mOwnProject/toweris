"""Ciosy bohatera z bronią w ręku (PixelLab) do gry: jeden zasób SpriteFrames na broń, podpięty w Item.battle_frames.

Użycie (z katalogu projektu): python3 tools/art/import_weapon_motions.py axe
Surowe: art/pixellab/hero_<broń>/{attack,heavy}/<kierunek>/<i>.png oraz start/<kierunek>.png (postawa z bronią, 64 px).
held/<ruch>/<kierunek>/<i>.png to zwykłe ruchy bohatera z dorysowaną bronią (już wyrównane).
Płótno klatek ciosów bywa różne, więc cały ruch wyrównujemy do postawy po butach z pierwszej klatki.
"""
import sys
from pathlib import Path

from PIL import Image

from pixel_clean import clean

SIZE = 64
FPS = {"attack": 14.0, "heavy": 11.0, "idle": 5.0, "run": 10.0, "hurt": 14.0, "guard": 18.0, "cast": 12.0, "defeat": 12.0, "victory": 10.0}
BOOTS = 4  # tyle dolnych rzędów postaci to buty
## Kolejność klatek: zamach skrócony tak, żeby ostrze spadało w czwartej klatce (Motion.REACH).
ORDER = {
    ("attack", "east"): [0, 1, 2, 3, 4, 5, 6, 7],
    ("attack", "west"): [0, 2, 4, 5, 5, 6, 7],
    ("attack", "north"): [0, 1, 2, 4, 5, 6, 7],
    ("heavy", "east"): [0, 1, 3, 5, 6, 7, 7],
    ("heavy", "west"): [0, 1, 3, 6, 7, 7, 7],
    ("heavy", "north"): [0, 1, 3, 4, 5, 6, 7],
}


def boots(image: Image.Image) -> tuple[int, int]:
    """Środek butów i dolny rząd postaci."""
    bottom = image.getbbox()[3]
    xs = [x for x in range(image.width) for y in range(bottom - BOOTS, bottom) if image.getpixel((x, y))[3]]
    return (min(xs) + max(xs)) // 2, bottom


weapon = sys.argv[1]
raw = Path(f"art/pixellab/hero_{weapon}")
folder = Path(f"assets/sprites/hero/battle/{weapon}")
folder.mkdir(parents=True, exist_ok=True)
links, animations = "", []


def add(motion: str, direction: str, order: list[int], images: dict[int, Image.Image]) -> None:
    """Zapisuje klatki ruchu i dopisuje go do zasobu."""
    global links
    for i, image in images.items():
        path = folder / f"{motion}_{direction}_{i}.png"
        image.save(path)
        links += f'[ext_resource type="Texture2D" path="res://{path}" id="{path.stem}"]\n'
    cells = ", ".join('{\n"duration": 1.0,\n"texture": ExtResource("%s_%s_%d")\n}' % (motion, direction, i) for i in order)
    animations.append('{\n"frames": [%s],\n"loop": false,\n"name": &"%s_%s",\n"speed": %s\n}' % (cells, motion, direction, FPS[motion]))


for (motion, direction), order in ORDER.items():
    frames = [clean(Image.open(raw / motion / direction / f"{i}.png")) for i in range(8)]
    goal, start = boots(clean(Image.open(raw / "start" / f"{direction}.png"))), boots(frames[0])
    images = {}
    for i in sorted(set(order)):
        images[i] = Image.new("RGBA", (SIZE, SIZE))
        images[i].paste(frames[i], (goal[0] - start[0], goal[1] - start[1]))
    add(motion, direction, order, images)
for source in sorted((raw / "held").glob("*/*")):
    count = len(list(source.glob("*.png")))
    add(source.parent.name, source.name, list(range(count)), {i: clean(Image.open(source / f"{i}.png")) for i in range(count)})
Path(f"data/sprites/hero_{weapon}_frames.tres").write_text(
    '[gd_resource type="SpriteFrames" format=3]\n\n' + links + "\n[resource]\nanimations = [" + ", ".join(animations) + "]\n")
print("Gotowe:", weapon)
