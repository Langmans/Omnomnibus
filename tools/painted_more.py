"""Makes painted/duke, robot, yuri, jungle, keeper, stars, elf, plumber and warcraft3, as painted.py does painted/diablo2.

    python tools/painted_more.py paint <folder> <theme> [names]
    python tools/painted_more.py cut <folder> <theme> [names]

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
WILD = "A painted game portrait in the style of a bright adventure cartoon, bold brush strokes, warm sunlight: "
DEEP = "A painted game portrait in the style of dark humorous fantasy, oil paint, light of torches: "

SPACE = "A painted game portrait in the style of the cover of an old science fiction novel, oil paint, strong warm light: "
TALE = "A painted game portrait in the style of a warm fairy tale book, soft brush strokes, golden light: "
REALM = "A painted game portrait in the style of a colourful heroic fantasy strategy game, bold brush strokes, strong light from above: "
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
        "crab": PIPES + "a grumpy crab, a crustacean with a wide flat hard green shell, two eyes on short stalks and two huge pincers, one of them pinching a rusty tap." + FACE + "dark green.",
        "frog": PIPES + "a grand frog with a shower cap, half closed eyes and a bubble pipe." + FACE + "dark blue.",
        "turnip": PIPES + "a furious purple and white turnip with a face, thick eyebrows and a tuft of leaves." + FACE + "dark red.",
        "roach": PIPES + "a cockroach with a broad shameless grin, long feelers and a stained bow tie." + FACE + "dark ochre.",
        "eel": PIPES + "a long snake-like yellow fish, an electric eel, coiled like a spring, with a nasty toothy grin, a fin along its back and small lightning bolts around it." + FACE + "dark green.",
        "clog": PIPES + "a round fuzzy blob of slimy tangled dark brown fibres that rises out of a metal drain grate, a creature without skin, arms or neck, with two round white eyes, one bigger than the other, a wide mouth full of crooked teeth and some soap bubbles." + FACE + "dark blue.",
        "nut": "A bright painting of one single shiny brass hexagonal nut with a round hole in the middle, seen straight from the front, with a thick dark outline." + THING,
        "wrench": "A bright painting of one big golden pipe wrench, shining, standing diagonally, with a thick dark outline." + THING,
        "cellar-wall": FLAT[0] + "rows of shining copper water pipes close together, with bends, rings and a few small red valves." + FLAT[1],
        "cellar-floor": FLAT[0] + "dark wet cellar bricks, grey blue, with thin puddles." + FLAT[1],
        "bath-wall": FLAT[0] + "glossy turquoise square bathroom tiles with white joints." + FLAT[1],
        "bath-floor": FLAT[0] + "small dark navy blue hexagonal floor tiles, a few of them lighter." + FLAT[1],
    },
    "warcraft3": {
        "peon": REALM + "a tired orc miner, dark olive green skin, a heavy brow, a flat nose, two thick white tusks that stand up from his lower jaw, long pointed ears that hang down, a topknot of black hair and a rope over his bare shoulder." + FACE + "dark red.",
        "peasant": REALM + "a tired human farm worker with a big dark moustache, a brown cloth hood and a small axe over his shoulder." + FACE + "dark blue.",
        "acolyte": REALM + "a hunched cultist whose face is hidden in the shadow of a purple hood, with two glowing green eyes and a bone clasp." + FACE + "dark purple.",
        "wisp": REALM + "a round floating ball of pale green light with soft swirling wisps around it and no face." + THING,
        "footman": REALM + "a foot soldier whose face is completely covered by a closed steel helmet with a narrow eye slit and golden rims, a blue collar and the rim of a round shield." + FACE + "dark blue.",
        "knight": REALM + "a proud knight with long black hair, a full black beard and silver plate armour." + FACE + "dark blue.",
        "rifleman": REALM + "a sturdy dwarf with a white beard and a blue hood, a long gun barrel over his shoulder." + FACE + "dark blue.",
        "sorceress": REALM + "a stern sorceress with red hair, a golden headband and a high white collar closed at the neck." + FACE + "dark blue.",
        "grunt": REALM + "a fierce orc warrior with green skin, long tusks, a fur cap and a shouting mouth." + FACE + "dark red.",
        "raider": REALM + "an orc rider with green skin, an iron helmet with two horns and a black beard." + FACE + "dark red.",
        "headhunter": REALM + "a wiry troll with blue skin, very long curved tusks and a tall red mohawk." + FACE + "dark red.",
        "shaman": REALM + "the wrinkled green face of an old orc with tusks and a white beard, large in the middle, under a fur hood made of a white wolf pelt whose snout and ears lie on top of his head." + FACE + "dark red.",
        "abomination": REALM + "a grotesque bloated undead giant, a bald lumpy head on a very fat neck, his swollen face sewn together from patches of sallow, grey green and bruised purple skin, coarse black stitches across the brow and both cheeks, raw flesh wounds between the seams, one big bulging milky eye and one tiny sunken eye, a wide drooling lopsided mouth with a few crooked brown teeth." + FACE + "dark green.",
        "ghoul": REALM + "a starved grey ghoul with a wide open mouth full of sharp teeth and white eyes, no blood." + FACE + "dark green.",
        "cryptfiend": REALM + "the huge head of a giant undead spider seen from close by, six violet glowing eyes, long hanging curved grey mandibles, bony plates like a skull, two spiked front legs beside it." + FACE + "dark green.",
        "necromancer": REALM + "a necromancer with a long grey beard, glowing violet eyes and a hood with ram horns." + FACE + "dark green.",
        "huntress": REALM + "an elf huntress with violet skin, long pointed ears and a silver mask over her brow." + FACE + "dark teal.",
        "archer": REALM + "a proud adult elf woman, an archer, with violet skin, long pointed ears, dark blue hair in a long braid, green leaf shoulder armour closed at the neck and a longbow." + FACE + "dark teal.",
        "druid": REALM + "an old elf druid with violet skin, a wild grey mane, a long beard and amber eyes." + FACE + "dark teal.",
        "dryad": REALM + "a beautiful adult woman of the night elves, a wild forest spirit with pale lilac skin, very long pointed elf ears, soft cheeks, silver eyes, long flowing moss green hair with leaves and small white flowers in it, and a high collar of leaves up to her neck." + FACE + "dark teal.",
        "ogre": REALM + "a dumb ogre with two heads next to each other on one body, yellowish skin and one small horn each." + FACE + "dark ochre.",
        "lurker": REALM + "a swamp creature that is half frog and half fish, a wide flat yellow head with red stripes, one huge glassy blue eye on each side, a very wide mouth full of small needle teeth, a crest of long red spines, a hunched slimy body with thin arms." + FACE + "dark ochre.",
        "gnoll": REALM + "a snarling hyena man with a spotted mane, a torn ear and a leather collar." + FACE + "dark ochre.",
        "kobold": REALM + "a grumpy rat man with a grey beard and a burning candle on top of his head." + FACE + "dark ochre.",
        "sheep": REALM + "the head and shoulders of a fluffy white sheep with a dull look, chewing a tuft of grass, two small white feathered wings on its back." + FACE + "dark green.",
        "coin": "An oil painting of one big round golden coin with a small pickaxe stamped in it, seen straight from the front." + THING,
        "rage": "An oil painting of a red wooden war mask with angry eyes, two tusks and golden rims, seen from the front." + THING,
        "keep-wall": FLAT[0] + "courses of big grey castle stones with thin joints and a little moss." + FLAT[1],
        "keep-floor": FLAT[0] + "short bright green grass with small tufts and a few tiny yellow flowers." + FLAT[1],
        "mine-wall": FLAT[0] + "rough reddish brown rock with cracks, and thin veins of gold in it." + FLAT[1],
        "mine-floor": FLAT[0] + "dry orange brown trodden earth with small pebbles." + FLAT[1],
    },
}
# The middle of what is shown and how much around it, of 256; the rest is shown whole.
# Without what is behind them.
LOOSE = ("banana",)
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
    ("stars", "hero"): (142, 96, 186),
    ("stars", "tyrant"): (138, 96, 196),
    ("stars", "smuggler"): (130, 94, 180),
    ("stars", "bounty"): (150, 102, 192),
    ("stars", "oracle"): (118, 104, 196),
    ("stars", "soldier"): (120, 100, 196),
    ("stars", "toad"): (142, 176, 160),
    ("stars", "yeti"): (128, 120, 220),
    ("stars", "probe"): (122, 108, 206),
    ("stars", "crystal"): (128, 126, 240),
    ("stars", "sun"): (128, 126, 232),
    ("elf", "hero"): (128, 104, 196),
    ("elf", "pumpkin"): (128, 116, 220),
    ("elf", "scarecrow"): (132, 114, 190),
    ("elf", "stag"): (126, 112, 220),
    ("elf", "witch"): (126, 126, 220),
    ("elf", "beetle"): (136, 96, 196),
    ("elf", "chest"): (134, 120, 210),
    ("elf", "owl"): (132, 104, 204),
    ("elf", "ghost"): (126, 100, 190),
    ("elf", "gem"): (130, 118, 222),
    ("elf", "lamp"): (128, 130, 250),
    ("plumber", "hero"): (126, 110, 200),
    ("plumber", "snail"): (134, 120, 226),
    ("plumber", "rat"): (134, 128, 206),
    ("plumber", "frog"): (128, 118, 222),
    ("plumber", "turnip"): (128, 130, 250),
    ("plumber", "roach"): (128, 140, 210),
    ("plumber", "nut"): (128, 132, 206),
    ("plumber", "wrench"): (128, 128, 250),
    ("plumber", "crab"): (128, 128, 250),
    ("plumber", "eel"): (134, 96, 170),
    ("plumber", "clog"): (128, 124, 236),
    ("warcraft3", "peon"): (128, 96, 186),
    ("warcraft3", "peasant"): (140, 100, 190),
    ("warcraft3", "acolyte"): (126, 94, 186),
    ("warcraft3", "wisp"): (128, 128, 222),
    ("warcraft3", "footman"): (136, 84, 166),
    ("warcraft3", "knight"): (128, 92, 184),
    ("warcraft3", "rifleman"): (134, 108, 196),
    ("warcraft3", "sorceress"): (126, 104, 200),
    ("warcraft3", "grunt"): (126, 104, 204),
    ("warcraft3", "raider"): (126, 104, 204),
    ("warcraft3", "headhunter"): (124, 100, 200),
    ("warcraft3", "shaman"): (130, 100, 196),
    ("warcraft3", "abomination"): (132, 96, 200),
    ("warcraft3", "ghoul"): (122, 104, 204),
    ("warcraft3", "cryptfiend"): (136, 136, 190),
    ("warcraft3", "necromancer"): (126, 100, 200),
    ("warcraft3", "huntress"): (126, 96, 190),
    ("warcraft3", "archer"): (114, 92, 150),
    ("warcraft3", "druid"): (134, 96, 190),
    ("warcraft3", "dryad"): (126, 112, 210),
    ("warcraft3", "ogre"): (128, 108, 214),
    ("warcraft3", "lurker"): (132, 108, 206),
    ("warcraft3", "gnoll"): (134, 104, 200),
    ("warcraft3", "kobold"): (136, 116, 214),
    ("warcraft3", "sheep"): (134, 112, 208),
    ("warcraft3", "coin"): (128, 128, 234),
    ("warcraft3", "rage"): (128, 130, 236),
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
    for name in sys.argv[4:] or words:
        if is_stone(name):
            tile(opened(folder, name), out / f"{name}.jpg")
        elif name in LOOSE:
            loose(opened(folder, name), out / f"{name}.png")
        else:
            round_(part(opened(folder, name), CUT.get((theme, name), (128, 128, 256))), out / f"{name}.png")


main()
