"""Przebarwia zimne, szare kamienie na szarobrązowy kamień malowanych skał (ROCK w paint_places.py).

Rusza tylko chłodne szarości, więc mech zostaje, a ponowne uruchomienie nic nie zmienia.

Uruchomienie: python3 tools/art/warm_stones.py plik.png [...]
"""
import sys

import numpy as np
from PIL import Image

ROCK = np.array([[0x2b, 0x26, 0x22], [0x4a, 0x41, 0x39], [0x6b, 0x5f, 0x53], [0x8d, 0x80, 0x72], [0xad, 0xa0, 0x8f], [0xcf, 0xc5, 0xb4]])
LIFT = 1.25  # stare głazy są ciemniejsze niż skały
MAX_COLOR = 45  # większa różnica kanałów to już mech albo woda

for path in sys.argv[1:]:
    image = np.array(Image.open(path).convert("RGBA")).astype(int)
    color = image[..., :3]
    light = color.mean(axis=-1)
    cold = (image[..., 3] > 0) & (np.ptp(color, axis=-1) < MAX_COLOR) & (color[..., 2] >= color[..., 0]) & (light > 34) & (light < 175)
    tones = ROCK.mean(axis=1)
    lifted = (light * LIFT).clip(tones[0], tones[-1])
    warm = np.stack([np.interp(lifted, tones, ROCK[:, i]) for i in range(3)], axis=-1)
    color[cold] = warm[cold].round()
    Image.fromarray(image.astype(np.uint8)).save(path, optimize=True)
    print(path, int(cold.sum()), "pikseli")
