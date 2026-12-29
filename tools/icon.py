"""Makes painted/icon.png, that of the window, and tools/omnomnibus.ico, that of the program, of tools/icon.svg.

    python tools/icon.py        needs ImageMagick 7 and Pillow

The sizes are those of LÖVE's own icon, not squeezed, so tools/build.py can put each in the place of LÖVE's.
https://learn.microsoft.com/en-us/previous-versions/ms997538(v=msdn.10)
"""

import io
import pathlib
import struct
import subprocess

from PIL import Image

SIZES = (16, 32, 48, 64, 128, 256)


def main():
    drawn = subprocess.run(["magick", "-background", "none", "-density", "384", "tools/icon.svg", "png32:-"], capture_output=True, check=True).stdout
    large = Image.open(io.BytesIO(drawn)).convert("RGBA")
    large.resize((128, 128), Image.LANCZOS).save("painted/icon.png", optimize=True)
    heads, pictures, at = b"", b"", 6 + 16 * len(SIZES)
    for size in SIZES:
        small = large.resize((size, size), Image.LANCZOS).transpose(Image.FLIP_TOP_BOTTOM)
        colours = small.tobytes("raw", "BGRA")
        # Behind the colours, a bit per dot for old programs: all of it is to be drawn.
        bits = bytes((size + 31) // 32 * 4 * size)
        data = struct.pack("<IiiHHIIiiII", 40, size, size * 2, 1, 32, 0, len(colours), 0, 0, 0, 0) + colours + bits
        heads += struct.pack("<BBBBHHII", size % 256, size % 256, 0, 0, 1, 32, len(data), at + len(pictures))
        pictures += data
    pathlib.Path("tools/omnomnibus.ico").write_bytes(struct.pack("<HHH", 0, 1, len(SIZES)) + heads + pictures)


main()
