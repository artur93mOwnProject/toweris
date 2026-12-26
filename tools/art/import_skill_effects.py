"""Efekty umiejętności z PixelLab VFX Creator („game pack”) do gry: paski klatek i zasoby BattleClip.

Użycie (z katalogu projektu): python3 tools/art/import_skill_effects.py
Surowe: art/pixellab/skill_effects/<efekt>/{manifest.json, front.png, behind.png}, sadzonka: art/pixellab/sapling_ally/.
Każdy efekt to pasek „przed postacią” i „za postacią” na wspólnym płótnie, z punktem zaczepienia (stopy albo środek pocisku).
"""
import json
from pathlib import Path

from PIL import Image

RAW = Path("art/pixellab/skill_effects")
OUT = Path("assets/effects/skills")
DATA = Path("data/effects")
LOOPS = {"flame_shield": 2, "guard_stance": 1, "weaken": 1, "smoulder": 1}  # ile razy zagrać pętlę
ANCHOR = {"cleave": (38, 79)}  # cięcie ląduje w celu, a nie obok bijącego
SKIP = {"cleave": 2, "twin_cut": 2}  # tyle klatek wstępu mniej: rozbłysk równo z ostrzem
WAVE_FRAMES = range(5, 9)  # lecący sierp bez rozbłysku na starcie


def cut(folder: Path, manifest: dict, layer: str) -> list[Image.Image] | None:
    """Klatki warstwy na pełnym płótnie efektu (puste tam, gdzie warstwa nie gra)."""
    clip = next((c for c in manifest["clips"] if c["name"] == layer), None)
    if clip is None:
        return None
    w, h, sheet = clip["frame"]["w"], clip["frame"]["h"], clip["sheets"][0]
    source = Image.open(folder / sheet["file"]).convert("RGBA")
    at = (manifest["anchor"]["x"] + clip["offset"]["x"], manifest["anchor"]["y"] + clip["offset"]["y"])
    frames = [Image.new("RGBA", (manifest["canvas"]["w"], manifest["canvas"]["h"])) for _ in range(manifest["frames"])]
    for i in range(clip["frames"]):
        x, y = i % sheet["columns"] * w, i // sheet["columns"] * h
        frames[clip["start_frame"] + i].paste(source.crop((x, y, x + w, y + h)), at)
    return frames


def save(name: str, layers: dict, fps: float, anchor: tuple, loops: int, grounded: bool) -> None:
    lines = ['[gd_resource type="Resource" script_class="BattleClip" format=3]\n',
             '[ext_resource type="Script" path="res://scripts/battle/battle_clip.gd" id="1_clip"]']
    fields, count = [], 0
    for layer, frames in layers.items():
        if not frames:
            continue
        count = len(frames)
        strip = Image.new("RGBA", (frames[0].width * count, frames[0].height))
        for i, frame in enumerate(frames):
            strip.paste(frame, (i * frame.width, 0))
        path = OUT / f"{name}_{layer}.png"
        strip.save(path)
        lines.append(f'[ext_resource type="Texture2D" path="res://{path}" id="{layer}"]')
        fields.append(f'{layer} = ExtResource("{layer}")')
    lines += ["\n[resource]", 'script = ExtResource("1_clip")', *fields, f"frames = {count}", f"fps = {float(fps)}",
              f"anchor = Vector2i({anchor[0]}, {anchor[1]})", f"loops = {loops}", f"grounded = {str(grounded).lower()}", ""]
    (DATA / f"{name}.tres").write_text("\n".join(lines))
    print(name, count)


def wave(frames: list[Image.Image]) -> list[Image.Image]:
    """Sierp stoi w miejscu (leci cały pocisk): klatki wyrównane do prawej krawędzi."""
    out = []
    for i in WAVE_FRAMES:
        right = frames[i].getbbox()[2]
        out.append(frames[i].crop((right - 64, 0, right, frames[i].height)))
    return out


OUT.mkdir(parents=True, exist_ok=True)
DATA.mkdir(parents=True, exist_ok=True)
for folder in sorted(p for p in RAW.iterdir() if p.is_dir()):
    name, manifest = folder.name, json.loads((folder / "manifest.json").read_text())
    layers = {layer: cut(folder, manifest, layer) for layer in ("front", "behind")}
    anchor = ANCHOR.get(name, (manifest["anchor"]["x"], manifest["anchor"]["y"]))
    if name == "ember_wave":
        layers = {"front": wave(layers["front"])}
        anchor = (52, manifest["canvas"]["h"] // 2)
    layers = {k: v[SKIP.get(name, 0):] for k, v in layers.items() if v}
    save(name, layers, manifest["fps"], anchor, LOOPS.get(name, 1), manifest["anchor"]["kind"] == "feet")

poses = [Image.open(f"art/pixellab/sapling_ally/{i}.png").convert("RGBA") for i in range(9)]
ground = max(p.getbbox()[3] for p in poses)
growing = []
for part in (0.25, 0.5, 0.75):  # wyrasta spod ziemi
    frame = Image.new("RGBA", poses[0].size)
    shown = poses[0].crop((0, 0, 32, round(ground * part)))
    frame.paste(shown, (0, ground - shown.height))
    growing.append(frame)
save("sapling", {"front": growing + poses + growing[::-1]}, 12.0, (16, ground), 1, True)
