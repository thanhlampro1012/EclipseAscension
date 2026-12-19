"""Render the original Sunfall Observatory stems with Python's standard library."""
from array import array
from functools import lru_cache
from math import exp, sin, tau, tanh
from pathlib import Path
from random import Random
import sys
import wave

RATE = 22050
EIGHTH = 4900  # 90 dotted quarters per minute, 6/8
LENGTH = 16 * 6 * EIGHTH
OUT = Path(__file__).resolve().parents[1] / "game" / "sound"

# D minor. The second eight bars answer the opening bell above a moving bass.
CHORDS = [(38, 53, 57, 64), (34, 53, 57, 62), (36, 52, 55, 62), (33, 52, 55, 61),
          (38, 53, 57, 62), (41, 53, 57, 60), (31, 50, 55, 58), (33, 52, 55, 61),
          (34, 50, 53, 57), (36, 52, 55, 62), (38, 53, 57, 64), (41, 53, 57, 60),
          (31, 50, 55, 58), (34, 53, 57, 62), (33, 52, 55, 61), (33, 52, 57, 61)]
MELODY = [(74, 81, 77), (76, 74, 0), (72, 79, 76), (73, 0, 69),
          (74, 77, 81), (84, 81, 0), (79, 77, 74), (76, 73, 0),
          (77, 81, 86), (84, 79, 0), (81, 76, 77), (72, 0, 69),
          (70, 74, 77), (81, 82, 0), (76, 74, 73), (69, 0, 0)]


@lru_cache(None)
def note(voice, midi):
    hz = 440 * 2 ** ((midi - 69) / 12)
    duration = {"bow": 2.18, "bell": 2.4, "pluck": 0.62, "drum": 0.56, "brass": 0.36}[voice]
    samples = array("f")
    noise = Random(midi)
    for i in range(round(duration * RATE)):
        t = i / RATE
        p = tau * hz * t
        if voice == "bow":
            p += 0.09 * sin(tau * 4.6 * t)
            x = (sin(p) + 0.53 * sin(1.004 * p) + 0.22 * sin(2 * p) + 0.11 * sin(3 * p))
            x *= min(1, t * 4) * min(1, (duration - t) * 1.08)
        elif voice == "bell":
            x = (sin(p) + 0.48 * sin(p * 2.006) + 0.31 * sin(p * 3.92) * exp(-5 * t)) * exp(-2.3 * t)
        elif voice == "pluck":
            x = (sin(p) + 0.45 * sin(2 * p) + 0.29 * sin(3 * p)) * exp(-7.6 * t)
        elif voice == "drum":
            x = sin(p + 10 * (1 - exp(-45 * t))) * exp(-9 * t)
            x += noise.uniform(-0.4, 0.4) * exp(-75 * t)
        else:
            x = (sin(p) + 0.67 * sin(p * 2.79) + 0.38 * sin(p * 5.21)) * exp(-18 * t)
        samples.append(x * min(1, 210 * t, (duration - t) * 12))
    return samples


class Stem:
    def __init__(self):
        self.left = array("f", [0]) * LENGTH
        self.right = array("f", [0]) * LENGTH

    def play(self, beat, voice, pitch, gain, pan=0.0):
        if not pitch:
            return
        start = round(beat * EIGHTH)
        for i, sample in enumerate(note(voice, pitch)):
            k = (start + i) % LENGTH
            self.left[k] += sample * gain * (1 - pan)
            self.right[k] += sample * gain * (1 + pan)

    def save(self, name, peak):
        # Reflections wrap across the same bar line as note releases.
        mix = array("f")
        for i in range(LENGTH):
            for a, b in ((self.left, self.right), (self.right, self.left)):
                wet = 0.17 * b[i - 3761] + 0.13 * a[i - 5923] + 0.08 * b[i - 9869]
                mix.append(tanh(a[i] + wet))
        scale = 32767 * peak / max(map(abs, mix))
        pcm = array("h", (round(x * scale) for x in mix))
        if sys.byteorder != "little":
            pcm.byteswap()
        with wave.open(str(OUT / (name + ".wav")), "wb") as wav:
            wav.setparams((2, 2, RATE, LENGTH, "NONE", "not compressed"))
            wav.writeframes(pcm.tobytes())


def bake():
    theme, wings, wind = Stem(), Stem(), Stem()
    for bar, (bass, low, mid, high) in enumerate(CHORDS):
        at = 6 * bar
        theme.play(at, "bow", bass, 0.21)
        theme.play(at, "bow", low, 0.095, -0.37)
        theme.play(at + 0.12, "bow", mid, 0.075, 0.42)
        for step, pitch in zip((0, 2.5, 4), MELODY[bar]):
            theme.play(at + step, "bell", pitch, 0.19 if not step else 0.12, -0.14 if step == 0 else 0.19)
        for j, pitch in enumerate((bass + 12, mid, low, high, mid, low)):
            theme.play(at + j, "pluck", pitch, 0.14 if j % 3 == 0 else 0.072, (-1) ** j * 0.32)
        for step in (0, 3):
            wings.play(at + step, "drum", 35 if not step else 38, 0.41 if not step else 0.28)
        for step in (1.5, 2, 4.5, 5):
            wings.play(at + step, "pluck", bass + (12 if step == 2 else 0), 0.23, 0.12)
        for step in ((0, 3, 5) if bar % 4 != 3 else (0, 2, 3, 4, 5, 5.5)):
            wings.play(at + step, "brass", mid + 12, 0.11 if step == 3 else 0.055, -0.42)
    # Cross the seam with a continuous, slowly moving bank of air.
    rng = Random(8589)
    for channel in (wind.left, wind.right):
        for _ in range(52):
            cycles = round(rng.uniform(95, 770) * LENGTH / RATE)
            phase = rng.random() * tau
            for i in range(LENGTH):
                channel[i] += 0.009 * sin(tau * cycles * i / LENGTH + phase)
    for i in range(LENGTH):
        wind.left[i] *= 0.72 + 0.25 * sin(3 * tau * i / LENGTH)
        wind.right[i] *= 0.72 + 0.25 * sin(3 * tau * i / LENGTH + 0.88)
    theme.save("sunfall", 0.29)
    wings.save("wings", 0.27)
    wind.save("wind", 0.15)


def bake_arenas():
    # Keep the same bass changes and loop boundary as Wings. The furnace
    # accents the back of the bar, the mirrors answer across the stereo field.
    furnace, mirrors = Stem(), Stem()
    calls = [(50, 57), (46, 53), (48, 55), (45, 52),
             (50, 53), (53, 60), (43, 50), (45, 49)]
    replies = [(81, 77, 74), (77, 74, 70), (79, 76, 72), (76, 73, 69),
               (77, 81, 86), (81, 84, 77), (82, 79, 74), (81, 76, 73)]
    for bar, (bass, low, mid, high) in enumerate(CHORDS):
        at = 6 * bar
        first, answer = calls[bar % 8]
        furnace.play(at, "bow", bass, 0.25, -0.12)
        furnace.play(at + 0.18, "bow", mid - 12, 0.13, 0.31)
        for beat, pitch in [(0, first), (2, answer), (3.5, high - 12), (5, low)]:
            if bar % 4 == 3 and beat >= 3.5:
                continue
            furnace.play(at + beat, "pluck", pitch, 0.20, 0.22 if beat == 2 else -0.25)
            furnace.play(at + beat, "brass", pitch + 12, 0.058, 0.12)
        furnace.play(at + 2.5, "drum", 38, 0.24)
        if bar % 2:
            furnace.play(at + 4.5, "drum", 33, 0.17)
        mirrors.play(at, "bow", low, 0.079, -0.28)
        mirrors.play(at + 0.7, "bow", bass + 12, 0.10, 0.26)
        motif = replies[bar % 8]
        for i, beat in enumerate((0, 1.5, 3)):
            if bar % 4 == 3 and i == 2:
                continue
            pitch = motif[i if bar < 8 else 2 - i]
            pan = 0.34 if (bar + i) % 2 else -0.34
            mirrors.play(at + beat, "bell", pitch, 0.103, pan)
            mirrors.play(at + beat + 0.75, "pluck", pitch - 12, 0.065, -pan)
    furnace.save("foundry", 0.27)
    mirrors.save("reflections", 0.24)


if __name__ == "__main__":
    bake()
    bake_arenas()
