"""Rozpakowuje pokój z PixelLab (create_room + cut_out_room_furniture) do grafik gry.

Z pliku layers.json (link `layers:` z get_room) zapisuje:
- room.png: cały namalowany pokój (tło mapy: podłoga, ściany, meble i ich cienie),
- pieces/<nazwa>.png: każdy mebel osobno, w tych samych pikselach co na room.png,
- pieces.json: [{"name", "x", "y", "foot"}] – lewy górny róg mebla i jego najniższy rząd (w pikselach pokoju).
Meble rysujemy w grze nad tłem i sortujemy wg Y, więc bohater chowa się za nimi.

Użycie:
    python3 tools/art/extract_room.py <layers.json> <wyjście_katalog>
Np.:
    python3 tools/art/extract_room.py art/pixellab/rooms/hero_room/layers.json assets/rooms/hero_room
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


def _slug(name: str) -> str:
    return re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_")


def main() -> None:
    if len(sys.argv) != 3:
        print(__doc__)
        sys.exit(1)
    layers_path, out_dir = sys.argv[1], sys.argv[2]
    layers = json.load(open(layers_path))
    os.makedirs(os.path.join(out_dir, "pieces"), exist_ok=True)
    _image(layers["room"]).save(os.path.join(out_dir, "room.png"))
    pieces = []
    for sprite in layers["sprites"]:
        img = _image(sprite["img"])
        box = img.getbbox()  # przycinamy przezroczysty margines
        name = _slug(sprite["name"])
        img.crop(box).save(os.path.join(out_dir, "pieces", name + ".png"))
        pieces.append({"name": name, "x": sprite["x"] + box[0], "y": sprite["y"] + box[1], "foot": sprite["foot"]})
    with open(os.path.join(out_dir, "pieces.json"), "w") as f:
        json.dump(pieces, f, indent=1)
    print("OK", out_dir, [p["name"] for p in pieces])


if __name__ == "__main__":
    main()
