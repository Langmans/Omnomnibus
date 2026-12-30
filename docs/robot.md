# The robot from the future

> [!NOTE]
> **Inspiration:** The films of the eighties in which a machine comes back from the future, and does not stop.

You are a machine of steel from the future, in a city at night, and the last people hunt you. **T** has it in the list of
[themes](themes.md). There is no game of it: everything was made for Omnomnibus and comes along.

This is how it plays; click for the film, with sound:

[![Film of the robot from the future: 24 seconds, with sound](films/robot.jpg)](https://github.com/Langmans/Omnomnibus/releases/download/films/robot.mp4)

![The ruins, the maze as the machine sees it, and the factory](robot.jpg)

You pick up nuts. The big potion is a power cell: as long as it works you see the maze as a machine does, red, with numbers in
the corner, and they run. When they get you, only the light of one eye is left, and it fades. But you will be back.

| Key | |
|---|---|
| F | who hunts you: a soldier, a scout, a sniper and an engineer, or a tank, a drone, a spider and one of mercury |
| B | the board: the ruins, the factory, or plain |
| L | portraits or discs |

## How it was made

- The pictures by [Z-Image Turbo](https://huggingface.co/Tongyi-MAI/Z-Image-Turbo), an open model under the Apache 2.0
  license, on our own computer; the words for each are in [tools/painted_more.py](../tools/painted_more.py).
- The voices by [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M), also Apache 2.0, and that of the robot rung by a low
  tone, as in a steel head: [tools/voices.py](../tools/voices.py).
- The sounds by [MOSS-SoundEffect](https://github.com/OpenMOSS), also Apache 2.0, from the words in
  [tools/robot-sounds.json](../tools/robot-sounds.json).
- The music is calculated by [tools/night.py](../tools/night.py).

No picture, sound or music of any film went into it.
