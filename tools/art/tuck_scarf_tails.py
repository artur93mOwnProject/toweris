"""Chowa końce szalika bohatera za plecami w widoku z przodu (south): bez czerwonych „toporków” przy dłoniach.

W widoku south końce szalika wiszą po bokach pod dłońmi i wyglądają, jakby bohater coś trzymał
(decyzja projektanta 2026-12-10: bohater nie nosi broni). Skrypt czyści piksele po bokach nóg
poniżej dłoni i dorysowuje czarny kontur tam, gdzie postać straciła brzeg.

Użycie:
    python3 tools/art/tuck_scarf_tails.py <wejście.png> <wyjście.png> [<wejście.png> <wyjście.png> ...]
Np.:
    python3 tools/art/tuck_scarf_tails.py art/pixellab/hero_a/south.png assets/sprites/hero/south.png
"""

import sys

from PIL import Image

MIN_Y = 33  # pierwszy wiersz pod dłońmi: tu po bokach nóg czyścimy wszystko
TAIL_MIN_Y = 26  # od pasa w dół: po bokach ciała czyścimy czerwień szalika (w chodzie końce odstają wyżej)
LEFT_MAX_X = 17  # lewy koniec szalika: kolumny <= 17 (noga zaczyna się konturem w kolumnie 18)
RIGHT_MIN_X = 30  # prawy koniec szalika: kolumny >= 30 (noga kończy się konturem w kolumnie 29)
OUTER = 3  # tyle kolumn dalej od nóg (poza dłońmi) czyścimy wszystko już od pasa
RED_RATIO = 1.6  # czerwień szalika: R > 1.6 * G (skóra ma ok. 1.3, spodnie ok. 1.3)
RED_MIN = 80
OUTLINE = (5, 2, 1, 255)  # kolor konturu bohatera
DARK = 40  # piksel ciemniejszy niż to (suma kanałów / 3) liczy się jako kontur


def is_dark(p: tuple) -> bool:
    return p[3] > 0 and sum(p[:3]) / 3 < DARK


def is_scarf(p: tuple) -> bool:
    return p[3] > 0 and p[0] > RED_MIN and p[0] > RED_RATIO * p[1]


def is_side(x: int) -> bool:
    return x <= LEFT_MAX_X or x >= RIGHT_MIN_X


def tuck(img: Image.Image) -> Image.Image:
    out = img.convert("RGBA").copy()
    px = out.load()
    w, h = out.size
    for y in range(TAIL_MIN_Y, h):
        for x in range(w):
            outer = x <= LEFT_MAX_X - OUTER or x >= RIGHT_MIN_X + OUTER
            if outer or (is_side(x) and (y >= MIN_Y or is_scarf(px[x, y]))):
                px[x, y] = (0, 0, 0, 0)
    # osierocony kontur szalika: ciemny piksel z boku bez jasnego sąsiada (8 kierunków)
    src = out.copy().load()
    for y in range(TAIL_MIN_Y, h):
        for x in range(w):
            if is_side(x) and is_dark(src[x, y]) and not any(
                0 <= x + dx < w and 0 <= y + dy < h and src[x + dx, y + dy][3] and not is_dark(src[x + dx, y + dy])
                for dx in (-1, 0, 1) for dy in (-1, 0, 1)
            ):
                px[x, y] = (0, 0, 0, 0)
    # kontur: pusty piksel obok jasnego piksela postaci
    src = out.copy().load()
    for y in range(TAIL_MIN_Y - 1, h):
        for x in range(w):
            if src[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] and not is_dark(src[nx, ny]):
                    px[x, y] = OUTLINE
                    break
    _drop_loose_pixels(out)
    return out


def _drop_loose_pixels(img: Image.Image) -> None:
    """Usuwa resztki szalika: piksele niepołączone (8 kierunków) z postacią."""
    px = img.load()
    w, h = img.size
    start = next((x, y) for y in range(h // 2, h) for x in range(w // 2, w) if px[x, y][3])
    seen = {start}
    stack = [start]
    while stack:
        x, y = stack.pop()
        for dx in (-1, 0, 1):
            for dy in (-1, 0, 1):
                n = (x + dx, y + dy)
                if n not in seen and 0 <= n[0] < w and 0 <= n[1] < h and px[n][3]:
                    seen.add(n)
                    stack.append(n)
    for y in range(h):
        for x in range(w):
            if px[x, y][3] and (x, y) not in seen:
                px[x, y] = (0, 0, 0, 0)


def main() -> None:
    args = sys.argv[1:]
    if not args or len(args) % 2:
        print(__doc__)
        sys.exit(1)
    for src, dst in zip(args[::2], args[1::2]):
        tuck(Image.open(src)).save(dst)
        print("OK", dst)


if __name__ == "__main__":
    main()
