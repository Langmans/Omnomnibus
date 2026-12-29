"""Draws the pictures and makes the sounds of the theme in packs/arcade, and the tunes of packs/kenney.

    python tools/arcade.py      from the repository's root; needs Pillow

Everything here is our own. The sound of swallowing (packs/arcade/potion.wav) is not: see theme.txt there.
"""

import math
import struct
import wave

from PIL import Image, ImageDraw

ARCADE, KENNEY = "packs/arcade/", "packs/kenney/"
SIZE, SMOOTH = 128, 4
RATE = 22050


# Pictures, on a field of 100 by 100, drawn four times as large and made smaller for smooth edges.


def picture(name, draw):
    scale = SIZE * SMOOTH / 100
    image = Image.new("RGBA", (SIZE * SMOOTH, SIZE * SMOOTH))
    pen = ImageDraw.Draw(image)

    def points(*xy):
        return [value * scale for value in xy]

    draw(pen, points)
    image.resize((SIZE, SIZE), Image.LANCZOS).save(ARCADE + name + ".png", optimize=True)


def murloc(opening):
    """A round yellow head that looks right, with fins, a bulging eye and its mouth this many degrees open."""

    def draw(pen, at):
        fin = (240, 130, 30)
        pen.polygon(at(30, 30, 34, 2, 46, 16, 58, 0, 64, 18, 74, 8, 72, 32), fill=fin)
        pen.polygon(at(18, 40, 0, 30, 6, 50, 0, 70, 18, 62), fill=fin)
        pen.pieslice(at(8, 14, 92, 98), opening, 360 - opening, fill=(255, 220, 40))
        if opening < 5:
            pen.line(at(56, 63, 86, 61), fill=(150, 90, 10), width=int(at(3)[0]))
        pen.ellipse(at(46, 12, 74, 40), fill=(255, 255, 255))
        pen.ellipse(at(58, 19, 71, 33), fill=(20, 20, 40))

    return draw


def jellyfish(color, afraid=False):
    """A dome on curling tentacles."""

    def draw(pen, at):
        dark = tuple(int(part * 0.65) for part in color)
        width = int(at(7)[0])
        for number, x in enumerate((20, 35, 50, 65, 80)):
            way = 1 if number % 2 else -1
            for step in range(0, 41):
                down = 58 + step
                across = x + way * 5 * math.sin(step / 40 * 2 * math.pi)
                pen.ellipse(at(across - 3.5, down - 3.5, across + 3.5, down + 3.5), fill=dark)
        pen.pieslice(at(8, 6, 92, 116), 180, 360, fill=color)
        pen.ellipse(at(8, 50, 92, 72), fill=color)
        pen.ellipse(at(22, 14, 40, 24), fill=tuple(min(part + 70, 255) for part in color))
        if afraid:
            pen.ellipse(at(30, 36, 40, 46), fill=(255, 235, 200))
            pen.ellipse(at(60, 36, 70, 46), fill=(255, 235, 200))
            pen.ellipse(at(43, 52, 57, 66), fill=(255, 235, 200))
            return
        for x in (24, 54):
            pen.ellipse(at(x, 28, x + 22, 54), fill=(255, 255, 255))
            pen.ellipse(at(x + 6, 36, x + 16, 48), fill=(20, 20, 60))

    return draw


def dot(pen, at):
    pen.ellipse(at(28, 28, 72, 72), fill=(255, 205, 165))


def flask(pen, at):
    pen.rectangle(at(40, 8, 60, 40), fill=(225, 235, 245))
    pen.rectangle(at(36, 4, 64, 14), fill=(150, 95, 50))
    pen.ellipse(at(14, 30, 86, 98), fill=(225, 235, 245))
    pen.chord(at(20, 36, 80, 93), -10, 190, fill=(230, 40, 60))
    pen.ellipse(at(30, 68, 40, 78), fill=(255, 150, 160))


# Sounds. A sound is a list of numbers from -1 to 1.


def tone(seconds, pitch, shape="square", fade=0.0, loud=1.0):
    """`pitch` is in Hz, or tells it for each moment from 0 to 1."""
    count, phase, out = int(seconds * RATE), 0.0, []
    for i in range(count):
        part = i / count
        phase += (pitch(part) if callable(pitch) else pitch) / RATE
        turn = phase % 1
        if shape == "square":
            value = 0.6 if turn < 0.5 else -0.6
        else:
            value = 4 * abs(turn - 0.5) - 1
        # In and out without a click.
        edge = min(1, i / 60, (count - i) / 200)
        out.append(value * edge * loud * (1 - fade * part))
    return out


def notes(text, beat, shape="square", fade=0.6, loud=1.0):
    """Notes such as C4 or F#5, a - for silence; each may have a length in beats: C4:2."""
    out = []
    for word in text.split():
        name, _, length = word.partition(":")
        seconds = beat * float(length or 1)
        if name == "-":
            out += [0.0] * int(seconds * RATE)
            continue
        half = "C C# D D# E F F# G G# A A# B".split().index(name[:-1]) + 12 * int(name[-1]) - 57
        out += tone(seconds, 440 * 2 ** (half / 12), shape, fade, loud)
    return out


def together(*parts):
    length = max(map(len, parts))
    return [sum(part[i] for part in parts if i < len(part)) for i in range(length)]


def save(path, sound, loud=0.5):
    top = max(map(abs, sound))
    with wave.open(path, "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", ""))
        file.writeframes(b"".join(struct.pack("<h", int(value / top * loud * 32767)) for value in sound))


def wail(part):
    """Six wails, each lower than the one before it."""
    turn = part * 6
    return (950 - 125 * int(turn)) * (1 - 0.55 * abs(2 * (turn % 1) - 1))


def main():
    picture("murloc", murloc(38))
    picture("murloc2", murloc(2))
    for name, color in (
        ("warrior", (235, 50, 50)),
        ("rogue", (245, 130, 200)),
        ("hunter", (40, 200, 200)),
        ("mage", (245, 150, 50)),
    ):
        picture(name, jellyfish(color))
    picture("fleeing", jellyfish((50, 70, 220), True))
    picture("coin", dot)
    picture("big", flask)

    save(ARCADE + "death.wav", tone(1.7, wail, "triangle") + tone(0.12, 160) + [0.0] * 900 + tone(0.12, 120))
    save(ARCADE + "shield.wav", notes("G4 C5 E5 G5 C6:3", 0.06))
    save(ARCADE + "shieldEnd.wav", notes("G5 E5 C5 G4:2", 0.07))
    save(ARCADE + "slay.wav", tone(0.45, lambda part: 250 + 1500 * part * part))
    save(ARCADE + "level.wav", notes("D4 A4 D5 - F5 D5 A5:3 - G5 E5 C5 E5 D5:4", 0.11), 0.4)
    save(ARCADE + "cleared.wav", notes("D5 F5 A5 D6 A5 D6:4", 0.1))
    save(ARCADE + "extraLife.wav", notes("E5 G5 E6 C6 D6 G6:2", 0.09))
    save(ARCADE + "over.wav", notes("D5 C5 A4 F4 D4:4", 0.18, "triangle"))

    # Two tunes of eight bars, over and over.
    bass = "D3 A3 D3 A3 C3 G3 C3 G3 A#2 F3 A#2 F3 A2 E3 A2 E3 "
    tune = "D5 - F5 D5 A5 - F5 - E5 - G5 E5 C5 - E5 - D5 - F5 D5 A#5 - A5 - C#5 E5 G5 E5 A5:4 "
    tune += "A5 - D6 A5 F5 - A5 - G5 - C6 G5 E5 - G5 - F5 - A#5 F5 D5 - F5 - E5 C#5 E5 G5 A4:4 "
    save(
        ARCADE + "music.wav",
        together(notes(tune, 0.13, loud=0.5), notes(bass * 2, 0.26, "triangle", 0.4)),
    )
    bass = "F3 C4 A3 C4 A#3 F4 D4 F4 C3 G3 E3 G3 F3 C4 A3 C4 "
    tune = "C5:2 A5 G5 F5:2 C5:2 D5:2 A#5 A5 G5:4 E5:2 G5 A#5 A5:2 G5:2 A5 G5 F5 E5 F5:4 "
    tune += "A5:2 C6 A5 G5:2 F5:2 A#5:2 D6 A#5 A5:4 G5:2 E5 C5 D5:2 E5:2 F5 A5 G5 E5 F5:4 "
    save(
        KENNEY + "music.wav",
        together(notes(tune, 0.16, "triangle", 0.8), notes(bass * 2, 0.32, "triangle", 0.7, 0.7)),
    )


main()
