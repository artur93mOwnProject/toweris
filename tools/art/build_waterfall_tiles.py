"""Rysuje animowane kafelki wodospadu (assets/tiles/waterfall.png): rzędy = kawałki wodospadu, w poziomie klatki.
Kawałek ma 4 kratki szerokości: 2 środkowe to woda, boczne to kamienie, bryzgi i mgiełka (przezroczyste tło).
Ruch o całe piksele, pętla bez szwu: wzór wody powtarza się dokładnie po FRAMES klatkach.

Uruchomienie: python3 tools/art/build_waterfall_tiles.py   (potem godot --headless --path . --import)
"""
import math
import random

from PIL import Image

OUT = "assets/tiles/waterfall.png"
TILE = 16
COLUMNS = 4
FRAMES = 8
KINDS = ("stream", "lip", "middle", "foot", "shore", "ripples")  # kolejność jak HillMapBuilder.Fall
WIDTH = TILE * COLUMNS
LEFT, RIGHT = 17, 46  # skrajne kolumny wody
FALL_PERIOD, FALL_STEP = 32, 4  # px; FALL_PERIOD = FALL_STEP * FRAMES
STREAM_PERIOD, STREAM_STEP = 16, 2
LIP_Y, FOOT_Y = 10, 9  # gdzie w kafelku góry zaczyna się i kończy ściana
SEED = 5

DEEP, DARK, MID, BLUE, LIGHT = (1, 88, 200), (1, 103, 222), (3, 123, 234), (21, 142, 246), (41, 156, 251)
PALE, FOAM_SHADE, FOAM = (128, 206, 255), (186, 226, 250), (249, 249, 248)
ROCK = [(92, 90, 98), (66, 63, 74), (43, 41, 51)]
BANK = (35, 87, 45)


def fall_pattern():
    rng = random.Random(f"{SEED}/fall")
    pattern = {}
    x = LEFT
    while x <= RIGHT:
        color = rng.choice((MID, BLUE, BLUE, LIGHT, DARK))
        for x in range(x, min(RIGHT, x + rng.randrange(1, 4)) + 1):
            for y in range(FALL_PERIOD):
                pattern[x, y] = color
        x += 1
    for _ in range(34):
        x, y, length = rng.randrange(LEFT, RIGHT + 1), rng.randrange(FALL_PERIOD), rng.randrange(5, 15)
        color = rng.choice((FOAM, FOAM_SHADE, PALE, PALE, DARK))
        for j in range(length):
            pattern[x, (y + j) % FALL_PERIOD] = PALE if color == FOAM and j < 2 else color
    return pattern


def stream_pattern():
    rng = random.Random(f"{SEED}/stream")
    pattern = {(x, y): MID if (x // 5 + y // 6) % 3 else BLUE for x in range(LEFT, RIGHT + 1) for y in range(STREAM_PERIOD)}
    for _ in range(13):
        x, y, length = rng.randrange(LEFT + 2, RIGHT - 5), rng.randrange(STREAM_PERIOD), rng.randrange(3, 7)
        color = rng.choice((PALE, LIGHT, LIGHT, DARK, FOAM_SHADE))
        for i in range(length):
            pattern[x + i, (y + (1 if 0 < i < length - 1 else 0)) % STREAM_PERIOD] = color
    return pattern


FALL, STREAM = fall_pattern(), stream_pattern()


def bank(y):
    """Falowanie brzegu strumienia (0–2 px), z okresem jednego kafelka."""
    return round(1 + math.sin(y / TILE * math.tau)), round(1 + math.cos(y / TILE * math.tau))


def put_stream(image, y, frame):
    left, right = bank(y)
    for x in range(LEFT + left, RIGHT - right + 1):
        edge = x in (LEFT + left, RIGHT - right)
        image.putpixel((x, y), (*(PALE if edge else STREAM[x, (y - frame * STREAM_STEP) % STREAM_PERIOD]), 255))
    for x in (LEFT + left - 1, RIGHT - right + 1):
        image.putpixel((x, y), (*BANK, 255))


def put_fall(image, y, row, frame):
    """`row` = numer kafelka od progu: dzięki temu wzór płynie przez kafelki bez szwu."""
    for x in range(LEFT, RIGHT + 1):
        color = DEEP if x in (LEFT, RIGHT) else FALL[x, (row * TILE + y - frame * FALL_STEP) % FALL_PERIOD]
        image.putpixel((x, y), (*color, 255))


def put_rock(image, cx, bottom, width, height):
    for y in range(height):
        up = (height - y - 0.5) / height  # 0 = dół kamienia, 1 = czubek
        half = width / 2 * math.sqrt(max(0.0, 1 - ((up - 0.4) / 0.62) ** 2))
        for x in range(round(cx - half), round(cx + half) + 1):
            edge = x in (round(cx - half), round(cx + half)) or y in (0, height - 1)
            color = ROCK[2] if edge else ROCK[0] if y < height * 0.45 and x < cx + 1 else ROCK[1]
            image.putpixel((x, bottom - height + 1 + y), (*color, 255))


def put_foam(image, center_y, half_width, height, frame, seed):
    """Kłęby piany: rząd bąbli, które rosną i maleją w różnych fazach; pod nimi cień piany, nad nimi mgiełka."""
    rng = random.Random(f"{SEED}/{seed}")
    middle = (LEFT + RIGHT) / 2
    for i in range(11):
        cx = middle - half_width + 2 * half_width * i / 10
        phase = rng.random() * math.tau
        radius = height * (0.75 + 0.3 * math.sin(frame / FRAMES * math.tau + phase)) * (0.7 if i in (0, 10) else 1)
        cy = center_y + rng.randrange(-1, 2)
        for y in range(TILE):
            for x in range(WIDTH):
                distance = math.hypot(x - cx, (y - cy) * 1.25)
                if distance <= radius:
                    low = y > cy + radius * 0.3
                    image.putpixel((x, y), (*(FOAM_SHADE if low else FOAM), 255))
                elif distance <= radius + 2 and y < cy and (x + y + frame) % 3 == 0:
                    image.putpixel((x, y), (*FOAM_SHADE, 255))


def draw(kind, frame):
    image = Image.new("RGBA", (WIDTH, TILE))
    if kind == "stream":
        for y in range(TILE):
            put_stream(image, y, frame)
    elif kind == "lip":
        for y in range(TILE):
            if y < LIP_Y:
                put_stream(image, y, frame)
            else:
                put_fall(image, y, 0, frame)
        for x in range(LEFT, RIGHT + 1):  # grzbiet fali na progu
            crest = LIP_Y - 1 + round(0.8 * math.sin(x * 0.9 + frame / FRAMES * math.tau))
            image.putpixel((x, crest), (*FOAM, 255))
            image.putpixel((x, crest + 1), (*(FOAM_SHADE if x % 3 else FOAM), 255))
        put_rock(image, LEFT - 2, LIP_Y + 3, 8, 8)
        put_rock(image, RIGHT + 2, LIP_Y + 2, 7, 6)
    elif kind == "middle":
        for y in range(TILE):
            put_fall(image, y, 1, frame)
    elif kind == "foot":
        for y in range(TILE):
            if y <= FOOT_Y:
                put_fall(image, y, 2, frame)
            else:
                put_stream(image, y, frame)
        put_rock(image, LEFT - 4, FOOT_Y + 5, 10, 8)
        put_rock(image, RIGHT + 4, FOOT_Y + 4, 8, 7)
        put_foam(image, FOOT_Y + 1, 17, 4, frame, "foot")
    elif kind == "shore":
        for y in range(TILE):
            put_stream(image, y, frame)
        put_foam(image, TILE - 5, 13, 3, frame, "shore")
    elif kind == "ripples":
        for ring in range(2):
            t = (frame / FRAMES + ring / 2) % 1
            for i in range(120):
                angle = i / 120 * math.pi
                x = (LEFT + RIGHT) / 2 + math.cos(angle) * (13 + 12 * t)
                y = math.sin(angle) * (3 + 11 * t)
                if y < TILE and (t < 0.45 or i % 6 < (4 if t < 0.75 else 2)):
                    image.putpixel((round(x), int(y)), (*(FOAM if t < 0.45 else PALE), 255))
    return image


def main():
    sheet = Image.new("RGBA", (WIDTH * FRAMES, TILE * len(KINDS)))
    for row, kind in enumerate(KINDS):
        for frame in range(FRAMES):
            sheet.paste(draw(kind, frame), (frame * WIDTH, row * TILE))
    sheet.save(OUT)
    print(OUT, sheet.size)


if __name__ == "__main__":
    main()
