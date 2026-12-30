# Dungeon Keeper 2

> [!NOTE]
> **Inspiration:** [Dungeon Keeper 2](https://en.wikipedia.org/wiki/Dungeon_Keeper_2), Bullfrog, 1999. The imps did all the work there, so one of them gets the leading part.

You are an imp in its own cellar, and the heroes have come for your gold. **T** has it in the list of [themes](themes.md).

> [!WARNING]
> **The theme of a game.** The film and the pictures show what comes along: [our own](films.md#why-some-show-our-own). The game's adviser, creatures and music are only there with your own Dungeon Keeper 2.
> [Drag your own copy onto the window](#with-the-game), once, and it is all here.

This is how it plays; click for the film, with sound:

[![Film of Dungeon Keeper 2: 24 seconds, with sound](films/keeper.jpg)](https://github.com/Langmans/Omnomnibus/releases/download/films/keeper.mp4)

![The rock with veins of gold, the reaper, and the fort](keeper.jpg)

You gather coins. The big potion is the heart of the dungeon: as long as it works you are the reaper, and they run. The adviser
sees everything, and makes fun of who stands still.

The [powers](../README.md#powers) fit in a dungeon: your feet catch fire and you are faster, they freeze, a pot of fire goes off, you fade away until
they lose sight of you, or an iron shield takes a hit.

![A burning foot, a hand in ice, a pot of fire, a faded imp and an iron shield with horns](dungeon-keeper-2-powers.png)

| Key | |
|---|---|
| F | who hunts you: a knight or a guard, a thief or a dwarf, an archer, and a wizard or a monk; or your own bile demon, goblin, skeleton and warlock, who want their wages |
| B | the board: the rock, the fort, or plain |
| L | portraits or discs |
| M | the sounds, and so what the adviser says |

## With the game

The portraits and boards were made for Omnomnibus and come along, and so do lines of our own. With **Dungeon Keeper 2**
on your computer you hear the game itself:

**Drag the folder `Dungeon Keeper 2` onto the window.** In Steam: right-click the game, *Manage*, *Browse local files*, and then
go up one folder.

The adviser speaks the language Steam has the game in. For another one: right-click the game, *Properties*, *Language*, and drag
the folder once more when Steam is done.

That takes a second, and is needed once. The adviser, the creatures, the reaper, the spells, the music and the song of its casino are the
game's from then on, in the language you have the game in. The pictures stay ours.

Those files are Electronic Arts', so they are not in this repository or in a release, and may not be handed on. They are kept in
`%APPDATA%\Omnomnibus\dk2`, 13 MB. Nothing is downloaded and nothing in the game's folder is changed. To be rid of them, delete that
folder; the painted theme stays.

- Tried with that of Steam, in Dutch.

## How it was made

How the game's packages of sounds (`.sdt`) are built was found by looking at them: how many sounds there are, where each begins,
and then per sound a head with its size and name, and MPEG audio. [src/sdt.lua](../src/sdt.lua) reads them.

The pictures are by [Z-Image Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo), an open model under the Apache 2.0
license, on our own computer; the words for each are in [tools/painted_more.py](../tools/painted_more.py). The lines without
the game are said by [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M), also Apache 2.0, with voices of its own:
[tools/voices.py](../tools/voices.py). The sounds of the powers are by [MOSS-SoundEffect](https://github.com/OpenMOSS), under the same license:
[tools/keeper-sounds.json](../tools/keeper-sounds.json). No
picture or sound of the game went into them.
