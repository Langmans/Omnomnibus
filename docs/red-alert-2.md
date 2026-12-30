# Red Alert 2: Yuri's Revenge

You are Yuri, with a taste for the minds of others. **T** has it in the list of [themes](themes.md).

> [!WARNING]
> **The theme of a game.** The film and the pictures show what comes along: [our own](films.md#why-some-show-our-own). Yuri's own voice, the sounds and the music are only there with your own Yuri's Revenge.
> [Drag your own copy onto the window](#with-the-game), once, and it is all here.

This is how it plays; click for the film, with sound:

[![Film of Red Alert 2: 24 seconds, with sound](films/yuri.jpg)](https://github.com/Langmans/Omnomnibus/releases/download/films/yuri.mp4)

![The base, those who obey, and the snow](yuri.jpg)

You gather ore. The big potion is a brain in a jar: as long as it works your thoughts are theirs. Who obeys wears your purple,
and runs.

| Key | |
|---|---|
| F | who hunts you: a tesla trooper, a commando, a conscript and a soldier, or a brute, a terror drone, a dog and a squid |
| B | the board: the base, the snow, or plain |
| L | portraits or discs |

## With the game

The portraits and boards were made for Omnomnibus and come along, and so do lines of our own, by another voice. With **Red Alert
2 and Yuri's Revenge** on your computer you hear Yuri himself:

**Drag the folder `Command & Conquer Red Alert II` onto the window.** In Steam: right-click the game, *Manage*, *Browse local
files*, and then go up one folder. Or drag Steam's shortcut of the game from your desktop.

That takes a few seconds, and is needed once. The voices, the sounds and the music are the game's from then on. The pictures
stay ours: in the game everybody is a few dots high.

Yuri comments on what you do, on being caught, and on who stands still. Those who hunt you have something to say as they come
near, and when your mind takes over one of them now and then cries out.

Those files are Electronic Arts', so they are not in this repository or in a release, and may not be handed on. They are kept in
`%APPDATA%\Omnomnibus\ra2`, about 50 MB, most of it music. Nothing is downloaded and nothing in the game's folder is changed. To be rid
of them, delete that folder; the painted theme stays.

- It needs Yuri's Revenge, not only Red Alert 2. Tried with that of Steam.

## How it was made

How the game's packages are built is described by the ModdingWiki: [MIX](https://moddingwiki.shikadi.net/wiki/MIX_Format_(Westwood)).
Its sounds are squeezed to four bits: [IMA ADPCM](https://wiki.multimedia.cx/index.php/IMA_ADPCM).

The pictures are by [Z-Image Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo), an open model under the Apache 2.0
license, on our own computer; the words for each are in [tools/painted_more.py](../tools/painted_more.py). The lines without
the game are said by [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M), also Apache 2.0, with a voice of its own:
[tools/voices.py](../tools/voices.py). No picture or sound of the game went into them.
