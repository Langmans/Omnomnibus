# Themes

**T** opens the list. Up and down choose, and the board behind it shows the theme at once; Enter plays on. Below
the list is who made it, with links that open in your browser.

![Choosing a theme](choosing.jpg)

Two more games lend their art to whoever has them: [World of Warcraft](world-of-warcraft.md) and
[Diablo II](diablo-2.md). The second is painted, and is there without the game too.

## Arcade

Lines of blue light, four jellyfish and a hungry yellow murloc.

![Arcade](arcade.jpg)

| What | By | License |
|---|---|---|
| [Pictures, music and the other sounds](https://github.com/Langmans/Murgulp) | Langmans, for Murgulp | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [The sound of swallowing, made louder and mono](https://lpc.opengameart.org/content/pacman-clone-wakka-sound) | remaxim | [CC-BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0/) |

## Dungeon Crawl

A frog in a cellar of stone, among an ogre, a kobold, a gnoll and an orc.

![Dungeon Crawl](dungeoncrawl.jpg)

| What | By | License |
|---|---|---|
| [Figures, potion and floor](https://opengameart.org/content/dungeon-crawl-32x32-tiles) | the artists of Dungeon Crawl Stone Soup | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Stone](https://opengameart.org/content/handpainted-stone-texture) | MELLE | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Coin](https://opengameart.org/content/prerendered-underwater-sprites) | BdRGames | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Voices](https://opengameart.org/content/80-cc0-creature-sfx) | rubberduck | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Water and bubbles](https://opengameart.org/content/40-cc0-water-splash-slime-sfx) | rubberduck | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Sounds of the coin, fanfare and extra life](https://opengameart.org/content/512-sound-effects-8-bit-style) | SubspaceAudio | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Music, Basilisk Boss Battle](https://opengameart.org/content/basilisk-boss-battle-loop) | beardalaxy | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |

## Kenney's Animals

A frog among a parrot, a penguin, a narwhal and a walrus, on the beach.

![Kenney's Animals](kenney.jpg)

| What | By | License |
|---|---|---|
| [Animals](https://kenney.nl/assets/animal-pack-redux) | Kenney | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Fish and sand](https://kenney.nl/assets/fish-pack) | Kenney | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Coin](https://opengameart.org/content/prerendered-underwater-sprites) | BdRGames | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Voices](https://opengameart.org/content/80-cc0-creature-sfx) | rubberduck | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Water and bubbles](https://opengameart.org/content/40-cc0-water-splash-slime-sfx) | rubberduck | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Fanfare](https://opengameart.org/content/512-sound-effects-8-bit-style) | SubspaceAudio | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| [Music](https://github.com/Langmans/Murgulp) | Langmans, for Murgulp | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |

The sounds were made mono and equally loud, the pictures cut to size. The changed sound of swallowing in Arcade
stays under CC-BY-SA 3.0, as its maker asks.

## Your own

A theme is a folder with pictures and sounds, in `%APPDATA%\Murgulp\packs`, or in `packs` when you play from
the source. (Played from the source, or as a `.love`, the first is `%APPDATA%\LOVE\Murgulp\packs`.) Every
file may be left out: a disc, or silence, takes its place.

| File | What it is |
|---|---|
| `murloc.png` | you, looking right |
| `murloc2.png` | the same with its mouth shut; the two take turns |
| `warrior.png` `rogue.png` `hunter.png` `mage.png` | the four who hunt you |
| `fleeing.png` | one of them that flees |
| `coin.png` | a coin, small |
| `big.png` | the big potion |
| `wall.png` `floor.png` | the maze, repeated every five cells; the floor is shown darker |
| `music` | music, over and over |
| `potion` | a coin or potion swallowed; keep it short |
| `step` | a step of yours, every few cells |
| `shield` `shieldEnd` | the big potion, and when it wears off |
| `slay` `death` | one of the four is caught, and you are |
| `level` `cleared` `extraLife` `over` | a level begins, it is empty, a life more, the game is over |
| `theme.txt` | its name and makers, see below |

Pictures are square `.png` files, best 128 by 128 or larger, with a see-through background. Sounds are `.ogg`,
`.wav` or `.mp3`.

`theme.txt` has a line for each of these; the numbers are red, green and blue, up to 255:

```
name Coral Reef
credit Fish and coral | Someone | CC0 | https://example.com/fish
lines 40 90 255
```

With `lines` the walls are lines of that colour, in place of `wall.png` and `floor.png`.

A theme can only come into this repository when the licenses of all its parts allow that, with a `credit` for
each.
