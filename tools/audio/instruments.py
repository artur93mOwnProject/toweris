"""Instrumenty i pogłos dla muzyki i efektów gry: wszystko liczone w numpy, bez próbek z zewnątrz.

Każdy instrument to funkcja (częstotliwość, sekundy) -> dźwięk mono, razem z wybrzmieniem.
Barwa powstaje z sumy składowych poniżej połowy próbkowania, więc nic nie zgrzyta."""
import numpy as np
from scipy import signal

RATE = 32000
rng = np.random.default_rng(12)


def times(seconds: float) -> np.ndarray:
    return np.arange(int(seconds * RATE)) / RATE


def envelope(hold: float, attack: float, decay: float, sustain: float, release: float) -> np.ndarray:
    """Głośność nuty: narasta, opada do `sustain`, trwa `hold` sekund i wybrzmiewa."""
    t = times(hold + release)
    level = np.interp(t, [0, attack, attack + decay], [0, 1, sustain])
    end = np.interp(hold, [0, attack, attack + decay], [0, 1, sustain])
    tail = t >= hold
    level[tail] = end * (1 - (t[tail] - hold) / release) ** 2
    return level


def partials(freq: float, t: np.ndarray, levels: list[float], vibrato=0.0, detune=0.0) -> np.ndarray:
    """Suma składowych harmonicznych; `vibrato` w półtonach, narasta po ćwierci sekundy."""
    bend = 2 ** (detune / 12) * freq
    phase = 2 * np.pi * bend * t
    if vibrato:
        depth = vibrato * np.log(2) / 12 * np.clip((t - 0.25) / 0.3, 0, 1)
        phase = phase + 2 * np.pi * bend * np.cumsum(depth * np.sin(2 * np.pi * 5.2 * t)) / RATE
    wave = np.zeros_like(t)
    for number, level in enumerate(levels, 1):
        if level and bend * number < RATE * 0.45:
            wave += level * np.sin(phase * number)
    return wave


def flute(f: float, s: float) -> np.ndarray:
    e = envelope(s, 0.05, 0.12, 0.8, 0.16)
    t = times(len(e) / RATE + 0.01)[:len(e)]
    breath = signal.lfilter(*signal.butter(2, [min(f * 1.5, 9000), min(f * 4, 14000)], "band", fs=RATE), rng.normal(size=len(t)))
    return e * (partials(f, t, [1, 0.32, 0.12, 0.05], vibrato=0.18) + 0.05 * breath) * 0.8


def reed(f: float, s: float) -> np.ndarray:
    """Miękki prostokąt: główny głos w stylu konsol 16-bitowych."""
    e = envelope(s, 0.012, 0.15, 0.65, 0.12)
    t = times(len(e) / RATE + 0.01)[:len(e)]
    return e * partials(f, t, [1, 0.1, 0.36, 0.06, 0.2, 0.04, 0.11, 0.02, 0.06], vibrato=0.15) * 0.6


def brass(f: float, s: float) -> np.ndarray:
    e = envelope(s, 0.04, 0.12, 0.75, 0.14)
    t = times(len(e) / RATE + 0.01)[:len(e)]
    dark = partials(f, t, [1, 0.6, 0.3, 0.1], vibrato=0.1)
    bright = partials(f, t, [0, 0, 0.3, 0.4, 0.32, 0.22, 0.15, 0.1], vibrato=0.1)
    return e * (dark + bright * e) * 0.5


def strings(f: float, s: float) -> np.ndarray:
    e = envelope(s, 0.16, 0.1, 0.9, 0.35)
    t = times(len(e) / RATE + 0.01)[:len(e)]
    levels = [1 / n ** 1.5 for n in range(1, 13)]
    return e * sum(partials(f, t + shift, levels, 0.08, d) for d, shift in [(-0.07, 0.013), (0, 0), (0.08, 0.031)]) * 0.3


def pluck(f: float, s: float) -> np.ndarray:
    """Struna szarpana (lutnia): wyższe składowe gasną szybciej."""
    t = times(max(s, 0.25) + 0.7)
    wave = sum(np.sin(2 * np.pi * f * n * (1 + 0.0002 * n * n) * t) * np.exp(-t * (2.6 + 1.5 * n)) / n ** 1.1
               for n in range(1, 11) if f * n < RATE * 0.45)
    return wave * np.minimum(t / 0.003, 1) * np.minimum((t[-1] - t) / 0.05, 1) * 0.8


def bell(f: float, s: float) -> np.ndarray:
    t = times(max(s, 0.3) + 1.4)
    wave = sum(level * np.sin(2 * np.pi * f * ratio * t) * np.exp(-t * fall)
               for ratio, level, fall in [(1, 1, 2.2), (2, 0.4, 3), (3.01, 0.28, 5), (5.4, 0.12, 9)] if f * ratio < RATE * 0.45)
    return wave * np.minimum(t / 0.002, 1) * np.minimum((t[-1] - t) / 0.1, 1) * 0.6


def bass(f: float, s: float) -> np.ndarray:
    e = envelope(s, 0.008, 0.18, 0.7, 0.06)
    t = times(len(e) / RATE + 0.01)[:len(e)]
    return e * partials(f, t, [1, 0.45, 0.2, 0.08, 0.04]) * 0.9


def kick(_f=0.0, _s=0.0) -> np.ndarray:
    t = times(0.22)
    return np.sin(2 * np.pi * (48 * t + 5.5 * (1 - np.exp(-t * 28)))) * np.exp(-t * 15)


def snare(_f=0.0, _s=0.0) -> np.ndarray:
    t = times(0.2)
    noise = signal.lfilter(*signal.butter(2, [900, 9000], "band", fs=RATE), rng.normal(size=len(t)))
    return noise * np.exp(-t * 24) * 0.7 + np.sin(2 * np.pi * 185 * t) * np.exp(-t * 32) * 0.5


def hat(_f=0.0, _s=0.0) -> np.ndarray:
    t = times(0.07)
    return signal.lfilter(*signal.butter(2, 7000, "high", fs=RATE), rng.normal(size=len(t))) * np.exp(-t * 60) * 0.5


def tom(f=110.0, _s=0.0) -> np.ndarray:
    t = times(0.35)
    return np.sin(2 * np.pi * (f * t + 3 * (1 - np.exp(-t * 20)))) * np.exp(-t * 9)


def room(seconds: float, brightness: float) -> np.ndarray:
    """Odpowiedź pomieszczenia (stereo): zanikający szum, osobny dla każdego ucha."""
    t = times(seconds)
    noise = rng.normal(size=(2, len(t))) * np.exp(-t * 6.5 / seconds) * np.minimum(t / 0.012, 1)
    wet = signal.lfilter(*signal.butter(1, brightness, fs=RATE), noise)
    return wet / np.sqrt((wet ** 2).sum(axis=1, keepdims=True))


def reverb_loop(sound: np.ndarray, amount: float, seconds=1.6, brightness=3500.0) -> np.ndarray:
    """Pogłos zawinięty w koło: koniec utworu wybrzmiewa na jego początku, więc pętla nie ma szwu."""
    size = sound.shape[1]
    answer = np.zeros((2, size))
    tail = room(seconds, brightness)
    for start in range(0, tail.shape[1], size):
        piece = tail[:, start:start + size]
        answer[:, :piece.shape[1]] += piece
    return sound + amount * np.fft.irfft(np.fft.rfft(sound) * np.fft.rfft(answer), size)
