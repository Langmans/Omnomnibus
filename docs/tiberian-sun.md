# Tiberian Sun

> [!NOTE]
> **Inspiration:** [Tiberian Sun](https://en.wikipedia.org/wiki/Command_%26_Conquer:_Tiberian_Sun), Westwood, 1999. In that game everybody shoots at the visceroids and forgets to look after the harvester. Here they get their turn.

You are a visceroid, and the next level a harvester. Both want the same crystals. **T** has it in the list of
[themes](themes.md).

> [!WARNING]
> **The theme of a game.** The film and the pictures show what comes along: [our own](films.md#why-some-show-our-own). The faces, voices, sounds and music of the game are only there with your own Tiberian Sun.
> [Drag your own copy onto the window](#with-the-game), once, and it is all here.

This is how it plays; click for the film, with sound:

[![Film of Tiberian Sun: 24 seconds, with sound](films/tibsun.jpg)](https://github.com/Langmans/Omnomnibus/releases/download/films/tibsun.mp4)

![The field with the visceroid, the large one it melts into, and the snow](tibsun.jpg)

GDI, Nod or the mutants are after you, another army every level. The big potion of the visceroid is a second one: the two melt
together into a large one, and everybody runs. That of the harvester is a load of blue.

The [powers](../README.md#powers) are of both sides: full thrust makes you faster, an EMP stops them, the ion cannon hits who is near, under a stealth generator they
lose sight of you, and a firestorm wall takes a hit.

![A jet flame, a dish with blue rings, a beam from the sky, the outline of a tank and a wall of fire](tiberian-sun-powers.png)

| Key | |
|---|---|
| F | who hunts you: the armies; or for the visceroid the machines of both sides, and for the harvester what lives in the field |
| B | the board: the field, the snow, or plain |
| L | portraits or discs |

## With the game

The portraits, the boards and the lines that come along were made for Omnomnibus. With **Tiberian Sun** on your computer you see
the faces of its buttons, and hear the game itself:

**Drag its folder onto the window,** the one with `TIBSUN.MIX` in it or, with CnCNet, with the folder `MIX`. In Steam: right-click the
game, *Manage*, *Browse local files*, and then go up one folder. A shortcut of the game on your desktop will do too.

That takes a few seconds, and is needed once. The computer of the side that hunts you has something to say from then on: EVA for GDI,
and CABAL for Nod, who does not think much of you. The harvester has the lines of its driver.

Who has no button in the game keeps our own picture: the visceroid, the beasts of the field, and the old man of the mutants.

Those files are Electronic Arts', so they are not in this repository or in a release, and may not be handed on. They are kept in
`%APPDATA%\Omnomnibus\tibsun`, about 35 MB, most of it music. Nothing is downloaded and nothing in the game's folder is changed. To be rid
of them, delete that folder; the painted theme stays.

- Tried with the free version of [CnCNet](https://cncnet.org/tiberian-sun). That of Steam has the same packages, one inside the other,
  but has not been tried yet.

## How it was made

The game's packages are those of [MIX](https://moddingwiki.shikadi.net/wiki/MIX_Format_(Westwood)), some with a lock on their list of
files. Which files are used, and for what, is in [tibsun.txt](../tibsun.txt).

The pictures are by [Z-Image Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo), an open model under the Apache 2.0
license, on our own computer; the words for each are in [tools/painted_more.py](../tools/painted_more.py). The lines without
the game are said by [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M), also Apache 2.0: [tools/voices.py](../tools/voices.py). The
visceroid has no words; what it does say, and the thunder, are by [MOSS-SoundEffect](https://github.com/OpenMOSS), under the same
license: [tools/crystal-sounds.json](../tools/crystal-sounds.json), and for the powers
[tools/power-sounds.json](../tools/power-sounds.json). No picture or sound of the game went into them.
