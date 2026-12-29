"""Makes the moos of painted/diablo2 out of recordings of a real cow.

    python tools/moos.py <folder>

The recordings are JarredGibb's, on Freesound, under CC0: https://freesound.org/people/JarredGibb/. The folder has the
previews in high quality, named after their number there. Needs numpy and soundfile.
"""

import pathlib
import sys

import numpy as np
import soundfile

RATE = 44100
MOOS = {
    "moo-level": (233129, 233128),
    "moo-cry": (233127, 233134),
    "moo-gurgle": (233141, 233146),
    "moo-death": (233128, 233127),
}
# A dying cow slows down until this speed, and so sinks in tone.
DYING = 0.5

for name, numbers in MOOS.items():
    for i, number in enumerate(numbers, 1):
        moo, rate = soundfile.read(pathlib.Path(sys.argv[1]) / f"{number}.ogg")
        moo = moo if moo.ndim == 1 else moo.mean(axis=1)
        loud = np.flatnonzero(np.abs(moo) > 0.08 * np.abs(moo).max())
        moo = moo[loud[0] : loud[-1]]
        # A mean over what falls between two samples, so that nothing above the new rate stays.
        few = max(1, round(rate / RATE))
        moo = np.convolve(moo, np.ones(few) / few, "same")
        speed = rate / RATE
        size = int(len(moo) / speed / (0.5 + DYING / 2 if name == "moo-death" else 1))
        speeds = np.linspace(1, DYING, size) if name == "moo-death" else np.ones(size)
        moo = np.interp(np.cumsum(speeds) * speed, np.arange(len(moo)), moo)
        # As loud as each other, and without a click at either end.
        moo *= min(0.16 / np.sqrt(np.mean(moo**2)), 0.9 / np.abs(moo).max())
        ends = np.arange(len(moo))
        moo *= np.minimum(1, np.minimum(ends / (0.01 * RATE), ends[::-1] / (0.08 * RATE)))
        soundfile.write(f"painted/diablo2/{name}-{i}.ogg", moo, RATE, format="OGG", subtype="VORBIS")
        print(name, i, round(len(moo) / RATE, 2))
