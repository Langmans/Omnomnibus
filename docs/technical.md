# How it is made

In Lua, with [LÖVE](https://love2d.org). The rules, the maze and the keys are the addon's own files: its
repository is a submodule in `murgulp/`, so both play the same game.

| File | What it does |
|---|---|
| `main.lua` | the window, the keys and the saved scores |
| `src/view.lua` | draws: the same interface as the addon's window ([UI/View.lua](https://github.com/Langmans/Murgulp/blob/main/UI/View.lua)) |
| `src/packs.lua`, `src/themes.lua` | the themes, and the screen to choose one |
| `src/welcome.lua`, `src/panel.lua` | the welcome, and what both screens are made of |
| `src/language.lua`, `src/windows.lua`, `locales/` | the languages; the game's own texts are those of the addon, except in Dutch |
| `src/art.lua`, `src/blp.lua` | the icons, stones and sounds of World of Warcraft |
| `src/diablo.lua` | the theme Diablo II |
| `src/games.lua` | the games whose files can be used, and the lists of them: `files.txt`, `diablo2.txt` |
| `src/take.lua`, `src/casc.lua`, `src/tvfs.lua` | take the files of such a list out of the installed game |
| `fetch/` | the same for `play.ps1`, without a window |
| `tools/arcade.py` | draws the theme Arcade, and makes its sounds and the tunes |
| `tools/painted.py` | paints the pictures of Diablo II, and cuts them |
| `tools/build.py` | makes the program |

## From the source

```powershell
git clone --recurse-submodules https://github.com/Langmans/Murgulp-Desktop.git
```

LÖVE has to be installed, or its zip unpacked in `.love`. Then `.\play.ps1`, or `love .` on any system.

The specs run with [busted](https://lunarmodules.github.io/busted/) on Lua 5.1, from the root: `busted`.

## A release

A tag such as `v1.0.0` makes GitHub run the specs, build the program and put it in a release. The same on your
own computer, into `build/`:

```powershell
python tools/build.py 1.0.0
```

The game's files go into a zip, the `.love`, and that behind LÖVE's own program:
[Game Distribution](https://love2d.org/wiki/Game_Distribution).

To follow the addon's rules: `git submodule update --remote murgulp`, and commit it.

## Sources

How the files of the games are put together:

- the storage of an installed game: [CASC](https://wowdev.wiki/CASC) on wowdev.wiki;
- the names in the storage of Diablo II: Resurrected: [TVFS](https://wowdev.wiki/TVFS) on wowdev.wiki. How its
  `.sprite` and `.texture` files are made was found by looking at them; the latter go to LÖVE as
  [DDS](https://learn.microsoft.com/en-us/windows/win32/direct3ddds/dds-header);
- the pictures of World of Warcraft: [BLP](https://wowdev.wiki/BLP) on wowdev.wiki, and Microsoft's
  [Block Compression](https://learn.microsoft.com/en-us/windows/win32/direct3d10/d3d10-graphics-programming-guide-resources-block-compression)
  for the blocks of 4 by 4;
- which number is which file: the [community listfile](https://github.com/wowdev/wow-listfile);
- which sound belongs to which sound kit: the client's own tables, on [wago.tools](https://wago.tools/db2/SoundKitEntry).
