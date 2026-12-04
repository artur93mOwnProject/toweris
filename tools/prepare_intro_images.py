"""Przygotowuje kadry intro do gry: art/concepts/intro/intro<NN>.(jpeg|jpg|png) -> assets/intro/intro_<NN>.jpg.

Zmniejsza obrazy do szerokości WIDTH (intro rysuje się gładko w rozdzielczości okna; zapas na przybliżanie).
Gdy kadr ma kilka plików (np. intro03.jpeg, intro03b.png, intro03v2.jpeg), bierze najnowszy.
Logo (art/concepts/intro/logo.*, napis na czarnym tle) -> assets/intro/logo.png: czarne tło staje się przezroczyste
(poświata zostaje jako półprzezroczysta), obraz przycięty do napisu i zmniejszony do LOGO_WIDTH.
Uruchomienie z katalogu projektu: python3 tools/prepare_intro_images.py
"""
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

SOURCE = Path("art/concepts/intro")
TARGET = Path("assets/intro")
WIDTH = 1920  # gładkie rysowanie w rozdzielczości okna (1440 px i więcej) + zapas na przybliżanie
JPEG_QUALITY = 90
LOGO_PATTERN = re.compile(r"^logo(?:v\d+)?\.(jpe?g|png)$", re.IGNORECASE)
LOGO_WIDTH = 750  # 3× szerokość logo na ekranie (250 px z 480); gra skaluje je do title_width
LOGO_SOLID = 0.45  # jasność, od której piksel jest w pełni nieprzezroczysty; ciemniejsza poświata przenika
LOGO_BLACK = 0.05  # jasność tła (z szumem JPEG) traktowana jako czysta czerń
LOGO_SHADOW = 0.55  # siła miękkiego ciemnego cienia pod napisem (czytelność na jasnym niebie)
LOGO_MARGIN = 0.03  # zapas wokół napisu przy przycinaniu (ułamek szerokości)
PATTERN = re.compile(r"^intro_?(\d{2})(?:[a-z]|v\d+)?\.(jpe?g|png)$", re.IGNORECASE)


def newest_per_frame(folder: Path) -> dict[str, Path]:
    frames: dict[str, Path] = {}
    for path in folder.iterdir():
        match = PATTERN.match(path.name)
        if not match:
            continue
        number = match.group(1)
        if number not in frames or path.stat().st_mtime > frames[number].stat().st_mtime:
            frames[number] = path
    return frames


def remove_black(image: Image.Image) -> Image.Image:
    """Czarne tło -> przezroczystość. Alfa rośnie z jasnością piksela, kolor jest „odmnożony” od czerni,
    więc poświata na dowolnym tle wygląda jak na czarnym, tylko bez czarnej ramki. Szum JPEG poniżej
    LOGO_BLACK znika całkiem."""
    rgb = np.asarray(image.convert("RGB"), dtype=np.float32) / 255.0
    brightness = np.clip((rgb.max(axis=2) - LOGO_BLACK) / (1.0 - LOGO_BLACK), 0.0, 1.0)
    alpha = np.clip(brightness / LOGO_SOLID, 0.0, 1.0)
    color = np.clip(rgb / np.maximum(alpha, 1e-6)[..., None], 0.0, 1.0)
    rgba = np.dstack([color, alpha]) * 255.0
    return Image.fromarray(rgba.round().astype(np.uint8), "RGBA")


def add_shadow(logo: Image.Image) -> Image.Image:
    """Miękki ciemny cień (rozmyta alfa napisu) pod logo."""
    shadow_alpha = logo.getchannel("A").filter(ImageFilter.GaussianBlur(LOGO_WIDTH / 80)).point(lambda a: round(a * LOGO_SHADOW))
    shadow = Image.new("RGBA", logo.size, (30, 15, 40, 0))
    shadow.putalpha(shadow_alpha)
    shadow.alpha_composite(logo)
    return shadow


def prepare_logo(folder: Path) -> None:
    logos = sorted((p for p in folder.iterdir() if LOGO_PATTERN.match(p.name)), key=lambda p: p.stat().st_mtime)
    if not logos:
        return
    source = logos[-1]
    image = Image.open(source)
    image = image.resize((image.width // 2, image.height // 2), Image.LANCZOS)  # szybciej, wynik i tak mały
    logo = remove_black(image)
    box = logo.getchannel("A").point(lambda a: 255 if a > 24 else 0).getbbox()
    if box is None:
        print(f"{source.name}: nie znaleziono napisu")
        return
    pad = round(logo.width * LOGO_MARGIN)
    logo = logo.crop((max(0, box[0] - pad), max(0, box[1] - pad), min(logo.width, box[2] + pad), min(logo.height, box[3] + pad)))
    height = round(logo.height * LOGO_WIDTH / logo.width)
    logo = add_shadow(logo.resize((LOGO_WIDTH, height), Image.LANCZOS))
    logo.save(TARGET / "logo.png", optimize=True)
    print(f"{source.name} -> logo.png ({LOGO_WIDTH}x{height})")


def main() -> int:
    TARGET.mkdir(parents=True, exist_ok=True)
    frames = newest_per_frame(SOURCE)
    if not frames:
        print(f"Brak kadrów w {SOURCE}")
        return 1
    for number, path in sorted(frames.items()):
        image = Image.open(path).convert("RGB")
        height = round(image.height * WIDTH / image.width)
        image.resize((WIDTH, height), Image.LANCZOS).save(TARGET / f"intro_{number}.jpg", quality=JPEG_QUALITY)
        print(f"{path.name} -> intro_{number}.jpg ({WIDTH}x{height})")
    prepare_logo(SOURCE)
    return 0


if __name__ == "__main__":
    sys.exit(main())
