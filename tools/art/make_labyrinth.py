"""Rzeczy z labiryntu w korzeniach (assets/objects/labyrinth/) i znaki rozkazów towarzysza (assets/ui/marker/partner_*.png).
Malowane kodem; młode korzenie i dźwignia to przemalowane korzenie i zastawka ze sztolni.

Uruchomienie: python3 tools/art/make_labyrinth.py, potem --import
"""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

from make_bubbles import marker

HOLLOW = Path("assets/objects/hollow")
OUTPUT = Path("assets/objects/labyrinth")
MARKERS = Path("assets/ui/marker")
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0 + 1 / 32
rng = np.random.default_rng(77)

BARK = ["1a0f14", "35201f", "53332a", "76503a", "9c7350", "c39c6c"]
RING = ["6e4a34", "8f6643", "b08a5a", "cfae78", "e6cd98"]
LEAF = ["12301f", "1f5230", "357c3a", "5fae45", "a2d957", "dcf58c"]
GOLD = ["7a4a16", "b9781f", "e8b23a", "ffe07a", "fff6c4"]
NIGHT = ["0b0a14", "151425", "23304a", "3a6b78"]
PETAL = ["5a3f8c", "8a6fd0", "bba6f2", "e6dcff", "ffffff"]
SEED = ["2a1a16", "5e3522", "8f5a2e", "c08a42", "f0c872"]
ORDER_SIGNS = {
    "partner_stay": ["....g....", "....l....", "....l....", "..ggLgg..", "...gLg...", "....g....", ".bbbbbbb.", "bybybybyb", ".bbbbbbb."],
    "partner_come": [".........", "....gg...", "....glg..", "gggggLlg.", "gLLLLLLlg", "gggggLlg.", "....glg..", "....gg...", "........."],
    "partner_blocked": [".........", ".rr...rr.", ".rRr.rRr.", "..rRrRr..", "...rRr...", "..rRrRr..", ".rRr.rRr.", ".rr...rr.", "........."],
}


def rgba(value: str) -> np.ndarray:
    return np.array([int(value[i:i + 2], 16) for i in (0, 2, 4)] + [255])


def canvas(w: int, h: int) -> np.ndarray:
    return np.zeros((h, w, 4), int)


def tone(palette: list[str], value: np.ndarray) -> np.ndarray:
    """Wartość 0–1 na kolory palety, przejścia ditheringiem."""
    h, w = value.shape
    soft = np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]
    index = np.floor(value.clip(0, 0.999) * (len(palette) - 1) + soft).astype(int).clip(0, len(palette) - 1)
    return np.array([rgba(c) for c in palette])[index]


def outline(image: np.ndarray, color: str) -> np.ndarray:
    shape = image[..., 3] > 0
    edge = ndimage.binary_dilation(shape) & ~shape
    image[edge] = rgba(color)
    return image


def rows(art: list[str], colors: dict[str, str]) -> np.ndarray:
    image = canvas(max(map(len, art)), len(art))
    for y, row in enumerate(art):
        for x, dot in enumerate(row):
            if dot in colors:
                image[y, x] = rgba(colors[dot])
    return image


def stamp(image: np.ndarray, part: np.ndarray, x: int, y: int) -> None:
    for py, px in zip(*np.nonzero(part[..., 3])):
        if 0 <= y + py < image.shape[0] and 0 <= x + px < image.shape[1]:
            image[y + py, x + px] = part[py, px]


def save(image: np.ndarray, name: str) -> None:
    Image.fromarray(image.astype(np.uint8), "RGBA").save(OUTPUT / f"{name}.png")


LEAF_ART = {  # listek w trzech kierunkach: o ciemny brzeg, m środek, l światło
    "up": ["..o..", ".olo.", "olmo.", "olmmo", ".omo.", "..o.."],
    "right": [".ooo..", "ollmoo", "ommmmo", ".ooo.."],
    "left": ["..ooo.", "oomllo", "ommmmo", "..ooo."],
}
LEAF_COLORS = {"o": LEAF[1], "m": LEAF[3], "l": LEAF[4]}


def leaf(turn: str) -> np.ndarray:
    return rows(LEAF_ART[turn], LEAF_COLORS)


def plate(pressed: bool) -> np.ndarray:
    """Plaster drewna w podłodze: słoje, kora dookoła i liść; wciśnięty siedzi niżej i świeci."""
    w, h = 32, 24
    image = canvas(w, h)
    ys, xs = np.mgrid[0:h, 0:w]
    drop = 0 if not pressed else 2
    rim = ((xs - 15.5) / 15.5) ** 2 + ((ys - 13.5) / 9.6) ** 2 <= 1
    image[rim] = tone(BARK, 0.35 + 0.25 * np.sin(xs * 1.3))[rim]
    hollow = ((xs - 15.5) / 14) ** 2 + ((ys - 11.5) / 8.4) ** 2 <= 1
    if pressed:
        image[hollow] = rgba(BARK[0])
    far = np.sqrt(((xs - 15.5) / 13.4) ** 2 + ((ys - 10.5 - drop) / 7.8) ** 2)
    top = far <= 1
    value = 0.62 + 0.24 * np.sin(far * 21) - 0.18 * (ys - 10) / 8 - (0.12 if pressed else 0)
    image[top] = tone(RING, value)[top]
    image[top & (far > 0.9)] = rgba(RING[4] if not pressed else GOLD[2])
    glyph = ["....o....", "...olo...", "..ollmo..", ".ollommo.", ".ollommo.", ".omlommo.", "..ommmo..", "...omo...", "....o....", "....o...."]
    colors = {"o": GOLD[1], "l": GOLD[4], "m": GOLD[3]} if pressed else {"o": LEAF[1], "l": LEAF[4], "m": LEAF[3]}
    stamp(image, rows(glyph, colors), 11, 5 + drop)
    return image


def glow(size: int, color: tuple, strength: float) -> np.ndarray:
    """Krąg światła z ditherowanymi progami (materiał dodaje go do obrazu)."""
    ys, xs = np.mgrid[0:size, 0:size] - (size - 1) / 2
    light = (1 - np.hypot(xs, ys) / (size / 2)).clip(0, 1) ** 1.4 * strength
    soft = np.tile(BAYER, (size // 4 + 1, size // 4 + 1))[:size, :size]
    light = np.floor(light * 6 + soft) / 6
    image = canvas(size, size)
    image[..., :3] = (light[..., None] * np.array(color)).astype(int)
    image[..., 3] = 255
    return image


def young_roots(number: int) -> np.ndarray:
    """Korzenie ze sztolni w zielonej, młodej korze, z listkami."""
    old = np.array(Image.open(HOLLOW / f"roots_{number}.png").convert("RGBA")).astype(int)
    light = old[..., :3].sum(-1) / 3
    shape = old[..., 3] > 0
    spread = (light - light[shape].min()) / np.ptp(light[shape])
    image = canvas(old.shape[1], old.shape[0])
    image[shape] = tone(["0f1a16", "20382a", "3a5c36", "5f8a42", "93bb55", "c9e27c"], spread)[shape]
    tips = {1: [("up", 7, 1), ("up", 27, 0), ("right", 34, 12), ("left", 0, 14), ("right", 22, 13), ("left", 13, 20)],
            2: [("up", 26, 0), ("left", 8, 6), ("right", 34, 15), ("left", 2, 22), ("right", 23, 20), ("up", 12, 27)]}
    for turn, x, y in tips[number]:
        stamp(image, leaf(turn), x, y)
    return image


def root_lever() -> np.ndarray:
    """Zastawka ze sztolni jako węzeł z drewna i bursztynu."""
    old = np.array(Image.open(HOLLOW / "sluice_lever.png").convert("RGBA")).astype(int)
    shape = old[..., 3] > 0
    grey = np.ptp(old[..., :3], axis=-1) < 40
    light = old[..., :3].sum(-1) / 765
    image = old.copy()
    image[shape & grey] = tone(BARK, light * 1.15)[shape & grey]
    image[shape & ~grey] = tone(GOLD, light * 1.5)[shape & ~grey]
    stamp(image, leaf("right"), 15, 11)
    return image


def crevice() -> np.ndarray:
    """Pęknięcie w ścianie: czarne, wąskie, z jasnym brzegiem kory i chłodnym światłem po drugiej stronie."""
    w, h = 22, 34
    image = canvas(w, h)
    middle = 10.5 + np.cumsum(rng.integers(-1, 2, h)) * 0.35
    middle += 10.5 - middle.mean()
    half = 1.2 + 3.6 * np.sin(np.linspace(0.15, 2.35, h)) ** 1.1
    for y in range(h):
        for x in range(w):
            gap = abs(x - middle[y]) - half[y]
            if gap <= 0:
                deep = 1 - abs(x - middle[y]) / half[y]
                image[y, x] = rgba(NIGHT[3] if deep > 0.72 and 6 < y < h - 4 and (x + y) % 2 == 0 else NIGHT[2] if deep > 0.45 else NIGHT[0])
            elif gap <= 1:
                image[y, x] = rgba(BARK[0])
            elif gap <= 2.2:
                image[y, x] = rgba(BARK[5] if x < middle[y] else BARK[3])
    stamp(image, leaf("left"), 0, 6)
    stamp(image, leaf("right"), 15, 13)
    stamp(image, leaf("left"), 1, 22)
    return image


def flower_bud() -> np.ndarray:
    """Zamknięty kwiat światła na łodydze z liśćmi."""
    image = canvas(24, 38)
    for y in range(16, 36):
        x = 11 + round(1.4 * np.sin(y / 4.5))
        image[y, x:x + 2] = [rgba(LEAF[3]), rgba(LEAF[2])]
    broad = ["....oooo..", "..oollmmo.", ".ollmmmmmo", "olmmmmmoo.", "ooooooo..."]
    stamp(image, rows([r[::-1] for r in broad], LEAF_COLORS), 1, 26)
    stamp(image, rows(broad, LEAF_COLORS), 13, 23)
    stamp(image, rows(broad, LEAF_COLORS), 12, 31)
    stamp(image, rows([r[::-1] for r in broad], LEAF_COLORS), 2, 32)
    ys, xs = np.mgrid[0:38, 0:24]
    bud = ((xs - 11.5) / (4.6 - (ys - 10).clip(-9, 0) * -0.28)) ** 2 + ((ys - 10) / 8.0) ** 2 <= 1
    image[bud] = tone(PETAL, 0.55 - (xs - 9) / 14 - (ys - 6) / 40 + 0.12 * np.sin(xs * 2.1))[bud]
    cup = bud & (ys > 13)
    image[cup] = tone(LEAF, 0.6 - (xs - 9) / 16)[cup]
    return outline(image, "1a1430")


def flower_open(frame: int) -> np.ndarray:
    """Otwarty kwiat: osiem płatków i złote serce, które lekko pulsuje."""
    size = 26
    image = canvas(size, size)
    ys, xs = np.mgrid[0:size, 0:size]
    dx, dy = xs - 12.5, (ys - 13) * 1.25
    radius, angle = np.hypot(dx, dy), np.arctan2(dy, dx)
    swell = [0, 0.5, 1, 0.5][frame]
    reach = 7.4 + swell * 0.8 + 3.8 * np.abs(np.cos(angle * 4 + 0.35))
    petals = radius <= reach
    value = 0.35 + 0.65 * (1 - radius / 13) + 0.18 * np.cos(angle * 8 + 0.7)
    image[petals] = tone(PETAL, value)[petals]
    heart = radius <= 4.2 + swell * 0.6
    image[heart] = tone(GOLD, 1.05 - radius / 9)[heart]
    return outline(image, "4a3478")


def seed_pod() -> np.ndarray:
    image = canvas(16, 24)
    ys, xs = np.mgrid[0:24, 0:16]
    image[0:7, 7:9] = [rgba(LEAF[3]), rgba(LEAF[1])]
    body = ((xs - 7.5) / 5.6) ** 2 + ((ys - 14) / 7.4) ** 2 <= 1
    image[body] = tone(SEED, 0.8 - (xs - 4) / 14 - (ys - 9) / 26 + 0.1 * np.sin(xs * 2.4))[body]
    stamp(image, leaf("left"), 1, 5)
    stamp(image, leaf("right"), 9, 5)
    image[11:13, 5:7] = rgba("fff2c0")
    return outline(image, SEED[0])


def seed_afloat() -> np.ndarray:
    image = canvas(20, 14)
    ys, xs = np.mgrid[0:14, 0:20]
    body = ((xs - 9.5) / 6.4) ** 2 + ((ys - 5.5) / 4.6) ** 2 <= 1
    image[body] = tone(SEED, 0.85 - (ys - 3) / 10 - (xs - 6) / 30)[body]
    stamp(image, leaf("up"), 8, 0)
    outline(image, SEED[0])
    image[10:12, 1:19] = np.where((xs[10:12, 1:19] % 5 < 3)[..., None], rgba(GOLD[4]), image[10:12, 1:19])
    return image


def beam() -> np.ndarray:
    """Korzeń przerzucony nad drogą od ściany do ściany, z listkami i zwisającym pędem na nasiono."""
    w, h = 136, 34
    image = canvas(w, h)
    xs = np.arange(w)
    top = 11 - 8 * np.sin(np.pi * xs / (w - 1)) + 1.6 * np.sin(xs / 7)
    thick = 9 + 3 * np.abs(xs - w / 2) / (w / 2) + 1.2 * np.sin(xs / 5 + 1)
    for x in xs:
        for y in range(max(0, round(top[x])), min(h, round(top[x] + thick[x]))):
            rise = (y - top[x]) / thick[x]
            grain = 0.12 * np.sin(y * 2.3 + x / 6)
            image[y, x] = tone(BARK, np.full((4, 4), 0.95 - rise * 0.85 + grain))[y % 4, x % 4]
    outline(image, BARK[0])
    for x, turn in ((14, "up"), (30, "left"), (47, "right"), (84, "left"), (101, "up"), (118, "right")):
        stamp(image, leaf(turn), x, round(top[x]) - 4)
    for x, length in ((24, 9), (52, 6), (92, 7), (112, 10)):
        base = round(top[x] + thick[x])
        for y in range(base, min(h, base + length)):
            image[y, x + (y // 3) % 2] = rgba(LEAF[2 + (y + x) % 2])
    return image


def seed_bridge() -> np.ndarray:
    """Most z młodego drewna: trzy splecione pędy wzdłuż drogi, poprzeczne szczeble i listki na brzegach."""
    w, h = 36, 84
    image = canvas(w, h)
    ys, xs = np.mgrid[0:h, 0:w]
    bulge = 13.5 + 1.8 * np.cos((ys - h / 2) / h * np.pi * 2)
    deck = (np.abs(xs - 17.5) <= bulge) & (ys > 1) & (ys < h - 2)
    planks = 0.66 - 0.34 * ((ys % 7) / 6) + 0.1 * np.sin(xs * 1.7 + (ys // 7) * 2.1)
    image[deck] = tone(["3a2a1c", "6b5230", "94783f", "bfa35a", "e2cd84"], planks)[deck]
    image[deck & (ys % 7 == 6)] = rgba("2c2018")
    for side in (-1, 1):
        rail = 17.5 + side * (bulge + 0.6 + 1.2 * np.sin(ys / 5.0 + side))
        vine = (np.abs(xs - rail) <= 2.1) & (ys > 0) & (ys < h - 1)
        image[vine] = tone(LEAF, 0.62 - side * (xs - rail) * 0.12 + 0.14 * np.sin(ys * 0.9))[vine]
    outline(image, "121c14")
    for y in range(6, h - 8, 13):
        stamp(image, leaf("left"), 0, y)
        stamp(image, leaf("right"), w - 6, y + 6)
    return image


def side_bridge() -> np.ndarray:
    """Ten sam most, gdy droga biegnie w bok: z boku widać też jego grubość."""
    image = np.rot90(seed_bridge()).copy()
    shape = image[..., 3] > 0
    result = canvas(image.shape[1], image.shape[0] + 3)
    under = np.roll(np.pad(shape, ((0, 3), (0, 0))), 3, 0)
    result[under] = rgba("121c14")
    stamp(result, image, 0, 0)
    return result


def needle() -> np.ndarray:
    return rows(["..swwws", "sswwwww", "..swwws"], {"s": "8a7fb0", "w": "f4f0ff"})


def sprout(kind: int) -> np.ndarray:
    """Młode pędy na podłodze."""
    image = canvas(16, 16)
    stems = [[(8, 8, 0)], [(5, 9, -1), (10, 7, 1)], [(4, 10, -1), (8, 6, 0), (12, 9, 1)]][kind]
    for x, top, lean in stems:
        for y in range(top, 15):
            image[y, x - round(lean * (y - top) / 6)] = rgba(LEAF[2])
        stamp(image, leaf("up"), x - 2, top - 5)
        if kind != 1:
            stamp(image, leaf("left"), x - 6, top + 1)
            stamp(image, leaf("right"), x + 1, top + 2)
    return image


def moon_flower() -> np.ndarray:
    art = ["..w...", ".wyw..", "..w.w.", "..gwyw", "..g.w.", ".gg.g.", "..ggg.", "..g..."]
    return rows(art, {"w": PETAL[3], "y": GOLD[3], "g": LEAF[2]})


def arch() -> np.ndarray:
    """Brama z dwóch splecionych korzeni: przejście środkiem, szerokie na trzy kratki."""
    w, h = 112, 84
    image = canvas(w, h)
    ys, xs = np.mgrid[0:h, 0:w]
    middle = w / 2 - 0.5
    outer = 1 - ((xs - middle) / 54) ** 2 - ((h - 2 - ys) / 80.0) ** 2
    inner = 1 - ((xs - middle) / 26) ** 2 - ((h - 2 - ys) / 56.0) ** 2
    wood = (outer >= 0) & (inner < 0) & (ys < h - 1)
    along = np.arctan2(h - ys, xs - middle)
    across = (np.hypot((xs - middle) / 54, (h - ys) / 80.0) - 0.62) / 0.38
    strands = np.sin(across * 9 + np.sin(along * 5) * 1.6 + along * 3)
    value = 0.42 + 0.34 * strands + 0.24 * (across - 0.4) - 0.18 * (xs - middle) / 54
    image[wood] = tone(BARK, value)[wood]
    outline(image, BARK[0])
    for i in range(26):
        angle = 0.12 + (np.pi - 0.24) * rng.random()
        ring = 0.7 + 0.32 * rng.random()
        x, y = middle + np.cos(angle) * 54 * ring, h - np.sin(angle) * 80 * ring
        stamp(image, leaf(["up", "left", "right"][i % 3]), round(x) - 2, round(y) - 3)
    for x, length in ((36, 14), (47, 9), (64, 11), (74, 17)):
        start = np.nonzero(image[:, x, 3])[0]
        base = start[start < h - 20].max() if (start < h - 20).any() else 10
        for y in range(base, base + length):
            image[y, x + (y // 4) % 2] = rgba(LEAF[2 + (y // 2) % 2])
    return image


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    save(plate(False), "root_plate")
    save(plate(True), "root_plate_pressed")
    save(glow(56, (150, 190, 70), 0.55), "glow_leaf")
    save(glow(144, (120, 110, 190), 0.5), "glow_flower")
    for number in (1, 2):
        save(young_roots(number), f"young_roots_{number}")
    save(root_lever(), "root_lever")
    save(crevice(), "crevice")
    save(flower_bud(), "light_flower")
    save(np.hstack([flower_open(i) for i in range(4)]), "light_flower_open")
    save(seed_pod(), "seed_pod")
    save(seed_afloat(), "seed_afloat")
    save(beam(), "root_beam")
    save(seed_bridge(), "seed_bridge")
    save(side_bridge(), "seed_bridge_side")
    save(needle(), "needle")
    for kind in range(3):
        save(sprout(kind), f"sprout_{kind + 1}")
    save(moon_flower(), "moon_flower")
    save(arch(), "root_arch")
    for name, art in ORDER_SIGNS.items():
        marker(art).save(MARKERS / f"{name}.png")


if __name__ == "__main__":
    main()
