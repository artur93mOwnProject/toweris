"""Maluje Starego Splota (strażnik labiryntu): klatki assets/sprites/monster_root_guardian/ i zasób SpriteFrames.

Uruchomienie z katalogu projektu: python3 tools/art/paint_guardian.py, potem dwa razy --import.
Szkielet: dwie wielkie ręce z korzeni oparte o ziemię, garb porośnięty mchem, maska ze starego drewna i bursztynowy rdzeń
w piersi za żebrami z korzeni. Pose przesuwa punkty szkieletu, więc ruchy to ta sama postać, a nie nowy rysunek.
"""
import sys
from dataclasses import dataclass, replace
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
from root_rig import AMBER, BARK, MOSS, OLD, Canvas, rgb, save_frames, write_sprite_frames  # noqa: E402

SPRITE = "monster_root_guardian"
OUT = Path("assets/sprites") / SPRITE
W, H = 136, 104
CX, GROUND = 68, 101
RISE = 7  # tyle pikseli nad rysunkiem na rogi


@dataclass
class Pose:
    sink: float = 0      # o ile cały tułów niżej
    lean: float = 0      # o ile tułów w bok
    left: tuple = (0, 0)   # przesunięcie lewej pięści (ekranowej)
    right: tuple = (0, 0)
    head: tuple = (0, 0)
    glow: int = 1        # jasność rdzenia: 0 zgasły, 1 tli się, 2 świeci, 3 rozbłysk
    open: float = 0      # rozchylenie żeber: 0 zamknięte, 1 rdzeń na wierzchu
    eyes: int = 1        # 0 zgasłe, 1 zwykłe, 2 płoną
    dig: float = 0       # pięści wbite w ziemię


def is_raised(pose: Pose, side: int) -> bool:
    return (pose.left if side < 0 else pose.right)[1] < -24


def arm(c: Canvas, side: int, pose: Pose) -> None:
    """Ręka: bark, łokieć na zewnątrz, pięść z palcami-korzeniami na ziemi."""
    dx, dy = pose.left if side < 0 else pose.right
    x = lambda v: CX + side * v
    shoulder = (x(25) + pose.lean, 38 + pose.sink + RISE)
    fist = (x(41) + dx, 80 + dy + pose.dig + RISE)
    elbow = (max(shoulder[0], fist[0]) + 4 if side > 0 else min(shoulder[0], fist[0]) - 4, (shoulder[1] + fist[1]) / 2 - 2)
    raised = is_raised(pose, side)
    if raised:  # łokieć zgięty na zewnątrz, pięść nad barkiem
        elbow = (shoulder[0] + side * 17, max((shoulder[1] * 1.6 + fist[1]) / 2.6 + 9, shoulder[1] - 4))
    c.tube([(shoulder[0] - side * 3, shoulder[1] - 1, 13), (*elbow, 9), (fist[0], fist[1] - 5, 8)], seed=side + 3, grooves=3)
    # skręcony korzeń wokół ramienia
    c.tube([(shoulder[0] + side * 9, shoulder[1] - 6, 3), (elbow[0] - side * 6, elbow[1] - 4, 3.2),
            (elbow[0] + side * 3, elbow[1] + 9, 2.8), (fist[0] - side * 7, fist[1] - 3, 2)], OLD, grooves=0, lift=0.5)
    c.blob(fist[0], fist[1] - 1, 13 if raised else 10.5, 11.5 if raised else 8.5, BARK, lift=0.2, power=2.4)
    if raised:  # zaciśnięta pięść: cztery kłykcie, zawinięte palce i kciuk w poprzek
        for i, spread in enumerate((-9, -3, 3, 9)):
            low = 2 - abs(spread) * 0.25
            c.tube([(fist[0] + spread, fist[1] - 5 - low, 3.8), (fist[0] + spread * 1.08, fist[1] + 1 + low, 3.4)], grooves=0, lift=0.7 - 0.3 * i)
        c.tube([(fist[0] + side * 11, fist[1] + 7, 3.4), (fist[0] + side * 3, fist[1] + 7, 3.4), (fist[0] - side * 5, fist[1] + 5, 2.4)],
               grooves=0, lift=0.3)
        for spread in (-7, 1, 8):  # zadziory
            c.tube([(fist[0] + spread, fist[1] - 9, 2), (fist[0] + spread * 1.5, fist[1] - 15, 0.6)], OLD, grooves=0, lift=0.6)
        return
    for i, (spread, long) in enumerate(((-9, 9), (-4, 13), (2, 14), (8, 11))):
        flare = spread + np.sign(spread) * 5 + (2 if i == 2 else 0)
        tip = min(fist[1] + long, GROUND - (i in (0, 3)))
        knuckle = min(fist[1] + long * 0.45, tip - 2)
        c.tube([(fist[0] + spread * 0.7, fist[1] + 1, 3.4), (fist[0] + spread * 1.05, knuckle, 2.9), (fist[0] + flare, tip, 0.9)],
               grooves=0, lift=0.5 - 0.25 * i)
    if pose.dig:
        dirt(c, fist[0])


def dirt(c: Canvas, x: float) -> None:
    """Rozkopana ziemia tam, gdzie korzenie wchodzą pod podłogę."""
    for dx, r in ((-13, 3.0), (-7, 4.2), (0, 4.8), (7, 4.2), (13, 3.0)):
        c.blob(x + dx, GROUND - r * 0.5, r + 1.5, r, ["241410", "3a2018", "56331f", "74492a", "946238", "b07c4a"], edge="241410", lift=-0.2)


def antler(c: Canvas, side: int, x: float, y: float) -> None:
    """Gałąź-róg z odrostami i liśćmi."""
    c.tube([(x, y, 3.6), (x + side * 9, y - 8, 3), (x + side * 12, y - 17, 2.3), (x + side * 20, y - 24, 1.1)], OLD, grooves=0, lift=0.4)
    c.tube([(x + side * 11, y - 13, 2), (x + side * 19, y - 13, 1.6), (x + side * 24, y - 17, 0.9)], OLD, grooves=0, lift=0.4)
    c.tube([(x + side * 10, y - 11, 1.9), (x + side * 6, y - 20, 1.5), (x + side * 8, y - 27, 0.8)], OLD, grooves=0, lift=0.4)
    for lx, ly in ((20, -25), (24, -18), (8, -28), (16, -14)):
        leaf(c, x + side * lx, y + ly, side)


def leaf(c: Canvas, x: float, y: float, side: int) -> None:
    x, y = round(x), round(y)
    c.dots(MOSS[2], [(x, y), (x + side, y), (x + side, y - 1), (x + 2 * side, y - 1), (x, y + 1), (x + side, y + 1)])
    c.dots(MOSS[4], [(x + side, y - 2), (x + 2 * side, y - 2), (x, y - 1)])
    c.dots(MOSS[1], [(x + 2 * side, y), (x + side, y + 1)])


def core(c: Canvas, x: float, y: float, pose: Pose) -> None:
    """Bursztyn w wydrążonej piersi; im mocniej świeci, tym jaśniejsze jest też drewno wokół."""
    rx, ry = 13 + 2 * pose.open, 13 + pose.open
    nx, ny = (c.xs - x) / rx, (c.ys - y) / ry
    hollow = nx ** 2 + ny ** 2 <= 1
    c.color[hollow] = rgb("1f0a10")
    if pose.glow >= 2:
        halo = (nx ** 2 + ny ** 2 <= 1.0) & (nx ** 2 + ny ** 2 > 0.62)
        c.color[halo] = rgb("8a3510" if pose.glow == 2 else "d06a18")
    size = 8.5 + 1.5 * pose.open + (1 if pose.glow == 3 else 0)
    # oszlifowana bryła: ośmiokąt z fasetami
    ax, ay = c.xs - x, c.ys - y
    gem = (np.abs(ax) + np.abs(ay) * 0.75 <= size * 1.18) & (np.abs(ax) <= size * 0.86) & (np.abs(ay) <= size * 1.12)
    tone = np.full(gem.shape, 2)
    tone[ax + ay * 0.6 < -size * 0.35] = 3
    tone[ax + ay * 0.6 > size * 0.45] = 1
    tone[(np.abs(ax) <= size * 0.4) & (np.abs(ay) <= size * 0.5)] = 3
    tone[(np.abs(ax + 1) <= size * 0.22) & (np.abs(ay + 1) <= size * 0.32)] = 4
    tone = tone + {0: -2, 1: 0, 2: 1, 3: 2}[pose.glow]
    c.color[gem] = np.array([rgb(a) for a in AMBER])[tone.clip(0, 5)][gem]
    edge = gem & ~(np.roll(gem, 1, 0) & np.roll(gem, -1, 0) & np.roll(gem, 1, 1) & np.roll(gem, -1, 1))
    c.color[edge] = rgb(AMBER[0] if pose.glow < 2 else AMBER[1])
    if pose.glow:
        c.dots(AMBER[5], [(x - 4, y - 5), (x - 3, y - 5), (x - 4, y - 4)])


def ribs(c: Canvas, x: float, y: float, pose: Pose) -> None:
    """Korzenie-żebra spięte nad rdzeniem; przy otwarciu rozchodzą się na boki."""
    gap = pose.open * 11
    for side in (-1, 1):
        for i, dy in enumerate((-9, 0, 9)):
            reach = 1.5 - abs(dy) * 0.12 + gap
            c.tube([(x + side * 19, y + dy * 0.75 - 1, 3.4), (x + side * (11 + gap * 0.4), y + dy * 1.05 + 1, 2.8),
                    (x + side * reach, y + dy * 0.85 + 2 + side * 1.5, 1.4)], grooves=0, lift=0.5 if side < 0 else 0.0)


def mask(c: Canvas, x: float, y: float, pose: Pose) -> None:
    """Twarz: maska ze starego drewna, ciężkie brwi, oczy z bursztynu, broda z korzonków."""
    for i, dx in enumerate((-9, -5, -1, 3, 7)):
        c.tube([(x + dx, y + 7, 2.6), (x + dx * 1.15 + (i % 2), y + 13 + 3 * (i % 2), 1.9), (x + dx * 0.9, y + 17 + 3 * (i % 2), 0.8)],
               OLD, grooves=0, lift=-0.2 if i > 2 else 0.4)
    c.blob(x, y, 14, 12.5, OLD, lift=0.7, power=2.6)
    x0, y0 = round(x), round(y)
    for side in (-1, 1):  # oczodoły i oczy
        for dx in range(3, 10):
            for dy in range(-1, 5):
                if (dx - 6) ** 2 / 12 + (dy - 1.5) ** 2 / 7 <= 1:
                    c.dots("1a0a0e", [(x0 + side * dx, y0 + dy)])
        if pose.eyes:
            bright = AMBER[3] if pose.eyes == 1 else AMBER[5]
            c.dots(bright, [(x0 + side * 6, y0 + 1), (x0 + side * 5, y0 + 1), (x0 + side * 5, y0 + 2), (x0 + side * 6, y0 + 2), (x0 + side * 7, y0 + 1)])
            c.dots(AMBER[2], [(x0 + side * 4, y0 + 2), (x0 + side * 7, y0 + 2)])
            if pose.eyes == 2:
                c.dots(AMBER[3], [(x0 + side * 8, y0), (x0 + side * 9, y0 - 1), (x0 + side * 8, y0 + 1), (x0 + side * 5, y0 + 3)])
        c.tube([(x + side * 13, y - 6, 2.4), (x + side * 7, y - 2.5, 2.6), (x + side * 1.5, y + 0.5, 1.8)], OLD, grooves=0, lift=1.0 if side < 0 else 0.4)
    c.tube([(x, y - 3, 1.8), (x, y + 3, 2.2), (x, y + 6, 1.8)], OLD, grooves=0, lift=1.0)
    c.dots("1a0a0e", [(x0 + dx, y0 + 8 + abs(dx) // 4) for dx in range(-6, 7)])  # usta: krzywa szpara


def paint(pose: Pose) -> Image.Image:
    c = Canvas(W, H)
    bx, by = CX + pose.lean, pose.sink + RISE
    for side in (-1, 1):
        antler(c, side, bx + side * 15, 24 + by)
    for side in (-1, 1):  # nogi: pęki korzeni
        c.tube([(bx + side * 13, 68 + by, 9), (CX + side * 17, 82 + RISE, 8), (CX + side * 19, GROUND - 3, 6)], seed=side, grooves=3, lift=-0.5)
        for dx in (-7, 0, 7):
            c.tube([(CX + side * 19 + dx * 0.6, GROUND - 6, 3), (CX + side * 19 + dx * 1.3, GROUND - 0.5, 1.3)], grooves=0, lift=-0.4)
    c.blob(bx, 50 + by, 31, 29, BARK, lift=-0.3, power=2.3)
    for i, (x1, x2, x3) in enumerate(((-24, -29, -13), (24, 29, 13), (-13, -21, -7), (13, 21, 7))):  # sploty tułowia
        c.tube([(bx + x1 * 0.7, 25 + by, 5), (bx + x2, 50 + by, 6), (bx + x3, 76 + by, 5)], seed=i, grooves=2, lift=0.2 if x1 < 0 else -0.4)
    core(c, bx, 60 + by, pose)
    ribs(c, bx, 60 + by, pose)
    for side in (1, -1):
        if not is_raised(pose, side):
            arm(c, side, pose)
    hump = c.tube([(bx - 27, 35 + by, 10), (bx - 11, 23 + by, 12), (bx + 11, 23 + by, 12), (bx + 27, 35 + by, 10)], seed=9, grooves=3)
    c.moss(c.ys < 52 + by, 0.62, 4)
    for side in (1, -1):
        if is_raised(pose, side):
            arm(c, side, pose)
    crystals(c, bx - 30, 25 + by)
    mask(c, bx + pose.head[0], 36 + by + pose.head[1], pose)
    cap = c.ys < 29 + by + pose.head[1]
    c.moss(cap & (np.abs(c.xs - bx - pose.head[0]) < 13), 0.75, 8)
    return c.finish()


def crystals(c: Canvas, x: float, y: float) -> None:
    vein = Image.open("assets/objects/hollow/amber_vein.png").convert("RGBA")
    c.paste(vein.crop((8, 5, 21, 26)), round(x), round(y - 10))


def idle(glow: int, eyes: int, opened: float) -> list:
    return [Pose(sink=k, head=(0, h), left=(0, 0), glow=glow + g, eyes=eyes, open=opened) for k, h, g in
            ((0, 0, 0), (1, 0, 0), (2, 1, 1), (2, 1, 1), (1, 1, 0), (0, 1, 0))]


RAISED = Pose(sink=1, lean=-3, right=(5, -67), head=(-1, 1), glow=2)
CLIPS = {
    "idle": idle(1, 1, 0),
    "idle_rage": idle(2, 2, 0.35),
    "raise": [RAISED, replace(RAISED, right=(5, -68), lean=-4), replace(RAISED, right=(6, -67), lean=-3, sink=2)],
    "dig": [Pose(sink=6, lean=k, dig=8, head=(0, 3), left=(3, 4), right=(-3, 4), glow=2) for k in (0, 1, 0, -1)],
    "flare": [Pose(sink=-1 + k, lean=0, head=(0, -4), left=(-1, 0), right=(1, 0), glow=g, open=1, eyes=2) for k, g in ((0, 2), (0, 3), (1, 3), (0, 2))],
    "broken": [Pose(sink=7 + k, head=(0, 6 + k), left=(-1, 5), right=(1, 5), glow=g, open=1, eyes=0) for k, g in ((0, 2), (1, 2), (1, 3), (0, 2))],
    "attack": [Pose(sink=2, lean=-2, right=(-2, -14)), Pose(sink=0, lean=-4, right=(3, -40), glow=2), replace(RAISED, right=(3, -69)),
               Pose(sink=3, lean=4, right=(9, -30), head=(2, 2), glow=2), Pose(sink=6, lean=6, right=(8, 7), head=(3, 5), glow=2),
               Pose(sink=5, lean=5, right=(8, 7), head=(3, 4)), Pose(sink=3, lean=2, right=(2, 2), head=(1, 2)), Pose(sink=1)],
    "cast": [Pose(sink=2, head=(0, 3), left=(4, -4), right=(-4, -4), glow=2, eyes=2, open=0.6),
             Pose(sink=3, head=(0, 4), left=(6, -8), right=(-6, -8), glow=3, eyes=2, open=0.8),
             Pose(sink=0, head=(0, -5), left=(-6, -48), right=(6, -48), glow=3, eyes=2, open=1.2),
             Pose(sink=0, head=(0, -5), left=(-7, -52), right=(7, -52), glow=3, eyes=2, open=1.2),
             Pose(sink=0, head=(0, -2), left=(-1, -14), right=(1, -14), glow=2, eyes=2, open=0.8), Pose(sink=1, glow=2, eyes=2, open=0.4)],
    "hurt": [Pose(sink=1, lean=-5, head=(-3, -2), eyes=0, glow=2, right=(-2, -4)), Pose(sink=2, lean=-4, head=(-3, 0), eyes=0, right=(-1, -2)),
             Pose(sink=2, lean=-2, head=(-1, 1)), Pose(sink=1)],
    "defeat": [Pose(sink=3, lean=-3, head=(-2, -2), eyes=2, glow=3, open=0.8), Pose(sink=6, lean=2, head=(2, 3), glow=3, open=1, eyes=2),
               Pose(sink=9, lean=0, head=(1, 6), glow=2, open=1), Pose(sink=14, head=(0, 8), left=(-1, 5), right=(1, 5), glow=1, open=1, eyes=0),
               Pose(sink=20, head=(0, 9), left=(-1, 6), right=(1, 6), glow=1, open=0.8, eyes=0),
               Pose(sink=25, head=(0, 8), left=(-1, 7), right=(1, 7), glow=0, open=0.6, eyes=0),
               Pose(sink=26, head=(0, 8), left=(-1, 7), right=(1, 7), glow=0, open=0.6, eyes=0)],
}
SPEEDS = {"idle": 5, "idle_rage": 8, "raise": 8, "dig": 10, "flare": 8, "broken": 5, "attack": 10, "cast": 8, "hurt": 10, "defeat": 8}
LOOPS = {"idle", "idle_rage", "raise", "dig", "flare", "broken"}


# Miniatura do kolejki tur 16x16: mech, maska i bursztynowe oczy (cała maska jest na to za duża).
FACE = """
..gggggggggggg..
.gGgGGgGgGGgGgg.
gGgggGggGgggGggg
ddwwddwwwwddwwdd
dwwwwddwwddwwwwd
dwkkkwddddwkkkwd
dwkaakkwwkkaakwd
dwkaaakwwkaaakwd
dwwkkkwwlwkkkwwd
dwwwwwwwlwwwwwwd
.dwwwwwwlwwwwwd.
.dwkkkkkkkkkkwd.
..dwwkwwwwkwwd..
..dw.dwddwd.wd..
...d..d..d..d...
................
""".split()
FACE_INKS = {"g": "4d9133", "G": "a5cb3f", "d": "3a201a", "w": "8f6a48", "l": "b18d62", "k": "1a0a0e", "a": "ffbe3c"}


def face() -> Image.Image:
    image = Image.new("RGBA", (16, 16))
    for y, row in enumerate(FACE):
        for x, mark in enumerate(row):
            if mark != ".":
                image.putpixel((x, y), rgb(FACE_INKS[mark]) + (255,))
    return image


def main() -> None:
    clips = {name: [paint(pose) for pose in poses] for name, poses in CLIPS.items()}
    save_frames(OUT, clips)
    clips["idle"][0].save(OUT / "south.png")
    face().save("assets/ui/turn_root_guardian.png")
    write_sprite_frames(Path("data/sprites/root_guardian_frames.tres"), SPRITE, clips, SPEEDS, LOOPS)


if __name__ == "__main__":
    main()
