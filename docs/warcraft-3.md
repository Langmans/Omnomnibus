# Warcraft III

> [!NOTE]
> **Inspiration:** [Warcraft III](https://en.wikipedia.org/wiki/Warcraft_III:_Reign_of_Chaos), Blizzard, 2002, and what its workers say when you keep clicking on them.

You are a worker, and somebody has to get the gold. **T** has it in the list of [themes](themes.md).

> [!WARNING]
> **The theme of a game.** The film has the portraits, voices and music of Warcraft III: Reforged. Without the game you get our own painted ones.
> [Drag your own copy onto the window](#with-the-game), once, and it is all here.

This is how it plays; click for the film, with sound:

[![Film of Warcraft III: 24 seconds, with sound](films/warcraft3.jpg)](https://github.com/Langmans/Omnomnibus/releases/download/films/warcraft3.mp4)

![A peon and the night elves on the grass of the keep, the same ones on the run, and the creatures in the mine](warcraft3.jpg)

Every level it is another one's turn: a peon of the orcs, a peasant of the humans, an acolyte of the undead and a wisp of the night
elves. Each time the army of one of the other three races is after you. The big potion is Bloodlust: the work can wait, and they run,
red in the face.

The [powers](../README.md#powers) are of here too: a Scroll of Speed makes you faster, a Frost Nova freezes them, a Goblin Land Mine blows up who is
near, with Wind Walk they lose sight of you, and a Divine Shield takes a hit.

![A scroll with a winged boot, a burst of ice, a round mine, a whirlwind and a golden shield](warcraft-3-powers.png)

| Key | |
|---|---|
| F | who hunts you: the armies, or an ogre, a murloc, a gnoll and a kobold |
| B | the board: the keep, the mine, or plain; with the game the ice of Icecrown too |
| L | portraits or discs |

## With the game

The portraits, the boards and the lines that come along were made for Omnomnibus. With **Warcraft III: Reforged** on your
computer you see and hear the game itself:

**Drag its shortcut on your desktop onto the window,** or its folder. In Battle.net: the cogwheel next to *Play*, *Show in
Explorer*.

![The same three moments with the game's own portraits, ground, letters and coins](warcraft3-game.jpg)

*Above it is painted, here with the game. The pictures in this one are © Blizzard Entertainment, shown for a game that is not for money.*

That takes a few seconds, and is needed once. From then on the portraits, the ground, the letters, the music and the voices are the
game's: each worker has its own lines for when a level begins, for when it is angry, was caught or stands still. So have the sixteen of the
armies and the four creatures. The powers have their icons and sounds of the game. The voices speak the language you have the game in.

Those files are Blizzard Entertainment's, so they are not in this repository or in a release, and may not be handed on. They are kept
in `%APPDATA%\Omnomnibus\warcraft3`, about 50 MB, most of it music. Nothing is downloaded and nothing in the game's folder is changed.
To be rid of them, delete that folder; the painted theme stays.

- Tried with Reforged, as Battle.net installs it now. The old Warcraft III from the discs keeps its files in another way, and does
  not work.

## How it was made

The game keeps its files as Diablo II: Resurrected does, in a [CASC](https://wowdev.wiki/CASC) storage with the names in a
[TVFS](https://wowdev.wiki/TVFS). Which files are used, and for what, is in [warcraft3.txt](../warcraft3.txt).

The pictures are by [Z-Image Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo), an open model under the Apache 2.0
license, on our own computer; the words for each are in [tools/painted_more.py](../tools/painted_more.py). The lines without
the game are said by [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M), also Apache 2.0: [tools/voices.py](../tools/voices.py). The
wisp has no words; its chimes, and the sounds of the powers, are by [MOSS-SoundEffect](https://github.com/OpenMOSS), under the
same license: [tools/warcraft-sounds.json](../tools/warcraft-sounds.json). No picture or sound of the game went into them.
