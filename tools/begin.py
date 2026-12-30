"""Cuts the quiet start off sounds, so that they are heard at once.

    python tools/begin.py <folder with .ogg files> <folder for the result>

A name that begins with a theme, as those of power-sounds.json, goes to the folder of that theme there:
yuri-haste-1.ogg becomes yuri/haste-1.ogg. It needs soundfile and numpy.
"""

import pathlib
import sys

import numpy as np
import soundfile

THEMES = ("diablo2", "yuri", "aoe2", "tibsun", "generals")
# Heard is what has this part of the loudest moment; so many seconds are kept before it, and fade in.
HEARD, BEFORE, MOMENT = 0.25, 0.02, 0.01

source, target = map(pathlib.Path, sys.argv[1:3])
for file in sorted(source.glob("*.ogg")):
    sound, rate = soundfile.read(file, always_2d=True)
    size = int(rate * MOMENT)
    loud = [np.sqrt(np.mean(sound[at : at + size] ** 2)) for at in range(0, len(sound), size)]
    first = next(i for i, one in enumerate(loud) if one >= HEARD * max(loud))
    start = max(0, first * size - int(rate * BEFORE))
    sound = sound[start:]
    if start:
        fade = int(rate * BEFORE)
        sound[:fade] *= np.linspace(0, 1, fade)[:, None]
    theme, _, rest = file.name.partition("-")
    to = target / theme / rest if theme in THEMES else target / file.name
    to.parent.mkdir(parents=True, exist_ok=True)
    soundfile.write(to, sound, rate, format="OGG", subtype="VORBIS")
    print(f"{file.name}: {start / rate:.2f} s off")
