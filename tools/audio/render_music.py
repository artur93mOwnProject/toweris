"""Składa utwory z songs.py do plików WAV (katalog podany w wywołaniu); do gry pakuje je pack.gd.

Uruchomienie: python3 tools/audio/render_music.py <katalog> [utwory...]"""
import re
import sys
from pathlib import Path

import numpy as np
from scipy.io import wavfile

import instruments as inst
from songs import SONGS

NAMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
LEVELS = {"lead": 0.34, "chord": 0.13, "bass": 0.3, "drums": 0.24}
LOUDNESS = 0.1  ## wspólna głośność skuteczna utworów
# perkusja: ósemka taktu -> uderzenia (k = stopa, s = werbel, h = talerz, t = kocioł)
DRUMS = {"soft": {0: "t"}, "deep": {0: "t", 5: "t"}, "waltz": {0: "k", 2: "h", 4: "h"},
         "light": {0: "k", 2: "h", 4: "k", 6: "h"}, "march": {0: "k", 2: "h", 3: "s", 4: "ks", 6: "h", 7: "s"},
         "rock": {0: "kh", 1: "h", 2: "sh", 3: "h", 4: "kh", 5: "kh", 6: "sh", 7: "h"},
         "heavy": {0: "kt", 1: "h", 2: "sh", 3: "k", 4: "kt", 5: "k", 6: "sh", 7: "ks"}}
KIT = {"k": (inst.kick, 1.0), "s": (inst.snare, 0.6), "h": (inst.hat, 0.35), "t": (inst.tom, 0.8)}


def pitch(name: str) -> int:
    """Nuta „F#5” jako numer MIDI."""
    letter, sign, octave = re.fullmatch(r"([A-G])([#b]?)(\d)", name).groups()
    return NAMES[letter] + {"": 0, "#": 1, "b": -1}[sign] + 12 * (int(octave) + 1)


def chord(name: str) -> list[int]:
    root = NAMES[name[0]] + (1 if "#" in name else -1 if name[1:2] == "b" else 0)
    return [root, root + (3 if name.endswith("m") else 4), root + 7]


class Track:
    """Utwór w zawiniętym buforze: wybrzmienie ostatnich nut wchodzi na początek."""

    def __init__(self, song: dict):
        self.song = song
        self.eighth = 30.0 / song["bpm"]
        self.bars = sum(len(part[0][0].split()) for part in song["parts"])
        self.sound = np.zeros((2, round(self.bars * song["beats"] * self.eighth * inst.RATE)))

    def add(self, play, midi: float, at: float, length: float, level: float, pan=0.0) -> None:
        note = play(440 * 2 ** ((midi + self.song["key"] - 69) / 12), length * self.eighth) * level
        spots = (int(at * self.eighth * inst.RATE) + np.arange(len(note))) % self.sound.shape[1]
        for ear, side in enumerate((1 - pan, 1 + pan)):
            np.add.at(self.sound[ear], spots, note * side)

    def render(self) -> np.ndarray:
        bar = 0
        for (chords, melody), lead, style, drums in self.song["parts"]:
            names = chords.split()
            self._melody(melody, lead.split("+"), bar, len(names))
            for number, name in enumerate(names):
                self._accompany(style, chord(name), (bar + number) * self.song["beats"])
                for beat, hits in DRUMS.get(drums, {}).items():
                    for hit in hits:
                        play, level = KIT[hit]
                        at = (bar + number) * self.song["beats"] + beat
                        self.add(lambda _f, _s, play=play: play(), 60, at, 1, level * LEVELS["drums"], 0.25 if hit == "h" else 0)
            bar += len(names)
        mix = inst.reverb_loop(self.sound, self.song["room"])
        mix *= LOUDNESS / np.sqrt((mix ** 2).mean())
        return np.tanh(mix * 1.15) / 1.15  # łagodnie ścina szczyty

    def _melody(self, text: str, leads: list[str], bar: int, bars: int) -> None:
        measures = [m.split() for m in text.split("|")]
        assert len(measures) == bars, (len(measures), bars)
        for number, tokens in enumerate(measures):
            at = (bar + number) * self.song["beats"]
            assert sum(map(int, tokens[1::2])) == self.song["beats"], tokens
            for name, length in zip(tokens[::2], map(int, tokens[1::2])):
                if name != "r":
                    for lead in leads:
                        self.add(getattr(inst, lead), pitch(name), at, length * 0.94, LEVELS["lead"] / len(leads) ** 0.6, -0.08)
                at += length

    def _accompany(self, style: str, notes: list[int], at: float) -> None:
        low = 36 + notes[0] if notes[0] < 8 else 24 + notes[0]
        mid = sorted(48 + n if n >= 5 else 60 + n for n in notes)  # przewrót w środku skali, bez skoków
        chords, basses = LEVELS["chord"], LEVELS["bass"]
        beats = self.song["beats"]
        if style == "harp":
            self.add(inst.bass, low, at, beats, basses)
            for i, n in enumerate([mid[0], mid[1], mid[2], mid[0] + 12, mid[1] + 12, mid[0] + 12, mid[2], mid[1]][:beats]):
                self.add(inst.pluck, n, at + i, 1.5, chords * 1.2, 0.3)
            for n in mid:
                self.add(inst.strings, n, at, beats, chords * 0.45, -0.25)
        elif style == "waltz":
            self.add(inst.bass, low, at, 1.8, basses)
            for beat in (2, 4):
                for n in mid:
                    self.add(inst.pluck, n, at + beat, 1, chords, 0.25)
        elif style == "stroll":
            for beat, n in ((0, low), (3, low + 7), (4, low), (6, low + 7)):
                self.add(inst.bass, n, at + beat, 0.9, basses)
            for beat in (2, 5, 6):
                for i, n in enumerate(mid):
                    self.add(inst.pluck, n, at + beat + i * 0.04, 1, chords, 0.3)
        elif style == "march":
            for beat, n in ((0, low), (3, low), (4, low + 7), (6, low)):
                self.add(inst.bass, n, at + beat, 0.9, basses)
            for n in mid:
                self.add(inst.strings, n, at, beats, chords * 0.8, -0.2)
            for beat in (2, 3, 6, 7):
                self.add(inst.pluck, mid[beat % 3] + 12, at + beat, 1, chords, 0.3)
        elif style == "drone":
            self.add(inst.strings, low, at, beats, basses * 0.9)
            for n in mid:
                self.add(inst.strings, n, at, beats, chords * 0.7, -0.2)
            self.add(inst.pluck, mid[0] + 12, at + 5, 2, chords, 0.4)
        elif style == "drive":
            for beat in range(beats):
                self.add(inst.bass, low + (12 if beat in (3, 6) else 0), at + beat, 0.75, basses)
            for n in mid:
                self.add(inst.strings, n, at, beats, chords * 0.6, -0.25)
                for beat in (0, 3, 6):
                    self.add(inst.reed, n, at + beat, 0.6, chords * 0.8, 0.3)


def main() -> None:
    folder = Path(sys.argv[1])
    folder.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[2:] or SONGS:
        sound = Track(SONGS[name]).render()
        wavfile.write(folder / f"{name}.wav", inst.RATE, (sound.T * 32767).astype(np.int16))
        print(f"{name}: {sound.shape[1] / inst.RATE:.1f} s, szczyt {abs(sound).max():.2f}, "
              f"szew {abs(sound[:, 0] - sound[:, -1]).max():.3f}, największy skok {abs(np.diff(sound)).max():.3f}")


if __name__ == "__main__":
    main()
