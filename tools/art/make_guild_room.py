"""Sala Gildii Cruxerów w Wakabie (assets/rooms/guild/): pusty sklep z Erabary poszerzony o połowę, z drzwiami na plac
egzaminu (drzwi z parteru domu bohatera), kręgiem słojów pod dzwonem i meblami z naszych pokoi. Bez kredytów; tymczasowe (art/TODO.md).

Uruchomienie z katalogu projektu: python3 tools/art/make_guild_room.py
"""
from PIL import Image, ImageDraw

import furnish_rooms as rooms
from tree_rings import cut_wood

ROOM = "guild"
STRIP = (16, 80)  # kolumny bez okien; podłoga powtarza się co 32 px, więc wstawki pasują do siebie
INSERTS = (80, 176)  # przed oknami i za nimi
DOOR = (47, 13, 81, 50)  # łukowe drzwi na obrazie parteru
DOOR_AT = (271, 12)  # kratki 17-18, dolny brzeg na podłodze
BELL_FLOOR = (192, 158)  # środek kręgu słojów pod dzwonem (BELL w build_guild.gd)
BELL_FLOOR_SIZE = (92, 46)  # półosie
# (pokój, nazwa w layers.json, nazwa u nas, x, y)
PIECES = [
    ("shop", "counter with treasure chest and bell", "counter", 47, 80),
    ("hero_room", "bookshelf", "bookshelf_left", 18, 36), ("hero_room", "bookshelf", "bookshelf_right", 50, 36),
    ("hero_room", "potted plant", "plant_left", 18, 184), ("hero_room", "potted plant", "plant_right", 332, 184),
    ("hero_room", "round table with books", "round_table", 326, 122),
]


def widen(picture):
    strip = picture.crop((STRIP[0], 0, STRIP[1], picture.height))
    first, second = INSERTS
    out = Image.new("RGBA", (picture.width + strip.width * 2, picture.height))
    out.paste(picture.crop((0, 0, first, picture.height)), (0, 0))
    out.paste(strip, (first, 0))
    out.paste(picture.crop((first, 0, second, picture.height)), (first + strip.width, 0))
    out.paste(strip, (second + strip.width, 0))
    out.paste(picture.crop((second, 0, picture.width, picture.height)), (second + strip.width * 2, 0))
    return out


def arched_door():
    door = rooms._decode(rooms._layers("house_ground")["lit"]).convert("RGBA").crop(DOOR)
    mask = Image.new("L", door.size)
    draw = ImageDraw.Draw(mask)
    draw.ellipse((0, 0, door.width - 1, door.width - 1), fill=255)
    draw.rectangle((0, door.width // 2, door.width - 1, door.height), fill=255)
    door.putalpha(mask)
    return door


def back_door():
    """Drzwi na plac jako osobna grafika: zamknięte (te z tła) i otwarte, ze światłem z placu i skrzydłem przy lewej futrynie."""
    closed = arched_door()
    opened = closed.copy()
    pixels = opened.load()
    middle, radius, spring, bottom = 16.5, 12, 18, 35
    for y in range(bottom + 1):
        for x in range(opened.width):
            dx = x - middle
            if abs(dx) > radius - 0.5 or y < spring and dx * dx + (y - spring) ** 2 > (radius - 0.5) ** 2:
                continue
            leaf = x - (middle - radius)
            if leaf < 5:
                pixels[x, y] = [(58, 32, 20), (96, 58, 32), (122, 76, 42), (96, 58, 32), (44, 24, 18)][int(leaf)] + (255,)
            elif y > bottom - 5:
                pixels[x, y] = ((214, 178, 116) if (x + y) % 5 else (188, 148, 92)) + (255,)  # ścieżka
            elif y > bottom - 11 + (x // 2) % 2:
                pixels[x, y] = ((122, 190, 78) if (x * 3 + y) % 7 else (90, 160, 64)) + (255,)  # trawa
            else:
                pixels[x, y] = ((255, 244, 200) if y > spring - 4 or (x + y) % 2 else (255, 250, 226)) + (255,)
    for name, image in (("arena_door", closed), ("arena_door_open", opened)):
        image.save(f"assets/objects/wakaba/{name}.png")


def main():
    back_door()
    picture = widen(rooms._decode(rooms._layers("shop")["lit"]).convert("RGBA"))
    picture.alpha_composite(arched_door(), DOOR_AT)
    circle = cut_wood(*BELL_FLOOR_SIZE, side=0, seed=9, ring_gap=8.0)
    picture.alpha_composite(circle, (BELL_FLOOR[0] - circle.width // 2, BELL_FLOOR[1] - circle.height // 2))
    pieces = []
    for source, layer, name, x, y in PIECES:
        sprite = next(s for s in rooms._layers(source)["sprites"] if s["name"] == layer)
        image = rooms._decode(sprite["img"]).convert("RGBA")
        pieces.append((name, x, y, image.crop(image.getbbox())))
    for _, x, y, image in sorted(pieces, key=lambda p: p[2] + p[3].height):
        shade = Image.new("RGBA", (image.width, 5))
        ImageDraw.Draw(shade).ellipse((0, 0, image.width - 1, 4), fill=(0, 0, 0, 80))
        picture.alpha_composite(shade, (x, y + image.height - 3))
        picture.alpha_composite(image, (x, y))
    rooms._save(ROOM, picture, pieces)


if __name__ == "__main__":
    main()
