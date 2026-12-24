"""Mieszkańcy z PixelLab do gry: z rozpakowanego ZIP-a postaci robi klatki 48 px i zasób SpriteFrames.

Użycie: python3 tools/art/import_townsfolk.py <katalog z ZIP-a> <nazwa> [rozmiar]
Zapisuje assets/sprites/npc_<nazwa>/{kierunek}.png, .../walk/{kierunek}_{i}.png
i data/sprites/npc_<nazwa>_frames.tres (animacje idle_* i walk_* jak u bohatera; bez chodu: walk_* = postawa).
"""
import sys
from pathlib import Path
from PIL import Image

DIRECTIONS = ["south", "east", "north", "west"]
FPS = 8.0


def fit(image: Image.Image, size: int) -> Image.Image:
    """Wspólny środek płótna; klatki chodu PixelLab mają zapas po bokach."""
    out = Image.new("RGBA", (size, size))
    out.paste(image, ((size - image.width) // 2, (size - image.height) // 2))
    return out


def main() -> None:
    raw, name = Path(sys.argv[1]), sys.argv[2]
    size = int(sys.argv[3]) if len(sys.argv) > 3 else 48
    sprites = Path("assets/sprites") / f"npc_{name}"
    (sprites / "walk").mkdir(parents=True, exist_ok=True)
    resources, animations = [], []

    def add(key: str, files: list[str]) -> None:
        frames = []
        for path in files:
            uid = Path(path).stem if "/walk/" not in path else "walk_" + Path(path).stem
            if uid not in [r[0] for r in resources]:
                resources.append((uid, path))
            frames.append('{"duration": 1.0, "texture": ExtResource("%s")}' % uid)
        animations.append('{"frames": [%s], "loop": true, "name": &"%s", "speed": %s}' % (", ".join(frames), key, FPS))

    for d in DIRECTIONS:
        still = next(raw.glob(f"*/rotations/{d}.png"))
        fit(Image.open(still).convert("RGBA"), size).save(sprites / f"{d}.png")
        idle = f"res://{sprites}/{d}.png"
        add(f"idle_{d}", [idle])
        clips = sorted(raw.glob(f"*/animations/walk*/{d}/frame_*.png"))
        clips = [c for c in clips if "skeleton" not in str(c)]
        for i, clip in enumerate(clips):
            fit(Image.open(clip).convert("RGBA"), size).save(sprites / "walk" / f"{d}_{i}.png")
        add(f"walk_{d}", [f"res://{sprites}/walk/{d}_{i}.png" for i in range(len(clips))] or [idle])
    if not any((sprites / "walk").iterdir()):
        (sprites / "walk").rmdir()

    lines = ['[gd_resource type="SpriteFrames" format=3]', ""]
    lines += [f'[ext_resource type="Texture2D" path="{p}" id="{u}"]' for u, p in resources]
    lines += ["", "[resource]", "animations = [" + ", ".join(animations) + "]", ""]
    Path(f"data/sprites/npc_{name}_frames.tres").write_text("\n".join(lines))
    print(name, len(resources), "klatek")


if __name__ == "__main__":
    main()
