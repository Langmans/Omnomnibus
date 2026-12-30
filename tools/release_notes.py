"""The text of a release, for release.yml: how to install it, what is new in it, and folded away what was new before.

python3 tools/release_notes.py 0.13.0

A beta without a part of its own in CHANGELOG.md has what is under Unreleased.
"""

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).parent.parent


def unwrapped(text):
    """The same without line breaks inside a paragraph or a bullet: a release shows each of those."""
    return re.sub(r"(?<=\S)\n +(?=\S)", " ", text.strip())


def notes(install, changelog, version):
    parts = re.split(r"^## (\S+)\n", changelog, flags=re.M)[1:]
    changes = dict(zip(parts[::2], map(unwrapped, parts[1::2])))
    versions = list(changes)
    if version not in changes and "-" in version and "Unreleased" in changes:
        changes = {version if name == "Unreleased" else name: text for name, text in changes.items()}
        versions = list(changes)
    if version not in changes:
        raise SystemExit(f"CHANGELOG.md has nothing about {version}")
    before = versions[versions.index(version) + 1 :]
    text = f"## New in {version}\n\n{changes[version]}\n\n## Install\n\n{install.strip()}\n"
    if before:
        older = "\n\n".join(f"### {one}\n\n{changes[one]}" for one in before)
        text += f"\n<details>\n<summary>What was new before</summary>\n\n{older}\n\n</details>\n"
    return text


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    print(notes(*((ROOT / file).read_text(encoding="utf-8") for file in ("tools/release-notes.md", "CHANGELOG.md")), sys.argv[1]))
