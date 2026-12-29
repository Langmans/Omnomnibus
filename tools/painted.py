"""Makes painted/diablo2: paints the originals, and cuts them for the game.

    python tools/painted.py paint <folder> [names]    the originals, some 20 seconds each
    python tools/painted.py cut <folder>              painted/diablo2 out of the originals

Painting is done on the computer itself, by the open model Z-Image Turbo: PAINT is a script that takes a file, the
words, --seed, --size and --tile, and runs it with stable-diffusion.cpp. The same words and seed give the same
picture. It needs Pillow.
"""

import os
import pathlib
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageOps

PAINT = os.environ.get("PAINT", str(pathlib.Path.home() / ".claude/skills/paint-images/scripts/paint.mjs"))
OUT = pathlib.Path("painted/diablo2")
HERO = "A dark fantasy oil painting, game portrait icon: the head and shoulders of"
FACE = (
        "The face is large, seen from the front and in the middle of the picture. Strong warm golden light "
        "from the left, bright highlights, the background is empty and reaches all edges, bold clear shapes "
        "that read well when very small. "
)
# The words and the seed.
PORTRAITS = {
    "storyteller": (
        3,
        "A dark fantasy oil painting: the head and shoulders of a kind very old scholar, a long white beard, "
        "bushy white eyebrows, a wrinkled friendly face, a worn grey blue hooded robe, the top of a wooden "
        "staff beside him. He leans a little towards the viewer as if he begins a story. Plain dark brown "
        "background. "
        + FACE,
    ),
    "cowking": (
        3,
        "A dark fantasy oil painting: the head of a mighty black and white cow seen from the front, filling "
        "the whole picture, a big golden crown with red gems between two large curved horns, glowing orange "
        "eyes, pink muzzle with a golden ring in the nose, spiked iron armour at its neck. Plain dark red "
        "background, empty and reaching all edges. Strong warm golden light from the left, bold clear shapes "
        "that read well when very small. ",
    ),
    "sorceress": (
        3,
        HERO
        + "an adult sorceress with long straight black hair, olive skin, a thin golden headband with a red gem, "
        "golden earrings, a wide golden collar and an emerald green silk top. Plain dark blue background. "
        + FACE,
    ),
    "paladin": (
        3,
        HERO
        + "a proud dark-skinned paladin, clean-shaven, with short black hair and no helmet, wearing broad olive "
        "bronze shoulder plates with golden rims. Plain dark golden brown background. "
        + FACE,
    ),
    "druid": (
        3,
        HERO
        + "a rugged middle-aged druid with shoulder length reddish brown hair, a short stubble beard, and thick "
        "brown fur and leather hides on his shoulders with a small bone charm. Plain dark green background. "
        + FACE,
    ),
    "barbarian": (
        4,
        HERO
        + "a huge bald barbarian with a bare smooth chin and jaw, a thick neck, a stern scarred young face, "
        "blue war paint on his cheek and neck, and brown leather straps with an iron ring on his shoulder. "
        "Plain dark red background. "
        + FACE,
    ),
    "necromancer": (
        3,
        HERO
        + "a gaunt pale older necromancer with a high forehead and long grey hair combed straight back, hollow "
        "cheeks, a grim look, and dark leather shoulder armour with ivory bone plates. Plain dark grey green "
        "background. "
        + FACE,
    ),
    "amazon": (
        3,
        HERO
        + "an adult amazon warrior woman with auburn hair in a high ponytail, a bronze headband, no helmet, and "
        "red leather shoulder armour with golden rims. Plain dark teal background. "
        + FACE,
    ),
    "assassin": (
        3,
        HERO
        + "an adult assassin woman with short black hair combed back, a cold look, uncovered face, a high dark "
        "leather collar and large steel shoulder plates. Plain dark purple background. "
        + FACE,
    ),
    "warlock": (
        3,
        HERO
        + "a sinister warlock in a deep crimson hood, a black goatee, glowing violet eyes, and a silver clasp "
        "at his throat. Plain dark violet background. "
        + FACE,
    ),
    "chicken": (
        2,
        "A dark fantasy oil painting, game portrait icon: the head of a startled white chicken seen from the "
        "side, filling the picture, big red comb and wattle, wide round orange eye, open yellow beak. Plain "
        "dark blue background. Strong warm torch light from the upper left, bold clear shapes that read well "
        "when very small. ",
    ),
    "doomknight": (
        2,
        "A dark fantasy oil painting: the helmet of an undead black knight seen from the front, filling the "
        "picture, a heavy black iron great helm with two curved horns and a narrow slit with two burning red "
        "eyes, spiked black shoulder plates. Plain dark red background, empty and reaching all edges. "
        + FACE,
    ),
    "oblivionknight": (
        2,
        "A dark fantasy oil painting: the head and shoulders of an undead sorcerer knight, a pale bare skull "
        "with glowing ice blue eyes under a tall black iron crown, a torn dark blue cloak over black armour. "
        "Plain dark grey blue background, empty and reaching all edges. "
        + FACE,
    ),
    "venomlord": (
        2,
        "A dark fantasy oil painting: the head of a huge horned demon seen from the front, filling the "
        "picture, dark red leathery skin, two thick ram horns, small yellow eyes, a wide mouth with fangs and "
        "fire glowing in its throat. Plain nearly black background, empty and reaching all edges. "
        + FACE,
    ),
    "stormcaster": (
        2,
        "A dark fantasy oil painting: the head of a pale violet ghostly demon mage seen from the front, a "
        "smooth bony face, white glowing eyes, long thin tentacles hanging from its chin, small sparks of "
        "lightning around it. Plain dark violet background, empty and reaching all edges. "
        + FACE,
    ),
    "coin": (
        2,
        "A dark fantasy oil painting: one single old round gold coin seen straight from the front, a worn "
        "skull stamped on it, thick rim, strong shine, filling the picture. Plain pure black background, "
        "empty and reaching all edges. ",
    ),
    "shrine": (
        1,
        "A dark fantasy oil painting: a small ancient stone shrine seen from the front, filling the picture, a broad carved stone "
        "basin on a pedestal between two short horned pillars, filled with bright glowing red liquid light that shines upwards. "
        "Plain nearly black background, empty and reaching all edges. Bold clear shapes that read well when very small."
    ),
    "leg": (
        2,
        "A dark fantasy oil painting: an old wooden peg leg of a poor boy, standing upright. The upper third "
        "is a wide open funnel of rough worn brown and red leather for the knee, with a slanted rim that is "
        "much higher on the right than on the left, and a row of old stitches. Below it a long straight pole "
        "of pale rough wood, its lower half wrapped in dented grey metal, with a brass cap at the end. The "
        "whole object is seen and fills the height. Plain dark blue background, empty and reaching all edges. ",
    ),
    "cow": (
        2,
        "A dark fantasy oil painting, game portrait icon: the head of a fierce black and white cow seen from "
        "the front, filling the whole picture, two large curved pale horns, pink muzzle with flared nostrils, "
        "glowing orange eyes, white blaze down the forehead. Strong warm torch light from the upper left, "
        "bright highlights, plain dark mossy green background, bold clear shapes that read well when very "
        "small. ",
    ),
}
STONE = {
    "church-wall": (
        2,
        "A flat game texture seen straight from the front, filling the whole picture edge to edge: the wall "
        "of a sinister gothic cathedral, weathered grey stone blocks with carved pointed blind arches, stone "
        "tracery and small demon skulls, thin cracks that glow deep red. Even soft light, no perspective, the "
        "same detail everywhere. ",
    ),
    "church-floor": (
        2,
        "A flat game texture seen straight from above, filling the whole picture edge to edge: the floor of a "
        "dark infernal church, big cracked black and dark red flagstones, thin glowing red lines of molten "
        "light in a few cracks, old dried stains, dust. Even soft light, no perspective, the same detail "
        "everywhere. ",
    ),
    "field-wall": (
        2,
        "A flat game texture seen straight from the front, filling the whole picture edge to edge: an old dry "
        "stone wall of a farm field, rough rounded grey brown stones of many sizes stacked without mortar, "
        "dark gaps, some green moss and small tufts of grass. Dark fantasy oil painting, even soft light, no "
        "perspective, the same detail everywhere. ",
    ),
    "field-floor": (
        2,
        "A flat game texture seen straight from above, filling the whole picture edge to edge: a damp meadow "
        "at night, short dark green grass with patches of brown trampled mud and a few small stones. Dark "
        "fantasy oil painting, even soft light, no perspective, the same detail everywhere. ",
    ),
}
# The middle of a face and how much around it, of 256.
CUT = {
    "sorceress": (134, 98, 176),
    "paladin": (142, 104, 176),
    "druid": (150, 108, 176),
    "barbarian": (134, 110, 180),
    "necromancer": (134, 106, 170),
    "amazon": (134, 108, 180),
    "assassin": (132, 108, 176),
    "warlock": (128, 118, 186),
    "chicken": (122, 126, 240),
    "doomknight": (128, 106, 200),
    "oblivionknight": (128, 92, 166),
    "venomlord": (128, 120, 236),
    "stormcaster": (128, 118, 190),
    "shrine": (128, 126, 236),
    "coin": (128, 131, 174),
    "cowking": (128, 115, 229),
}
# How much lighter each stone gets, and which part of its height is used.
LIGHT = {"church-wall": (1.25, 0, 1), "church-floor": (1.7, 0, 1), "field-wall": (1.35, 0.17, 0.8), "field-floor": (1.6, 0, 1)}
# How far the leg leans; its background is as wide as the circle, so no corner is missed.
LEAN = 40
# The second step of a walk is the picture turned a little, over the colour of its background.
NOD, COW_BACK, KING_BACK = 7, (30, 48, 28), (70, 12, 14)


def paint(folder, names, portraits, stones):
    """Paints the originals of all, or of those with these names."""
    for name, (seed, words) in {**portraits, **stones}.items():
        if names and name not in names:
            continue
        size = ["--size=1024x1024", "--tile"] if name in stones else ["--size=768x768"]
        subprocess.run(["node", PAINT, str(folder / f"{name}.png"), words, f"--seed={seed}", *size], check=True)
        print(name)


def opened(folder, name):
    return Image.open(folder / f"{name}.png").convert("RGB")


def round_(image, file):
    """Cut round, as large as the game shows it at most."""
    image = image.convert("RGBA").resize((256, 256), Image.LANCZOS)
    mask = Image.new("L", (512, 512))
    ImageDraw.Draw(mask).ellipse((4, 4, 508, 508), fill=255)
    image.putalpha(mask.resize((256, 256), Image.LANCZOS))
    image.save(file, optimize=True)


def part(image, cut):
    """The part around a face: its middle and size, of 256."""
    x, y, size = cut
    unit, half = image.width / 256, size / 2
    x, y = min(max(x, half), 256 - half), min(max(y, half), 256 - half)
    return image.crop(tuple(int(v * unit) for v in (x - half, y - half, x + half, y + half)))


def tile(stone, file, light=1.0, top=0.0, bottom=1.0):
    """A texture that repeats: left and right fit by themselves; mirrored, the top and bottom do too."""
    stone = stone.crop((0, int(stone.height * top), stone.width, int(stone.height * bottom)))
    stone = stone.resize((640, round(640 * (bottom - top))), Image.LANCZOS)
    both = Image.new("RGB", (640, 2 * stone.height))
    both.paste(stone, (0, 0))
    both.paste(ImageOps.flip(stone), (0, stone.height))
    both.point(lambda v: min(255, int(v * light))).save(file, quality=88)


def cut(folder):
    OUT.mkdir(parents=True, exist_ok=True)
    for name in CUT:
        if name != "cowking":
            round_(part(opened(folder, name), CUT[name]), OUT / f"{name}.png")
    round_(opened(folder, "leg").rotate(-LEAN, resample=Image.BICUBIC), OUT / "leg.png")
    king = opened(folder, "cowking")
    round_(part(king, CUT["cowking"]), OUT / "king.png")
    nodding = king.rotate(NOD, resample=Image.BICUBIC, fillcolor=KING_BACK)
    round_(part(nodding, CUT["cowking"]), OUT / "king2.png")
    # The cow's horns touch the edge, so it gets some more background.
    cow = opened(folder, "cow")
    size, more = cow.width, int(cow.width * 0.07)
    wide = cow.filter(ImageFilter.GaussianBlur(30)).resize((size + 2 * more, size + 2 * more))
    mask = Image.new("L", cow.size)
    ImageDraw.Draw(mask).rectangle((25, 25, size - 25, size - 25), fill=255)
    wide.paste(cow, (more, more), mask.filter(ImageFilter.GaussianBlur(10)))
    round_(wide, OUT / "cow.png")
    round_(wide.rotate(NOD, resample=Image.BICUBIC, fillcolor=COW_BACK), OUT / "cow2.png")
    story = opened(folder, "storyteller").resize((512, 512), Image.LANCZOS)
    story.save(OUT / "storyteller.jpg", quality=90)
    for name, how in LIGHT.items():
        tile(opened(folder, name), OUT / f"{name}.jpg", *how)


if __name__ == "__main__":
    if sys.argv[1] == "paint":
        paint(pathlib.Path(sys.argv[2]), sys.argv[3:], PORTRAITS, STONE)
    else:
        cut(pathlib.Path(sys.argv[2]))
