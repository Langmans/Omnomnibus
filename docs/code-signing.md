# Code signing policy

**Releases are not signed yet.** That is why Windows calls the publisher unknown. We want
[SignPath Foundation](https://signpath.org) to sign them, which it does for open source projects it accepts. This page says how that will
go; it changes when they are signed.

## Once releases are signed

- Free code signing provided by [SignPath.io](https://about.signpath.io), certificate by [SignPath Foundation](https://signpath.org). So
  Windows names SignPath Foundation as the publisher.
- Only what GitHub itself builds from a tag in [this repository](https://github.com/Langmans/Omnomnibus) is signed, by its
  [release workflow](https://github.com/Langmans/Omnomnibus/blob/main/.github/workflows/release.yml). Nothing from anybody's own computer is.
- Every release is approved by hand.

## Who does what

| | |
|---|---|
| Committers and reviewers | [Langmans](https://github.com/Langmans) |
| Approvers | [Langmans](https://github.com/Langmans) |

A change by anybody else comes in as a pull request, and is read before it is merged.

## Privacy

This program will not transfer any information to other networked systems unless specifically requested by the user or the
person installing or operating it, with one exception that you can switch off: when it starts, it asks GitHub which versions there are.
That question holds nothing about you, your computer or your games. [What is sent, and how to switch it off](updates.md#what-is-sent).

It has no account, no ads and no statistics. A link in the game opens in your own browser, when you click it.

It reads the games you drag onto its window, and changes nothing in them.

## What is in it

| Part | By | License |
|---|---|---|
| The game, its paintings, and most of its sounds | Langmans | [MIT](https://github.com/Langmans/Omnomnibus/blob/main/LICENSE), and CC0 for the theme Arcade |
| [LÖVE 11.5](https://love2d.org): the start of `Omnomnibus.exe`, and the `.dll` files | the LÖVE Development Team and others | zlib and others, all in `LICENSE-LOVE.txt` in the zip |
| Pictures and sounds of others | named in [Themes](themes.md) and in the game | CC0, and one sound under CC-BY-SA 3.0 |
| The voice of the spoken lines | made with [Kokoro](https://github.com/hexgrad/kokoro) | Apache 2.0 |
| The installer and its remover | [NSIS](https://nsis.sourceforge.io/License) | zlib |
| Fonts | named next to [each of them](https://github.com/Langmans/Omnomnibus/tree/main/fonts) | SIL Open Font License |

`Omnomnibus.exe` is LÖVE's own program with our icon, our name and version, and the game behind it, as
[LÖVE describes](https://love2d.org/wiki/Game_Distribution). [How it is made](technical.md#a-release).

## Is something wrong?

[Open an issue](https://github.com/Langmans/Omnomnibus/issues/new). Once releases are signed, you can also write to SignPath at
support@signpath.io about a signed file that should not have been.
