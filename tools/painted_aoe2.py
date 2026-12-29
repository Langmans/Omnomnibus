"""Makes painted/aoe2, as painted.py does painted/diablo2.

    python tools/painted_aoe2.py paint <folder> [names]
    python tools/painted_aoe2.py cut <folder>
"""

import pathlib
import sys

from painted import opened, paint, part, round_, tile

OUT = pathlib.Path("painted/aoe2")
FACE = (
    "The head and shoulders are seen from the front and fill the picture, strong warm daylight from the left, "
    "bold clear shapes that read well when very small. The background is one plain colour, empty, and reaches "
    "all edges: "
)
HERO = "A painted game portrait of the late Middle Ages, oil on wood: "
PORTRAITS = {
    "monk": (
        1,
        HERO
        + "a friendly middle-aged monk with a shaved crown and a ring of short brown hair, clean-shaven, a bright "
        "purple robe with a broad white stole, singing with his mouth open. " + FACE + "dark purple. ",
    ),
    "knight": (
        1,
        HERO
        + "a knight in a closed shining steel great helmet with a narrow slit, a bright red surcoat over chain "
        "mail. " + FACE + "dark red. ",
    ),
    "scout": (
        1,
        HERO
        + "a young rider with a simple round leather cap, a sharp look, a bright yellow tunic and a brown leather "
        "strap. " + FACE + "dark ochre. ",
    ),
    "archer": (
        1,
        HERO
        + "an archer with a bright green hood, a short brown beard, and the ends of white feathered arrows behind "
        "his shoulder. " + FACE + "dark green. ",
    ),
    "militia": (
        1,
        HERO
        + "a sturdy foot soldier with an iron hat with a wide brim, a big moustache and a bright blue padded coat. "
        + FACE + "dark blue. ",
    ),
    "boar": (
        1,
        HERO + "the head of an angry wild boar with two big white tusks and dark bristles. " + FACE + "dark red. ",
    ),
    "wolf": (
        1,
        HERO + "the head of a snarling grey wolf with yellow eyes and white fangs. " + FACE + "dark ochre. ",
    ),
    "lion": (
        1,
        HERO + "the head of a roaring lion with a thick golden brown mane. " + FACE + "dark green. ",
    ),
    "bear": (
        1,
        HERO + "the head of a growling brown bear with small dark eyes and open jaws. " + FACE + "dark blue. ",
    ),
    "relic": (
        1,
        "An oil painting of one small golden shrine for a relic, shaped as a little house with a steep roof and a "
        "round window, set with red and blue gems, shining brightly. It is seen from the front and fills the "
        "picture. The background is plain nearly black, empty, and reaches all edges. Bold clear shapes. ",
    ),
    "gold": (
        1,
        "An oil painting of a small heap of a few big raw nuggets of shining yellow gold, seen from the front, "
        "filling the picture. The background is plain pure black, empty, and reaches all edges. Bold clear shapes. ",
    ),
    "car": (
        1,
        "An oil painting of a small open sports car of the nineteen sixties, bright blue with two broad white "
        "stripes over its long round bonnet, round headlights, seen from the front and a little from the side, "
        "whole in the picture. No letters. The background is plain dark blue, empty, and reaches all edges. ",
    ),
}
STONE = {
    "village-wall": (
        3,
        "A flat game texture seen straight from the front, filling the whole picture edge to edge: masonry of many "
        "rough hewn rounded stones of different sizes, pale grey and warm sand, laid close together with deep dark "
        "joints, a little moss in them. "
        "Painted, even soft light, no perspective, the same detail everywhere. ",
    ),
    "village-floor": (
        1,
        "A flat game texture seen straight from above, filling the whole picture edge to edge: a sunny meadow, "
        "short bright green grass with a few small patches of trodden brown earth and tiny flowers. Painted, "
        "even soft light, no perspective, the same detail everywhere. ",
    ),
}
# The middle of what is shown and how much around it, of 256; the rest is shown whole.
CUT = {
    "monk": (128, 80, 150),
    "knight": (132, 92, 155),
    "scout": (133, 84, 150),
    "archer": (150, 100, 160),
    "militia": (127, 88, 160),
    "boar": (140, 118, 205),
    "wolf": (145, 112, 205),
    "lion": (145, 112, 205),
    "bear": (145, 108, 200),
    "relic": (128, 132, 226),
    "gold": (128, 140, 218),
    "car": (127, 160, 256),
}


def cut(folder):
    OUT.mkdir(parents=True, exist_ok=True)
    for name in PORTRAITS:
        round_(part(opened(folder, name), CUT.get(name, (128, 128, 256))), OUT / f"{name}.png")
    for name in STONE:
        tile(opened(folder, name), OUT / f"{name}.jpg")


if __name__ == "__main__":
    if sys.argv[1] == "paint":
        paint(pathlib.Path(sys.argv[2]), sys.argv[3:], PORTRAITS, STONE)
    else:
        cut(pathlib.Path(sys.argv[2]))
