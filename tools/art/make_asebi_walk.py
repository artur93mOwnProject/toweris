"""Chód Asebiego z jego czterech postaw (assets/sprites/asebi/<kierunek>.png): nogi na zmianę, tułów lekko podskakuje.

Zapisuje klatki assets/sprites/asebi/walk/<kierunek>_<0-3>.png i data/sprites/asebi_frames.tres.
Uruchomienie: python3 tools/art/make_asebi_walk.py, potem --import
"""
from pathlib import Path

import numpy as np
from PIL import Image

DIR = Path("assets/sprites/asebi")
FRAMES = Path("data/sprites/asebi_frames.tres")
DIRECTIONS = ["north", "south", "west", "east"]
FRONT_LEGS = {"south": (34, (15, 21), (24, 31)), "north": (35, (15, 21), (23, 30))}  # rząd kolan, kolumny lewej i prawej nogi
SIDE_LEGS = {"east": (35, (19, 28), 1), "west": (35, (19, 28), -1)}  # rząd kolan, kolumny nogi, strona marszu
SPEED = 8.0
SHADE = 0.72


def shaded(part: np.ndarray) -> np.ndarray:
    dark = part.astype(float)
    dark[..., :3] *= SHADE
    return dark.astype(np.uint8)


def paste(image: np.ndarray, part: np.ndarray, x: int, y: int) -> None:
    h = min(part.shape[0], image.shape[0] - y)
    area, part = image[y:y + h, x:x + part.shape[1]], part[:h]
    seen = part[..., 3] > 0
    area[seen] = part[seen]


def front_step(still: np.ndarray, knee: int, legs: tuple, lifted: int, rise: int) -> np.ndarray:
    """Marsz przodem albo tyłem: podniesiona noga jest krótsza i w cieniu."""
    image = still.copy()
    left, right = legs[lifted]
    leg = still[knee:, left:right].copy()
    image[knee:, left:right] = 0
    paste(image, shaded(leg[rise:]), left, knee)
    return image


def side_step(still: np.ndarray, knee: int, columns: tuple, ahead: int, reach: int, lift: int) -> np.ndarray:
    """Marsz bokiem: bliższa noga o `reach` w przód, dalsza (w cieniu) tyle samo w tył i podniesiona o `lift`."""
    image = still.copy()
    leg = still[knee:, columns[0]:columns[1]].copy()
    image[knee:, columns[0]:columns[1]] = 0
    paste(image, shaded(leg[lift:]), columns[0] - ahead * reach, knee)
    paste(image, leg, columns[0] + ahead * reach, knee)
    return image


def bob(image: np.ndarray, knee: int) -> np.ndarray:
    """Tułów o piksel niżej, gdy nogi są rozstawione."""
    result = image.copy()
    result[1:knee + 1] = image[:knee]
    return result


def walk(direction: str) -> list[np.ndarray]:
    still = np.array(Image.open(DIR / f"{direction}.png").convert("RGBA"))
    if direction in FRONT_LEGS:
        knee, *legs = FRONT_LEGS[direction]
        return [bob(front_step(still, knee, legs, 0, 3), knee), front_step(still, knee, legs, 0, 1),
                bob(front_step(still, knee, legs, 1, 3), knee), front_step(still, knee, legs, 1, 1)]
    knee, columns, ahead = SIDE_LEGS[direction]
    return [bob(side_step(still, knee, columns, ahead, 3, 1), knee), side_step(still, knee, columns, ahead, 1, 2),
            bob(side_step(still, knee, columns, ahead, -3, 0), knee), side_step(still, knee, columns, ahead, -1, 2)]


def animation(name: str, textures: list[str]) -> str:
    frames = ", ".join(f'{{"duration": 1.0, "texture": ExtResource("{t}")}}' for t in textures)
    return f'{{"frames": [{frames}], "loop": true, "name": &"{name}", "speed": {SPEED}}}'


def main() -> None:
    (DIR / "walk").mkdir(exist_ok=True)
    resources, animations = [], []
    for direction in DIRECTIONS:
        resources.append((direction, f"{direction}.png"))
        animations.append(animation(f"idle_{direction}", [direction]))
        names = []
        for i, frame in enumerate(walk(direction)):
            Image.fromarray(frame).save(DIR / "walk" / f"{direction}_{i}.png")
            names.append(f"{direction}_{i}")
            resources.append((names[-1], f"walk/{direction}_{i}.png"))
        animations.append(animation(f"walk_{direction}", names))
    lines = [f'[ext_resource type="Texture2D" path="res://assets/sprites/asebi/{path}" id="{key}"]' for key, path in resources]
    FRAMES.write_text('[gd_resource type="SpriteFrames" format=3]\n\n' + "\n".join(lines)
                      + "\n\n[resource]\nanimations = [" + ", ".join(animations) + "]\n")


if __name__ == "__main__":
    main()
