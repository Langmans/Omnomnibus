"""Makes what is handed out: Murgulp.love, and a zip with Murgulp.exe for Windows.

    python tools/build.py 1.0.0      from the repository's root; the files come in build/

LÖVE is downloaded once, and checked. A .love is a zip with the game; behind love.exe it is a program:
https://love2d.org/wiki/Game_Distribution
"""

import hashlib
import pathlib
import subprocess
import sys
import urllib.request
import zipfile

VERSION = "11.5"
LOVE = f"https://github.com/love2d/love/releases/download/{VERSION}/love-{VERSION}-win64.zip"
LOVE_SHA256 = "ba6e56be2685e53c817749c4a5007f51137136fe5a3ab64920508babc2e74369"
# What the game reads, of what git has; the addon's files are those tools/load.lua there names.
OURS = ("main.lua", "conf.lua", "files.txt", "diablo2.txt", "aoe2.txt", "duke3d.txt", "ra2.txt", "vorbis/", "src/", "locales/", "packs/", "painted/", "LICENSE")
ADDON = ("Game/", "Locales/", "UI/", "tools/load.lua", "LICENSE")
BUILD = pathlib.Path("build")


def files(folder, wanted):
    """Only what git knows, so nothing of this computer comes along."""
    said = subprocess.run(["git", "-C", folder, "ls-files", "-z"], check=True, capture_output=True).stdout
    for name in sorted(said.decode().split("\0")):
        if name and name.startswith(wanted):
            yield name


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

    game = BUILD / f"Murgulp-{version}.love"
    with zipfile.ZipFile(game, "w", zipfile.ZIP_DEFLATED) as out:
        for name in files(".", OURS):
            out.write(name)
        for name in files("murgulp", ADDON):
            out.write(f"murgulp/{name}")

    folder = f"Murgulp-{version}/"
    program = BUILD / f"Murgulp-{version}-windows.zip"
    with zipfile.ZipFile(love) as parts, zipfile.ZipFile(program, "w", zipfile.ZIP_DEFLATED) as out:
        for name in parts.namelist():
            base = name.rsplit("/", 1)[-1]
            if base == "love.exe":
                out.writestr(folder + "Murgulp.exe", parts.read(name) + game.read_bytes())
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
