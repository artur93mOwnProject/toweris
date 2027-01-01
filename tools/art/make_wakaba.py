"""Grafika tymczasowa stolicy Wakaba (art/TODO.md), zrobiona z plików, które już są w grze:
budynek Gildii (karczma z dodatkowymi skrzydłami, zielonym dachem i liściem), domy z innymi kolorami dachów,
dzwon z drewna Hanataki, sztandar Gildii, maszt z girlandami liści, ring ze ściętego korzenia oraz mieszkańcy i kandydaci w innych kolorach ubrań.

Uruchomienie z katalogu projektu: python3 tools/art/make_wakaba.py
"""
import colorsys
import math
import os
import random

from PIL import Image, ImageDraw

from make_capital import CANDIDATES, recolor
from tree_rings import cut_wood

VILLAGE = "assets/objects/village/"
OUT = "assets/objects/wakaba/"
SPRITES = "assets/sprites/wakaba/"
PORTRAITS = "assets/ui/portraits/"
FACE_PATCH = 40  # największa plama na twarzy (piksele), którą cofamy
FACE_SKIN = 0.4  # tyle jej brzegu musi stykać się ze skórą
FRAMES = "data/sprites/npc_wakaba_%s_frames.tres"
DIRECTIONS = ("south", "east", "north", "west")
WALK_FRAMES = 8
FPS = 8.0
LEAF = [(38, 82, 44), (74, 140, 52), (132, 190, 72), (190, 226, 120)]
WOOD = [(44, 18, 14), (86, 40, 26), (128, 66, 38), (168, 98, 54), (204, 138, 82), (230, 178, 118)]
GOLD = [(120, 78, 30), (214, 160, 62)]
INK = (30, 14, 18)
BRASS = [(74, 44, 24), (134, 88, 34), (196, 144, 58), (240, 206, 118)]
BELL_FRAME = 96
BELL_SWAY = (-5, -3, 0, 3, 5)  # wychylenie brzegu dzwonu w pikselach, klatka po klatce
# dom u nas: (dom z wiosek, barwy dachu od, do, najmniejsze nasycenie, najniższy rząd pikseli, nowa barwa, mnożnik nasycenia)
HOUSES = {
    "house_stone": ("house_stone", 180, 240, 0.30, 999, 112, 0.75),
    "house_red": ("house_red", 330, 370, 0.40, 95, 172, 0.70),
    "house_miners": ("house_miners", 20, 60, 0.45, 78, 100, 0.70),
    "house_jeweller": ("house_jeweller", 150, 200, 0.30, 70, 268, 0.60),
    "house_wood": ("house_wood", 150, 200, 0.20, 84, 12, 1.10),
    "house_blue": ("house_red", 330, 370, 0.40, 95, 212, 0.75),
    "house_plum": ("house_miners", 20, 60, 0.45, 78, 285, 0.40),
    "house_ochre": ("house_ochre", 150, 190, 0.40, 999, 350, 0.90),
}
# Domy bez wnętrz stoją do nas tyłem: w miejscu drzwi ściana i okno, żeby drzwi zawsze znaczyły „tu można wejść”.
# dom z wiosek: [(wzór ściany, zasypywany prostokąt)], (dom z oknem, okno, gdzie je wstawić)
BACKS = {
    "house_stone": ([((36, 98, 46, 108), (46, 98, 80, 108)), ((31, 108, 42, 141), (47, 108, 79, 141))], None),
    "house_red": ([((50, 95, 52, 120), (52, 95, 77, 120)), ((26, 120, 51, 132), (52, 120, 77, 132))],
        ("house_red", (36, 94, 49, 114), (58, 94))),
    "house_miners": ([((47, 84, 48, 134), (49, 84, 79, 134))], ("house_miners", (29, 96, 47, 116), (55, 96))),
    "house_wood": ([((62, 92, 66, 120), (36, 92, 62, 120)), ((63, 120, 88, 132), (36, 120, 61, 132))],
        ("house_wood", (67, 87, 90, 114), (39, 87))),
    "house_ochre": ([((40, 98, 46, 136), (46, 98, 83, 136))], ("house_wood", (67, 87, 90, 114), (53, 102))),
}
# Girlandy: piksele względem środka kratki masztu (LeafMast w build_wakaba.gd); słupki stoją na GARLAND_POSTS.
MAST_TOP = (0, -136)
POST_HEIGHT = 72
GARLAND_POSTS = [(-11, -2), (-3, 7), (2, 8), (19, -2)]  # kratki względem masztu
GUILD_EAVES = [(-54, -201), (148, -201)]  # rogi dachu Gildii
SAG = 14
LEAF_GAP = 11
LEAF_EDGE = (28, 58, 34)
CANOPY = (512, 336)  # rozmiar obrazu girland...
CANOPY_AT = (192, 226)  # ...i miejsce masztu na nim
RING = (252, 76, 9)  # półosie ringu i wysokość ściętego brzegu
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


def _bell_half(t):
    """Połowa szerokości dzwonu na wysokości t (0 = korona, 1 = brzeg)."""
    dome = 21 * (1 - (1 - min(t / 0.34, 1)) ** 2) ** 0.5
    return round(max(dome, 8) + max(t - 0.55, 0) ** 2 * 26)


def bell_body():
    """Sam dzwon, wydrążony z jednego kloca: słoje, wyrzeźbiony wieniec płatków i dwie wygięte obręcze."""
    img = Image.new("RGBA", (BELL_FRAME, BELL_FRAME))
    px = img.load()
    top, bottom, middle = 21, 80, 48
    for y in range(top, bottom + 1):
        t = (y - top) / (bottom - top)
        half = _bell_half(t)
        for x in range(-half, half + 1):
            side = x / (half + 0.5)
            curve = y - 3.4 * (1 - side * side) ** 0.5  # poziome linie wyginają się jak na walcu
            light = 0.80 - (side + 0.38) ** 2 * 0.52 - (0.10 if t > 0.94 else 0)
            light += 0.05 if side > 0.90 else 0  # odbite światło na cieniu
            turn = math.asin(max(-1, min(1, side))) * 21  # odległość po obwodzie
            ring = int(curve + 1.5 * math.sin(turn * 0.16) + 100)
            if ring % 5 == 0 and (turn * 0.5 + ring * 3.7) % 17 < 11:  # słoje z przerwami
                light -= 0.13
            tone = max(1, min(len(WOOD) - 1, int(light * len(WOOD))))
            color = WOOD[tone]
            for band in (33.5, 68.5):
                if abs(curve - band) < 1.6:
                    color = BRASS[max(0, min(3, int(light * 4.4) - (1 if curve > band + 0.5 else 0)))]
            petal = _carved_petal(turn, curve - 56)
            if petal:
                color = WOOD[max(0, min(5, tone + petal))]
            px[middle + x, y] = color + (255,)
        for x in (-half - 1, half + 1):
            px[middle + x, y] = INK + (255,)
    half = _bell_half(1)
    for x in range(-half, half + 1):  # brzeg wygięty ku dołowi, pod nim ciemne wnętrze
        drop = round(3 * (1 - (x / half) ** 2) ** 0.5)
        for y in range(bottom + 1, bottom + 1 + drop):
            px[middle + x, y] = WOOD[2 if x < half * 0.4 else 1] + (255,)
        px[middle + x, bottom + 1 + drop] = INK + (255,)
    draw = ImageDraw.Draw(img)
    draw.line((middle - 7, top - 1, middle + 7, top - 1), fill=INK)
    draw.rectangle((middle - 4, 14, middle + 3, top - 1), BRASS[1], INK)
    draw.line((middle - 2, 15, middle - 2, top - 2), BRASS[3])
    return img


def _carved_petal(turn, down):
    """Wieniec płatków zwisających nad dolną obręczą: -2 = rowek, 1 = oświetlony brzeg pod nim, 0 = gładkie drewno."""
    across = ((turn + 100) % 11 - 5.5) / 5.5
    edge = 9 * (1 - across * across) ** 0.5
    if 0 <= down < 9 and abs(down - edge) < 0.75:
        return -2
    return 1 if 0 <= down < edge and abs(across) < 0.12 else 0


def _sway(body, amount):
    """Dzwon wychylony w bok: rzędy przesunięte o całe piksele, tym dalej, im niżej."""
    frame = Image.new("RGBA", body.size)
    for y in range(body.height):
        shift = round(amount * max(y - 15, 0) / 66)
        frame.alpha_composite(body.crop((0, y, body.width, y + 1)).transform((body.width, 1), Image.Transform.AFFINE, (1, 0, -shift, 0, 1, 0)), (0, y))
    return frame


def bell():
    """Rama dzwonu i osobno dzwon w klatkach wychylenia (BELL_SWAY), żeby kołysał się po uderzeniu."""
    img = Image.new("RGBA", (BELL_FRAME, BELL_FRAME))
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
    for x in (12, 84):  # okucia, na których belka leży na słupach
        draw.rectangle((x - 5, 4, x + 4, 17), BRASS[1], INK)
        draw.line((x - 4, 5, x + 3, 5), BRASS[3])
        draw.point((x, 11), BRASS[0])
    img.save(OUT + "bell_frame.png")
    body = bell_body()
    sheet = Image.new("RGBA", (BELL_FRAME * len(BELL_SWAY), BELL_FRAME))
    for i, amount in enumerate(BELL_SWAY):
        sheet.alpha_composite(_sway(body, amount), (BELL_FRAME * i, 0))
    sheet.save(OUT + "bell_sway.png")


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


def mast():
    """Maszt na placu i słupki na brzegach: ta sama okorowana żerdź z wiechą liści."""
    for name, height, width in (("leaf_mast", -MAST_TOP[1], 5), ("garland_post", POST_HEIGHT, 3)):
        img = Image.new("RGBA", (32, height + 16))
        draw = ImageDraw.Draw(img)
        _post(draw, 16 - width // 2, 10, img.height - 4, width)
        draw.ellipse((9, img.height - 9, 22, img.height - 1), WOOD[1], INK)
        draw.arc((10, img.height - 8, 21, img.height - 3), 180, 360, WOOD[3])
        if name == "leaf_mast":
            for y in range(24, img.height - 12, 22):
                draw.line((14, y, 18, y - 3), GOLD[1])
        _leaf(draw, 16, 8, 7 if name == "leaf_mast" else 4)
        img.save(f"{OUT}{name}.png")


def _small_leaf(draw, x, y, tones, lean):
    """Liść z płótna: ciemny obrys, jaśniejsza lewa strona i nerw."""
    for dy, spread in enumerate((0, 1, 2, 3, 3, 3, 2, 1, 0)):
        shift = lean if dy > 5 else 0
        for dx in range(-spread - 1, spread + 2):
            edge = abs(dx) > spread
            tone = LEAF_EDGE if edge else tones[0] if dx == 0 else tones[2] if dx < 0 else tones[1]
            draw.point((x + dx + shift, y + dy), tone)
    draw.point((x + lean, y + 9), LEAF_EDGE)


def garlands():
    """Sznury od masztu do słupków i dachu Gildii: jeden liść = jedna osoba, która zdała. Osobno cień na bruku."""
    dice = random.Random(5)
    leaves, shadow = Image.new("RGBA", CANOPY), Image.new("RGBA", CANOPY)
    draw, dark = ImageDraw.Draw(leaves), ImageDraw.Draw(shadow)
    ends = [((x * 16, y * 16 - POST_HEIGHT), y * 16) for x, y in GARLAND_POSTS]
    ends += [(point, -112) for point in GUILD_EAVES]
    palettes = [LEAF[1:4]] * 5 + [LEAF[0:3]] * 3 + [[(150, 120, 38), (196, 164, 58), (232, 208, 104)]]
    for (x1, y1), ground in ends:
        x0, y0 = MAST_TOP
        length = math.hypot(x1 - x0, y1 - y0)
        steps = round(length)
        for i in range(steps + 1):
            t = i / steps
            x = round(CANOPY_AT[0] + x0 + (x1 - x0) * t)
            y = round(CANOPY_AT[1] + y0 + (y1 - y0) * t + SAG * 4 * t * (1 - t))
            draw.point((x, y), WOOD[1])
            if i % LEAF_GAP == LEAF_GAP // 2 and 6 < i < steps - 5:
                _small_leaf(draw, x, y + 1, dice.choice(palettes), dice.choice((-1, 0, 1)))
                floor = round(CANOPY_AT[1] + ground * t) + 6
                if t < 0.8 or ground > -112:  # pod okapem Gildii nie ma już bruku
                    dark.ellipse((x - 3, floor, x + 3, floor + 2), (24, 30, 44, 70))
    leaves.save(OUT + "garlands.png")
    shadow.save(OUT + "garlands_shadow.png")


def ring():
    """Ring: jeden stary korzeń Hanataki ścięty na płasko."""
    cut_wood(*RING, seed=4).save(OUT + "root_ring.png")


def _window(house, box):
    """Okno wycięte ze ściany: tło w rogach (aż do obrysu) jest przezroczyste."""
    window = Image.open(f"{VILLAGE}{house}.png").convert("RGBA").crop(box)
    corners = [(0, 0), (window.width - 1, 0), (0, window.height - 1), (window.width - 1, window.height - 1)]
    for corner in corners:
        ImageDraw.floodfill(window, corner, (0, 0, 0, 0), thresh=60)
    return window


def _turn_back(house, image):
    fills, window = BACKS[house]
    for source, target in fills:
        pattern = image.crop(source)
        for x in range(target[0], target[2], pattern.width):
            image.paste(pattern.crop((0, 0, min(pattern.width, target[2] - x), pattern.height)), (x, target[1]))
    if window:
        image.alpha_composite(_window(*window[:2]), window[2])


def houses():
    for name, (house, *change) in HOUSES.items():
        image = Image.open(f"{VILLAGE}{house}.png").convert("RGBA")
        if house in BACKS:
            _turn_back(house, image)
        _hue_swap(image, *change).save(f"{OUT}{name}.png")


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


def _is_skin(c):
    h, l, s = colorsys.rgb_to_hls(*[v / 255 for v in c[:3]])
    return c[3] > 0 and l > 0.5 and s > 0.3 and (h * 360 < 38 or h * 360 > 345)


def _keep_face(source, target):
    """Usta, policzki i cienie twarzy zostają w swoich kolorach: małe plamy otoczone głównie skórą wracają do oryginału."""
    old, new = Image.open(source).convert("RGBA"), Image.open(target).convert("RGBA")
    todo = {(x, y) for y in range(old.height) for x in range(old.width) if old.getpixel((x, y)) != new.getpixel((x, y))}
    while todo:
        patch, border, queue = [], [], [todo.pop()]
        while queue:
            x, y = queue.pop()
            patch.append((x, y))
            for spot in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if spot in todo:
                    todo.remove(spot)
                    queue.append(spot)
                elif 0 <= spot[0] < old.width and 0 <= spot[1] < old.height and spot not in patch:
                    border.append(_is_skin(old.getpixel(spot)))
        if len(patch) <= FACE_PATCH and sum(border) >= len(border) * FACE_SKIN:
            for spot in patch:
                new.putpixel(spot, old.getpixel(spot))
    new.save(target)


def portraits():
    """Twarze w tych samych barwach co postacie na mapie."""
    os.makedirs(PORTRAITS + "wakaba", exist_ok=True)
    faces = {name: person[:3] for name, person in PEOPLE.items()}
    faces.update({name: CANDIDATES[candidate] for name, candidate in CAPITAL_CANDIDATES.items()})
    for name, (person, turn, saturation) in faces.items():
        _dress(f"{PORTRAITS}{person}.png", f"{PORTRAITS}wakaba/{name}.png", name, turn, saturation)
        _keep_face(f"{PORTRAITS}{person}.png", f"{PORTRAITS}wakaba/{name}.png")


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
    mast()
    garlands()
    ring()
    houses()
    people()
    portraits()
