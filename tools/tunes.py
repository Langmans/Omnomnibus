"""Makes the music and the notes of the jungle in painted/jungle, and the disco in painted/keeper, all by sums.

    python tools/tunes.py

The jungle has a marimba, a bass and drums of skin and wood. Needs numpy and soundfile.
"""

import numpy as np
import soundfile

from night import RATE, saw, shaped, softer

rng = np.random.default_rng(4)


def seconds(length):
    return np.arange(int(length * RATE)) / RATE


def hertz(key):
    """Of a key of a piano."""
    return 440 * 2 ** ((key - 69) / 12)


def marimba(key, length=0.9):
    """A bar of wood: its tone, one two octaves up that dies at once, and the knock."""
    time, tone = seconds(length), hertz(key)
    sound = np.sin(2 * np.pi * tone * time) * np.exp(-time * 6)
    sound += 0.35 * np.sin(2 * np.pi * tone * 3.93 * time) * np.exp(-time * 22)
    sound += 0.12 * np.sin(2 * np.pi * tone * 9.2 * time) * np.exp(-time * 60)
    return sound * np.minimum(1, time / 0.002)


def skin(tone, fall, slap=0.2):
    """A drum of skin: its tone sinks after the blow."""
    time = seconds(0.5)
    sound = np.sin(2 * np.pi * (tone * time + tone * 0.02 * (1 - np.exp(-time * 30)))) * np.exp(-time * fall)
    noise = softer(rng.standard_normal(len(time)), 1800) * np.exp(-time * 70)
    return (sound + slap * noise) * np.minimum(1, time / 0.001)


def shaker():
    time = seconds(0.12)
    noise = rng.standard_normal(len(time))
    return (noise - softer(noise, 5000)) * np.minimum(1, time / 0.02) * np.exp(-time * 40)


class Loop:
    """Where sounds are put by the beat; what runs over the end sounds in the start."""

    def __init__(self, beats, pace, ends=False):
        self.beat, self.ends = 60 / pace, ends
        self.out = np.zeros((int(beats * self.beat * RATE), 2))

    def add(self, sound, beat, loud, side=0.0):
        at = int(beat * self.beat * RATE) + np.arange(len(sound))
        if self.ends:
            sound, at = sound[at < len(self.out)], at[at < len(self.out)]
        at %= len(self.out)
        self.out[at, 0] += sound * loud * min(1, 1 - side)
        self.out[at, 1] += sound * loud * min(1, 1 + side)

    def save(self, file, loud=0.7, fade=0.0):
        out = np.tanh(self.out * 1.1)
        if fade:
            left = np.arange(len(out))[::-1] / RATE
            out = out * np.minimum(1, left / fade)[:, None]
        out *= loud / np.abs(out).max()
        # All at once is too much for it.
        with soundfile.SoundFile(file, "w", RATE, 2, "VORBIS", format="OGG") as target:
            for i in range(0, len(out), RATE):
                target.write(out[i : i + RATE])
        print(file, round(len(out) / RATE, 1), "seconds")


# Per four beats: the bass, and the chord over it.
JUNGLE = [
    (45, (57, 60, 64)), (45, (57, 60, 64)), (43, (55, 59, 62)), (45, (57, 60, 64)),
    (41, (57, 60, 65)), (43, (55, 59, 62)), (45, (57, 60, 64)), (40, (56, 59, 64)),
]
# In eighths: which tone of the chord the marimba plays, or none; the second answers the first.
CALL = (0, None, 2, 1, None, 2, 0, None)
ANSWER = (3, 2, None, 4, None, 3, 2, 1)
CONGAS = ((0, "low"), (0.75, "high"), (1.5, "high"), (2, "low"), (2.5, "slap"), (3, "high"), (3.5, "high"))


def jungle():
    drums = {"low": skin(92, 9), "high": skin(164, 13), "slap": skin(210, 26, 0.7)}
    deep, rattle = skin(54, 7), shaker()
    rounds = 5
    loop = Loop(len(JUNGLE) * rounds * 4, 116)
    for bar in range(len(JUNGLE) * rounds):
        bass, chord = JUNGLE[bar % len(JUNGLE)]
        part, start = bar // len(JUNGLE), bar * 4
        tones = [key + 12 for key in chord] + [key + 24 for key in chord]
        loop.add(deep, start, 0.6)
        loop.add(deep, start + 2.5, 0.42)
        for beat, name in CONGAS:
            loop.add(drums[name], start + beat, 0.24, 0.35 if name == "high" else -0.2)
        for eighth in range(8):
            loop.add(rattle, start + eighth / 2 + (0.06 if eighth % 2 else 0), 0.05 if eighth % 2 else 0.09, -0.5)
        for beat in (0, 1.5, 3):
            note = shaped(softer(saw(bass, 0.4), 320), 0.006, 0.2)
            loop.add(note, start + beat, 0.42)
        # At first only the drums and one marimba; in the fourth round the drums are nearly alone.
        lines = {0: (CALL,), 1: (CALL, ANSWER), 2: (CALL, ANSWER), 3: (), 4: (CALL, ANSWER)}[part]
        for number, line in enumerate(lines):
            for eighth, tone in enumerate(line):
                if tone is None or (number == 1 and bar % 2 == 0):
                    continue
                key = tones[tone] + (12 if part == 2 and number == 1 else 0)
                loop.add(marimba(key), start + eighth / 2, 0.26, 0.45 if number else -0.35)
        if part == 3 and bar % 2 == 1:
            for i in range(6):
                loop.add(drums["high" if i % 2 else "slap"], start + 2.5 + i / 4, 0.2 + 0.03 * i, 0.2)
    loop.save("painted/jungle/drums.ogg")

    for number, key in enumerate((81, 84, 88), 1):
        note = Loop(1, 200, True)
        note.add(marimba(key, 0.3), 0, 0.8)
        note.save(f"painted/jungle/coin-{number}.ogg", 0.4, 0.05)

    def tune(name, notes, beats, pace, rolls=()):
        some = Loop(beats, pace, True)
        for beat, key in notes:
            some.add(marimba(key), beat, 0.5)
        for beat, drum in rolls:
            some.add(drums.get(drum, deep), beat, 0.5)
        some.save(f"painted/jungle/{name}-1.ogg", 0.6, 0.1)

    tune("extraLife", ((0, 76), (0.5, 79), (1, 84), (1.5, 88), (2, 91)), 4, 200)
    tune("cleared", ((0, 69), (0.5, 72), (1, 76), (1.5, 81), (2.5, 79), (3, 81), (4, 84), (4, 88)), 7, 170,
         ((0, "deep"), (1, "high"), (2, "deep"), (3, "slap"), (4, "deep"), (4, "slap")))
    tune("all", [(i / 4, 69 + step) for i, step in enumerate((0, 3, 5, 7, 10, 12, 15, 17, 19, 22, 24, 27))] + [(3.5, 93), (3.5, 88)],
         7, 150, [(i / 2, "high" if i % 2 else "deep") for i in range(7)] + [(3.5, "deep"), (3.5, "slap")])
    tune("over", ((0, 76), (1, 72), (2, 69), (3.5, 64), (3.5, 57)), 7, 130, ((3.5, "deep"),))


# The disco: a chord per four beats, the bass jumps an octave.
DISCO = [(45, (57, 60, 64, 67)), (50, (57, 60, 62, 66)), (43, (55, 59, 62, 66)), (48, (55, 60, 64, 67))]


def disco():
    time = seconds(0.35)
    kick = np.sin(2 * np.pi * (46 * time + 7 * (1 - np.exp(-time * 35)))) * np.exp(-time * 11)
    noise = rng.standard_normal(int(0.3 * RATE))
    high, long = noise - softer(noise, 6500), seconds(0.3)
    hat, clap = high * np.exp(-long * 26), (noise - softer(noise, 900)) * np.exp(-long * 17)
    loop = Loop(28, 120, True)
    for bar in range(7):
        bass, chord = DISCO[bar % 4]
        for beat in range(4):
            at = bar * 4 + beat
            loop.add(kick, at, 0.75)
            loop.add(hat, at + 0.5, 0.16, 0.2)
            if beat % 2:
                loop.add(clap, at, 0.22)
            for half in (0, 0.5):
                note = shaped(softer(saw(bass + (12 if half else 0), 0.24), 700), 0.004, 0.13)
                loop.add(note, at + half, 0.42)
            # The guitar, always just after the beat.
            for late in (0.25, 0.75):
                stab = sum(shaped(softer(saw(key + 12, 0.1), 3000), 0.002, 0.04) for key in chord)
                loop.add(stab, at + late, 0.05, -0.5)
        strings = sum(saw(key + 12, 2, d) for key in chord[1:] for d in (-0.07, 0.08))
        time = np.arange(len(strings)) / RATE
        loop.add(softer(strings, 2400) * np.minimum(1, time / 0.15) * np.minimum(1, (2 - time) / 0.1), bar * 4, 0.028, 0.3)
        if bar % 2:
            for i, key in enumerate((76, 79, 81, 84)):
                loop.add(shaped(softer(saw(key + 12, 0.2), 4000), 0.004, 0.09), bar * 4 + 2 + i / 2, 0.08, 0.5)
    loop.save("painted/keeper/disco-1.ogg", 0.7, 1.2)


if __name__ == "__main__":
    jungle()
    disco()
