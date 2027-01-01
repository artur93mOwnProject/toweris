"""Miejsca w dali: stolica Wakaba z obozem kandydatów i kilka zagadek w nieodkrytych krainach [?]."""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

from .canvas import ROCK, TILE, Canvas, rgb

OBJECTS = Path("assets/objects")
CITY = (106.3, 72.6)  # środek stolicy w kratkach
CITY_RADIUS = (84, 51)  # półosie murów w pikselach
HOUSE_SCALE = 4.5
# Domy stolicy: [plik, x, y stopy względem środka w pikselach]
HOUSES = [
    ("house_blue", -47, -21), ("house_miners", -23, -32), ("house_red", 36, -30), ("house_ochre", 54, -18), ("house_plum", -65, -4),
    ("house_wood", 68, 0), ("house_jeweller", 45, 5), ("house_red", -43, 4), ("house_miners", 63, 21), ("house_blue", 40, 26),
    ("house_ochre", 20, 35), ("house_wood", -20, 39),
]
INK = [42, 26, 24, 255]
BONE = ["6b5644", "b39f80", "ddcfae", "f6efd8"]


def shrink(path: Path, scale: float, colors: int = 14) -> np.ndarray:
    """Miniatura dużego obiektu: piksel bierze kolor najbliższy średniej swojego pola, na końcu ciemny kontur."""
    a = np.array(Image.open(path).convert("RGBA")).astype(float)
    a = a[np.any(a[..., 3] > 0, 1)][:, np.any(a[..., 3] > 0, 0)]
    h, w = int(a.shape[0] / scale), int(a.shape[1] / scale)
    small = np.zeros((h, w, 4), np.uint8)
    for y in range(h):
        for x in range(w):
            block = a[int(y * scale):int((y + 1) * scale), int(x * scale):int((x + 1) * scale)].reshape(-1, 4)
            seen = block[block[:, 3] > 128][:, :3]
            if len(seen) > len(block) * 0.5:
                mean = seen.mean(0)
                small[y, x] = [*(seen[((seen - mean) ** 2).sum(1).argmin()] * 0.6 + mean * 0.4), 255]
    small[..., :3] = np.array(Image.fromarray(small[..., :3]).quantize(colors, dither=0).convert("RGB"))
    return outlined(small)


def outlined(part: np.ndarray) -> np.ndarray:
    padded = np.pad(part.astype(int), ((1, 1), (1, 1), (0, 0)))
    solid = padded[..., 3] > 0
    padded[ndimage.binary_dilation(solid) & ~solid] = INK
    return padded


def drawn(rows: list[str], colors: dict[str, str]) -> np.ndarray:
    """Mały rysunek z liter: każda litera to kolor, kropka to przezroczystość."""
    part = np.zeros((len(rows), max(map(len, rows)), 4), int)
    for y, row in enumerate(rows):
        for x, letter in enumerate(row):
            if letter in colors:
                part[y, x] = [*rgb([colors[letter]])[0], 255]
    return outlined(part)


def _put(canvas: Canvas, part: np.ndarray, x: float, foot: float, shadow: int = 3) -> None:
    before = canvas.blocked.copy()
    canvas.stamp(part, int(x), int(foot))
    canvas.shadow(canvas.blocked & ~before, shadow)


def capital(canvas: Canvas) -> None:
    cx, cy = int(CITY[0] * TILE), int(CITY[1] * TILE)
    ys, xs = np.mgrid[0:canvas.shape[0], 0:canvas.shape[1]]
    ring = np.hypot((xs - cx) / CITY_RADIUS[0], (ys - cy) / CITY_RADIUS[1])
    ground = ring < 1
    canvas.water &= ~ground
    canvas.image[ground] = canvas.pick(["b98f5e", "cda873", "dcbc88", "e8cf9f"], canvas.noise("paving", 6) * 0.7 + 0.2, 0.4)[ground]
    green = ground & (canvas.noise("city green", 17) > 0.60) & (ring > 0.3)
    canvas.image[green] = canvas.pick(["4d9133", "5d9e33", "72ae32"], canvas.noise("city lawn", 5), 0.3)[green]
    canvas.blocked |= ground
    _wall(canvas, ring, ys < cy, cx, cy)
    parts = [(foot, x, shrink(OBJECTS / "wakaba" / f"{name}.png", HOUSE_SCALE)) for name, x, foot in HOUSES]
    parts.append((-12, 6, shrink(OBJECTS / "wakaba/guild_hall.png", 3.7, 18)))
    parts.append((24, -8, shrink(OBJECTS / "wakaba/root_ring.png", 7.4)))
    for x in (-34, 18):
        parts.append((27, x, drawn(["r.", "rr", "rr", "w.", "w.", "w.", "w.", "w.", "w.", "w."], {"r": "d8402f", "w": "c98f5a"})))
    tree = np.array(Image.open("art/pixellab/world/paint/tree_0.png").convert("RGBA")).astype(int)
    parts += [(foot, x, tree) for foot, x in ((-30, -54), (14, -59), (35, 53), (-7, 31), (42, 0), (-39, 14))]
    for foot, x, part in sorted(parts, key=lambda p: p[0]):
        low = canvas.image[cy + foot - 2:cy + foot + 2, cx + x - part.shape[1] // 2 + 1:cx + x + part.shape[1] // 2 + 2]
        low[:] = (low * [0.72, 0.72, 0.78]).astype(int)
        canvas.stamp(part, cx + x, cy + foot)
    _wall(canvas, ring, ys >= cy, cx, cy)
    canvas.shadow(canvas.blocked & (ring < 1.25), 4)


def _wall(canvas: Canvas, ring: np.ndarray, half: np.ndarray, cx: int, cy: int) -> None:
    """Niski mur z jasnego kamienia, baszty pod zielonymi dachami i brama od południa."""
    foot = (np.abs(ring - 1) < 0.022) & half
    wall = foot.copy()
    for step in range(1, 9):
        wall |= np.roll(foot, -step, 0)
    ys, xs = np.nonzero(wall)
    brick = ((xs + (ys // 3 % 2) * 3) % 6 == 0) | (ys % 3 == 0)
    canvas.image[ys, xs] = np.where(brick[:, None], rgb(["a89a8a"]), rgb(["d3c6b2"]))
    crest = wall & ~np.roll(wall, 1, 0)
    canvas.image[crest] = rgb(["f1e8d6"])[0]
    canvas.image[wall & ~np.roll(wall, -1, 0)] = rgb(["5a4a48"])[0]
    canvas.blocked |= wall
    tower = drawn(["....g....", "...gGg...", "..gGGgg..", ".gGGGggg.", "gGGGggggg", ".sSSSsss.", ".sSwSsss.", ".sSwSsss.", ".sSSSsss.",
                   ".sSSSsss.", ".sSSSsss.", ".sSSSsss.", ".sSSSsss."],
                  {"g": "2f7a4a", "G": "57a860", "s": "b3a593", "S": "e6dbc7", "w": "3b3040"})
    south = half[cy + 5, cx]
    for angle in ((20, 52, 128, 160) if south else (200, 235, 270, 305, 340)):
        a = np.deg2rad(angle)
        canvas.stamp(tower, int(cx + np.cos(a) * CITY_RADIUS[0]), int(cy + np.sin(a) * CITY_RADIUS[1]) + 3)
    if south:
        gate = drawn(["gg...........gg", "gGg.........gGg", "GGgg.......GGgg", "sSsggggggggggSs", "sSsGGGGGGGGGgSs", "sSsssssssssssSs",
                      "sSssddddddddsSs", "sSsddddddddddSs", "sSsddddddddddSs", "sSsddddddddddSs", "sSsddddddddddSs", "sSsddddddddddSs"],
                     {"g": "2f7a4a", "G": "57a860", "s": "b3a593", "S": "e6dbc7", "d": "4a2a1e"})
        canvas.stamp(gate, cx, cy + CITY_RADIUS[1] + 3)


def _arch_only(gate: np.ndarray) -> np.ndarray:
    """Brama bez pnia dookoła: łuk z futryną i kępki u progu, resztę ściany daje sam korzeń."""
    y, x = np.mgrid[0:gate.shape[0], 0:gate.shape[1]]
    arch = (np.hypot((x - 23.5) / 14.5, (y - 25) / 16) < 1) | ((np.abs(x - 23.5) < 14.5) & (y >= 25))
    part = gate.copy()
    part[~(arch | (y >= 39))] = 0
    return part


def camp(canvas: Canvas) -> None:
    """Obóz kandydatów po drugiej stronie korzenia i brama, którą się tu wychodzi."""
    gate = np.array(Image.open(OBJECTS / "world/root_gate.png").convert("RGBA")).astype(int)
    _put(canvas, _arch_only(gate), 105.3 * TILE, 87.2 * TILE, 1)  # sam otwór, w ścianie korzenia
    for name, x, foot in (("tent_blue", 111.2, 85.6), ("tent_sand", 114.0, 86.6), ("tent_blue", 113.4, 89.4)):
        _put(canvas, shrink(OBJECTS / f"camp/{name}.png", 3.6), x * TILE, foot * TILE)
    fire = drawn(["..y..", ".yo..", ".oyo.", "ooyro", "bbbbb"], {"y": "ffe27a", "o": "f59a3a", "r": "d8402f", "b": "5a3a28"})
    _put(canvas, fire, 112.4 * TILE, 87.3 * TILE, 1)


def lighthouse(canvas: Canvas, x: float, foot: float) -> None:
    rows = ["....r....", "...rrr...", "..rrRrr..", "..kyyyk..", "..kyYyk..", ".kkkkkkk."] + ["..wWWww.."] * 5 + ["..rRRrr.."] * 5 \
        + [".wwWWWww."] * 6 + [".rrRRRrr."] * 5 + ["wwwWWWwww"] * 5 + ["ssssSssss"]
    _put(canvas, drawn(rows, {"r": "b5352c", "R": "e0604a", "k": "3b3040", "y": "ffd95a", "Y": "fff7c8", "w": "c9c2ba", "W": "fbf6ea",
                              "s": "7a6d66", "S": "bdb0a0"}), x * TILE, foot * TILE)


def ribs(canvas: Canvas, x: float, foot: float) -> None:
    """Szkielet olbrzyma na pustkowiu: łuki żeber coraz mniejsze ku ogonowi i czaszka."""
    part = np.zeros((44, 104, 4), int)
    yy, xx = np.mgrid[0:44, 0:104]
    for i, (cx, size) in enumerate(((34, 18), (47, 19), (60, 17), (72, 14), (83, 10), (92, 7))):
        for turn, tone in ((-1, 1), (1, 2)):  # dalsze żebro ciemniejsze
            arc = np.hypot((xx - cx - turn * 2) / (size * 0.42), (yy - 42) / (size * 1.9))
            on = (np.abs(arc - 1) < 1.6 / (size * 0.42)) & (yy < 42) & ((xx > cx) if turn > 0 else (xx <= cx))
            part[on] = [*rgb([BONE[tone]])[0], 255]
            part[on & (np.abs(arc - 1) < 0.10) & (turn > 0)] = [*rgb([BONE[3]])[0], 255]
    skull = np.hypot((xx - 13) / 12, (yy - 31) / 9) < 1
    jaw = (np.abs(xx - 9) < 8) & (np.abs(yy - 38) < 4)
    part[skull | jaw] = [*rgb([BONE[2]])[0], 255]
    part[skull & (yy < 29) & (xx < 16)] = [*rgb([BONE[3]])[0], 255]
    part[(np.hypot(xx - 14, yy - 31) < 3.2) | ((yy == 37) & (xx < 17) & (xx > 2)) | ((yy > 37) & (yy < 41) & (xx < 16) & (xx % 4 == 1) & jaw)] = [59, 40, 46, 255]
    _put(canvas, outlined(part), x * TILE, foot * TILE, 4)


def wreck(canvas: Canvas, x: float, foot: float) -> None:
    """Wrak na mieliźnie: przechylony kadłub i złamany maszt z resztką żagla."""
    rows = [
        "...........m..............", "..........mm..............", "..........mmcc............", ".........mmccccc..........",
        ".........m.cccccc.........", "........mm.ccc.ccc........", "........m..cc...c.........", ".......mm..c..............",
        "l......m..................", "bl.....m..........m.......", "bbl...mm.........mm....l..", "bBbllllmllllllllmmllllbl..",
        ".bBBBBBBBBBBBBBBBBBBBBb...", ".bbbbbkkbbbbbkkkbbbbBb....", "..bBBBkkBBBBBkkkBBBBb.....", "...bbbbbbbbbbkkbbbbb......",
        "....bBBBBBBBBBBBBBb.......",
    ]
    _put(canvas, drawn(rows, {"m": "8a5a34", "c": "e9dfc4", "l": "c98f5a", "b": "4f2f20", "B": "7a4a2c", "k": "1f1520"}), x * TILE, foot * TILE, 0)


def frozen_tower(canvas: Canvas, x: float, foot: float) -> None:
    """Samotna wieża pośród zamarzniętego jeziora: w oknie pali się światło."""
    ys, xs = np.mgrid[0:canvas.shape[0], 0:canvas.shape[1]]
    ice = np.hypot((xs - x * TILE) / 74, (ys - foot * TILE + 4) / 34) + (canvas.noise("ice", 18) - 0.5) * 0.4 < 1
    ice &= ~canvas.blocked & canvas.snow
    glint = canvas.noise("ice glint", 9, (0.5, 3.0))
    canvas.image[ice] = canvas.pick(["5f9fd0", "7db9e0", "9fd2ee", "c6e8f7"], glint, 0.2)[ice]
    canvas.image[ice & ~np.roll(ice, 2, 0)] = rgb(["4a7fb4"])[0]
    rows = ["w.w...w.w", "wwwwwwwww", "sssSSssss", ".ssSSsss.", ".ssSSsss.", ".ssyYsss.", ".ssyYsss.", ".ssSSsss."] + [".ssSSsss."] * 9 \
        + ["sssSSssss"] * 5 + ["wwwwwwwww"]
    _put(canvas, drawn(rows, {"w": "f4f9fd", "s": "56608a", "S": "8794bd", "y": "ffb84a", "Y": "fff0a0"}), x * TILE, foot * TILE, 5)


def stone_circle(canvas: Canvas, x: float, y: float) -> None:
    """Krąg menhirów na północnym zachodzie; jeden świeci."""
    rng = canvas.rng("menhirs")
    spots = sorted(((np.sin(a) * 24, np.cos(a) * 40, i) for i, a in enumerate(np.linspace(0, 2 * np.pi, 10)[:-1])))
    for dy, dx, i in spots:
        tall = int(rng.integers(11, 18))
        rows = [".SSs.", "SSSss"] + ["SSsss"] * tall
        colors = {"S": ROCK[5], "s": ROCK[3]} if i != 4 else {"S": "a8f0e4", "s": "4fb8b8"}
        _put(canvas, drawn(rows, colors), x * TILE + dx, y * TILE + dy, 4)


def farm(canvas: Canvas, x: float, foot: float) -> None:
    part = np.array(Image.open("art/pixellab/world/icons/farm.png").convert("RGBA")).astype(int)
    _put(canvas, part, x * TILE, foot * TILE, 1)


def mysteries(canvas: Canvas) -> None:
    from .coast import islet
    rng = canvas.rng("far islands")
    for x, y, size in ((24.5, 104.5, 24), (33.0, 109.0, 13), (148.5, 26.0, 15), (12.0, 26.0, 20)):
        islet(canvas, int(x * TILE), int(y * TILE), size, rng, True)
    lighthouse(canvas, 24.3, 104.7)
    wreck(canvas, 53.6, 111.5)
    ribs(canvas, 124.0, 44.0)
    frozen_tower(canvas, 80.0, 37.0)
    stone_circle(canvas, 40.2, 32.5)
    farm(canvas, 36.0, 53.0)
    farm(canvas, 115.4, 79.6)
