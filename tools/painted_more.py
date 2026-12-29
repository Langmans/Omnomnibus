"""Makes painted/duke, robot, yuri, jungle, keeper, stars, elf, plumber and icon, as painted.py does painted/diablo2.

    python tools/painted_more.py paint <folder> <theme> [names]
    python tools/painted_more.py cut <folder> <theme> [names]

The folder has a folder per theme. The heroes are nobody who exists, and no copies of who is in those games.
"""

import pathlib
import random
import struct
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
WILD = "A painted game portrait in the style of a bright adventure cartoon, bold brush strokes, warm sunlight: "
DEEP = "A painted game portrait in the style of dark humorous fantasy, oil paint, light of torches: "

SPACE = "A painted game portrait in the style of the cover of an old science fiction novel, oil paint, strong warm light: "
TALE = "A painted game portrait in the style of a warm fairy tale book, soft brush strokes, golden light: "
PIPES = "A painted game portrait in the style of a bright cheerful cartoon, bold brush strokes, thick dark outline: "

THEMES = {
    "duke": {
        "hero": ACTION
        + "a tough action hero, a man with a black mullet, a thick black moustache, big golden aviator sunglasses and a "
        "cigar, in an olive green bomber jacket, grinning." + FACE + "dark orange.",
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
        "blast": "An oil painting of one big round explosion of fire, bright yellow in the middle, orange flames and sparks around it." + THING.replace("nearly black", "black"),
        "hive-wall": FLAT[0] + "rows of thick ribbed tubes of dark green brown horn, side by side from top to bottom, wet and shining, like the inside of a giant insect." + FLAT[1],
        "hive-floor": FLAT[0] + "very dark slimy floor of a nest of aliens, black green winding ridges." + FLAT[1],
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
    "jungle": {
        "hero": WILD
        + "a strong friendly gorilla with a broad grin, thick dark brown fur, a headband of green leaves and a necklace of "
        "small white shells." + FACE + "dark green.",
        "crocodile": WILD
        + "a burly crocodile bandit with an iron cap, one broken tooth and a leather strap with spikes." + FACE + "dark red.",
        "cobra": WILD + "a sly cobra with its hood spread wide, a black eye patch and its tongue out." + FACE + "dark ochre.",
        "wasp": WILD + "a giant angry wasp with big shiny eyes, yellow and black stripes and a leather flying cap." + FACE + "dark olive green.",
        "vulture": WILD
        + "a vulture witch doctor with a bald pink neck, a crown of blue feathers and a string of small bones." + FACE + "dark blue.",
        "boar": WILD + "a furious wild boar with big curved tusks and war paint." + FACE + "dark red.",
        "piranha": WILD + "a piranha with a huge jaw full of sharp teeth and yellow eyes." + FACE + "dark ochre.",
        "chameleon": WILD + "a chameleon hunter with a crest, two round eyes that look different ways and a hat of leaves." + FACE + "dark green.",
        "octopus": WILD + "a wise purple octopus with a golden ring in one arm, arms curling around its head." + FACE + "dark blue.",
        "banana": "A bright painting of one single ripe yellow banana, curved, with a thick dark outline." + THING,
        "barrel": "A bright painting of one wooden barrel with golden hoops, light shining out between its planks." + THING,
        "forest-wall": FLAT[0] + "dense big green jungle leaves and ferns, layered, a few small red flowers." + FLAT[1],
        "forest-floor": FLAT[0] + "trodden brown earth of a forest path with small stones, roots and moss." + FLAT[1],
        "mine-wall": FLAT[0] + "brown cave rock held by rough wooden beams, with a few blue crystals." + FLAT[1],
        "mine-floor": FLAT[0] + "old wooden planks of a mine, dark, worn, with nails and gaps." + FLAT[1],
    },
    "keeper": {
        "hero": DEEP
        + "a small cheeky imp, a goblin like miner with big pointed ears, grey green skin, yellow eyes, a wide toothy grin "
        "and a pickaxe over the shoulder." + FACE + "dark brown.",
        "reaper": DEEP
        + "a huge red demon with long curved black horns, burning yellow eyes, a grin full of teeth and a big scythe over "
        "the shoulder." + FACE + "very dark red.",
        "knight": DEEP + "a proud knight in shining plate armour with a closed helmet and a white plume." + FACE + "dark red.",
        "guard": DEEP + "a royal guard with a tall round helmet, a halberd, a blue tabard and a stern moustache." + FACE + "dark red.",
        "thief": DEEP + "a sneaky thief with a brown hood, a mask over his eyes, a stubble and a crooked smile." + FACE + "dark ochre.",
        "dwarf": DEEP + "a stout dwarf miner with a huge red beard and an iron helmet with a candle on it." + FACE + "dark ochre.",
        "archer": DEEP + "an elven archer, a woman with long blond hair, pointed ears, a green cloak and a bow." + FACE + "dark green.",
        "wizard": DEEP + "an old wizard with a long white beard, a tall blue pointed hat with stars and round glasses." + FACE + "dark blue.",
        "monk": DEEP + "a bald cheerful monk with a brown habit, a big belly and a glowing wooden staff." + FACE + "dark blue.",
        "bile": DEEP + "a very fat pink demon with small horns, tiny eyes and a big mouth that burps." + FACE + "dark red.",
        "goblin": DEEP + "a mean green goblin warrior with a spiked helmet and one big tooth." + FACE + "dark ochre.",
        "skeleton": DEEP + "a skeleton warrior, a grinning skull with a dented iron helmet and glowing green eyes." + FACE + "dark green.",
        "warlock": DEEP + "a sinister warlock with a dark red robe with a high collar, a black goatee and a burning book." + FACE + "dark blue.",
        "gold": "An oil painting of one single big round thick gold coin with a grinning skull on it, seen straight from the front, only this one coin." + THING,
        "heart": "An oil painting of a glowing red heart shaped crystal held in claws of dark stone, light shining out of it." + THING,
        "rock-wall": FLAT[0] + "dark brown earth and rock with bright veins and nuggets of gold." + FLAT[1],
        "rock-floor": FLAT[0] + "old square stone tiles of a dungeon, dark grey, worn, with small cracks." + FLAT[1],
        "fort-wall": FLAT[0] + "a wall of big dark stone blocks with iron bands and rivets, faint red light in the seams." + FLAT[1],
        "fort-floor": FLAT[0] + "cracked black rock with thin glowing orange lava in the cracks." + FLAT[1],
    },
    "stars": {
        "hero": SPACE
        + "a knight of the stars, a young woman with short dark hair, a grey hood, a silver collar and a small scar on her cheek, "
        "calm and brave, blue light on her face." + FACE + "dark blue.",
        "tyrant": SPACE
        + "a tyrant of an empire in space, an old man with ash grey skin, a tall crown of black iron spikes, burning orange eyes "
        "and a high purple collar." + FACE + "dark red.",
        "smuggler": SPACE
        + "a sly smuggler with four eyes, lilac skin, a leather pilot cap and a gold tooth." + FACE + "dark ochre.",
        "bounty": SPACE
        + "a bounty hunter in an old round copper diving helmet with one round window that glows yellow, and a torn poncho." + FACE + "dark green.",
        "oracle": SPACE
        + "an oracle from space with a long smooth white face, no mouth, three glowing blue eyes and a golden veil." + FACE + "dark blue.",
        "soldier": SPACE
        + "a soldier in space with a tall smooth egg shaped helmet of dark red lacquer, quite plain, with one single round white lamp in the middle and a wide brass collar." + FACE + "dark red.",
        "toad": SPACE + "a fat toad who leads a gang in space, with golden rings in his lip and a small silk hat." + FACE + "dark ochre.",
        "yeti": SPACE + "a snow beast with thick white fur, curled horns and small black eyes, roaring." + FACE + "dark green.",
        "probe": SPACE + "one round copper ball, a machine without a body, with one big glowing yellow lens and many small lenses around it, and three thin aerials." + FACE + "dark blue.",
        "crystal": "An oil painting of one single bright blue crystal, cut as a star with four points, shining." + THING,
        "sun": "An oil painting of a small white sun, blazing with blue light, held in a ring of polished silver." + THING,
        "station-wall": FLAT[0] + "grey steel panels of a space station with rivets, vents and a few small orange and white lamps." + FLAT[1],
        "station-floor": FLAT[0] + "very dark blue black polished metal floor plates with thin seams." + FLAT[1],
        "desert-wall": FLAT[0] + "a wall of rough pale sandstone blocks, worn round by the wind." + FLAT[1],
        "desert-floor": FLAT[0] + "dark orange brown desert sand with small ripples of the wind." + FLAT[1],
    },
    "elf": {
        "hero": TALE
        + "a young elf hero, a boy with long pointed ears, wild dark red hair, a blue scarf, a leather headband with a white "
        "feather, a brave smile." + FACE + "dark green.",
        "pumpkin": TALE + "a goblin knight with a helmet made of a carved pumpkin, yellow eyes glowing in it." + FACE + "dark red.",
        "scarecrow": TALE + "a wicked scarecrow with a face of sackcloth, a stitched grin and a torn straw hat." + FACE + "dark ochre.",
        "stag": TALE + "a spirit of the forest with the skull of a stag, big antlers with moss, and glowing green eyes." + FACE + "dark green.",
        "witch": TALE + "a moth witch, a woman with grey skin, big black eyes, feathery feelers and a collar of moth wings." + FACE + "dark blue.",
        "beetle": TALE + "a beetle knight, shiny dark green shell, one big horn on the head and a small iron visor." + FACE + "dark red.",
        "chest": TALE + "a wooden treasure chest that is a monster, the lid open, long teeth, a red tongue and two eyes." + FACE + "dark ochre.",
        "owl": TALE + "a grim horned owl with an iron monocle and ruffled brown feathers." + FACE + "dark green.",
        "ghost": TALE + "a pale blue ghost with a hollow smile that carries a small lantern under its chin." + FACE + "dark blue.",
        "gem": "A bright painting of one single round red ruby with clear facets, shining, with a thick dark outline." + THING,
        "lamp": "A bright painting of one glass lantern in which a small golden fairy light shines very bright." + THING,
        "meadow-wall": FLAT[0] + "a dense clipped green hedge with a few small white flowers." + FLAT[1],
        "meadow-floor": FLAT[0] + "a trodden sandy path with short grass, pebbles and small leaves, light brown and dark." + FLAT[1],
        "temple-wall": FLAT[0] + "big old blue grey stone blocks of a temple with carved spirals and moss in the joints." + FLAT[1],
        "temple-floor": FLAT[0] + "very dark teal old square floor tiles, worn, with small cracks." + FLAT[1],
    },
    "plumber": {
        "hero": PIPES
        + "a cheerful plumber, a sturdy man with a big ginger beard, a bald head, a yellow miner's helmet with a lamp, a grey "
        "overall and a big wrench over his shoulder." + FACE + "dark blue.",
        "snail": PIPES + "an angry snail with an iron bucket as its house and eyes on stalks." + FACE + "dark red.",
        "rat": PIPES + "a sneaky sewer rat with a torn ear, big front teeth and a fish bone in its mouth." + FACE + "dark ochre.",
        "crab": PIPES + "a grumpy green crab holding a rusty tap in its claw." + FACE + "dark green.",
        "frog": PIPES + "a grand frog with a shower cap, half closed eyes and a bubble pipe." + FACE + "dark blue.",
        "turnip": PIPES + "a furious purple and white turnip with a face, thick eyebrows and a tuft of leaves." + FACE + "dark red.",
        "roach": PIPES + "a cockroach with a broad shameless grin, long feelers and a stained bow tie." + FACE + "dark ochre.",
        "eel": PIPES + "an electric eel with a nasty grin and small yellow sparks around its head." + FACE + "dark green.",
        "clog": PIPES + "a monster of wet brown hair and soap foam out of a drain, two round white eyes and a wide mouth." + FACE + "dark blue.",
        "nut": "A bright painting of one single shiny brass hexagonal nut with a round hole in the middle, seen straight from the front, with a thick dark outline." + THING,
        "wrench": "A bright painting of one big golden pipe wrench, shining, standing diagonally, with a thick dark outline." + THING,
        "cellar-wall": FLAT[0] + "rows of shining copper water pipes close together, with bends, rings and a few small red valves." + FLAT[1],
        "cellar-floor": FLAT[0] + "dark wet cellar bricks, grey blue, with thin puddles." + FLAT[1],
        "bath-wall": FLAT[0] + "glossy turquoise square bathroom tiles with white joints." + FLAT[1],
        "bath-floor": FLAT[0] + "small dark navy blue hexagonal floor tiles, a few of them lighter." + FLAT[1],
    },
    "icon": {
        "murloc": "A bright clear painting for the icon of a computer game: the head of a cheerful murloc, a green blue fish man with "
        "a big open mouth, round yellow eyes and a tall orange fin on its head, seen half from the side, thick dark outline, "
        "in a round golden bubble. The background is plain black, empty, and reaches all edges. Bold clear shapes that read well when very small. No letters.",
    },
}
# The middle of what is shown and how much around it, of 256; the rest is shown whole.
# Without what is behind them.
LOOSE = ("banana",)
ICON_SIZES, ICON_SHOWN = (16, 32, 48, 64, 128, 256), 0.945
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
    ("jungle", "hero"): (128, 112, 216),
    ("jungle", "crocodile"): (142, 96, 200),
    ("jungle", "cobra"): (134, 84, 150),
    ("jungle", "wasp"): (120, 96, 190),
    ("jungle", "vulture"): (136, 104, 206),
    ("jungle", "boar"): (134, 116, 214),
    ("jungle", "piranha"): (142, 118, 206),
    ("jungle", "chameleon"): (136, 100, 192),
    ("jungle", "octopus"): (128, 98, 196),
    ("jungle", "barrel"): (128, 126, 240),
    ("keeper", "gold"): (131, 128, 232),
    ("keeper", "heart"): (128, 128, 244),
    ("keeper", "hero"): (142, 122, 196),
    ("keeper", "reaper"): (142, 90, 180),
    ("keeper", "knight"): (138, 84, 164),
    ("keeper", "guard"): (136, 84, 164),
    ("keeper", "thief"): (128, 96, 168),
    ("keeper", "dwarf"): (142, 104, 200),
    ("keeper", "archer"): (128, 96, 176),
    ("keeper", "wizard"): (134, 100, 194),
    ("keeper", "monk"): (134, 80, 140),
    ("keeper", "bile"): (128, 96, 186),
    ("keeper", "goblin"): (138, 100, 180),
    ("keeper", "skeleton"): (142, 100, 180),
    ("keeper", "warlock"): (134, 78, 152),
}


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


def icon(image):
    """That of the window, and the one for the program: in the sizes LÖVE's has, not squeezed, so tools/build.py can put
    each in the place of LÖVE's. https://learn.microsoft.com/en-us/previous-versions/ms997538(v=msdn.10)"""
    middle, half = (image.width // 2, image.height // 2), round(image.width * ICON_SHOWN / 2)
    image = image.crop((middle[0] - half, middle[1] - half, middle[0] + half, middle[1] + half))
    large = image.resize((1024, 1024), Image.LANCZOS).convert("RGBA")
    mask = Image.new("L", large.size)
    ImageDraw.Draw(mask).ellipse((4, 4, 1019, 1019), fill=255)
    large.putalpha(mask)
    large.resize((128, 128), Image.LANCZOS).save("painted/icon.png", optimize=True)
    heads, pictures, at = b"", b"", 6 + 16 * len(ICON_SIZES)
    for size in ICON_SIZES:
        small = large.resize((size, size), Image.LANCZOS).transpose(Image.FLIP_TOP_BOTTOM)
        colours = small.tobytes("raw", "BGRA")
        # Behind the colours, a bit per dot for old programs: all of it is to be drawn.
        bits = bytes((size + 31) // 32 * 4 * size)
        data = struct.pack("<IiiHHIIiiII", 40, size, size * 2, 1, 32, 0, len(colours), 0, 0, 0, 0) + colours + bits
        heads += struct.pack("<BBBBHHII", size % 256, size % 256, 0, 0, 1, 32, len(data), at + len(pictures))
        pictures += data
    pathlib.Path("tools/omnomnibus.ico").write_bytes(struct.pack("<HHH", 0, 1, len(ICON_SIZES)) + heads + pictures)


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
    if theme == "icon":
        icon(opened(folder, "murloc"))
        return
    out = pathlib.Path("painted") / theme
    out.mkdir(parents=True, exist_ok=True)
    for name in sys.argv[4:] or words:
        if is_stone(name):
            tile(opened(folder, name), out / f"{name}.jpg")
        elif name in LOOSE:
            loose(opened(folder, name), out / f"{name}.png")
        else:
            round_(part(opened(folder, name), CUT.get((theme, name), (128, 128, 256))), out / f"{name}.png")


main()
