"""Makes painted/aoe2/car-1.ogg: the horn of a car, twice.

    python tools/horn.py

Two horns a third apart, each a tone with many overtones, as a steel plate gives. Needs numpy and soundfile.
"""

import numpy as np
import soundfile

RATE = 32000
HORNS = (415, 523)
# When it sounds, and for how long.
TOOTS = ((0.0, 0.16), (0.26, 0.42))


def toot(seconds):
    time = np.arange(int(seconds * RATE)) / RATE
    out = np.zeros(len(time))
    for hertz in HORNS:
        for k in range(1, int(9000 / hertz)):
            # The plate is loudest around 2000 Hz.
            loud = (0.35 + np.exp(-(((k * hertz - 2100) / 1100) ** 2))) / k**0.35
            out += loud * np.sin(2 * np.pi * k * hertz * time + k * k)
    fade = np.minimum(1, np.minimum(time / 0.012, (seconds - time) / 0.03))
    return np.tanh(out / 3) * np.clip(fade, 0, 1)


def main():
    horn = np.zeros(int(1.0 * RATE))
    for at, seconds in TOOTS:
        sound = toot(seconds)
        horn[int(at * RATE) : int(at * RATE) + len(sound)] += sound
    # The street gives a little of it back.
    for late, part in ((0.043, 0.2), (0.071, 0.13), (0.118, 0.07)):
        horn[int(late * RATE) :] += part * horn[: -int(late * RATE)]
    soundfile.write("painted/aoe2/car-1.ogg", 0.5 * horn / np.abs(horn).max(), RATE, format="OGG", subtype="VORBIS")


main()
