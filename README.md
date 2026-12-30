# Omnomnibus

An arcade maze game. You are hungry: swallow every coin, and stay out of the hands of the four who hunt you. After a big
potion they flee, and you hunt them.

> [!NOTE]
> **Inspiration:** [Murgulp](https://github.com/Langmans/Murgulp), my maze game with a hungry murloc inside World of Warcraft.
> It had to be playable outside of that as well, and then every old game I love wanted to be a theme.

What it looks and sounds like is up to you. It begins with lines of neon, and there are sixteen more
[themes](docs/themes.md): a gorilla in the jungle, a knight of the stars, a plumber among what lives in a drain. World of Warcraft,
Diablo II, Warcraft III, Age of Empires II, Duke Nukem 3D, Red Alert 2, Tiberian Sun, Generals and Dungeon Keeper 2 are themes too,
with the pictures and voices of the game itself for whoever has it.

![Six themes, one after the other, as the game plays by itself](docs/omnomnibus.webp)

**[See and hear all seventeen](docs/films.md)**

There are seventeen easter eggs too, one in every theme. Which, and how, is for you to find out.

![Three themes: Arcade, Dungeon Crawl and Kenney's Animals](docs/themes.jpg)

## Install

**Windows:** take the `-setup.exe` of the [newest release](https://github.com/Langmans/Omnomnibus/releases/latest) and start it. It
installs the game for you alone, so you need not be an administrator, and you remove it in the list of apps of Windows. Windows does not
know the program and may stop it: choose *More info*, then *Run anyway*. See the [code signing policy](docs/code-signing.md).

**Without installing:** unpack the `-windows.zip` and start `Omnomnibus.exe`. To be rid of it, delete the folder; your scores and
choices are in `%APPDATA%\Omnomnibus`, which can go too.

The game says when there is a [newer version](docs/updates.md), and puts it in place when you say so. That can be switched off.

**Mac and Linux:** install [LÖVE 11.5](https://love2d.org) and open the `.love` of the release with it. Only
Windows has been tried.

## Play

| Key | |
|---|---|
| Arrows, W A S D | move |
| P | pause; it also pauses when you go to another window |
| 1 2 3 4 | a new game on Easy, Normal, Hard without spells or Hard |
| T | the [theme](docs/themes.md), and who made it |
| G | your games: which of them lend their theme something, and what is missing |
| Tab | the game plays by itself, and back |
| M | sounds off and on |
| N | music off and on |
| L | figures or plain discs |
| U | [updates](docs/updates.md): what is new, and whether it looks for that |
| H | the welcome of the first start again, and the language |
| F11 or Alt+Enter | full screen |
| Esc | stop |

### Powers

Now and then a power lies where the coins are gone. It is there for ten seconds, and works as soon as you are on it.

![Lightning, a snowflake, a bomb, a ghost and a shield](docs/powers.png)

| | |
|---|---|
| Lightning | you are faster for 6 seconds |
| Snowflake | they stand still for 4 seconds, and you can catch them |
| Bomb | catches everyone near you |
| Ghost | for 6 seconds they do not know where you are |
| Shield | the next hit does nothing |

World of Warcraft, [Warcraft III](docs/warcraft-3.md), [Dungeon Keeper 2](docs/dungeon-keeper-2.md) and [Duke Nukem 3D](docs/duke-nukem-3d.md)
have pictures and sounds of their own for them.

The game is in English, Dutch, German, Spanish, French, Russian and Korean. At first it takes the language of
Windows; the welcome has them all to choose from. The voices of your own games speak the language you have the game in.

![The theme Diablo II](docs/diablo2.jpg)

![The theme Warcraft III](docs/warcraft3.jpg)

![The theme World of Warcraft](docs/worldofwarcraft.jpg)

![The theme Age of Empires II](docs/aoe2.jpg)

![The theme Duke Nukem 3D](docs/duke.jpg)

![The theme Robot from the future](docs/robot.jpg)

![The theme Red Alert 2](docs/yuri.jpg)

![The theme Tiberian Sun](docs/tibsun.jpg)

![The theme Generals](docs/generals.jpg)

![The theme Dungeon Keeper 2](docs/keeper.jpg)

![The theme Gorilla in the jungle](docs/jungle.jpg)

![The welcome, over the board of the theme Arcade](docs/welcome.jpg)

The best score is kept per difficulty, and so are your theme and the other choices. The numbers behind the
difficulties are in [the rules](https://github.com/Langmans/Murgulp/blob/main/docs/rules.md).

## More

- [Films](docs/films.md) of every theme.
- [Themes](docs/themes.md): those that come along, with their makers, and how to make one of your own.
- [Diablo II](docs/diablo-2.md): a painted theme with a cow, and the heroes who hunt it. Whoever has the game
  drags its folder onto the window for the sounds.
- [Warcraft III](docs/warcraft-3.md): a worker of another race every level, and somebody else's army. Painted, and with the
  game's own portraits, ground, voices and music for whoever has it.
- [Age of Empires II](docs/age-of-empires-2.md): a monk who sings his enemies over to his side. Painted, and with the
  game's own portraits and sounds for whoever drags its folder onto the window.
- [Duke Nukem 3D](docs/duke-nukem-3d.md): aliens in the city and in their nest, pipe bombs, and a hero who swears about all of
  it. With the game he is Duke himself.
- [Robot from the future](docs/robot.md): steel, red eyes and the last people. All our own, there is no game of it.
- [Red Alert 2: Yuri's Revenge](docs/red-alert-2.md): a brain in a jar gives you the minds of who hunts you. Painted, and with
  the game's own faces, voices and music for whoever has it.
- [Tiberian Sun](docs/tiberian-sun.md): a visceroid and a harvester by turns, after the same crystals. Painted, and with the
  game's own faces, voices and music for whoever has it, EVA and CABAL among them.
- [Generals: Zero Hour](docs/generals.md): a worker who would like a pair of shoes. Painted, and with the game's own faces,
  voices and music for whoever has it.
- [Dungeon Keeper 2](docs/dungeon-keeper-2.md): an imp in its own cellar, and a heart that wakes the reaper. Painted, and
  with the game's own adviser, creatures and music for whoever has it.
- [Gorilla in the jungle](docs/jungle.md): bananas, a barrel and a crocodile with a hat. All our own.
- [Knight of the stars, the elf and the lantern, and the plumber in the pipes](docs/own-tales.md): all our own.
- [With the icons and sounds of World of Warcraft](docs/world-of-warcraft.md), for whoever has the
  game: the same way.
- [Updates and betas](docs/updates.md): how they come, and how to switch them off.
- [How it is made](docs/technical.md), from the source to a release.

## Code signing policy

Releases are not signed yet. We want SignPath Foundation to do that: [how, by whom, and what the game does with your
data](docs/code-signing.md).

## License

The program is under the [MIT license](LICENSE). Pictures, sounds, music and fonts are under those of their makers,
who are named in [Themes](docs/themes.md) and in the game itself. Omnomnibus is a fan's game. It is not made,
endorsed by or affiliated with Blizzard Entertainment, Microsoft, 3D Realms, Gearbox, 2K or Electronic Arts.
Is something of yours in here that should not be? [Tell us, and we take it down](docs/rights.md).
