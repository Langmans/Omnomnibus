"""Makes painted/robot/night.ogg: the music of the robot, on synthesizers that are only sums.

    python tools/night.py

A bass that never stops, slow chords, a melody in steps over them, and a drum of steel. Its end goes on into its start.
Needs numpy and soundfile.
"""

import numpy as np
import soundfile

RATE = 32000
BEAT = 60 / 108
# Per four beats: the bass, and the chord over it, as keys of a piano.
BARS = [
    (38, (50, 53, 57)), (38, (50, 53, 57)), (34, (50, 53, 58)), (36, (48, 52, 55)),
    (38, (50, 53, 57)), (43, (50, 55, 58)), (34, (50, 53, 58)), (33, (49, 52, 57)),
]
STEPS = (0, 1, 2, 1, 0, 2, 1, 2)
ROUNDS = 4
rng = np.random.default_rng(9)


def saw(key, seconds, detune=0.0):
    time = np.arange(int(seconds * RATE)) / RATE
    hertz = 440 * 2 ** ((key + detune - 69) / 12)
    return 2 * ((time * hertz + 0.37 * key) % 1) - 1


def softer(sound, hertz):
    """Takes the high tones away, more so the higher they are."""
    tones = np.fft.rfft(sound)
    at = np.fft.rfftfreq(len(sound), 1 / RATE)
    return np.fft.irfft(tones / (1 + (at / hertz) ** 4), len(sound))


def shaped(sound, rise, fall):
    time = np.arange(len(sound)) / RATE
    end = time[-1]
    return sound * np.minimum(1, time / rise) * np.exp(-time / fall) * np.minimum(1, (end - time) / 0.01)


def main():
    length = int(len(BARS) * ROUNDS * 4 * BEAT * RATE)
    out = np.zeros((length, 2))

    def add(sound, beat, loud, side=0.0):
        """Side is from -1, left, to 1; what runs over the end sounds in the start."""
        at = (int(beat * BEAT * RATE) + np.arange(len(sound))) % length
        out[at, 0] += sound * loud * min(1, 1 - side)
        out[at, 1] += sound * loud * min(1, 1 + side)

    thump_time = np.arange(int(0.3 * RATE)) / RATE
    thump = np.sin(2 * np.pi * (48 * thump_time + 9 * (1 - np.exp(-thump_time * 28)))) * np.exp(-thump_time * 13)
    noise = rng.standard_normal(int(0.5 * RATE))
    steel_time = np.arange(len(noise)) / RATE
    steel = sum(np.sin(2 * np.pi * hertz * steel_time) for hertz in (431, 673, 1187, 1723)) / 4
    steel = (0.6 * steel + 0.3 * (noise - softer(noise, 2500))) * np.exp(-steel_time * 11)

    for bar in range(len(BARS) * ROUNDS):
        bass, chord = BARS[bar % len(BARS)]
        part, start = bar // len(BARS), bar * 4
        for eighth in range(8):
            key = bass + (12 if eighth in (3, 6) else 0)
            note = saw(key, BEAT / 2) + saw(key, BEAT / 2, 0.09)
            add(shaped(softer(note, 420 + 160 * part), 0.004, 0.16), start + eighth / 2, 0.24)
        pad = sum(saw(key, 4.6 * BEAT, d) for key in chord for d in (-0.08, 0.07))
        time = np.arange(len(pad)) / RATE
        swell = np.minimum(1, time / 0.7) * np.minimum(1, (time[-1] - time) / 0.5)
        add(softer(pad, 900) * swell, start, 0.035, -0.3)
        add(softer(pad, 700) * swell, start + 0.05, 0.035, 0.3)
        if part > 0:
            for i in range(16):
                key = chord[STEPS[i % 8]] + (24 if part == 2 and i % 4 == 3 else 12)
                note = shaped(softer(saw(key, BEAT * 0.5), 2200), 0.003, 0.09)
                for back in range(3):
                    add(note, start + i / 4 + back * 0.75, 0.085 * 0.45**back, (-0.6, 0.6, -0.3)[back])
        if part in (1, 2):
            for beat in range(4):
                add(thump, start + beat, 0.5)
            add(steel, start + 1, 0.2, 0.15)
            add(steel, start + 3, 0.24, -0.15)
    out = np.tanh(out * 1.1)
    out *= 0.7 / np.abs(out).max()
    # All at once is too much for it.
    with soundfile.SoundFile("painted/robot/night.ogg", "w", RATE, 2, "VORBIS", format="OGG") as file:
        for i in range(0, length, RATE):
            file.write(out[i : i + RATE])
    print(length / RATE, "seconds")


if __name__ == "__main__":
    main()
