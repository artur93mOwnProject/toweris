"""Płasko ścięte drewno Hanataki widziane z góry: słoje, pęknięcia i brzeg z kory. Wspólne dla ringu na placu
egzaminu (make_wakaba.py) i kręgu pod dzwonem w sali Gildii (make_guild_room.py).
"""
import math
import random

from PIL import Image

FACE = [(134, 84, 50), (164, 110, 67), (184, 131, 82), (199, 149, 97), (212, 166, 113)]
BARK = [(44, 22, 18), (78, 40, 28), (112, 62, 40), (146, 90, 56)]
MOSS = [(58, 104, 44), (98, 150, 58)]
RIM = 5  # szerokość kory widzianej z góry


def _wobble(waves, angle):
    return sum(size * math.sin(count * angle + phase) for count, size, phase in waves)


def cut_wood(half_width, half_height, side, seed, ring_gap=11.0):
    """Owal słojów; `side` = wysokość ściętego brzegu widoczna od południa (0 = wpuszczony w podłogę)."""
    dice = random.Random(seed)
    waves = [(n, 0.022 / n ** 0.5, dice.uniform(0, math.tau)) for n in (2, 3, 5, 9)]
    cracks = [(dice.uniform(0, math.tau), dice.uniform(0.25, 0.6), dice.uniform(0.8, 0.97)) for _ in range(7)]
    rings = [dice.uniform(0.7, 1.4) for _ in range(200)]  # lata suche i mokre: raz ciaśniej, raz szerzej
    edges, total = [], 0.0
    for width in rings:
        total += width * ring_gap / half_width
        edges.append(total)
    image = Image.new("RGBA", (half_width * 2 + 8, half_height * 2 + 8 + side))
    px = image.load()
    cx, cy = image.width / 2 - 0.5, half_height + 3.5
    rim = RIM / half_height

    def radius(x, y):
        dx, dy = (x - cx) / half_width, (y - cy) / half_height
        angle = math.atan2(dy, dx)
        return math.hypot(dx, dy) * (1 + _wobble(waves, angle)) * 1.03, angle

    for y in range(image.height):
        for x in range(image.width):
            r, angle = radius(x, y)
            if r > 1:
                if side and any(radius(x, y - up)[0] <= 1 for up in range(1, side + 1)):
                    groove = (x * 7 + x // 5 * 3) % 11
                    tone = 0 if groove < 3 or radius(x, y - side)[0] > 1.0 and radius(x, y - side + 1)[0] > 1.0 else 1
                    px[x, y] = BARK[tone if radius(x, y - 2)[0] > 1 else 0] + (255,)
                continue
            if r > 1 - rim * (1.0 if side else 0.5):
                mossy = side and math.sin(angle * 5 + 1) + math.sin(angle * 13) > 1.1
                light = math.sin(angle) < 0.2
                tones = MOSS if mossy else BARK[1:3] if not light else BARK[2:4]
                px[x, y] = (tones[(x // 2 + y) % 3 == 0] if r < 0.985 else BARK[0]) + (255,)
                continue
            index = next(i for i, edge in enumerate(edges) if edge > r)
            inner = edges[index - 1] if index else 0.0
            line = (r - inner) * half_width * (1 if abs(math.cos(angle)) > 0.5 else half_height / half_width * 1.6)
            tone = 3 if index % 3 else 2
            if index % 7 == 3:
                tone = 4
            if line < 1.3:
                tone = 1 if index % 4 == 0 else 2 if tone > 2 else 1
            for where, start, end in cracks:
                away = abs((angle - where + math.pi) % math.tau - math.pi) * r * half_height
                if start < r < end and away < 0.9:
                    tone = 0
            px[x, y] = FACE[tone] + (255,)
    return image
