# Generals: Zero Hour

> [!NOTE]
> **Inspiration:** [Generals](https://en.wikipedia.org/wiki/Command_%26_Conquer:_Generals), EA Pacific, 2003, and its Zero Hour of the same year. Its worker asks for shoes all game long. It was about time.

You are a worker who carries supplies, without shoes, on a field where three armies have other plans. **T** has it in the
list of [themes](themes.md).

> [!WARNING]
> **The theme of a game.** The film and the pictures show what comes along: [our own](films.md#why-some-show-our-own). The faces, voices, sounds and music of the game are only there with your own Zero Hour.
> [Drag your own copy onto the window](#with-the-game), once, and it is all here.

This is how it plays; click for the film, with sound:

[![Film of Generals: 24 seconds, with sound](films/generals.jpg)](https://github.com/Langmans/Omnomnibus/releases/download/films/generals.mp4)

![The desert with the worker, who runs from his new shoes, and the city](generals.jpg)

Every level it is another army: the Americans, the Chinese or the GLA. The big potion is a pair of new shoes: as long as they
last you are the one to run from.

The [powers](../README.md#powers) are what lies around on such a field: a bike makes you faster, a flashbang stops them, TNT blows up who is near, under a helmet with
leaves they lose sight of you, and sandbags take a hit.

![A motorcycle, a flash grenade, dynamite, a helmet with leaves and sandbags](generals-powers.png)

| Key | |
|---|---|
| F | who hunts you: the armies, or a tank, an armoured car, a helicopter and a tractor |
| B | the board: the desert, the city, or plain |
| L | portraits or discs |

## With the game

The portraits, the boards and the lines that come along were made for Omnomnibus. With **Generals: Zero Hour** on your computer
you see the game's own faces, and hear the worker himself:

**Drag its folder onto the window.** In Steam: right-click the game, *Manage*, *Browse local files*, and then go up one folder. A
shortcut of the game on your desktop will do too.

That takes a few seconds, and is needed once. The worker has something to say about the work, about being caught and about
standing still, and each of the twelve soldiers and four machines has lines of its own as it comes near. With a power you hear who has it there.

Those files are Electronic Arts', so they are not in this repository or in a release, and may not be handed on. They are kept in
`%APPDATA%\Omnomnibus\generals`, about 65 MB, most of it music. Nothing is downloaded and nothing in the game's folder is changed. To be
rid of them, delete that folder; the painted theme stays.

- It needs Zero Hour, not only Generals. Tried with that of Steam.

## How it was made

The game's packages (`.big`) are a list of names, places and sizes, and then the files: [src/big.lua](../src/big.lua). Which files are
used, and for what, is in [generals.txt](../generals.txt).

The pictures are by [Z-Image Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo), an open model under the Apache 2.0
license, on our own computer; the words for each are in [tools/painted_more.py](../tools/painted_more.py). The lines without
the game are said by [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M), also Apache 2.0: [tools/voices.py](../tools/voices.py). The sounds of the powers are by [MOSS-SoundEffect](https://github.com/OpenMOSS), under the same
license: [tools/power-sounds.json](../tools/power-sounds.json). No
picture or sound of the game went into them.
