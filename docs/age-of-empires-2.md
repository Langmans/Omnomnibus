# Age of Empires II

> [!NOTE]
> **Inspiration:** [Age of Empires II](https://en.wikipedia.org/wiki/Age_of_Empires_II), Ensemble Studios, 1999. A monk sings, and a soldier changes sides: that is a power potion if there ever was one.

You are a monk, and the soldiers of four players hunt you. **T** has it in the list of [themes](themes.md).

> [!WARNING]
> **The theme of a game.** The film and the pictures show what comes along: [our own](films.md#why-some-show-our-own). The portraits, voices and music of the game are only there with your own Definitive Edition.
> [Drag your own copy onto the window](#with-the-game), once, and it is all here.

This is how it plays; click for the film, with sound:

[![Film of Age of Empires II: 24 seconds, with sound](films/aoe2.jpg)](https://github.com/Langmans/Omnomnibus/releases/download/films/aoe2.mp4)

![The village with the soldiers, and those a relic sang over to the monk](aoe2.jpg)

The big potion is a relic: *wololo*, and as long as it works everybody wants to be yours. They wear your colour, with who
they were small beside them, and run; whoever you catch is converted. Every level is an age further.

The [powers](../README.md#powers) are of the village: a hand cart makes you faster, at the bell they stand ground, a petard blows up who is near, garrisoned in a
tower they lose sight of you, and plate armor takes a hit.

![A hand cart, a bell, two barrels of powder, a tower and a suit of armour](age-of-empires-2-powers.png)

| Key | |
|---|---|
| F | who hunts you: soldiers, or a boar, a wolf, a lion and a bear |
| B | the board: the village, with the game also a desert and snow, or plain |
| L | portraits or discs |

## With the game

The portraits, the village and the horn were made for Omnomnibus and come along. Without the game the other sounds and the
music are those of the theme Dungeon Crawl. With **Age of Empires II: Definitive Edition** on your computer:

**Drag the folder `AoE2DE` onto the window.** In Steam: right-click the game, *Manage*, *Browse local files*, and then go
up one folder.

That takes a second, and is needed once. The portraits, the stone, the gold, the relic, the sounds and the music are the
game's from then on. The voices speak the language you installed the game in, the
riders bring their horses, and only then the monk sings his *wololo*.

Those files are Microsoft's, so they are not in this repository or in a release, and may not be handed on. The 88 files,
31 MB, are kept in `%APPDATA%\Omnomnibus\aoe2`. Nothing is downloaded and nothing in the game's folder is changed. To be rid
of them, delete that folder; the painted theme stays.

- While Steam is still downloading the game, it cannot be used yet; Omnomnibus says so.
- The voices need Windows 10 or later, which has what unpacks them.
- Only the Definitive Edition; the older ones keep their files in another way.

## How it was made

The pictures by [Z-Image Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo), an open model under the Apache 2.0
license, on our own computer; the words for each are in [tools/painted_aoe2.py](../tools/painted_aoe2.py), and
those for the powers in [tools/painted_more.py](../tools/painted_more.py). The sounds of the powers are by [MOSS-SoundEffect](https://github.com/OpenMOSS), under the same
license: [tools/power-sounds.json](../tools/power-sounds.json). The horn is calculated by [tools/horn.py](../tools/horn.py). No picture or sound of the game went into them.
