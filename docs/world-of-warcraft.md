# With the icons and sounds of World of Warcraft

Those are Blizzard's, so they are not in this repository or in a release, and may not be handed on. With
WoW: Forever on your computer, the game takes them out of your own installation:

**Drag the folder `World of Warcraft` onto the window.** It is the one with `Data` in it, not the folder of one
client such as `_forever_`.

![The theme World of Warcraft](worldofwarcraft.jpg)

That takes a second or two, and is needed once: the 176 files are kept in `%APPDATA%\Omnomnibus\art`. Nothing is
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
