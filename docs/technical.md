# How it is made

In Lua, with [LÖVE](https://love2d.org). The rules, the maze and the keys are the addon's own files: its
repository is a submodule in `murgulp/`, so both play the same game.

| File | What it does |
|---|---|
| `main.lua` | the window, the keys and the saved scores |
| `src/view.lua` | draws: the same interface as the addon's window ([UI/View.lua](https://github.com/Langmans/Murgulp/blob/main/UI/View.lua)) |
| `src/packs.lua`, `src/themes.lua` | the themes, and the screen to choose one |
| `src/home.lua` | the name of the folder the scores are kept in, moved once from the game's old name |
| `src/original.lua` | what the themes that are of no game share |
| `src/four.lua`, `src/treat.lua` | the surprises, which are not told here |
| `src/checklist.lua` | the screen with the games: what is there of each list, and what the player's own copy lacked when it was taken |
| `src/powers.lua`, `painted/powers/` | the pictures and sounds of the powers, for a theme that has none of its own |
| `src/style.lua` | gives a theme powers of its own |
| `src/rts.lua` | reads the taunts of Duke Nukem 3D |
| `src/letters.lua`, `src/ink.lua`, `fonts/` | the letters of each theme, and the shadow, edge and colours they are drawn with |
| `src/welcome.lua`, `src/panel.lua` | the welcome, and what both screens are made of |
| `src/language.lua`, `src/windows.lua`, `locales/` | the languages; the game's own texts are those of the addon, except in Dutch |
| `src/art.lua`, `src/blp.lua` | the icons, stones and sounds of World of Warcraft |
| `src/diablo.lua`, `src/aoe2.lua`, `src/duke.lua`, `src/yuri.lua`, `src/keeper.lua`, `src/warcraft3.lua`, `src/tibsun.lua`, `src/generals.lua`, `src/robot.lua` | the themes of other games, and one of our own, on what they share: `src/gameart.lua`; the last seven also `src/painted.lua` |
| `src/jungle.lua`, `src/stars.lua`, `src/elf.lua`, `src/plumber.lua` | themes of our own, on `src/original.lua` |
| `src/speaker.lua`, `src/party.lua` | what some of those have: somebody who has something to say about everything; and rain and lights |
| `src/games.lua` | the games whose files can be used, and the lists of them: `files.txt`, `diablo2.txt`, `aoe2.txt`, `duke3d.txt`, `ra2.txt`, `dk2.txt`, `warcraft3.txt`, `tibsun.txt`, `generals.txt` |
| `src/take.lua`, `src/casc.lua`, `src/tvfs.lua` | take the files of such a list out of an installed game of Blizzard's, of World of Warcraft out of every version that is there |
| `src/db2.lua` | reads a table of World of Warcraft, for who can be what |
| `src/shortcut.lua` | the folder a shortcut leads to, for who drags that onto the window: one of [Windows](https://learn.microsoft.com/openspecs/windows_protocols/ms-shllink) or of Steam |
| `src/mount.lua` | lists such a folder, which LÖVE does not by itself |
| `src/steam.lua` | the same for a game of Steam's, out of its folders and its packages |
| `src/pck.lua`, `src/grp.lua`, `src/mix.lua`, `src/mixname.lua`, `src/big.lua`, `src/sdt.lua` | the packages of Wwise, of Duke Nukem 3D, of Red Alert 2 and Tiberian Sun, of Generals and of Dungeon Keeper 2 |
| `src/lock.lua`, `src/pi.lua`, `src/xor.lua` | open the list of such a package of Westwood's when there is a lock on it |
| `src/portraits.lua`, `src/cameos.lua`, `src/shp.lua` | the faces of a game, cut round, or painted for who has none there; those on the buttons of Westwood's games |
| `src/oldsound.lua`, `src/voc.lua`, `src/ima.lua`, `src/aud.lua`, `src/nibble.lua`, `src/bytes.lua` | make the sounds of Duke Nukem 3D, Red Alert 2 and Tiberian Sun into WAV; `src/unpackold.lua` does the next track next to the game |
| `src/playable.lua`, `src/wwise.lua`, `src/opus.lua`, `vorbis/` | make the sounds of Wwise into Ogg and WAV; `src/unpack.lua` does the next track next to the game |
| `fetch/` | the same for `play.ps1`, without a window |
| `tools/arcade.py` | draws the theme Arcade, and makes its sounds and the tunes |
| `tools/painted.py`, `tools/painted_aoe2.py` | paint the pictures of Diablo II and Age of Empires II, and cut them |
| `tools/painted_more.py` | the same for the themes after those |
| `tools/voices.py` | makes the lines they say without the game |
| `tools/night.py`, `tools/robot-sounds.json` | the music and the sounds of the robot |
| `tools/tunes.py`, `tools/jungle-sounds.json` | the music and the sounds of the jungle, and a tune |
| `tools/tales.py`, `tools/tale-sounds.json` | those of the stars, the elf and the plumber, and Duke's bombs |
| `tools/warcraft-sounds.json` | the chimes, the bang and the powers of Warcraft III |
| `tools/keeper-sounds.json` | the powers of Dungeon Keeper 2 |
| `tools/power-sounds.json` | those of Diablo II, Red Alert 2, Age of Empires II, Tiberian Sun and Generals, by the name of the theme |
| `tools/begin.py` | cuts the quiet start off the sounds of the powers, and puts each in the folder of its theme |
| `tools/crystal-sounds.json` | the visceroid and the thunder of Tiberian Sun |
| `tools/powers.py` | draws the powers, and makes their sounds |
| `tools/film.py`, `tools/film.lua` | makes the [films](films.md) |
| `tools/hidden.py` | runs the game on a desktop nobody sees, so that its window leaves the keyboard alone |
| `tools/posters.py` | makes the stills of those films, and the moving picture of the README |
| `tools/horn.py` | makes a horn |
| `tools/moos.py` | cuts the moos of Diablo II out of the recordings |
| `tools/icon.svg`, `tools/icon.py` | the hungry bus, and the icons that are made of it |
| `tools/build.py` | makes the program, with `tools/omnomnibus.ico` in the place of LÖVE's icon, and our name and version in that of LÖVE's |
| `tools/setup.nsi` | the installer, which `build.py` has [NSIS](https://nsis.sourceforge.io) make |
| `tests/install.ps1` | installs, updates and removes the game, on GitHub's Windows |

## From the source

```powershell
git clone --recurse-submodules https://github.com/Langmans/Omnomnibus.git
```

LÖVE has to be installed, or its zip unpacked in `.love`. Then `.\play.ps1`, or `love .` on any system.

The specs run with [busted](https://lunarmodules.github.io/busted/) on Lua 5.1, from the root: `busted`.

## A release

A tag such as `v1.0.0` makes GitHub run the specs, build the program and put it in a release. The same on your
own computer, into `build/`:

```powershell
python tools/build.py 1.0.0
```

With `--setup` after it there is an installer too; NSIS has to be on the path for that, or its `makensis` in the variable `MAKENSIS`.

A tag such as `v1.0.0-beta.1` becomes a pre-release, which the game [offers](updates.md#betas) only to who asked for betas. Its text is what
stands under *Unreleased* in the changelog. From 1.0.0 on every version is a beta first.

Its text there is made from the [changelog](../CHANGELOG.md): what is new in this version, how to install it, and folded away what
the versions before it brought. To see it first:

```powershell
python tools/release_notes.py 1.0.0
```

The game's files go into a zip, the `.love`, and that behind LÖVE's own program:
[Game Distribution](https://love2d.org/wiki/Game_Distribution). A signature may come behind that: a signed program was
tried, and finds its files. Who signs: the [code signing policy](code-signing.md).

### winget

The game is not on winget: that asks for signing a Contributor License Agreement of Microsoft. What it would need is here.

[winget](https://learn.microsoft.com/windows/package-manager/) has to be told about each finished version, in a
[manifest](https://learn.microsoft.com/windows/package-manager/package/manifest). After the release this makes it, into `build/winget/`:

```powershell
python tools/winget.py 1.0.0
```

The workflow *winget*, started by hand, does the same, and has winget install, update and remove the game with it on a clean Windows.
Then it can be sent to [winget-pkgs](https://github.com/microsoft/winget-pkgs), under
[these rules](https://learn.microsoft.com/windows/package-manager/package/windows-package-manager-policies).

To follow the addon's rules: `git submodule update --remote murgulp`, and commit it.

## Sources

How the files of the games are put together:

- the storage of an installed game: [CASC](https://wowdev.wiki/CASC) on wowdev.wiki;
- the names in the storage of Diablo II: Resurrected and Warcraft III: Reforged: [TVFS](https://wowdev.wiki/TVFS) on wowdev.wiki. How its
  `.sprite` and `.texture` files are made was found by looking at them; the latter go to LÖVE as
  [DDS](https://learn.microsoft.com/en-us/windows/win32/direct3ddds/dds-header);
- the pictures of World of Warcraft: [BLP](https://wowdev.wiki/BLP) on wowdev.wiki, and Microsoft's
  [Block Compression](https://learn.microsoft.com/en-us/windows/win32/direct3d10/d3d10-graphics-programming-guide-resources-block-compression)
  for the blocks of 4 by 4;
- the packages and sounds of Age of Empires II are of the sound engine Wwise. How its Vorbis was packed was found out in
  [ww2ogg](https://github.com/hcs64/ww2ogg), of which the list of codebooks in `vorbis/` is, under its
  [own license](../vorbis/LICENSE); what is written follows the
  [Vorbis specification](https://xiph.org/vorbis/doc/Vorbis_I_spec.html) and that of [Ogg](https://xiph.org/ogg/doc/framing.html).
  Its voices are Opus, which the [decoder of Windows](https://learn.microsoft.com/en-us/windows/win32/medfound/opus-audio-decoder)
  unpacks;
- the packages, pictures and sounds of Duke Nukem 3D: [GRP](https://moddingwiki.shikadi.net/wiki/GRP_Format),
  [ART](https://moddingwiki.shikadi.net/wiki/ART_Format_(Build)) and [VOC](https://moddingwiki.shikadi.net/wiki/VOC_Format) on the
  ModdingWiki;
- those of Red Alert 2 and Tiberian Sun: [MIX](https://moddingwiki.shikadi.net/wiki/MIX_Format_(Westwood)) there, and
  [IMA ADPCM](https://wiki.multimedia.cx/index.php/IMA_ADPCM) on the MultimediaWiki;
- those of Dungeon Keeper 2 (`.sdt`) were found by looking at them: [src/sdt.lua](../src/sdt.lua) says how;
- where a program for Windows has its icon: Microsoft's
  [PE Format](https://learn.microsoft.com/en-us/windows/win32/debug/pe-format#the-rsrc-section);
- which number is which file: the [community listfile](https://github.com/wowdev/wow-listfile);
- which sound belongs to which sound kit: the client's own tables, on [wago.tools](https://wago.tools/db2/SoundKitEntry).
