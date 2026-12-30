# Diablo II

> [!NOTE]
> **Inspiration:** [Diablo II](https://en.wikipedia.org/wiki/Diablo_II), Blizzard North, 2000, and the rumour of a secret level full of cows. Here the cow gets to play.

You are a cow in the church of the Chaos Sanctuary, and the heroes hunt you. **T** has it in the list of
[themes](themes.md).

> [!WARNING]
> **The theme of a game.** The film has the voices, music, gold and letters of Diablo II: Resurrected; the portraits are ours. Without the game those sounds are not there.
> [Drag your own copy onto the window](#with-the-sounds-of-the-game), once, and it is all here.

This is how it plays; click for the film, with sound:

[![Film of Diablo II: 24 seconds, with sound](films/diablo2.jpg)](https://github.com/Langmans/Omnomnibus/releases/download/films/diablo2.mp4)

![The church with the heroes, those who guard it, and the field](diablo2.jpg)

The big potion is a shrine, and in the field Wirt's Leg. As long as it works you are the king of the cows, and whoever hunts you is a chicken.

| Key | |
|---|---|
| F | who hunts you: the eight heroes, four others every level, or those who guard the sanctuary |
| B | the board: the church, a field with walls of stone, the game's own stone, or plain |
| L | faces or discs |

## With the sounds of the game

The portraits, the church and the field are painted for this game and come along, and so does a real cow. Without
Diablo II the other sounds and the music are those of the theme Dungeon Crawl. With **Diablo II: Resurrected** on your computer:

**Drag the folder `Diablo II Resurrected` onto the window.** It is the one with `Data` in it.

That takes some three seconds, and is needed once. The heroes and the cows then have their own voices, and the
music, the gold, the leg and the third board are the game's.

Those files are Blizzard's, so they are not in this repository or in a release, and may not be handed on. The 151
files, 64 MB, are kept in `%APPDATA%\Omnomnibus\diablo2`. Nothing is downloaded and nothing in the game's folder is
changed. To be rid of them, delete that folder; the painted theme stays.

The Diablo II of before Resurrected keeps its files in another way, and cannot be used.

## How it was painted

By [Z-Image Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo), an open model under the Apache 2.0 license, on our own
computer. The words for each picture are in [tools/painted.py](../tools/painted.py), which also cuts them to size.

The cow was recorded by [JarredGibb](https://freesound.org/people/JarredGibb/) and shared on Freesound under
[CC0](https://creativecommons.org/publicdomain/zero/1.0/): numbers
[233127](https://freesound.org/people/JarredGibb/sounds/233127/), [233128](https://freesound.org/people/JarredGibb/sounds/233128/),
[233129](https://freesound.org/people/JarredGibb/sounds/233129/), [233134](https://freesound.org/people/JarredGibb/sounds/233134/),
[233141](https://freesound.org/people/JarredGibb/sounds/233141/) and
[233146](https://freesound.org/people/JarredGibb/sounds/233146/). [tools/moos.py](../tools/moos.py) cuts them. No picture or sound of
the game went into it.
