"""Malowanie potworów z korzeni (strażnik labiryntu, korzonek): zaokrąglone korzenie, bryły, mech i bursztyn na jednym płótnie.

Każdy korzeń to gładka krzywa o zmiennej grubości, cieniowana jak wałek światłem z lewej góry, z rowkami kory wzdłuż osi,
w kilku tonach bez rozmycia. Poza potwora to położenie punktów krzywych, więc klatki animacji to ten sam szkielet w ruchu.
Kolory kory i mchu są te same, co na mapie świata (tools/art/paint_world.py).
"""
import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.interpolate import PchipInterpolator, CubicSpline

BARK = ["2a0f10", "461a14", "68301b", "8c4c29", "a9683d", "c98e58"]
OLD = ["22120f", "3a201a", "553426", "735038", "8f6a48", "b18d62"]  # starsza, szarsza kora: maska i tylne korzenie
MOSS = ["1d3f22", "2c6430", "4d9133", "72ae32", "a5cb3f"]
AMBER = ["7a2a0a", "c4560f", "f08a1c", "ffbe3c", "ffe987", "fffbe0"]
OUTLINE = "160a12"
LIGHT = np.array([-0.52, -0.62, 0.59])


def rgb(color: str) -> tuple:
    return tuple(int(color[i:i + 2], 16) for i in (0, 2, 4))


def table(colors: list) -> np.ndarray:
    return np.array([rgb(c) for c in colors])


class Canvas:
    def __init__(self, width: int, height: int) -> None:
        self.h, self.w = height, width
        self.color = np.zeros((height, width, 3), int)
        self.mask = np.zeros((height, width), bool)
        self.top = np.zeros((height, width))  # jak bardzo powierzchnia patrzy w górę (tam rośnie mech)
        self.ys, self.xs = np.mgrid[0:height, 0:width]

    def _put(self, mask: np.ndarray, tone: np.ndarray, colors: list, up: np.ndarray, edge: str | None) -> None:
        self.color[mask] = table(colors)[tone.clip(0, len(colors) - 1)][mask]
        self.top[mask] = up[mask]
        if edge:
            rim = mask & ~ndimage.binary_erosion(mask, border_value=1)
            self.color[rim & (self.mask)] = rgb(edge)  # obrys tylko tam, gdzie korzeń leży na czymś; zewnętrzny robi finish()
            self.top[rim & self.mask] = 0
        self.mask |= mask

    def tube(self, points: list, colors: list = BARK, edge: str | None = "2a0f10", grooves: float = 2.0, lift: float = 0.0,
             seed: int = 0) -> np.ndarray:
        """Korzeń przez punkty (x, y, promień); `grooves` = ile rowków kory, `lift` rozjaśnia całość (tony)."""
        p = np.array(points, float)
        t = np.concatenate([[0], np.cumsum(np.maximum(np.hypot(*np.diff(p[:, :2], axis=0).T), 0.01))])
        steps = np.linspace(0, t[-1], max(int(t[-1] * 2), 8))
        line = CubicSpline(t, p[:, :2])(steps) if len(p) > 2 else np.array([np.interp(steps, t, p[:, k]) for k in (0, 1)]).T
        radius = PchipInterpolator(t, p[:, 2])(steps) if len(p) > 2 else np.interp(steps, t, p[:, 2])
        way = np.gradient(line, axis=0)
        way /= np.maximum(np.hypot(*way.T), 1e-6)[:, None]
        dx, dy = self.xs[..., None] - line[:, 0], self.ys[..., None] - line[:, 1]
        near = (np.hypot(dx, dy) / np.maximum(radius, 0.35)).argmin(-1)
        ox, oy = self.xs - line[near, 0], self.ys - line[near, 1]
        r = np.maximum(radius[near], 0.35)
        dist = np.hypot(ox, oy) / r
        mask = dist <= 1.0
        side = (ox * -way[near, 1] + oy * way[near, 0]) / r
        depth = np.sqrt(np.clip(1 - dist ** 2, 0, 1))
        light = ox / r * LIGHT[0] + oy / r * LIGHT[1] + depth * LIGHT[2]
        value = 1.4 + light * 3.3 + lift
        if grooves:
            along = steps[near]
            wave = np.sin((side * grooves + 0.35 * np.sin(along * 0.23 + seed) + 0.2 * np.sin(along * 0.61 + seed * 2)) * np.pi)
            value = value - (wave > 0.86) * 1.1 * (r > 3) + (wave < -0.9) * 0.55 * (r > 4)
        self._put(mask, np.round(value).astype(int), colors, -oy / r * (dist > 0.15) + depth * 0.2, edge)
        return mask

    def blob(self, cx: float, cy: float, rx: float, ry: float, colors: list = BARK, edge: str | None = "2a0f10",
             lift: float = 0.0, power: float = 2.0) -> np.ndarray:
        """Bryła (elipsa, przy `power` > 2 bardziej kanciasta) cieniowana jak kula."""
        nx, ny = (self.xs - cx) / rx, (self.ys - cy) / ry
        dist = np.abs(nx) ** power + np.abs(ny) ** power
        depth = np.sqrt(np.clip(1 - dist, 0, 1))
        value = 1.4 + (nx * LIGHT[0] + ny * LIGHT[1] + depth * LIGHT[2]) * 3.3 + lift
        self._put(dist <= 1, np.round(value).astype(int), colors, -ny, edge)
        return dist <= 1

    def dots(self, color: str, points: list) -> None:
        for x, y in points:
            x, y = int(round(x)), int(round(y))
            if 0 <= x < self.w and 0 <= y < self.h:
                self.color[y, x] = rgb(color)
                self.mask[y, x] = True

    def moss(self, area: np.ndarray, amount: float, seed: int) -> None:
        """Mech na powierzchniach patrzących w górę wewnątrz `area`, z poszarpanym brzegiem i jasnymi czubkami."""
        rng = np.random.default_rng(seed)
        rough = ndimage.zoom(rng.random((self.h // 3 + 2, self.w // 3 + 2)), 3, order=1)[:self.h, :self.w]
        grown = area & self.mask & (self.top + (rough - 0.5) * 0.9 > 1.0 - amount)
        grown = ndimage.binary_opening(grown, np.ones((2, 2))) | (grown & (rough > 0.75))
        patches, count = ndimage.label(grown)
        sizes = ndimage.sum(grown, patches, range(1, count + 1))
        grown &= ~np.isin(patches, 1 + np.flatnonzero(sizes < 7))  # bez pojedynczych zielonych kresek
        depth = ndimage.distance_transform_edt(grown)
        tone = np.full(grown.shape, 2)
        tone[rough > 0.62] = 3
        tone[rough < 0.36] = 1
        under = grown & ~np.roll(grown, -1, 0)
        above = grown & ~np.roll(grown, 1, 0)
        tone[above] = 4
        tone[under] = 0
        tufts = (depth > 2) & (rng.random(grown.shape) > 0.9)
        tone[tufts] = 4
        tone[np.roll(tufts, 1, 0) & (depth > 1)] = 1
        self.color[grown] = table(MOSS)[tone][grown]

    def paste(self, image: Image.Image, x: int, y: int) -> None:
        part = np.array(image.convert("RGBA")).astype(int)
        for j in range(part.shape[0]):
            for i in range(part.shape[1]):
                if part[j, i, 3] > 127 and 0 <= y + j < self.h and 0 <= x + i < self.w:
                    self.color[y + j, x + i] = part[j, i, :3]
                    self.mask[y + j, x + i] = True

    def finish(self, outline: str = OUTLINE) -> Image.Image:
        """Ciemny kontur dookoła całej sylwetki (1 px na zewnątrz)."""
        rim = ndimage.binary_dilation(self.mask) & ~self.mask
        out = np.zeros((self.h, self.w, 4), np.uint8)
        out[self.mask, :3] = self.color[self.mask]
        out[rim, :3] = rgb(outline)
        out[self.mask | rim, 3] = 255
        return Image.fromarray(out)


def save_frames(folder, clips: dict) -> None:
    """Klatki do assets/sprites/<potwór>/<animacja>/<n>.png."""
    for name, frames in clips.items():
        (folder / name).mkdir(parents=True, exist_ok=True)
        for old in (folder / name).glob("*.png"):
            old.unlink()
        for i, frame in enumerate(frames):
            frame.save(folder / name / f"{i}.png")


def write_sprite_frames(path, sprite: str, clips: dict, speeds: dict, loops: set) -> None:
    """Zasób SpriteFrames dla klatek z save_frames."""
    head, body = ['[gd_resource type="SpriteFrames" format=3]\n'], []
    for name, frames in clips.items():
        for i in range(len(frames)):
            head.append(f'[ext_resource type="Texture2D" path="res://assets/sprites/{sprite}/{name}/{i}.png" id="{name}{i}"]')
        listed = ", ".join('{\n"duration": 1.0,\n"texture": ExtResource("%s%d")\n}' % (name, i) for i in range(len(frames)))
        body.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %.1f\n}' % (listed, str(name in loops).lower(), name, speeds[name]))
    path.write_text("\n".join(head) + "\n\n[resource]\nanimations = [" + ", ".join(body) + "]\n")
