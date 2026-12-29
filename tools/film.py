"""Makes a film of a theme, playing by itself: py tools/film.py <theme> <out.mp4> [seconds] [seed] [folder with a game's files]

Needs PyAV (pip install av) and LÖVE in ../.love. The surprise of a theme stays out of it. Without a folder a theme does with
what was made for Omnomnibus; what a film with a game's own sounds may be used for is up to that game's maker."""

import os
import shutil
import socket
import subprocess
import sys
import tempfile
from pathlib import Path

import av
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
RATE, HZ = 30, 48000
# How many seconds of a game are looked at for the best part.
LOOK = 150
PARTS = ("conf.lua", "fonts", "src", "locales", "packs", "painted", "murgulp", "vorbis")


def sound(file):
    """A sound as two rows of numbers, at our rate."""
    with av.open(str(file)) as source:
        turn = av.AudioResampler(format="fltp", layout="stereo", rate=HZ)
        parts = [part.to_ndarray() for frame in source.decode(audio=0) for part in turn.resample(frame)]
        parts += [part.to_ndarray() for part in turn.resample(None)]
    return np.concatenate(parts, axis=1)


def mix(heard, folder, seconds):
    """What was heard, put together out of the notes of film.lua."""
    out, sounds, playing = np.zeros((2, seconds * HZ), np.float32), {}, {}

    def lay(number, until):
        begin, offset, volume, loops, data = playing.pop(number)
        if begin < 0:
            # It began before the film did.
            begin, offset = 0, offset - begin * HZ // RATE
        start, stop = begin * HZ // RATE, min(until * HZ // RATE, out.shape[1])
        if not loops:
            stop = min(stop, start + data.shape[1] - offset)
        if stop > start:
            at = (np.arange(stop - start) + offset) % data.shape[1]
            out[:, start:stop] += data[:, at] * volume
        return offset + max(stop - start, 0), loops, data

    for line in heard.read_text(encoding="utf8").splitlines():
        frame, number, what, volume, loops, file = line.split(" ", 5)
        frame, volume = int(frame), float(volume)
        if number in playing:
            offset, looped, data = lay(number, frame)
            if what == "volume" and (looped or offset < data.shape[1]):
                playing[number] = (frame, offset, volume, looped, data)
        if what == "play":
            path = Path(file) if os.path.isabs(file) else folder / file
            if path not in sounds:
                sounds[path] = sound(path)
            playing[number] = (frame, 0, volume, loops == "true", sounds[path])
    for number in list(playing):
        lay(number, seconds * RATE)
    # The last second goes softer, and nothing is louder than it can be.
    out[:, -HZ:] *= np.linspace(1, 0, HZ, dtype=np.float32)
    return out * min(1.5, 0.9 / max(np.abs(out).max(), 0.01))


def best(notes, seconds):
    """Where the film begins: a little before a big potion after which some are caught, and nobody dies."""
    happened = [line.split() for line in (notes / "happened.txt").read_text().splitlines()]
    happened = [(float(time), what) for time, what in happened]
    found = []
    for time, what in happened:
        begin = int(time - seconds / 4)
        if what == "shield" and begin >= 0:
            during = [other for at, other in happened if begin <= at <= begin + seconds]
            if "death" not in during and "level" not in during:
                found.append((min(during.count("slay"), 3) + ("take" in during), -begin))
    return -max(found)[1] if found else 0


def film(theme, target, seconds, seed, art):
    folder = Path(tempfile.mkdtemp(prefix="omnomnibus-film-"))
    game = None
    try:
        for part in PARTS:
            source = ROOT / part
            if source.is_dir():
                shutil.copytree(source, folder / part, ignore=shutil.ignore_patterns(".git", "tests", "docs"))
            elif source.exists():
                shutil.copy(source, folder / part)
        for source in ROOT.glob("*.txt"):
            shutil.copy(source, folder)
        if art:
            shutil.copytree(art, folder, dirs_exist_ok=True)
        conf = (folder / "conf.lua").read_text(encoding="utf8")
        (folder / "conf.lua").write_text(conf + """
local conf = love.conf
function love.conf(t)
    conf(t)
    t.identity, t.window.vsync = "OmnomnibusFilm", 0
end
""", encoding="utf8")
        notes = folder / "heard"
        notes.mkdir()

        def play(port, begin, length):
            head = "FILM, FOLDER, PORT, FROM, SECONDS, SEED = %r, %r, %d, %d, %d, %d\n" % (
                theme, notes.as_posix(), port, begin, length, seed)
            (folder / "main.lua").write_text("\n".join([
                (ROOT / "main.lua").read_text(encoding="utf8"), head,
                (ROOT / "tools/film.lua").read_text(encoding="utf8")]), encoding="utf8")
            return subprocess.Popen([str(ROOT.parent / ".love/lovec.exe"), str(folder)], cwd=folder,
                                    creationflags=getattr(subprocess, "BELOW_NORMAL_PRIORITY_CLASS", 0))

        game = play(0, 0, LOOK)
        game.wait(60)
        begin = best(notes, seconds)
        server = socket.create_server(("127.0.0.1", 0))
        server.settimeout(30)
        game = play(server.getsockname()[1], begin, seconds)
        pictures = server.accept()[0].makefile("rb", 1 << 22)
        wide, high = int(pictures.read(5)), int(pictures.read(5))
        with av.open(str(target), "w", options={"movflags": "faststart"}) as out:
            stream = out.add_stream("libx264", rate=RATE, options={"crf": "23", "preset": "medium"})
            stream.width, stream.height, stream.pix_fmt = wide, high, "yuv420p"
            stream.codec_context.thread_count = 4
            voice = out.add_stream("aac", rate=HZ, layout="stereo")
            for _ in range(seconds * RATE):
                data = pictures.read(wide * high * 4)
                if len(data) < wide * high * 4:
                    raise SystemExit("the game stopped before the end")
                pixels = np.frombuffer(data, np.uint8).reshape(high, wide, 4)
                out.mux(stream.encode(av.VideoFrame.from_ndarray(pixels, format="rgba")))
            out.mux(stream.encode())
            game.wait(30)
            heard = mix(notes / "heard.txt", folder, seconds)
            for start in range(0, heard.shape[1], 1024):
                frame = av.AudioFrame.from_ndarray(np.ascontiguousarray(heard[:, start:start + 1024]), "fltp", "stereo")
                frame.sample_rate, frame.pts = HZ, start
                out.mux(voice.encode(frame))
            out.mux(voice.encode())
    finally:
        if game and game.poll() is None:
            game.kill()
            game.wait()
        shutil.rmtree(folder, ignore_errors=True)
    print(theme, "from %d s, %.1f MB" % (begin, Path(target).stat().st_size / 1e6))


if __name__ == "__main__":
    if len(sys.argv) < 3:
        raise SystemExit(__doc__)
    film(sys.argv[1], sys.argv[2], int((sys.argv[3:4] or [20])[0]), int((sys.argv[4:5] or [1])[0]), (sys.argv[5:6] or [None])[0])
