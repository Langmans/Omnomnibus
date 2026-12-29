"""Makes painted/duke, painted/robot and painted/yuri, as painted.py does painted/diablo2.

    python tools/painted_more.py paint <folder> <theme> [names]
    python tools/painted_more.py cut <folder> <theme>

The folder has a folder per theme. The heroes are nobody who exists, and no copies of who is in those games.
"""

import pathlib
import random
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFilter

from painted import opened, paint, part, round_, tile

FACE = (
    " The head and shoulders are seen from the front and fill the picture, bold clear shapes that read well when very "
    "small. The background is one plain colour, empty, and reaches all edges: "
)
THING = " It fills the picture. The background is plain nearly black, empty, and reaches all edges. Bold clear shapes. No letters."
FLAT = (
    "A flat game texture seen straight from the front, filling the whole picture edge to edge: ",
    " Painted, even soft light, no perspective, the same detail everywhere, no letters.",
)
ACTION = "A painted game portrait in the style of a poster of an action film of the nineties, bold brush strokes: "
STEEL = "A painted game portrait of a dark future at night, oil paint, cold blue rim light: "
WAR = "A painted game portrait in the style of a bold propaganda poster of the cold war, strong light: "

THEMES = {
    "duke": {
        "hero": ACTION
        + "a tough action hero, a man with a black mullet, a thick black moustache, big golden aviator sunglasses and a "
        "cigar, in an olive green bomber jacket, grinning." + FACE + "dark orange.",
        "dancer": ACTION
        + "a cheerful disco dancer, the whole man from head to shoes, a big round afro, a white suit with a wide collar "
        "and wide trousers, one arm pointing up. The background is plain dark purple.",
        "dancer2": ACTION
        + "a cheerful disco dancer, the whole woman from head to shoes, long curly hair, a loose golden glitter suit with "
        "long sleeves and wide trousers, one arm pointing up. The background is plain dark purple.",
        "dancer3": ACTION
        + "a glamorous nightclub singer, the whole woman from head to shoes, adult, a short black bob in the style of the twenties "
        "with a silver headband, a long emerald green sequin evening gown with long sleeves that reaches the floor, a black "
        "feather boa, one arm up like a star. The "
        "background is plain dark purple.",
        "pig": ACTION
        + "an angry humanoid wild boar with small tusks in the dark blue uniform and cap of a police officer." + FACE + "dark red.",
        "lizard": ACTION
        + "a humanoid lizard soldier from space with yellow green scales, orange eyes and a steel collar, hissing." + FACE + "dark ochre.",
        "brute": ACTION
        + "a heavy crocodile soldier from space with a steel helmet, a jaw full of teeth and an armoured vest." + FACE + "dark green.",
        "brain": ACTION
        + "a floating pink brain creature from space with one big glowing blue eye, a small mouth with sharp teeth and "
        "a few tentacles." + FACE + "dark blue.",
        "ogre": ACTION + "a giant horned monster from space with a cannon on his shoulder, roaring." + FACE + "dark red.",
        "drone": ACTION
        + "a flying steel machine from space shaped as a manta with one glowing yellow lamp and a grid of a mouth." + FACE + "dark ochre.",
        "slime": ACTION + "a blob of shiny green slime with two eyes and a wide mouth full of drops." + FACE + "dark green.",
        "queen": ACTION
        + "a pale blue alien queen with a tall ridged head, many small eyes and mandibles." + FACE + "dark blue.",
        "gum": "An oil painting of one round shiny ball of bright pink bubble gum." + THING,
        "atom": "An oil painting of a glowing ball of bright cyan energy with three thin golden rings around it as the "
        "paths of an atom." + THING,
        "street-wall": FLAT[0] + "a wall of weathered dark red bricks with grey joints, a few patched places." + FLAT[1],
        "street-floor": FLAT[0] + "dark grey asphalt of a street with fine cracks and some patches." + FLAT[1],
        "club-wall": FLAT[0] + "tufted dark purple velvet padding with small brass buttons in a diamond pattern." + FLAT[1],
    },
    "robot": {
        "hero": STEEL
        + "a robot shaped as a fish man, a skull of polished chrome with a broad mouth of steel teeth, a steel fin on "
        "its head like a crest and two glowing red lenses as eyes, no skin." + FACE + "very dark blue.",
        "soldier": STEEL
        + "a weary resistance soldier with a dented steel helmet, a grey stubble beard and a red scarf." + FACE + "dark red.",
        "scout": STEEL
        + "a resistance scout, a young woman with short black hair, a yellow bandana and a smudge of soot on her cheek." + FACE + "dark ochre.",
        "sniper": STEEL
        + "a resistance sniper with a green hood, a cloth over his mouth and nose, and one round green lens over an eye." + FACE + "dark green.",
        "engineer": STEEL
        + "an old resistance engineer, a woman with wild white hair, round welding goggles on her forehead and a blue coat." + FACE + "dark blue.",
        "tank": STEEL + "a war machine with a blocky steel head, two gun barrels and one red lamp." + FACE + "dark red.",
        "drone": STEEL + "a flying machine as a steel wasp with a round yellow lens." + FACE + "dark ochre.",
        "spider": STEEL + "a machine as a steel spider with a cluster of small green lenses." + FACE + "dark green.",
        "mercury": STEEL
        + "a smooth head without a face made of liquid mercury, ripples and drops running over it." + FACE + "dark blue.",
        "bolt": "An oil painting of one thick steel hexagonal nut that shines pale gold." + THING,
        "cell": "An oil painting of a power cell of the future, a short thick glass cylinder with glowing red light in it "
        "between two steel caps." + THING,
        "ruin-wall": FLAT[0]
        + "broken grey blue concrete with cracks, holes of shots and some bent rusty steel rods." + FLAT[1],
        "ruin-floor": FLAT[0] + "dark ground covered in ash, fine rubble and small bits of metal." + FLAT[1],
        "factory-wall": FLAT[0] + "heavy riveted steel plates, dark blue grey, scratched, with thin seams." + FLAT[1],
        "factory-floor": FLAT[0] + "a dark steel grating of small diamonds, with a faint orange glow from below." + FLAT[1],
    },
    "yuri": {
        "hero": WAR
        + "a sinister mind reader, a gaunt old man with a completely bald head, thick dark eyebrows, glowing violet eyes and "
        "a thin smile, a steel headband with cables on both temples, a high black collar." + FACE + "dark purple.",
        "tesla": WAR
        + "a deep sea diver of steel for war: a big round copper helmet that closes all around, with one small round window "
        "that glows bright blue, no face to be seen, and on each shoulder a copper coil with blue lightning." + FACE + "dark red.",
        "commando": WAR
        + "a commando, a confident woman with a brown ponytail, a black beret and a yellow scarf." + FACE + "dark ochre.",
        "conscript": WAR
        + "a grumpy conscript with a big moustache, a grey fur hat with ear flaps and a long green coat." + FACE + "dark green.",
        "soldier": WAR
        + "a soldier with a round steel helmet with its strap loose, a square jaw and a blue uniform." + FACE + "dark blue.",
        "bruiser": WAR + "a huge bald mutant with grey green skin, a tiny head on enormous shoulders and an angry face." + FACE + "dark red.",
        "spider": WAR + "a small steel robot spider with one red lens and sharp front legs, ready to jump." + FACE + "dark ochre.",
        "dog": WAR + "a barking german shepherd guard dog with a spiked collar." + FACE + "dark green.",
        "squid": WAR + "a giant squid with a big angry yellow eye and curling arms." + FACE + "dark blue.",
        "ore": "An oil painting of a small heap of glittering golden ore, rough crystals." + THING,
        "brain": "An oil painting of a glowing purple brain in a glass jar with a steel lid and foot." + THING,
        "snow-wall": FLAT[0] + "a wall of dark red brick with bands of grey concrete, some snow on the ledges." + FLAT[1],
        "snow-floor": FLAT[0] + "trodden snow, pale blue white, with faint tracks and some frozen earth." + FLAT[1],
        "base-wall": FLAT[0] + "rows of sandbags, stacked neatly, olive and beige." + FLAT[1],
        "base-floor": FLAT[0] + "short dry green grass with patches of brown earth and tracks of caterpillars." + FLAT[1],
    },
}
# The middle of what is shown and how much around it, of 256; the rest is shown whole.
CUT = {
    ("duke", "hero"): (128, 96, 190),
    ("duke", "pig"): (128, 112, 206),
    ("duke", "lizard"): (146, 100, 196),
    ("duke", "brute"): (150, 96, 190),
    ("duke", "brain"): (136, 122, 244),
    ("duke", "ogre"): (140, 108, 206),
    ("duke", "drone"): (128, 122, 244),
    ("duke", "slime"): (128, 128, 248),
    ("duke", "queen"): (128, 104, 200),
    ("duke", "gum"): (128, 128, 218),
    ("duke", "atom"): (130, 126, 226),
    ("robot", "hero"): (140, 102, 204),
    ("robot", "soldier"): (120, 112, 212),
    ("robot", "scout"): (128, 112, 204),
    ("robot", "sniper"): (140, 110, 206),
    ("robot", "engineer"): (128, 96, 188),
    ("robot", "tank"): (132, 108, 216),
    ("robot", "drone"): (128, 112, 220),
    ("robot", "spider"): (136, 100, 196),
    ("robot", "mercury"): (122, 104, 200),
    ("robot", "bolt"): (128, 130, 214),
    ("robot", "cell"): (128, 138, 236),
    ("yuri", "hero"): (128, 118, 216),
    ("yuri", "tesla"): (138, 112, 206),
    ("yuri", "commando"): (124, 96, 186),
    ("yuri", "conscript"): (126, 96, 186),
    ("yuri", "soldier"): (140, 104, 196),
    ("yuri", "bruiser"): (136, 104, 196),
    ("yuri", "spider"): (128, 128, 244),
    ("yuri", "dog"): (128, 110, 216),
    ("yuri", "squid"): (130, 124, 226),
    ("yuri", "ore"): (128, 130, 226),
    ("yuri", "brain"): (128, 128, 250),
}


def club_floor(file):
    """Tiles of glass with light under them, each of another colour."""
    chance, tiles, size = random.Random(4), 8, 64
    image = Image.new("RGB", (tiles * size, tiles * size), (8, 6, 14))
    for x in range(tiles):
        for y in range(tiles):
            color = chance.choice(((52, 30, 150), (120, 26, 130), (30, 60, 160), (150, 30, 90), (70, 24, 140)))
            light = chance.uniform(0.55, 1.15)
            for ring in range(size // 2 - 3):
                # Lighter towards its middle.
                shade = light * (0.7 + 0.5 * ring / (size / 2))
                box = (x * size + 3 + ring, y * size + 3 + ring, (x + 1) * size - 4 - ring, (y + 1) * size - 4 - ring)
                ImageDraw.Draw(image).rectangle(box, fill=tuple(min(255, int(c * shade)) for c in color))
    image.save(file, quality=88)


def loose(image, file):
    """Somebody without what is behind them, which is one colour, in a frame of white perhaps."""
    image = image.resize((512, 512), Image.LANCZOS)
    behind = image.getpixel((256, 12))
    # The frame first, so that a white suit next to it stays.
    for x, y in ((1, 256), (510, 256)):
        if sum(image.getpixel((x, y))) > 700:
            ImageDraw.floodfill(image, (x, y), behind, thresh=60)
    away = ImageChops.difference(image.filter(ImageFilter.MedianFilter(3)), Image.new("RGB", image.size, behind))
    red, green, blue = away.split()
    mask = ImageChops.lighter(ImageChops.lighter(red, green), blue).point(lambda v: 255 if v > 48 else 0)
    image.putalpha(mask.filter(ImageFilter.MedianFilter(7)).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8)))
    image = image.crop(image.getchannel("A").getbbox())
    image.resize((image.width // 2, image.height // 2), Image.LANCZOS).save(file, optimize=True)


def is_stone(name):
    return name.endswith(("-wall", "-floor"))


def main():
    folder, theme = pathlib.Path(sys.argv[2]) / sys.argv[3], sys.argv[3]
    folder.mkdir(parents=True, exist_ok=True)
    words = THEMES[theme]
    if sys.argv[1] == "paint":
        paint(
            folder,
            sys.argv[4:],
            {name: (1, text) for name, text in words.items() if not is_stone(name)},
            {name: (1, text) for name, text in words.items() if is_stone(name)},
        )
        return
    out = pathlib.Path("painted") / theme
    out.mkdir(parents=True, exist_ok=True)
    for name in words:
        if is_stone(name):
            tile(opened(folder, name), out / f"{name}.jpg")
        elif name.startswith("dancer"):
            loose(opened(folder, name), out / f"{name}.png")
        else:
            round_(part(opened(folder, name), CUT.get((theme, name), (128, 128, 256))), out / f"{name}.png")
    if theme == "duke":
        club_floor(out / "club-floor.jpg")


main()
