"""Makes what is handed out: Omnomnibus.love, and a zip with Omnomnibus.exe for Windows.

    python tools/build.py 1.0.0      from the repository's root; the files come in build/

LÖVE is downloaded once, and checked. A .love is a zip with the game; behind love.exe it is a program:
https://love2d.org/wiki/Game_Distribution
"""

import hashlib
import pathlib
import struct
import subprocess
import sys
import urllib.request
import zipfile

VERSION = "11.5"
LOVE = f"https://github.com/love2d/love/releases/download/{VERSION}/love-{VERSION}-win64.zip"
LOVE_SHA256 = "ba6e56be2685e53c817749c4a5007f51137136fe5a3ab64920508babc2e74369"
# What the game reads, of what git has; the addon's files are those tools/load.lua there names.
OURS = ("main.lua", "conf.lua", "files.txt", "diablo2.txt", "aoe2.txt", "duke3d.txt", "ra2.txt", "dk2.txt", "warcraft3.txt", "tibsun.txt", "generals.txt", "vorbis/", "src/", "locales/", "packs/", "painted/", "fonts/", "LICENSE")
ADDON = ("Game/", "Locales/", "UI/", "tools/load.lua", "LICENSE")
BUILD = pathlib.Path("build")
ICON = pathlib.Path("tools/omnomnibus.ico")


def files(folder, wanted):
    """Only what git knows, so nothing of this computer comes along."""
    said = subprocess.run(["git", "-C", folder, "ls-files", "-z"], check=True, capture_output=True).stdout
    for name in sorted(said.decode().split("\0")):
        if name and name.startswith(wanted):
            yield name


def with_icon(program, icon):
    """The program with our icon over LÖVE's. Both have the same sizes, not squeezed, so each goes where the other was.

    The format of a program: https://learn.microsoft.com/en-us/windows/win32/debug/pe-format#the-rsrc-section
    """
    ours = {}
    for i in range(struct.unpack_from("<H", icon, 4)[0]):
        size, at = struct.unpack_from("<II", icon, 6 + 16 * i + 8)
        # Its width is in its own head too; there a 256 is no 0.
        ours[struct.unpack_from("<I", icon, at + 4)[0]] = icon[at : at + size]
    out = bytearray(program)
    head = struct.unpack_from("<I", program, 0x3C)[0]
    count, extra = struct.unpack_from("<H", program, head + 6)[0], struct.unpack_from("<H", program, head + 20)[0]
    sections = [struct.unpack_from("<8sIIII", program, head + 24 + extra + 40 * i) for i in range(count)]
    address, start = next((s[2], s[4]) for s in sections if s[0].startswith(b".rsrc"))

    def entries(at):
        named, numbered = struct.unpack_from("<HH", program, start + at + 12)
        for i in range(named + numbered):
            yield struct.unpack_from("<II", program, start + at + 16 + 8 * i)

    ICONS, FOLDER = 3, 0x80000000
    done = set()
    icons = next(at for kind, at in entries(0) if kind == ICONS) - FOLDER
    for _, languages in entries(icons):
        for _, about in entries(languages - FOLDER):
            place, size = struct.unpack_from("<II", program, start + about)
            place += start - address
            width = struct.unpack_from("<I", program, place + 4)[0]
            if len(ours.get(width, b"")) != size:
                sys.exit(f"There is no icon of {width} pixels and {size} bytes in {ICON}")
            out[place : place + size] = ours[width]
            done.add(width)
    if done != set(ours):
        sys.exit(f"LÖVE has icons of {sorted(done)} pixels only")
    return bytes(out)


def main(version):
    BUILD.mkdir(exist_ok=True)
    love = BUILD / f"love-{VERSION}-win64.zip"
    if not love.exists():
        with urllib.request.urlopen(LOVE) as answer:
            love.write_bytes(answer.read())
    found = hashlib.sha256(love.read_bytes()).hexdigest()
    if found != LOVE_SHA256:
        love.unlink()
        sys.exit(f"This is not the LÖVE that was expected: {found}")

    game = BUILD / f"Omnomnibus-{version}.love"
    with zipfile.ZipFile(game, "w", zipfile.ZIP_DEFLATED) as out:
        for name in files(".", OURS):
            out.write(name)
        for name in files("murgulp", ADDON):
            out.write(f"murgulp/{name}")

    folder = f"Omnomnibus-{version}/"
    program = BUILD / f"Omnomnibus-{version}-windows.zip"
    with zipfile.ZipFile(love) as parts, zipfile.ZipFile(program, "w", zipfile.ZIP_DEFLATED) as out:
        for name in parts.namelist():
            base = name.rsplit("/", 1)[-1]
            if base == "love.exe":
                out.writestr(folder + "Omnomnibus.exe", with_icon(parts.read(name), ICON.read_bytes()) + game.read_bytes())
            elif base.endswith(".dll"):
                out.writestr(folder + base, parts.read(name))
            elif base == "license.txt":
                out.writestr(folder + "LICENSE-LOVE.txt", parts.read(name))
        out.write("LICENSE", folder + "LICENSE.txt")
        out.write("vorbis/LICENSE", folder + "LICENSE-ww2ogg.txt")
        out.write("tools/player.txt", folder + "README.txt")
        out.write("tools/speler.txt", folder + "LEESMIJ.txt")
        for name in files(".", "packs/"):
            if name.endswith("theme.txt"):
                out.write(name, f"{folder}credits/{name.split('/')[1]}.txt")
    print(game, program, sep="\n")


main(sys.argv[1])
