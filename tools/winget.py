"""Makes what winget has to know about a release that is on GitHub: https://learn.microsoft.com/windows/package-manager/package/manifest

    python tools/winget.py 1.0.0      the files come in build/winget/, in the folders winget-pkgs has them in

Betas are not for winget; the game offers those itself. To check the files: winget validate --manifest <the folder>.
"""

import json
import pathlib
import re
import sys
import urllib.request

REPO = "Langmans/Omnomnibus"
HOME = f"https://github.com/{REPO}"
ID = "Langmans.Omnomnibus"
# Not the newest: a somewhat older winget has to read it too.
SCHEMA = "1.12.0"


def setup(version):
    """The installer of that release, with the hash GitHub made of it, and the day it came out."""
    with urllib.request.urlopen(f"https://api.github.com/repos/{REPO}/releases/tags/v{version}") as answer:
        release = json.load(answer)
    name = f"Omnomnibus-{version}-setup.exe"
    asset = next(asset for asset in release["assets"] if asset["name"] == name)
    return asset["browser_download_url"], asset["digest"].removeprefix("sha256:").upper(), release["published_at"][:10]


def manifests(version, url, sha256, day):
    """The files by name, without what every one of them has."""
    return {
        "": ("version", "DefaultLocale: en-US"),
        # The installer writes its name, version and publisher in the list of apps under this product code.
        ".installer": ("installer", f"""InstallerType: nullsoft
Scope: user
UpgradeBehavior: install
ProductCode: Omnomnibus
ReleaseDate: {day}
Installers:
- Architecture: x64
  InstallerUrl: {url}
  InstallerSha256: {sha256}"""),
        ".locale.en-US": ("defaultLocale", f"""PackageLocale: en-US
Publisher: Langmans
PublisherUrl: https://github.com/Langmans
PublisherSupportUrl: {HOME}/issues
PackageName: Omnomnibus
PackageUrl: {HOME}
License: MIT
LicenseUrl: {HOME}/blob/main/LICENSE
ShortDescription: An arcade maze game with many themes.
Description: |-
  You are hungry: swallow every coin, and stay out of the hands of the four who hunt you. After a big potion they flee, and you hunt
  them. There are seventeen themes, and with your own copy of some older games, their pictures and voices.
Moniker: omnomnibus
Tags:
- arcade
- game
- love2d
- maze
ReleaseNotesUrl: {HOME}/releases/tag/v{version}"""),
        ".locale.nl-NL": ("locale", """PackageLocale: nl-NL
ShortDescription: Een doolhofspel met veel thema's.
Description: |-
  Je hebt honger: slok alle munten op, en blijf uit de handen van de vier die op je jagen. Na een grote drank vluchten ze, en jaag jij op
  hen. Er zijn zeventien thema's, en met je eigen exemplaar van een paar oudere games ook de plaatjes en stemmen daarvan."""),
    }


def main(version):
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise SystemExit(f"{version} is not a finished version")
    folder = pathlib.Path("build/winget/manifests/l/Langmans/Omnomnibus") / version
    folder.mkdir(parents=True, exist_ok=True)
    for name, (kind, text) in manifests(version, *setup(version)).items():
        text = f"""# yaml-language-server: $schema=https://aka.ms/winget-manifest.{kind}.{SCHEMA}.schema.json

PackageIdentifier: {ID}
PackageVersion: {version}
{text}
ManifestType: {kind}
ManifestVersion: {SCHEMA}
"""
        (folder / f"{ID}{name}.yaml").write_text(text, encoding="utf-8", newline="\n")
    print(folder)


if __name__ == "__main__":
    main(sys.argv[1])
