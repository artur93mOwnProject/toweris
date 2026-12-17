"""Rysuje drewniany mostek (48x32, poziomy) z desek w palecie płotu i drogowskazu.

Użycie: python3 tools/art/make_bridge.py assets/objects/village/bridge.png
"""
import sys
from PIL import Image

OUT = (0x3c, 0x26, 0x19, 255)
DARK = (0x6e, 0x43, 0x26, 255)
MID = (0x77, 0x47, 0x28, 255)
PLANK = (0xb3, 0x74, 0x3c, 255)
LIGHT = (0xf9, 0xc3, 0x8b, 255)
W, H = 48, 32
im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
px = im.load()

def rect(x0, y0, x1, y1, c):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px[x, y] = c

# pokład: y 8..23, deski pionowe po 4 px (3 jasne + 1 ciemna szczelina)
rect(0, 8, W - 1, 23, OUT)            # obrys
rect(0, 9, W - 1, 22, PLANK)
for x in range(0, W):
    if x % 4 == 3:
        rect(x, 9, x, 22, MID)
    if x % 4 == 0:
        rect(x, 9, x, 9, LIGHT)
for x in range(0, W, 8):               # sęki
    px[x + 1, 15] = DARK
    px[x + 5, 18] = DARK
rect(0, 22, W - 1, 22, DARK)           # cień pod krawędzią
# belki podporowe pod pokładem (widać z przodu)
rect(0, 24, W - 1, 25, OUT)
rect(0, 24, W - 1, 24, DARK)
# poręcz tylna (górna) z słupkami
rect(0, 3, W - 1, 4, OUT)
rect(0, 4, W - 1, 4, PLANK)
for x in range(2, W, 14):
    rect(x, 1, x + 2, 8, OUT)
    rect(x + 1, 2, x + 1, 7, PLANK)
    px[x + 1, 2] = LIGHT
# poręcz przednia (dolna)
rect(0, 25, W - 1, 28, OUT)
rect(0, 26, W - 1, 27, PLANK)
rect(0, 26, W - 1, 26, LIGHT)
for x in range(2, W, 14):
    rect(x, 23, x + 2, 31, OUT)
    rect(x + 1, 24, x + 1, 30, PLANK)
    px[x + 1, 24] = LIGHT
im.save(sys.argv[1])
