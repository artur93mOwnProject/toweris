"""Wspólne czyszczenie klatek z PixelLab: zostaje postać, znikają białe błyski i luźne kreski ruchu."""
from PIL import Image

WHITE = 215


def is_white(pixel: tuple) -> bool:
    return pixel[3] > 0 and min(pixel[:3]) >= WHITE


def groups(cells: set) -> list[set]:
    """Spójne grupy pikseli (stykające się także rogami), od największej."""
    result, left = [], set(cells)
    while left:
        stack, group = [left.pop()], set()
        while stack:
            x, y = stack.pop()
            group.add((x, y))
            for near in [(x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)]:
                if near in left:
                    left.remove(near)
                    stack.append(near)
        result.append(group)
    return sorted(result, key=len, reverse=True)


def clean(image: Image.Image) -> Image.Image:
    """Zostawia ciało i białe piksele wewnątrz niego (oczy, zęby, połysk)."""
    image = image.convert("RGBA")
    opaque = {(x, y) for x in range(image.width) for y in range(image.height) if image.getpixel((x, y))[3]}
    white = {c for c in opaque if is_white(image.getpixel(c))}
    body = groups(opaque - white)[0]
    keep = set(body)
    for spot in groups(white):
        rim = {(x + i, y + j) for x, y in spot for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))} - spot
        if len(rim & body) >= 0.75 * len(rim):  # otoczone ciałem
            keep |= spot
    for part in groups(opaque - keep - white):  # np. źrenica albo ząb odcięte bielą
        near = {(x + i, y + j) for x, y in part for i in (-1, 0, 1) for j in (-1, 0, 1)}
        if near & (keep & white):
            keep |= part
    out = Image.new("RGBA", image.size)
    for c in keep:
        out.putpixel(c, image.getpixel(c))
    return out
