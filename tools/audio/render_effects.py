"""Efekty dźwiękowe i odgłosy miejsc [?], liczone z tonów i szumu; do gry pakuje je pack.gd.

Uruchomienie: python3 tools/audio/render_effects.py <katalog efektów> <katalog odgłosów>"""
import sys
from pathlib import Path

import numpy as np
from scipy import signal
from scipy.io import wavfile

import instruments as inst
from instruments import RATE, rng, times
from render_music import pitch

LOOP = 16.0  ## sekundy pętli odgłosów miejsca


def hz(name: str) -> float:
    return 440 * 2 ** ((pitch(name) - 69) / 12)


def fade(seconds: float, fall: float, attack=0.003) -> np.ndarray:
    t = times(seconds)
    return np.exp(-t * fall) * np.minimum(t / attack, 1) * np.minimum((seconds - t) / 0.01, 1)


def sweep(start: float, end: float, seconds: float, fall=6.0, square=0.0) -> np.ndarray:
    """Ton, który zjeżdża albo wjeżdża między dwiema wysokościami."""
    t = times(seconds)
    phase = 2 * np.pi * np.cumsum(start * (end / start) ** (t / seconds)) / RATE
    return (np.sin(phase) + square * (np.sin(3 * phase) / 3 + np.sin(5 * phase) / 5)) * fade(seconds, fall)


def noise(low: float, high: float, seconds: float, fall=10.0, attack=0.003) -> np.ndarray:
    wave = signal.lfilter(*signal.butter(2, [low, high], "band", fs=RATE), rng.normal(size=len(times(seconds))))
    return wave / np.sqrt((wave ** 2).mean()) * 0.4 * fade(seconds, fall, attack)


def whoosh(low: float, high: float, seconds: float) -> np.ndarray:
    t = times(seconds)
    return noise(low, high, seconds, 0) * np.sin(np.pi * t / seconds) ** 2


def mix(*parts: tuple) -> np.ndarray:
    """Składa dźwięki: (początek w sekundach, dźwięk, głośność)."""
    size = max(int(at * RATE) + len(sound) for at, sound, _ in parts)
    out = np.zeros(size)
    for at, sound, level in parts:
        start = int(at * RATE)
        out[start:start + len(sound)] += sound * level
    return out


def tune(play, notes: str, step: float, level=0.5) -> np.ndarray:
    """Krótka melodia: „C5:1 E5:1”; długości w krokach po `step` sekund, akord łączy się znakiem +."""
    parts, at = [], 0.0
    for token in notes.split():
        names, length = token.split(":")
        for name in names.split("+"):
            parts.append((at, play(hz(name), float(length) * step), level))
        at += float(length) * step
    return mix(*parts)


# nazwa: (dźwięk, głośność szczytu)
def bell(note: float, seconds: float, wobble=0.0, thump=0.5) -> np.ndarray:
    """Dzwon z drewna: ciepły, głuchy, z krótkim stuknięciem i cichymi składowymi, które gasną szybciej niż ton."""
    t = np.arange(int(seconds * RATE)) / RATE
    bend = 1 + wobble * np.sin(2 * np.pi * 5.5 * t) * 0.01
    phase = 2 * np.pi * np.cumsum(note * bend) / RATE
    tone = sum(level * np.sin(ratio * phase) * np.exp(-fall * t / seconds)
               for ratio, level, fall in ((1, 1, 4), (0.5, 0.35, 3), (2.02, 0.45, 7), (3.9, 0.2, 14), (6.7, 0.08, 26)))
    tone *= np.minimum(t / 0.004, 1) * np.minimum((seconds - t) / 0.05, 1)
    return inst.reverb_loop(np.stack([mix((0, tone, 1), (0, sweep(note * 2.6, note, 0.07, 14), thump))] * 2), 0.25, 1.4)[0]


def bells() -> dict:
    """Głosy dzwonu Hanataki na egzaminie: każdy kandydat brzmi inaczej."""
    clean = bell(523.3, 1.6)
    cut = clean[:int(0.42 * RATE)] * np.minimum(np.arange(int(0.42 * RATE), 0, -1) / (0.012 * RATE), 1)
    answer = mix((0, bell(98, 5, 0, 0), 1), (0.05, bell(196, 5, 0.3, 0), 0.6), (0.4, bell(293.7, 4.4, 0.4, 0), 0.4), (0.8, bell(392, 4, 0.4, 0), 0.3))
    return {
        "low": (bell(110, 1.8, 0.8), 0.5), "thin": (bell(880, 1.6, 0.9, 0.2), 0.3), "deep": (bell(146.8, 2.4), 0.5),
        "cut": (cut, 0.45), "boom": (mix((0, bell(55, 3.4, 0, 1), 1), (0, bell(82.4, 3, 0.3, 1), 0.8), (0, noise(40, 300, 1.2, 4), 0.4)), 0.8),
        "answer": (answer, 0.6), "silent": (sweep(150, 70, 0.09, 12), 0.35),
    }


def effects() -> dict:
    thud = mix((0, sweep(170, 55, 0.18, 16), 1), (0, noise(200, 2500, 0.1, 34), 0.8))
    chime = tune(inst.bell, "E5:1 G5:1 C6:2", 0.07)
    return {
        "cursor": (sweep(880, 900, 0.05, 50, 0.4), 0.16),
        "confirm": (mix((0, sweep(660, 670, 0.06, 30, 0.4), 1), (0.05, sweep(990, 1000, 0.1, 26, 0.4), 1)), 0.22),
        "cancel": (sweep(520, 330, 0.11, 18, 0.4), 0.2),
        "talk": (sweep(430, 450, 0.035, 45, 0.3), 0.1),
        "door": (mix((0, noise(150, 900, 0.14, 22), 0.9), (0.1, sweep(130, 70, 0.16, 18), 0.8)), 0.4),
        "encounter": (mix((0, sweep(220, 880, 0.35, 2, 0.5), 0.6), (0.3, sweep(880, 220, 0.4, 5, 0.5), 0.7), (0, whoosh(400, 4000, 0.6), 0.5)), 0.42),
        "swing": (whoosh(900, 5000, 0.16), 0.3),
        "slash": (mix((0, noise(2500, 11000, 0.14, 26), 1), (0.01, sweep(1900, 500, 0.12, 20), 0.35), (0.02, thud, 0.6)), 0.5),
        "hit": (thud, 0.5),
        "critical": (mix((0, thud, 1), (0, noise(1800, 9000, 0.3, 14), 0.7), (0.03, sweep(1400, 200, 0.3, 9, 0.4), 0.4)), 0.62),
        "block": (mix((0, inst.partials(1730, times(0.4), [1, 0, 0.5]) * fade(0.4, 12), 0.6), (0, inst.partials(2470, times(0.4), [1]) * fade(0.4, 15), 0.5), (0, noise(3000, 9000, 0.05, 50), 0.5)), 0.36),
        "shatter": (mix(*[(i * 0.035, inst.bell(f, 0.05)[:int(0.4 * RATE)] * fade(0.4, 11), 0.5) for i, f in enumerate([2900, 2300, 3400, 1900, 2600])], (0, noise(1500, 10000, 0.35, 11), 0.8), (0, thud, 0.7)), 0.52),
        "dodge": (whoosh(500, 2600, 0.22), 0.26),
        "cast": (mix(*[(i * 0.05, inst.bell(hz(n), 0.05)[:int(0.5 * RATE)] * fade(0.5, 7), 0.5) for i, n in enumerate(["A4", "D5", "A5", "D6"])], (0, whoosh(1500, 7000, 0.4), 0.4)), 0.32),
        "fire": (mix((0, whoosh(250, 2200, 0.55), 1), (0.08, noise(120, 700, 0.6, 5, 0.05), 0.9), *[(0.1 + 0.05 * i, noise(2500, 8000, 0.02, 90), 0.5) for i in range(7)]), 0.5),
        "heal": (tune(inst.bell, "C5:1 E5:1 G5:1 C6:3", 0.09), 0.34),
        "power_up": (mix((0, sweep(330, 990, 0.35, 3, 0.4), 0.7), (0.2, inst.bell(hz("E6"), 0.1)[:int(0.6 * RATE)] * fade(0.6, 5), 0.5)), 0.32),
        "curse": (mix((0, sweep(420, 120, 0.5, 4, 0.6), 0.7), (0.05, sweep(445, 126, 0.5, 4, 0.6), 0.6)), 0.32),
        "roots": (mix(*[(i * 0.06, noise(180, 1400, 0.09, 28), 0.8) for i in range(4)], (0, sweep(90, 190, 0.35, 5), 0.6)), 0.42),
        "warning": (mix((0, sweep(196, 185, 0.5, 3, 0.8), 0.8), (0, sweep(277, 262, 0.5, 3, 0.8), 0.6), (0, sweep(65, 60, 0.6, 3), 0.9)), 0.42),
        "vanish": (mix((0, sweep(700, 90, 0.45, 5, 0.3), 0.6), (0, whoosh(800, 6000, 0.5), 0.7)), 0.4),
        "coin": (mix((0, inst.bell(hz("B5"), 0.04)[:int(0.25 * RATE)] * fade(0.25, 14), 0.7), (0.07, inst.bell(hz("E6"), 0.2)[:int(0.6 * RATE)] * fade(0.6, 6), 0.8)), 0.32),
        "item": (chime, 0.36),
        "equip": (mix((0, noise(700, 4000, 0.07, 34), 0.7), (0.07, inst.bell(hz("G5"), 0.05)[:int(0.3 * RATE)] * fade(0.3, 13), 0.6)), 0.32),
        "save": (tune(inst.bell, "G5:1 C6:1 E6:2", 0.1), 0.3),
        **{f"bell_{name}": sound for name, sound in bells().items()},
        "quest": (tune(inst.brass, "G4+E4:1 C5+E4:1 E5+G4+C5:4", 0.13, 0.4), 0.42),
        "level_up": (tune(inst.brass, "C5+E4:1 C5+E4:1 C5+E4:1 E5+G4:2 D5+G4:1 G5+C5+E5:5", 0.11, 0.4), 0.46),
        "victory": (tune(inst.brass, "G4+E4:1 G4+E4:1 G4+E4:1 C5+G4+E4:3 Bb4+F4+D4:3 D5+G4+B4:2 E5+C5+G4:7", 0.12, 0.4), 0.5),
        "defeat": (tune(inst.strings, "E5+C5:3 D5+B4:3 C5+A4:3 A4+E4+C4:7", 0.2, 0.6), 0.46),
        "sleep": (tune(inst.bell, "G5:2 E5:2 C5:2 G4:5", 0.2), 0.36),
    }


def circle(sound: np.ndarray, at: float, piece: np.ndarray, level: float, pan: float) -> None:
    spots = (int(at * RATE) + np.arange(len(piece))) % sound.shape[1]
    sound[0, spots] += piece * level * (1 - pan)
    sound[1, spots] += piece * level * (1 + pan)


def wind(low: float, high: float) -> np.ndarray:
    """Szum w kole: filtr na widmie, więc pętla nie ma szwu; faluje dwa razy na pętlę."""
    size = int(LOOP * RATE)
    f = np.fft.rfftfreq(size, 1 / RATE)
    shape = 1 / (1 + (low / np.maximum(f, 1)) ** 4) / (1 + (f / high) ** 4)
    air = np.fft.irfft(np.fft.rfft(rng.normal(size=(2, size))) * shape, size)
    swell = 0.65 + 0.35 * np.sin(2 * np.pi * 2 * np.arange(size) / size)
    return air / air.std() * swell


def bird(kind: int) -> np.ndarray:
    if kind == 0:
        return mix(*[(i * 0.13, sweep(3100, 4200, 0.09, 12), 1) for i in range(3)])
    if kind == 1:
        return mix((0, sweep(4300, 2900, 0.16, 8), 1), (0.22, sweep(3300, 3900, 0.12, 10), 0.8))
    return mix(*[(i * 0.07, sweep(3700, 3500, 0.05, 20), 0.8) for i in range(6)])


def places() -> dict:
    forest = wind(200, 900) * 0.25
    for i in range(9):
        circle(forest, rng.uniform(0, LOOP), bird(i % 3), rng.uniform(0.25, 0.6), rng.uniform(-0.7, 0.7))
    cave = wind(60, 220) * 0.4
    for _ in range(10):
        drop = sweep(1500, 700, 0.09, 24)
        at, level, pan = rng.uniform(0, LOOP), rng.uniform(0.2, 0.6), rng.uniform(-0.7, 0.7)
        for echo in range(4):
            circle(cave, at + echo * 0.21, drop, level * 0.45 ** echo, pan * (-1) ** echo)
    return {"forest": (forest, 0.035), "cave": (inst.reverb_loop(cave, 0.5, 2.2), 0.04), "wind": (wind(150, 700), 0.022)}


def main() -> None:
    for folder, sounds, loops in ((Path(sys.argv[1]), effects(), False), (Path(sys.argv[2]), places(), True)):
        folder.mkdir(parents=True, exist_ok=True)
        for name, (sound, level) in sounds.items():
            sound = sound * level / (np.sqrt((sound ** 2).mean()) if loops else abs(sound).max())
            wavfile.write(folder / f"{name}.wav", RATE, (sound.T.clip(-1, 1) * 32767).astype(np.int16))
        print(folder.name, len(sounds))


if __name__ == "__main__":
    main()
