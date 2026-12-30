# With the icons and sounds of World of Warcraft

> [!NOTE]
> **Inspiration:** [World of Warcraft](https://en.wikipedia.org/wiki/World_of_Warcraft), Blizzard, 2004, and [Murgulp](https://github.com/Langmans/Murgulp), the addon in which this game began.

> [!WARNING]
> **The theme of a game.** The film has the pictures, sounds and music of World of Warcraft. Without the game this theme is not in the list.
> [Drag your own copy onto the window](#with-the-game), once, and it is all here.

This is how it plays; click for the film, with sound:

[![Film of World of Warcraft: 24 seconds, with sound](films/wow.jpg)](https://github.com/Langmans/Omnomnibus/releases/download/films/wow.mp4)

## With the game

The icons and sounds are Blizzard's, so they are not in this repository or in a release, and may not be handed on. With
any World of Warcraft on your computer, the game takes them out of your own installation:

**Drag the folder `World of Warcraft` onto the window.** It is the one with `Data` in it, not the folder of one
client such as `_forever_`. The hunters are then of any race and class that go
together in one of the versions you have, as the game's own table has it: an undead hunter is for Mists, not for Era.

**Only one version?** Drag its folder, such as `_classic_era_` or `_retail_`. **G** shows which ones you have.

| Version | |
|---|---|
| Forever | has everything; tried |
| Classic Era | has everything but the Skyborne, who are not in it; tried |
| Retail, Mists, TBC | have the same files as Era, by the [lists of wago.tools](https://wago.tools/files); nobody has tried them yet |

Races that came after Classic, such as the blood elves, do not hunt you yet.

![The theme World of Warcraft](worldofwarcraft.jpg)

That takes a second or two, and is needed once: the files (274 of Forever) are kept in `%APPDATA%\Omnomnibus\art`. Nothing is
downloaded and nothing in the game's folder is changed. Do not hand on the folder `art`. To be rid of the theme,
delete it.

The list of [themes](themes.md) (**T**) then also has World of Warcraft, with the murloc's voice and wet feet, gold that clinks and the
music of battle. These keys are for that theme:

| Key | |
|---|---|
| L | faces, the icons of the classes, or discs |
| B | the board: Blackfathom Deeps, the Sunken Temple, Stranglethorn, the Wailing Caverns, or plain |
| F | who hunts you: adventurers or creatures |

## From the source

[From the source](technical.md#from-the-source), `play.ps1` finds the game by itself, and keeps the files in
`.art`:

```powershell
.\play.ps1          # easy, normal (as it is without a word) or hard
.\play.ps1 -Demo    # plays by itself, until you press Tab
```

When it does not: `.\play.ps1 -WoW "D:\Games\World of Warcraft"`.
