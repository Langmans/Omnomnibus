# The gorilla in the jungle

> [!NOTE]
> **Inspiration:** The platform games of the nineties, with a gorilla, barrels and a cart in a mine.

You are a gorilla, and the animals of the jungle have your bananas. **T** has it in the list of [themes](themes.md). There is no
game of it: everything was made for Omnomnibus and comes along.

This is how it plays; click for the film, with sound:

[![Film of the gorilla in the jungle: 24 seconds, with sound](films/jungle.jpg)](https://github.com/Langmans/Omnomnibus/releases/download/films/jungle.mp4)

![The forest, who runs from the barrel, and the mine](jungle.jpg)

You eat bananas. The big potion is a barrel to throw: as long as it works they run. Sun falls through the leaves of the forest,
and in the mine you have a lamp.

| Key | |
|---|---|
| F | who hunts you: a crocodile, a cobra, a wasp and a vulture, or a boar, a piranha, a chameleon and an octopus |
| B | the board: the forest, the mine, or plain |
| L | portraits or discs |

## How it was made

- The pictures by [Z-Image Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo), an open model under the Apache 2.0
  license, on our own computer; the words for each are in [tools/painted_more.py](../tools/painted_more.py).
- The sounds of the animals by [MOSS-SoundEffect](https://github.com/OpenMOSS), also Apache 2.0, from the words in
  [tools/jungle-sounds.json](../tools/jungle-sounds.json). The two footsteps were cut out of one sound, and the second try of
  `foe-death` was too soft to use.
- The music and the notes, on a marimba and drums that are only sums, by [tools/tunes.py](../tools/tunes.py).

No picture, sound or music of any game went into it.
