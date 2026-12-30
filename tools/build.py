"""Makes what is handed out: Omnomnibus.love, and a zip with Omnomnibus.exe for Windows.

    python tools/build.py 1.0.0      from the repository's root; the files come in build/. A beta is 1.0.0-beta.1

With --setup there is an installer too, for which NSIS has to be here: https://nsis.sourceforge.io. It is on the path, or its
makensis is in the variable MAKENSIS.

LÖVE is downloaded once, and checked. A .love is a zip with the game; behind love.exe it is a program:
https://love2d.org/wiki/Game_Distribution
"""

import hashlib
import os
import pathlib
import struct
import subprocess
import sys
import tempfile
import urllib.request
import zipfile

VERSION = "11.5"
LOVE = f"https://github.com/love2d/love/releases/download/{VERSION}/love-{VERSION}-win64.zip"
LOVE_SHA256 = "ba6e56be2685e53c817749c4a5007f51137136fe5a3ab64920508babc2e74369"
# What the game reads, of what git has; the addon's files are those tools/load.lua there names.
OURS = ("main.lua", "conf.lua", "files.txt", "diablo2.txt", "aoe2.txt", "duke3d.txt", "ra2.txt", "dk2.txt", "warcraft3.txt", "tibsun.txt", "generals.txt", "vorbis/", "src/", "locales/", "packs/", "painted/", "fonts/", "LICENSE")
ADDON = ("Game/", "Locales/", "UI/", "tools/load.lua", "LICENSE")
BUILD = pathlib.Path("build")
# Ours next to the program, by the name they have there.
TEXTS = {
    "LICENSE.txt": "LICENSE",
    "LICENSE-ww2ogg.txt": "vorbis/LICENSE",
    "README.txt": "tools/player.txt",
    "LEESMIJ.txt": "tools/speler.txt",
}
NSIS = os.environ.get("MAKENSIS", "makensis")
ICON = pathlib.Path("tools/omnomnibus.ico")
# In a program: the kinds of the parts we change, and what is added to a place to say that it is a list.
ICONS, DETAILS, FOLDER = 3, 16, 0x80000000


def files(folder, wanted):
    """Only what git knows, so nothing of this computer comes along."""
    said = subprocess.run(["git", "-C", folder, "ls-files", "-z"], check=True, capture_output=True).stdout
    for name in sorted(said.decode().split("\0")):
        if name and name.startswith(wanted):
            yield name


def resources(program, wanted):
    """Where the parts of a kind are in a program, and how long each is.

    https://learn.microsoft.com/en-us/windows/win32/debug/pe-format#the-rsrc-section
    """
    head = struct.unpack_from("<I", program, 0x3C)[0]
    count, extra = struct.unpack_from("<H", program, head + 6)[0], struct.unpack_from("<H", program, head + 20)[0]
    sections = [struct.unpack_from("<8sIIII", program, head + 24 + extra + 40 * i) for i in range(count)]
    address, start = next((s[2], s[4]) for s in sections if s[0].startswith(b".rsrc"))

    def entries(at):
        named, numbered = struct.unpack_from("<HH", program, start + at + 12)
        for i in range(named + numbered):
            yield struct.unpack_from("<II", program, start + at + 16 + 8 * i)

    for _, languages in entries(next(at for kind, at in entries(0) if kind == wanted) - FOLDER):
        for _, about in entries(languages - FOLDER):
            place, size = struct.unpack_from("<II", program, start + about)
            yield place + start - address, size


def with_icon(program, icon):
    """The program with our icon over LÖVE's. Both have the same sizes, not squeezed, so each goes where the other was."""
    ours = {}
    for i in range(struct.unpack_from("<H", icon, 4)[0]):
        size, at = struct.unpack_from("<II", icon, 6 + 16 * i + 8)
        # Its width is in its own head too; there a 256 is no 0.
        ours[struct.unpack_from("<I", icon, at + 4)[0]] = icon[at : at + size]
    out = bytearray(program)
    done = set()
    for place, size in resources(program, ICONS):
        width = struct.unpack_from("<I", program, place + 4)[0]
        if len(ours.get(width, b"")) != size:
            sys.exit(f"There is no icon of {width} pixels and {size} bytes in {ICON}")
        out[place : place + size] = ours[width]
        done.add(width)
    if done != set(ours):
        sys.exit(f"LÖVE has icons of {sorted(done)} pixels only")
    return bytes(out)


def block(key, value=b"", length=0, isText=0, inside=()):
    """A piece of what Windows shows under Details: https://learn.microsoft.com/en-us/windows/win32/menurc/vs-versioninfo"""
    out = bytes(6) + (key + "\0").encode("utf-16-le")
    for part in (value, *inside):
        out += bytes(-len(out) % 4) + part
    return struct.pack("<HHH", len(out), length, isText) + out[6:]


def numbered(version):
    """The three numbers of a version, without what follows a -."""
    return [int(part) for part in version.split("-")[0].split(".")]


def with_details(program, version):
    """The program with our name and version over LÖVE's. Whatever follows a - is only in the texts: 1.0.0-beta.1."""
    words = {
        "CompanyName": "Langmans",
        "FileDescription": "Omnomnibus",
        "FileVersion": version,
        "LegalCopyright": "\u00a9 Langmans, and the L\u00d6VE Development Team",
        "OriginalFilename": "Omnomnibus.exe",
        "ProductName": "Omnomnibus",
        "ProductVersion": version,
    }
    texts = [block(key, (word + "\0").encode("utf-16-le"), len(word) + 1, 1) for key, word in words.items()]
    major, minor, patch = numbered(version)
    numbers = (major << 16 | minor, patch << 16) * 2
    fixed = struct.pack("<13I", 0xFEEF04BD, 0x10000, *numbers, 0x3F, 0, 0x40004, 1, 0, 0, 0)
    # American English in Unicode, as LÖVE's own.
    inside = (
        block("StringFileInfo", isText=1, inside=[block("040904b0", isText=1, inside=texts)]),
        block("VarFileInfo", isText=1, inside=[block("Translation", struct.pack("<HH", 0x409, 0x4B0), 4)]),
    )
    ours = block("VS_VERSION_INFO", fixed, len(fixed), inside=inside)
    ((place, size),) = resources(program, DETAILS)
    if len(ours) > size:
        sys.exit(f"Our details are {len(ours)} bytes, and there is room for {size}")
    return program[:place] + ours.ljust(size, b"\0") + program[place + size :]


def main(version, setup):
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
        # For src/updates.lua.
        out.writestr("version.txt", version)

    # What a player gets, by its name in the folder of the game.
    parts = {}
    with zipfile.ZipFile(love) as theirs:
        for name in theirs.namelist():
            base = name.rsplit("/", 1)[-1]
            if base == "love.exe":
                own = with_details(with_icon(theirs.read(name), ICON.read_bytes()), version)
                parts["Omnomnibus.exe"] = own + game.read_bytes()
            elif base.endswith(".dll"):
                parts[base] = theirs.read(name)
            elif base == "license.txt":
                parts["LICENSE-LOVE.txt"] = theirs.read(name)
    for name, file in TEXTS.items():
        parts[name] = pathlib.Path(file).read_bytes()
    for name in files(".", "packs/"):
        if name.endswith("theme.txt"):
            parts[f"credits/{name.split('/')[1]}.txt"] = pathlib.Path(name).read_bytes()

    program = BUILD / f"Omnomnibus-{version}-windows.zip"
    with zipfile.ZipFile(program, "w", zipfile.ZIP_DEFLATED) as out:
        for name, data in parts.items():
            out.writestr(f"Omnomnibus-{version}/{name}", data)
    print(game, program, sep="\n")
    if setup:
        print(installer(version, parts))


def installer(version, parts):
    """An installer with the same in it, made by NSIS: tools/setup.nsi."""
    out = (BUILD / f"Omnomnibus-{version}-setup.exe").resolve()
    with tempfile.TemporaryDirectory() as folder:
        folder = pathlib.Path(folder)
        remove, inside = folder / "remove.nsh", folder / "game"
        for name, data in parts.items():
            (inside / name).parent.mkdir(parents=True, exist_ok=True)
            (inside / name).write_bytes(data)
        lines = ['Delete "$INSTDIR\\' + name.replace("/", "\\") + '"' for name in parts]
        lines += ['RMDir "$INSTDIR\\' + name + '"' for name in sorted({name.split("/")[0] for name in parts if "/" in name})]
        remove.write_text("\n".join(lines) + "\n", encoding="utf-8")
        numbers = ".".join(map(str, numbered(version))) + ".0"
        given = {"VERSION": version, "NUMBERS": numbers, "FOLDER": inside, "REMOVE": remove, "OUT": out}
        words = [f"-D{name}={value}" for name, value in given.items()]
        # Warnings are errors, and it speaks UTF-8.
        subprocess.run([NSIS, "-V2", "-WX", "-INPUTCHARSET", "UTF8", *words, "tools/setup.nsi"], check=True)
    return out


main(sys.argv[1], "--setup" in sys.argv)
