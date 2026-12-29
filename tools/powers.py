"""Makes painted/powers/: the picture and the sound of each power, for every theme that has none of its own.

    python tools/powers.py        needs numpy, soundfile and ImageMagick 7

Drawn and played from numbers alone, in the colours murgulp/UI/Window.lua gives them.
"""

import pathlib
import subprocess

import numpy as np
import soundfile

RATE = 44100
FOLDER = pathlib.Path("painted/powers")
LINE = 'stroke="#0b0d18" stroke-width="5" stroke-linejoin="round" stroke-linecap="round"'
# Per power the colour of its rim, and what is on it.
PICTURES = {
    "haste": ("#ffd926", f'<path d="M74 14L30 72H60L48 114L98 52H68Z" fill="#ffe14d" {LINE}/>'),
    "freeze": (
        "#73d9ff",
        '<g stroke="#dff6ff" stroke-width="8" stroke-linecap="round" fill="none">'
        + "".join(f'<path transform="rotate({turn} 64 64)" d="M64 64V22M52 28L64 40L76 28"/>' for turn in range(0, 360, 60))
        + "</g>",
    ),
    "blast": (
        "#ff7326",
        f'<circle cx="58" cy="74" r="32" fill="#2b2f3f" {LINE}/><rect x="70" y="34" width="20" height="16" rx="4" transform="rotate(40 80 42)" fill="#6b7288" {LINE}/>'
        '<path d="M86 36Q92 22 102 26" fill="none" stroke="#d8b27a" stroke-width="6" stroke-linecap="round"/>'
        '<path d="M103 12L107 21L116 24L107 28L104 37L99 28L90 25L99 21Z" fill="#ffd23d"/><circle cx="46" cy="62" r="8" fill="#8f97b0"/>',
    ),
    "vanish": (
        "#a666f2",
        f'<path d="M28 106V60C28 34 44 20 64 20S100 34 100 60V106L88 94L76 106L64 94L52 106L40 94Z" fill="#c9a6ff" fill-opacity="0.55" stroke="#e6d6ff" stroke-width="5" stroke-dasharray="12 9" stroke-linecap="round"/>'
        '<circle cx="50" cy="58" r="9" fill="#fff"/><circle cx="78" cy="58" r="9" fill="#fff"/><circle cx="52" cy="59" r="4" fill="#0b0d18"/><circle cx="80" cy="59" r="4" fill="#0b0d18"/>',
    ),
    "ward": (
        "#f2f2cc",
        f'<path d="M64 18L100 30V62C100 86 84 102 64 112C44 102 28 86 28 62V30Z" fill="#f4efc4" {LINE}/><path d="M64 30L90 39V62C90 80 78 92 64 100Z" fill="#c9b765"/>',
    ),
}


def pictures():
    for name, (rim, drawing) in PICTURES.items():
        svg = (
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 128 128">'
            f'<circle cx="64" cy="64" r="60" fill="#141a33" stroke="{rim}" stroke-width="6"/>'
            f'<g transform="translate(64 64) scale(0.8) translate(-64 -64)">{drawing}</g></svg>'
        )
        subprocess.run(["magick", "-background", "none", "-density", "96", "svg:-", f"png32:{FOLDER / name}.png"], input=svg.encode(), check=True)


def seconds(length):
    return np.arange(int(RATE * length)) / RATE


def tone(pitch):
    """A tone of which the pitch changes, in hertz per sample."""
    return np.sin(2 * np.pi * np.cumsum(pitch) / RATE)


def noise(length, low):
    """Noise without what is above `low` hertz."""
    some = np.fft.rfft(np.random.default_rng(1).standard_normal(int(RATE * length)))
    some[np.fft.rfftfreq(int(RATE * length), 1 / RATE) > low] = 0
    some = np.fft.irfft(some, int(RATE * length))
    return some / np.abs(some).max()


def bells(length, *notes):
    """Glass: a note every so often, each with the tones a bell has."""
    time, all_of_it = seconds(length), np.zeros(int(RATE * length))
    for at, key in notes:
        since = np.maximum(time - at, 0)
        hertz = 440 * 2 ** ((key - 69) / 12)
        for times, loud, fall in ((1, 1, 6), (2.76, 0.5, 9), (5.4, 0.25, 14)):
            all_of_it += (time >= at) * loud * np.sin(2 * np.pi * hertz * times * since) * np.exp(-since * fall)
    return all_of_it


def sounds():
    time = seconds(0.5)
    yield "haste", tone(300 + 1500 * (time / 0.5) ** 2) * (0.6 + 0.4 * np.sin(2 * np.pi * 24 * time)) * np.exp(-time * 2)
    yield "freeze", bells(0.9, (0, 96), (0.05, 91), (0.1, 88), (0.16, 84), (0.22, 79)) + 0.3 * np.resize(noise(0.9, 9000), int(RATE * 0.9)) * np.exp(-seconds(0.9) * 12)
    time = seconds(1.1)
    yield "blast", np.tanh(3 * (tone(40 + 110 * np.exp(-time * 12)) * np.exp(-time * 4) + noise(1.1, 1400) * np.exp(-time * 5)))
    time = seconds(0.7)
    yield "vanish", tone(900 * np.exp(-time * 2.5) * (1 + 0.04 * np.sin(2 * np.pi * 9 * time))) * np.exp(-time * 3) + 0.4 * noise(0.7, 3500) * np.sin(np.pi * time / 0.7)
    yield "ward", bells(1.0, (0, 72), (0.07, 79), (0.14, 84))
    yield "broken", bells(0.6, (0, 101), (0.02, 94), (0.06, 99), (0.11, 90)) + 0.6 * noise(0.6, 12000) * np.exp(-seconds(0.6) * 22)


def main():
    FOLDER.mkdir(parents=True, exist_ok=True)
    pictures()
    for name, wave in sounds():
        # In and out without a click, and as loud as each other.
        edge = int(RATE * 0.004)
        wave[:edge] *= np.linspace(0, 1, edge)
        wave[-10 * edge :] *= np.linspace(1, 0, 10 * edge)
        wave *= min(0.16 / np.sqrt(np.mean(wave**2)), 0.8 / np.abs(wave).max())
        soundfile.write(FOLDER / f"{name}.ogg", wave, RATE, format="OGG", subtype="VORBIS")
        print(name, round(len(wave) / RATE, 2), "s", round(float(np.abs(wave).max()), 2))


main()
