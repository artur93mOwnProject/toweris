"""Rozpakowuje pokój z PixelLab (create_room + cut_out_room_furniture) do grafik gry.

Z pliku layers.json (link `layers:` z get_room) zapisuje:
- room.png: cały namalowany pokój (tło mapy: podłoga, ściany, meble i ich cienie),
- pieces/<nazwa>.png: każdy mebel osobno, w tych samych pikselach co na room.png,
- pieces.json: [{"name", "x", "y", "foot"}] – lewy górny róg mebla i jego najniższy rząd (w pikselach pokoju).
Meble rysujemy w grze nad tłem i sortujemy wg Y, więc bohater chowa się za nimi.

Użycie:
    python3 tools/art/extract_room.py <layers.json> <wyjście_katalog> [--room <poprawiony.png>] [--drop <mebel>,...]
--room: tło z poprawionego obrazu (np. po inpaincie schodów) zamiast pokoju z layers.json;
--drop: meble, których już nie ma na poprawionym obrazie (zamalowane).
Np.:
    python3 tools/art/extract_room.py art/pixellab/rooms/hero_room/layers.json assets/rooms/hero_room \
        --room art/pixellab/rooms/hero_room/room_stairs_fix.png --drop cabinet_with_cloth
"""

import base64
import io
import json
import os
import re
import sys

from PIL import Image


def _image(data_url: str) -> Image.Image:
    return Image.open(io.BytesIO(base64.b64decode(data_url.split(",", 1)[1]))).convert("RGBA")


def _matches(room: Image.Image, piece: Image.Image, x: int, y: int) -> bool:
    """Czy nieprzezroczyste piksele mebla są takie same jak na tle (mebel wycięty z tego obrazu)."""
    r, p = room.load(), piece.load()
    for py in range(piece.height):
        for px in range(piece.width):
            if p[px, py][3] == 255 and r[x + px, y + py][:3] != p[px, py][:3]:
                return False
    return True


def _slug(name: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_")


def main() -> None:
    args = sys.argv[1:]
    options = {}
    while len(args) > 2 and args[-2] in ("--room", "--drop"):
        options[args[-2]] = args[-1]
        args = args[:-2]
    if len(args) != 2:
        print(__doc__)
        sys.exit(1)
    layers_path, out_dir = args
    dropped = set(options.get("--drop", "").split(",")) - {""}
    layers = json.load(open(layers_path))
    os.makedirs(os.path.join(out_dir, "pieces"), exist_ok=True)
    room = Image.open(options["--room"]).convert("RGBA") if "--room" in options else _image(layers["room"])
    room.save(os.path.join(out_dir, "room.png"))
    pieces = []
    for sprite in layers["sprites"]:
        img = _image(sprite["img"])
        box = img.getbbox()  # przycinamy przezroczysty margines
        name = _slug(sprite["name"])
        if name in dropped:
            continue
        if not _matches(room, img, sprite["x"], sprite["y"]):
            sys.exit(f"Mebel {name} nie pasuje do tła (zamalowany?): dodaj go do --drop")
        img.crop(box).save(os.path.join(out_dir, "pieces", name + ".png"))
        pieces.append({"name": name, "x": sprite["x"] + box[0], "y": sprite["y"] + box[1], "foot": sprite["foot"]})
    with open(os.path.join(out_dir, "pieces.json"), "w") as f:
        json.dump(pieces, f, indent=1)
    print("OK", out_dir, [p["name"] for p in pieces])


if __name__ == "__main__":
    main()
