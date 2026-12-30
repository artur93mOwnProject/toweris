"""Grafika tymczasowa stolicy Wakaba (art/TODO.md), zrobiona z plików, które już są w grze:
budynek Gildii (karczma z dodatkowymi skrzydłami, zielonym dachem i liściem), domy z innymi kolorami dachów,
dzwon z drewna Hanataki, sztandar Gildii oraz mieszkańcy i kandydaci w innych kolorach ubrań.

Uruchomienie z katalogu projektu: python3 tools/art/make_wakaba.py
"""
import colorsys
import math
import os

from PIL import Image, ImageDraw

from make_capital import CANDIDATES, recolor

VILLAGE = "assets/objects/village/"
OUT = "assets/objects/wakaba/"
SPRITES = "assets/sprites/wakaba/"
PORTRAITS = "assets/ui/portraits/"
FRAMES = "data/sprites/npc_wakaba_%s_frames.tres"
DIRECTIONS = ("south", "east", "north", "west")
WALK_FRAMES = 8
FPS = 8.0
LEAF = [(38, 82, 44), (74, 140, 52), (132, 190, 72), (190, 226, 120)]
WOOD = [(44, 18, 14), (86, 40, 26), (128, 66, 38), (168, 98, 54), (204, 138, 82), (230, 178, 118)]
GOLD = [(120, 78, 30), (214, 160, 62)]
INK = (30, 14, 18)
# dom: (barwy dachu od, do, najmniejsze nasycenie, najniższy rząd pikseli, nowa barwa, mnożnik nasycenia)
HOUSES = {
    "house_stone": (180, 240, 0.30, 999, 112, 0.75),
    "house_red": (330, 370, 0.40, 95, 172, 0.70),
    "house_miners": (20, 60, 0.45, 78, 100, 0.70),
    "house_jeweller": (150, 200, 0.30, 70, 268, 0.60),
    "house_wood": (150, 200, 0.20, 84, 12, 1.10),
    "shop": (0, 40, 0.45, 72, 205, 0.70),
    "house_ochre": (150, 190, 0.40, 999, 350, 0.90),
}
TUNICS = {"warden": (39, 58, 0.45, 48, 135, 0.6)}  # żółty strój strażniczki jest w barwach pomijanych przez recolor
# postać: (mieszkaniec, przesunięcie barwy ubrania, nasycenie, czy chodzi)
PEOPLE = {
    "straw_hat": ("peddler", 150, 1.2, False),
    "axeman": ("miner_man", 28, 1.0, False),
    "green_dress": ("woman", 250, 0.9, True),
    "porter": ("miner_woman", 95, 1.1, True),
    "vendor": ("baker", 130, 0.8, False),
    "elder": ("grandmother", 210, 1.2, False),
    "kid": ("child", 160, 1.1, True),
    "girl": ("girl", 220, 0.9, True),
    "clerk": ("shopkeeper", 190, 1.2, False),
    "merchant": ("shopkeeper", 95, 1.3, False),
    "sash": ("woman", 80, 1.0, False),
    "moss_hood": ("hunter", 330, 1.1, False),
    "reader": ("shopkeeper", 330, 1.2, False),
    "gardener": ("peddler", 60, 1.2, False),
    "neighbour": ("grandmother", 300, 1.0, False),
    "seamstress": ("woman", 330, 1.0, False),
    "cook": ("baker", 60, 0.9, False),
    "mason": ("miner_man", 230, 0.8, False),
    "fan_apron": ("baker", 215, 0.9, False),
    "fan_shawl": ("grandmother", 80, 1.1, False),
    "fan_boy": ("child", 60, 1.1, False),
    "fan_braids": ("girl", 120, 0.9, False),
    "fan_farmer": ("peddler", 260, 1.2, False),
    "fan_dress": ("woman", 160, 1.0, False),
    "fan_smith": ("miner_man", 300, 0.7, False),
    "fan_scribe": ("shopkeeper", 280, 1.2, False),
    "fan_maid": ("woman", 200, 1.1, False),
    "fan_grandpa": ("shopkeeper", 40, 1.2, False),
    "fan_tiny": ("child", 250, 0.9, False),
    "fan_aunt": ("grandmother", 150, 1.2, False),
    "warden": ("guard", 0, 1.0, False),
}

# kandydaci z make_capital.py, którzy w Wakabie coś mówią: (nazwa postaci w Wakabie, nazwa kandydata)
CAPITAL_CANDIDATES = {"lutist": "blue_bard", "nervous": "teal_boy", "red_hood": "red_hood"}


def _hue_swap(image, low, high, saturation, bottom, hue, strength):
    px = image.load()
    for y in range(min(image.height, bottom)):
        for x in range(image.width):
            r, g, b, a = px[x, y]
            h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
            if a and s >= saturation and (low <= h * 360 <= high or low <= h * 360 + 360 <= high):
                rgb = colorsys.hls_to_rgb(hue / 360, l, min(s * strength, 1))
                px[x, y] = tuple(round(c * 255) for c in rgb) + (a,)
    return image


def _leaf(draw, x, y, size):
    """Liść z ogonkiem, obrócony w prawo do góry; światło z lewej góry."""
    for dy in range(-size, size + 1):
        for dx in range(-size, size + 1):
            along, across = (dx - dy) / 1.414, (dx + dy) / 1.414
            if abs(along) > size or abs(across) > (size * 0.52) * (1 - (along / size) ** 2) ** 0.8:
                continue
            tone = 0 if abs(across) < 0.6 else (3 if across < -size * 0.22 else 2 if across < 0 else 1)
            draw.point((x + dx, y + dy), LEAF[tone])
    for i in range(3):
        draw.point((x - size * 7 // 10 - i, y + size * 7 // 10 + i), LEAF[0])


def _green_roof(tavern):
    """Dachy karczmy na zielono; belki pod szczytem i komin zostają."""
    px = tavern.load()
    for y in range(94):
        for x in range(tavern.width):
            r, g, b, a = px[x, y]
            gable = y > 42 and abs(x - 96) < (y - 42) * 0.86
            chimney = 127 <= x <= 144 and y < 62
            if a and not gable and not chimney and r > g:
                light = (r * 0.5 + g * 0.3 + b * 0.2) / 255
                px[x, y] = tuple(round(c * 255) for c in colorsys.hls_to_rgb(0.40 - light * 0.10, light * 0.88, 0.40)) + (a,)


def guild_hall():
    tavern = Image.open(VILLAGE + "tavern.png").convert("RGBA")
    _green_roof(tavern)
    wing = tavern.crop((10, 0, 58, 160))
    hall = Image.new("RGBA", (256, 160))
    hall.alpha_composite(wing, (16, 0))
    hall.alpha_composite(wing.transpose(Image.Transpose.FLIP_LEFT_RIGHT), (181, 0))
    hall.alpha_composite(tavern, (48, 0))
    draw = ImageDraw.Draw(hall)
    draw.ellipse((132, 57, 156, 81), INK)
    draw.ellipse((133, 58, 155, 80), GOLD[1])
    draw.ellipse((135, 60, 153, 78), (44, 52, 74))
    _leaf(draw, 144, 69, 8)
    hall.save(OUT + "guild_hall.png")


def _shade(value):
    return WOOD[max(0, min(len(WOOD) - 1, int(value * len(WOOD))))]


def _post(draw, x, top, bottom, width):
    for dx in range(width):
        tone = 0.78 - dx / width * 0.5
        for y in range(top, bottom):
            grain = 0.10 if (dx * 3 + y // 7 * 5 + y // 19) % 5 == 0 else 0.0
            draw.point((x + dx, y), _shade(tone - grain))
    draw.rectangle((x - 1, top - 1, x + width, bottom), outline=INK)


def bell():
    """Dzwon wydrążony z drewna: słoje dookoła, złota obręcz i liść; wisi na ramie z dwóch słupów."""
    img = Image.new("RGBA", (96, 96))
    draw = ImageDraw.Draw(img)
    for x in (8, 80):
        _post(draw, x, 14, 90, 8)
        draw.rectangle((x - 4, 88, x + 11, 94), WOOD[1], INK)
        draw.line((x - 3, 89, x + 10, 89), WOOD[3])
    for y in range(6, 16):
        for x in range(2, 94):
            grain = 0.12 if (x // 9 + y * 2) % 5 == 0 else 0.0
            draw.point((x, y), _shade(0.85 - (y - 6) / 10 * 0.55 - grain))
    draw.rectangle((1, 5, 94, 16), outline=INK)
    draw.rectangle((44, 14, 51, 24), GOLD[0], INK)
    draw.line((46, 15, 46, 23), GOLD[1])
    for y in range(22, 80):
        t = (y - 22) / 57
        half = 9 + 13 * math.sqrt(min(t / 0.32, 1)) + (max(t - 0.62, 0) / 0.38) ** 2 * 8
        half = round(min(half, 30) if t > 0.03 else 10)
        for x in range(-half, half + 1):
            side = x / half
            light = 0.74 - (side + 0.45) ** 2 * 0.42
            ring = 0.13 if (y + round(3 * side * side)) % 6 == 0 else 0.0  # słoje opadają ku brzegom
            draw.point((48 + x, y), INK if abs(x) == half or y == 22 else _shade(light - ring))
    for y, tone in ((70, 1), (71, 1), (72, 0), (33, 1), (34, 0)):
        row = [x for x in range(96) if img.getpixel((x, y))[:3] != INK and img.getpixel((x, y))[3] and 14 < x < 82]
        draw.line((min(row), y, max(row), y), GOLD[tone])
    draw.line((19, 79, 77, 79), INK)
    draw.ellipse((44, 76, 52, 84), WOOD[2], INK)
    draw.point((46, 78), WOOD[5])
    _leaf(draw, 48, 52, 11)
    img.save(OUT + "hanataka_bell.png")


def banner():
    img = Image.new("RGBA", (32, 64))
    draw = ImageDraw.Draw(img)
    _post(draw, 15, 4, 62, 3)
    draw.rectangle((4, 6, 28, 8), WOOD[2], INK)
    draw.polygon([(6, 9), (26, 9), (26, 40), (16, 34), (6, 40)], (46, 104, 62), INK)
    draw.line((8, 10, 8, 36), (84, 152, 84))
    draw.line((24, 10, 24, 36), (30, 74, 48))
    draw.line((7, 12, 25, 12), GOLD[1])
    _leaf(draw, 16, 22, 7)
    img.save(OUT + "guild_banner.png")


def houses():
    for name, change in HOUSES.items():
        _hue_swap(Image.open(f"{VILLAGE}{name}.png").convert("RGBA"), *change).save(f"{OUT}{name}.png")


def _frames(name, walks):
    """Zasób SpriteFrames jak z import_townsfolk.py; kto nie chodzi, ma w chodzie samą postawę."""
    resources, animations = [], []
    for d in DIRECTIONS:
        idle = [(d, f"res://{SPRITES}{name}/{d}.png")]
        steps = [(f"walk_{d}_{i}", f"res://{SPRITES}{name}/walk/{d}_{i}.png") for i in range(WALK_FRAMES)] if walks else idle
        for key, files in ((f"idle_{d}", idle), (f"walk_{d}", steps)):
            resources += [f for f in files if f not in resources]
            shown = ", ".join('{"duration": 1.0, "texture": ExtResource("%s")}' % uid for uid, _ in files)
            animations.append('{"frames": [%s], "loop": true, "name": &"%s", "speed": %s}' % (shown, key, FPS))
    lines = ['[gd_resource type="SpriteFrames" format=3]', ""]
    lines += [f'[ext_resource type="Texture2D" path="{path}" id="{uid}"]' for uid, path in resources]
    lines += ["", "[resource]", "animations = [" + ", ".join(animations) + "]", ""]
    with open(FRAMES % name, "w") as file:
        file.write("\n".join(lines))


def _dress(source, target, name, turn, saturation):
    img = Image.open(source).convert("RGBA")
    img.putdata([recolor(c, turn, saturation) for c in img.get_flattened_data()])
    if name in TUNICS:
        low, high, least, _, hue, strength = TUNICS[name]
        _hue_swap(img, low, high, least, img.height, hue, strength)
    img.save(target)


def portraits():
    """Twarze w tych samych barwach co postacie na mapie."""
    os.makedirs(PORTRAITS + "wakaba", exist_ok=True)
    faces = {name: person[:3] for name, person in PEOPLE.items()}
    faces.update({name: CANDIDATES[candidate] for name, candidate in CAPITAL_CANDIDATES.items()})
    for name, (person, turn, saturation) in faces.items():
        _dress(f"{PORTRAITS}{person}.png", f"{PORTRAITS}wakaba/{name}.png", name, turn, saturation)


def people():
    for name, (person, turn, saturation, walks) in PEOPLE.items():
        files = [f"{d}.png" for d in DIRECTIONS]
        if walks:
            files += [f"walk/{d}_{i}.png" for d in DIRECTIONS for i in range(WALK_FRAMES)]
        os.makedirs(f"{SPRITES}{name}" + ("/walk" if walks else ""), exist_ok=True)
        for file in files:
            _dress(f"assets/sprites/npc_{person}/{file}", f"{SPRITES}{name}/{file}", name, turn, saturation)
        _frames(name, walks)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    guild_hall()
    bell()
    banner()
    houses()
    people()
    portraits()
