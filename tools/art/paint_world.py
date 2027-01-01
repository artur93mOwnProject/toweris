"""Maluje cały teren mapy świata na jednym obrazie (assets/world/painting.png) z układu kratek generatora.

Zasada: obraz mówi prawdę o kolizjach. Co wygląda na przeszkodę, stoi na zajętej kratce, a goła ziemia jest wolna.
Poszczególne rzeczy (brzeg, łąka, korzenie, góry, lasy, miejsca) malują moduły z tools/art/worldpaint/.

Uruchomienie: python3 tools/art/paint_world.py (układ zapisuje tools/maps/build_world.gd -- --force)
"""
import json
import sys
import time
from pathlib import Path

import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
from worldpaint import biomes, coast, cutouts, forests, meadow, minimap, mountains, places, roots  # noqa: E402
from worldpaint.canvas import CLIFF, PARTS, SEA, Canvas  # noqa: E402

OUTPUT = Path("assets/world/painting.png")
WATER = PARTS / "water.png"

CELLS = PARTS / "cells.json"
SOLID = 0.5  # tyle kratki zajmuje rysunek przeszkody w odległych krainach, żeby kratka była zajęta

# Ścieżki krainy 1 (do ruin, kwitnącego drzewa, na plażę, pod pień) i drogi odległych krain [?]; kratki, ułamki.
TRAILS = [
    [(61.5, 87.2), (60.6, 84.2), (61.3, 81.8), (62.5, 80.4)], [(49.0, 87.2), (49.9, 84.0), (49.6, 81.4), (50.6, 79.4)],
    [(60.0, 87.0), (61.0, 91.0), (60.2, 97.0), (62.0, 103.0), (68.0, 107.5), (70.0, 112.5)],
    [(76.0, 86.0), (78.0, 82.0), (79.0, 77.0), (77.5, 72.0), (80.0, 66.5)], [(41.0, 85.2), (37.5, 84.7), (31.0, 84.8), (25.0, 84.2)],
    [(36.0, 54.0), (30.0, 53.0), (33.5, 47.0), (36.0, 40.5), (39.5, 35.0)], [(80.0, 49.0), (81.0, 45.0), (79.5, 41.0), (80.0, 38.0)], [(118.0, 88.0), (117.0, 96.0), (113.0, 104.0)],
]
FAR_ROADS = [
    [(104.4, 87.2), (106.6, 88.0), (109.5, 88.2), (111.6, 87.2), (111.4, 83.2), (107.6, 79.4), (106.3, 75.7)],
    [(108.4, 80.2), (114.0, 81.5), (121.0, 85.0), (130.0, 84.5), (138.0, 83.0), (146.0, 81.0)],
]


def paint(canvas: Canvas) -> None:
    coast.carve(canvas, roots.sunken_cells(canvas))
    meadow.grass(canvas)
    coast.paint_sea(canvas)
    biomes.snow(canvas)
    biomes.waste(canvas)
    coast.beaches(canvas)
    coast.cliffs(canvas)
    coast.sea_rocks(canvas)
    meadow.roads(canvas, TRAILS, 3.6, trail=True)
    meadow.roads(canvas, FAR_ROADS, 6.5)
    meadow.roads(canvas, [canvas.layout["road"]], 10.0)
    meadow.fields(canvas)
    roots.paint(canvas)
    roots.bury(canvas)
    mountains.home(canvas)
    mountains.distant(canvas)
    places.capital(canvas)
    places.camp(canvas)
    places.mysteries(canvas)
    forests.paint(canvas)
    cutouts.spring(canvas, OUTPUT.parent / "spring_fall.png")
    for name in cutouts.TOWNS:
        cutouts.place(canvas, name)
    meadow.plants(canvas)


def save(canvas: Canvas) -> None:
    Image.fromarray(canvas.image.clip(0, 255).astype(np.uint8)).save(OUTPUT, optimize=True)
    Image.fromarray((canvas.water * 255).astype(np.uint8)).save(WATER)
    minimap.save(canvas)
    share = canvas.share(canvas.blocked)
    solid = (canvas.solid == -1) & (canvas.source != SEA) & (share > SOLID) & ~canvas.in_region("home")
    CELLS.write_text(json.dumps({"open": cutouts.bare_cells(canvas, CLIFF), "block": [[int(x), int(y)] for y, x in np.argwhere(solid)]}))


if __name__ == "__main__":
    start = time.time()
    world = Canvas(json.loads((PARTS / "layout.json").read_text()))
    paint(world)
    save(world)
    print("Zapisano", OUTPUT, f"{time.time() - start:.0f} s")
