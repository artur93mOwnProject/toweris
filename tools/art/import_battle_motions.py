"""Ruchy walki z PixelLab do gry: czyści klatki i dopisuje animacje do zasobów SpriteFrames.

Użycie (z katalogu projektu): python3 tools/art/import_battle_motions.py
Surowe klatki: art/pixellab/battle_motions/<potwór>/<ruch>/<i>.png (klatka 0 = postawa, pomijamy ją)
i art/pixellab/battle_motions/hero/<ruch>/<kierunek>_<i>.png.
Czyszczenie: znikają białe błyski i iskry dorysowane przez generator (efekty ciosu rysuje gra).
"""
import re
from pathlib import Path

from PIL import Image

from pixel_clean import clean

RAW = Path("art/pixellab/battle_motions")
SPRITES = Path("assets/sprites")
FPS = {"hurt": 14.0, "defeat": 12.0, "attack": 14.0, "cast": 12.0, "guard": 18.0, "victory": 10.0}
HERO_SIZE = 64  # zapas na wykrok; środek płótna jak w klatkach 48 px


def animation(name: str, uids: list[str], motion: str) -> str:
    frames = ", ".join('{\n"duration": 1.0,\n"texture": ExtResource("%s")\n}' % u for u in uids)
    return '{\n"frames": [%s],\n"loop": false,\n"name": &"%s",\n"speed": %s\n}' % (frames, name, FPS[motion])


def texture(path: Path, uid: str) -> str:
    return f'[ext_resource type="Texture2D" path="res://{path}" id="{uid}"]\n'


def import_monster(raw: Path) -> None:
    name = raw.name
    folder = SPRITES / (name if name in ("slime", "king_slime") else f"monster_{name}")
    resource = Path(f"data/sprites/{name}_frames.tres")
    text = resource.read_text()
    for motion in ("hurt", "defeat"):
        files = sorted((raw / motion).glob("*.png"), key=lambda p: int(p.stem))[1:]
        (folder / motion).mkdir(exist_ok=True)
        uids, links = [], ""
        for i, file in enumerate(files):
            target = folder / motion / f"{i}.png"
            clean(Image.open(file)).save(target)
            uids.append(f"{motion}{i}")
            links += texture(target, uids[-1])
        if f'&"{motion}"' in text:
            continue  # zasób już zna ten ruch, odświeżamy tylko grafikę
        text = text.replace("\n[resource]\n", links + "\n[resource]\n", 1).rstrip()
        assert text.endswith("}]"), resource
        text = text[:-1] + ", " + animation(motion, uids, motion) + "]\n"
    resource.write_text(text)


def import_hero(raw: Path) -> None:
    folder = SPRITES / "hero" / "battle"
    links, animations = "", []
    for motion in sorted(p.name for p in raw.iterdir() if p.is_dir()):
        (folder / motion).mkdir(parents=True, exist_ok=True)
        directions = sorted({re.sub(r"_\d+$", "", p.stem) for p in (raw / motion).glob("*.png")})
        for direction in directions:
            uids = []
            for file in sorted((raw / motion).glob(f"{direction}_*.png"), key=lambda p: int(p.stem.split("_")[1])):
                image = clean(Image.open(file))
                assert image.size == (HERO_SIZE, HERO_SIZE), file
                target = folder / motion / file.name
                image.save(target)
                uids.append(f"{motion}_{file.stem}")
                links += texture(target, uids[-1])
            animations.append(animation(f"{motion}_{direction}", uids, motion))
    Path("data/sprites/hero_battle_frames.tres").write_text(
        '[gd_resource type="SpriteFrames" format=3]\n\n' + links + "\n[resource]\nanimations = [" + ", ".join(animations) + "]\n")


for source in sorted(p for p in RAW.iterdir() if p.is_dir()):
    import_hero(source) if source.name == "hero" else import_monster(source)
print("Gotowe")
