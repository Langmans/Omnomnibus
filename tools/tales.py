"""Makes the music and the notes of painted/stars, elf and plumber, and the bombs of painted/duke, all by sums, on melodies of our own.

    python tools/tales.py

A march on brass, a road on flute and harp, and pipes that are hit. Needs numpy and soundfile.
"""

import numpy as np

from night import saw, shaped, softer
from tunes import RATE, Loop, hertz, marimba, rng, seconds, shaker, skin

NOISE = rng.standard_normal(RATE)


def held(length, rise, end=0.06):
    time = seconds(length)
    return np.minimum(1, time / rise) * np.minimum(1, (time[-1] - time) / end)


def brass(key, length):
    sound = saw(key, length) + saw(key, length, 0.06) + 0.5 * saw(key - 12, length, -0.04)
    return softer(sound, 1500) * held(length, 0.045) * 0.5


def flute(key, length):
    time = seconds(length)
    wave = 2 * np.pi * hertz(key) * time + 0.12 * np.sin(2 * np.pi * 5 * time) * np.minimum(1, time * 2)
    breath = softer(np.resize(NOISE, len(time)), 3000) * 0.05
    return (np.sin(wave) + 0.22 * np.sin(2 * wave) + 0.06 * np.sin(3 * wave) + breath) * held(length, 0.05)


def harp(key, length=1.4):
    time, tone = seconds(length), hertz(key)
    return sum(np.sin(2 * np.pi * tone * n * time) * np.exp(-time * (2.5 + 2 * n)) / n for n in (1, 2, 3, 4)) * held(length, 0.002)


def pipe(key, length=0.5):
    """A pipe of copper that is hit: hollow, with a ring that is no part of its tone."""
    time, tone = seconds(length), hertz(key)
    sound = np.sin(2 * np.pi * tone * time) * np.exp(-time * 9) + 0.4 * np.sin(2 * np.pi * tone * 3 * time) * np.exp(-time * 14)
    return (sound + 0.18 * np.sin(2 * np.pi * tone * 5.4 * time) * np.exp(-time * 8)) * held(length, 0.001)


def tuba(key, length):
    return softer(saw(key, length), 420) * held(length, 0.02)


def snare(length=0.22):
    noise = NOISE[: int(length * RATE)]
    return (noise - softer(noise, 1200)) * np.exp(-seconds(length)[: len(noise)] * 22) * 0.6


def play(loop, line, start, instrument, pace, loud, side=0.0, up=0):
    """A melody of keys and how many beats each lasts; no key is a rest."""
    beat = start
    for key, beats in line:
        if key:
            loop.add(instrument(key + up, beats * 60 / pace * 0.95), beat, loud, side)
        beat += beats


# A march: the bass and its chord per four beats, and what the brass plays over eight of those.
STARS = [
    (36, (60, 64, 67)), (38, (62, 66, 69)), (36, (60, 64, 67)), (43, (62, 67, 71)),
    (45, (60, 64, 69)), (41, (60, 65, 69)), (38, (62, 66, 69)), (43, (62, 67, 71)),
]
STARS_LINE = (
    (64, 1), (67, 0.5), (69, 0.5), (71, 2), (69, 1), (66, 1), (62, 2), (64, 1), (67, 0.5), (69, 0.5), (72, 1.5), (71, 0.5),
    (74, 3), (None, 1), (76, 1.5), (74, 0.5), (72, 1), (69, 1), (72, 1.5), (69, 0.5), (65, 2), (66, 1), (69, 1), (74, 1), (72, 1),
    (71, 3), (None, 1),
)


def stars():
    pace, rounds = 104, 3
    loop, drum, rattle = Loop(len(STARS) * rounds * 4, pace), skin(62, 7), snare()
    for bar in range(len(STARS) * rounds):
        bass, chord = STARS[bar % len(STARS)]
        part, start = bar // len(STARS), bar * 4
        for beat in (0, 2):
            loop.add(tuba(bass, 0.5), start + beat, 0.42)
            loop.add(drum, start + beat, 0.45)
        for at, loud in ((0, 0.2), (1, 0.24), (1.5, 0.12), (1.75, 0.12), (2, 0.2), (3, 0.24), (3.5, 0.14)):
            loop.add(rattle, start + at, loud, 0.2)
        for key in chord:
            strings = softer(saw(key, 4.2 * 60 / pace, 0.05) + saw(key, 4.2 * 60 / pace, -0.05), 1100)
            loop.add(strings * held(4.2 * 60 / pace, 0.3, 0.3), start, 0.045, -0.3)
        if part == 1:
            for i in range(16):
                loop.add(harp(chord[i % 3] + 12 * (1 + i // 6 % 2), 0.5), start + i / 4, 0.09, 0.5 if i % 2 else -0.5)
        if bar % len(STARS) == 0:
            play(loop, STARS_LINE, start, flute if part == 1 else brass, pace, 0.2 if part == 1 else 0.17, 0.0, 12 if part == 1 else 0)
            if part == 2:
                play(loop, STARS_LINE, start, flute, pace, 0.1, 0.4, 12)
    loop.save("painted/stars/march.ogg")

    def bell(key, length=0.6):
        time, tone = seconds(length), hertz(key)
        return (np.sin(2 * np.pi * tone * time) + 0.5 * np.sin(2 * np.pi * tone * 2.76 * time)) * np.exp(-time * 9) * held(length, 0.002)

    notes("stars", bell, (88, 91, 95), brass)


# A road through hills, in D as the old church scales have it, three beats to a bar.
ELF = [
    (38, (62, 65, 69)), (36, (60, 64, 67)), (38, (62, 65, 69)), (43, (62, 67, 71)),
    (41, (60, 65, 69)), (36, (60, 64, 67)), (45, (60, 64, 69)), (38, (62, 65, 69)),
]
ELF_LINE = (
    (74, 2), (77, 1), (76, 1), (72, 2), (74, 1), (69, 1), (71, 1), (71, 3), (77, 1.5), (79, 0.5), (81, 1), (79, 1), (76, 2),
    (72, 1), (74, 1), (76, 1), (74, 3),
)


def elf():
    pace, rounds = 112, 4
    loop, drum, rattle = Loop(len(ELF) * rounds * 3, pace), skin(80, 8, 0.1), shaker()
    for bar in range(len(ELF) * rounds):
        bass, chord = ELF[bar % len(ELF)]
        part, start = bar // len(ELF), bar * 3
        for i, tone in enumerate((0, 1, 2, 1, 2, 1)):
            loop.add(harp(chord[tone] + (12 if i in (2, 4) else 0)), start + i / 2, 0.16, -0.45)
        loop.add(harp(bass, 1.8), start, 0.42)
        if part:
            loop.add(drum, start, 0.35)
            loop.add(drum, start + 2, 0.2)
            for beat in (1, 2, 2.5):
                loop.add(rattle, start + beat, 0.1, 0.4)
        if bar % len(ELF) == 0 and part != 0:
            play(loop, ELF_LINE, start, flute, pace, 0.24, 0.2)
            if part == 3:
                play(loop, ELF_LINE, start, brass, pace, 0.07, -0.2, -12)
    loop.save("painted/elf/road.ogg")
    notes("elf", harp, (86, 89, 93), harp)


# A walk through the cellar: the bass goes up and down, the pipes answer just after the beat.
PLUMBER = [
    (41, (65, 69, 72)), (38, (62, 65, 69)), (43, (62, 65, 70)), (36, (64, 67, 70)),
    (41, (65, 69, 72)), (45, (64, 67, 72)), (46, (62, 65, 70)), (36, (64, 67, 70)),
]
PLUMBER_LINE = (
    (72, 0.5), (None, 0.5), (69, 0.5), (70, 0.5), (72, 1), (77, 1), (74, 0.75), (72, 0.25), (69, 1), (None, 2),
    (70, 0.5), (None, 0.5), (67, 0.5), (69, 0.5), (70, 1), (74, 1), (72, 0.75), (70, 0.25), (67, 1), (None, 2),
    (72, 0.5), (None, 0.5), (69, 0.5), (70, 0.5), (72, 1), (81, 1), (79, 0.5), (76, 0.5), (72, 1), (None, 2),
    (77, 0.5), (74, 0.5), (70, 1), (74, 0.5), (77, 0.5), (79, 1), (76, 0.5), (72, 0.5), (76, 0.5), (79, 0.5), (77, 1), (None, 1),
)


def plumber():
    pace, rounds = 132, 4
    loop, drum, rattle, slap = Loop(len(PLUMBER) * rounds * 4, pace), skin(70, 12), shaker(), snare(0.15)
    for bar in range(len(PLUMBER) * rounds):
        bass, chord = PLUMBER[bar % len(PLUMBER)]
        part, start = bar // len(PLUMBER), bar * 4
        for beat, key in ((0, bass), (1, bass + 7), (2, bass + 12), (3, bass + 7)):
            loop.add(tuba(key, 0.3), start + beat, 0.4)
            for tone in chord:
                loop.add(marimba(tone, 0.3), start + beat + 0.5, 0.09, -0.4)
            loop.add(rattle, start + beat + 0.5, 0.12, 0.5)
        for beat in (0, 2):
            loop.add(drum, start + beat, 0.4)
            loop.add(slap, start + beat + 1, 0.18, 0.1)
        if part == 2 and bar % 2:
            for i in range(8):
                loop.add(pipe(chord[i % 3] + 12 * (i % 2)), start + 2 + i / 4, 0.14, 0.6 if i % 2 else -0.6)
        if bar % len(PLUMBER) == 0 and part != 2:
            play(loop, PLUMBER_LINE, start, lambda key, length: pipe(key), pace, 0.3, 0.15, 12 if part == 3 else 0)
            if part == 3:
                play(loop, PLUMBER_LINE, start, tuba, pace, 0.13, -0.3, -12)
    loop.save("painted/plumber/pipes.ogg")
    notes("plumber", pipe, (84, 88, 91), pipe)


def booms():
    """The bombs of painted/duke: a blow that sinks, and what rolls on after it."""
    for number, (tone, low) in enumerate(((62, 900), (50, 650)), 1):
        time = seconds(1.6)
        blow = np.sin(2 * np.pi * (tone * 0.5 * time + 6 * (1 - np.exp(-time * 14)))) * np.exp(-time * 4)
        rolls = softer(np.resize(NOISE, len(time)), low) * 3 * np.exp(-time * 3.2)
        boom = Loop(1, 60 / 1.6, True)
        boom.add(np.tanh((blow + rolls) * 2.5) * held(1.6, 0.002, 0.3), 0, 0.6)
        boom.save(f"painted/duke/boom-{number}.ogg", 0.75, 0.2)


def notes(theme, coin, keys, voice):
    """The notes of the coins, and the short tunes."""
    for number, key in enumerate(keys, 1):
        note = Loop(1, 200, True)
        note.add(coin(key, 0.29), 0, 0.8)
        note.save(f"painted/{theme}/coin-{number}.ogg", 0.4, 0.05)
    root = keys[0] - 24
    drum = skin(70, 7)

    def tune(name, line, beats, pace, drums=()):
        some = Loop(beats, pace, True)
        beat = 0
        for steps, long in line:
            for step in steps:
                some.add(voice(root + step, long * 60 / pace), beat, 0.4)
            beat += long
        for at in drums:
            some.add(drum, at, 0.5)
        some.save(f"painted/{theme}/{name}-1.ogg", 0.6, 0.1)

    tune("extraLife", (((7,), 0.5), ((12,), 0.5), ((16,), 0.5), ((19,), 0.5), ((12, 24), 2)), 4, 200)
    tune("cleared", (((0,), 1), ((4,), 0.5), ((7,), 0.5), ((9,), 1), ((7,), 0.5), ((11,), 0.5), ((0, 7, 12), 3)), 7, 160, (0, 2, 4))
    tune("all", tuple(((step,), 0.25) for step in (0, 4, 7, 9, 12, 16, 19, 21)) + (((12, 16, 24), 0.5), ((14, 19, 26), 0.5), ((12, 19, 28), 3)),
         6, 150, (0, 1, 2, 2.5, 3))
    tune("over", (((12,), 1), ((9,), 1), ((5,), 1.5), ((0, 3), 3)), 7, 130, (3.5,))


if __name__ == "__main__":
    import pathlib

    for theme in ("stars", "elf", "plumber"):
        pathlib.Path("painted", theme).mkdir(parents=True, exist_ok=True)
    stars()
    elf()
    plumber()
    booms()
