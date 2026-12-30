# Duke Nukem 3D

> [!NOTE]
> **Inspiration:** [Duke Nukem 3D](https://en.wikipedia.org/wiki/Duke_Nukem_3D), 3D Realms, 1996. He is out of gum, and there is a lot of it on this board.

You are Duke, and aliens hunt you through the city. **T** has it in the list of [themes](themes.md).

> [!WARNING]
> **The theme of a game.** The film has the figures, voices and music of Duke Nukem 3D. Without the game you get our own painted ones.
> [Drag your own copy onto the window](#with-the-game), once, and it is all here.

This is how it plays; click for the film, with sound:

[![Film of Duke Nukem 3D: 24 seconds, with sound](films/duke.jpg)](https://github.com/Langmans/Omnomnibus/releases/download/films/duke.mp4)

![The city with the game's own figures, and the nest of the aliens](duke.jpg)

You eat bubble gum. The big potion is an atom, and as long as it works the aliens run. Duke has something to say about all
of it, and gets impatient when nothing happens. **He swears, a lot.**
Now and then you hear an alien as it comes near.

The [powers](../README.md#powers) are his too: steroids make him faster, a freezethrower freezes the aliens, a pipe bomb blows up who
is near, and the Holoduke has them look elsewhere. For the one that takes a hit he visits a toilet, which heals him in the game too, with the
sounds [as far apart](https://github.com/jonof/jfduke3d/blob/master/src/player.c) as there. The pictures and sounds of these are the game's; without it they look as in the other themes.

![Steroids, a freezethrower, a pipe bomb, the Holoduke and a toilet](duke-powers.png)

With the game, every level begins with the war far away, and that comes nearer with the difficulty: the game's four
`WAR_AMBIENCE` sounds, from the softest to the loudest. And the aliens talk back: who catches you may have a line for you, and
Duke only swears when it is done.

| Key | |
|---|---|
| F | who hunts you: a pig cop, a lizard, a crocodile and a brain, or a battlelord, a drone, slime and an alien queen |
| B | the board: the street, a nest of the aliens, or plain |
| L | portraits or discs |
| M | the sounds, and so what Duke says |

## With the game

The portraits, the street and the nest were made for Omnomnibus and come along, and so do lines of our own, by another voice.
The hero there is a tough guy, but not Duke:

![The same three moments as they come along: painted, without the game](duke-painted.jpg)

*The picture at the top is with the game; its figures and stone are © their owner, Gearbox. Shown for a game that is not for money.*

With **Duke Nukem 3D** on your computer you are Duke himself:

**Drag the folder `Duke Nukem 3D` onto the window.** In Steam: right-click the game, *Manage*, *Browse local files*, and
then go up until you see that folder.

That takes a second, and is needed once. The figures, both boards, the sounds, the music and nearly seventy lines of Duke are
the game's from then on.

Those files are not ours to give, so they are not in this repository or in a release, and may not be handed on. They are kept
in `%APPDATA%\Omnomnibus\duke3d`, 20 MB. Nothing is downloaded and nothing in the game's folder is changed. To be rid of them,
delete that folder; the painted theme stays.

- Tried with the *Megaton Edition* of Steam. Another one works when `DUKE3D.GRP` is in its folder and has the files of the
  Atomic Edition. Nine of Duke's lines are the taunts players sent each other, out of `DUKE.RTS`. Its music is only there when it has it as `music/*.ogg`; else that of the theme Dungeon Crawl is played.

## How it was made

What each sound of the game says is in the [sound list](https://infosuite.duke4.net/index.php?page=references_sound_list) of
the Duke Nukem 3D Informational Suite. How its package and pictures are built is described by the ModdingWiki:
[GRP](https://moddingwiki.shikadi.net/wiki/GRP_Format), [ART](https://moddingwiki.shikadi.net/wiki/ART_Format_(Build)),
[VOC](https://moddingwiki.shikadi.net/wiki/VOC_Format), and for `DUKE.RTS`
[WAD](https://moddingwiki.shikadi.net/wiki/WAD_Format).

The painted pictures are by [Z-Image Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo), an open model under the Apache
2.0 license, on our own computer; the words for each are in [tools/painted_more.py](../tools/painted_more.py). The lines
without the game are said by [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M), also Apache 2.0, with a voice of its own:
[tools/voices.py](../tools/voices.py). No picture or sound of the game went into them.
