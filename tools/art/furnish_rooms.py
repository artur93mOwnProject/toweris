"""Składa wnętrza domów w wioskach do assets/rooms/<pokój>/ (ten sam układ co extract_room.py: room.png, pieces/, pieces.json).

CUT: pokój z PixelLab bez wyciętych mebli; mebel = to, czym obraz różni się od pustego pokoju (empty.png) w podanym prostokącie.
COMPOSED: pusty pokój z innego layers.json + meble z naszych pokoi ustawione od nowa (bez kredytów), razem z cieniami.

Użycie: python3 tools/art/furnish_rooms.py
"""

import base64
import colorsys
import io
import json
import os

from PIL import Image, ImageChops, ImageDraw, ImageFilter

RAW = "art/pixellab/rooms/"
OUT = "assets/rooms/"
DIFFERENCE = 26  # mniejsza różnica barwy to cień albo szum, nie mebel
SHADOW_REACH = 10

# mebel: x0, y0, x1, y1 na obrazie
CUT = {
    "windmill": {"flour_sacks": (48, 38, 98, 82), "gear_wheel": (100, 14, 158, 72), "millstone": (18, 96, 100, 164),
                 "worktable": (14, 172, 68, 212), "drawers": (208, 98, 242, 178)},
    "lodge": {"bed": (16, 48, 70, 142), "fireplace": (136, 6, 200, 94), "firewood": (202, 52, 242, 92),
              "workbench": (204, 130, 242, 198), "chopping_block": (204, 198, 242, 242)},
    "jeweller": {"firewood": (34, 54, 66, 84), "stove": (64, 14, 98, 86), "stove_tools": (97, 44, 126, 80), "workbench": (14, 88, 58, 184),
                 "stool": (58, 104, 88, 156), "cabinet": (160, 16, 208, 86), "amber_box": (182, 202, 215, 242), "sack": (215, 200, 242, 242)},
    "bunkhouse": {"stove": (72, 10, 108, 84), "toma_bed": (168, 42, 238, 92), "patched_bed": (200, 92, 242, 170), "grey_bed": (14, 88, 56, 168),
                  "table": (116, 98, 162, 178), "tool_rack": (16, 188, 88, 242), "lantern": (222, 168, 240, 194)},
}
# (pokój z meblem, nazwa w layers.json, nazwa u nas, x, y lewego górnego rogu)
COMPOSED = {
    "family_house": {"base": "cottage", "floor_hue": 0.36, "pieces": [
        ("hero_room", "bed", "bed", 18, 41), ("house_ground", "wooden dish cupboard", "cupboard", 199, 22),
        ("house_ground", "wooden dining table", "dining_table", 154, 112), ("house_ground", "wooden stool (left)", "stool_left", 134, 131),
        ("house_ground", "wooden stool (below table)", "stool_below", 178, 156), ("house_ground", "wooden barrel", "barrel", 18, 140),
        ("hero_room", "potted plant", "plant", 18, 184)]},
    "scholar_house": {"base": "shop", "pieces": [
        ("hero_room", "bookshelf", "bookshelf_left", 18, 36), ("hero_room", "bookshelf", "bookshelf_roots", 50, 36),
        ("hero_room", "bookshelf", "bookshelf_blooms", 108, 36), ("hero_room", "bed", "bed", 180, 41),
        ("hero_room", "round table with books", "round_table", 109, 122), ("hero_room", "stool", "stool", 92, 146),
        ("hero_room", "potted plant", "plant", 18, 184)]},
    "grandma_house": {"base": "herbalist", "pieces": [
        ("herbalist", "shelf with jugs and jars", "jar_shelf", None, None), ("herbalist", "herb drying rack", "herb_rack", None, None),
        ("herbalist", "left wooden barrel", "barrel_left", None, None), ("herbalist", "right wooden barrel with paddles", "barrel_right", None, None),
        ("hero_room", "bed", "bed", 180, 41), ("inn", "small round table with candle", "candle_table", 144, 140),
        ("inn", "wooden stool by small table", "stool", 180, 156), ("herbalist", "pile of burlap sacks", "sacks", None, None)]},
}


def _decode(url):
    return Image.open(io.BytesIO(base64.b64decode(url.split(",", 1)[1])))


def _layers(room):
    return json.load(open(f"{RAW}{room}/layers.json"))


def _save(room, picture, pieces):
    os.makedirs(f"{OUT}{room}/pieces", exist_ok=True)
    picture.save(f"{OUT}{room}/room.png")
    listed = []
    for name, x, y, image in pieces:
        image.save(f"{OUT}{room}/pieces/{name}.png")
        listed.append({"name": name, "x": x, "y": y, "foot": y + image.height - 1})
    json.dump(listed, open(f"{OUT}{room}/pieces.json", "w"), indent=1)


def _largest_part(mask):
    """Najwięsza spójna plama maski (bez okruchów sąsiednich mebli)."""
    width, height = mask.size
    px, left, best = mask.load(), {(x, y) for x in range(width) for y in range(height) if mask.getpixel((x, y))}, set()
    while left:
        part, queue = set(), [left.pop()]
        while queue:
            x, y = queue.pop()
            part.add((x, y))
            for near in ((x + dx, y + dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1)):
                if near in left:
                    left.remove(near)
                    queue.append(near)
        best = max(best, part, key=len)
    out = Image.new("L", mask.size)
    for spot in best:
        out.putpixel(spot, 255)
    return out


def _fill_holes(mask):
    """Blat w kolorze podłogi nie różni się od niej, więc wszystko otoczone meblem też jest meblem."""
    around = Image.new("L", (mask.width + 2, mask.height + 2))
    around.paste(mask, (1, 1))
    ImageDraw.floodfill(around, (0, 0), 128)
    return around.crop((1, 1, mask.width + 1, mask.height + 1)).point(lambda v: 0 if v == 128 else 255)


def cut(room, spots):
    full, empty = (Image.open(f"{RAW}{room}/{n}.png").convert("RGBA") for n in ("room", "empty"))
    pieces = []
    for name, box in spots.items():
        a, b = full.crop(box), empty.crop(box)
        bands = ImageChops.difference(a.convert("RGB"), b.convert("RGB")).split()
        strongest = ImageChops.lighter(ImageChops.lighter(bands[0], bands[1]), bands[2])
        mask = strongest.point(lambda v: 255 if v > DIFFERENCE else 0)
        mask = mask.filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))  # zamyka dziury w meblu
        mask = _fill_holes(_largest_part(mask))
        a.putalpha(mask)
        inner = mask.getbbox()
        pieces.append((name, box[0] + inner[0], box[1] + inner[1], a.crop(inner)))
    _save(room, full, pieces)


def _dye(picture, hue):
    """Czerwone pola podłogi w innym odcieniu (ten sam rysunek, inny dom)."""
    px = picture.load()
    for y in range(48, picture.height):
        for x in range(picture.width):
            r, g, b, a = px[x, y]
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if s > 0.55 and (h < 0.04 or h > 0.96):
                px[x, y] = tuple(round(c * 255) for c in colorsys.hsv_to_rgb(hue, s * 0.45, v * 0.85)) + (a,)


def compose(room, plan):
    picture = _decode(_layers(plan["base"])["lit"]).convert("RGBA")
    if "floor_hue" in plan:
        _dye(picture, plan["floor_hue"])
    pieces = []
    for source, layer, name, x, y in plan["pieces"]:
        sprite = next(s for s in _layers(source)["sprites"] if s["name"] == layer)
        image = _decode(sprite["img"]).convert("RGBA")
        inner = image.getbbox()
        old = (sprite["x"] + inner[0], sprite["y"] + inner[1])
        x, y = (old if x is None else (x, y))
        if sprite["shadow"]:
            shade = _decode(sprite["shadow"]["f"]).convert("L")
            dark = Image.new("RGBA", shade.size, (0, 0, 0, 255))
            dark.putalpha(shade.point(lambda v: 255 - v if v > 0 else 0))  # 0 = brak cienia
            layer_image = Image.new("RGBA", picture.size)
            reach = (x - SHADOW_REACH, y - SHADOW_REACH, x + inner[2] - inner[0] + SHADOW_REACH, y + inner[3] - inner[1] + SHADOW_REACH)
            layer_image.paste(dark, (sprite["shadow"]["x"] + x - old[0], sprite["shadow"]["y"] + y - old[1]))
            near = Image.new("RGBA", picture.size)  # bez cieni sąsiednich rzeczy z dawnego pokoju
            near.paste(layer_image.crop(reach), reach[:2])
            layer_image = near
            alpha = picture.getchannel("A")
            picture.alpha_composite(layer_image)
            picture.putalpha(alpha)
        pieces.append((name, x, y, image.crop(inner)))
    for _, x, y, image in sorted(pieces, key=lambda p: p[2] + p[3].height):
        picture.alpha_composite(image, (x, y))
    _save(room, picture, pieces)


if __name__ == "__main__":
    for room, spots in CUT.items():
        cut(room, spots)
    for room, plan in COMPOSED.items():
        compose(room, plan)
