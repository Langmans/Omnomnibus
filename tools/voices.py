"""Makes the spoken lines in painted/duke, painted/robot and painted/yuri, for who does not have the game.

    <python of the model> tools/voices.py <folder of the model> [themes]

The model is Kokoro (https://github.com/thewh1teagle/kokoro-onnx, Apache 2.0) with its own voices: nobody who exists.
The words are Murgulp's own. A line gets lower by being played slower, so it is spoken faster first.
"""

import pathlib
import sys

import numpy as np
import soundfile
from kokoro_onnx import Kokoro

RATE = 24000
# Per theme and sound: the voice, how much lower, and the lines.
DUKE = ("am_onyx", 0.86)
MIND = ("bm_george", 0.84)
MACHINE = ("am_onyx", 0.74)
LINES = {
    "duke": {
        "level": (DUKE, "Time to chew some gum. All of it.", "Four ugly aliens, and only one of me. Bad luck for them.",
                  "Knock knock, you slimy bastards!", "Nobody hogs my city."),
        "club": (DUKE, "Nice floor. Shame about the mess I'm gonna make.", "Everybody dance! Or else."),
        "get": (DUKE, "Oh yeah. Now we're talking.", "Run, you ugly bastards!", "My turn, assholes."),
        "gloat": (DUKE, "Damn, that felt good.", "Next!", "One ugly bastard less.", "That's gonna leave a mark.",
                  "And stay down, shithead."),
        "king": (DUKE, "Too damn easy.", "Keep the change."),
        "idle": (DUKE, "Are we gonna stand here all damn day?", "I'm getting old here.", "Hello? Any asses left to kick?",
                 "This gum is losing its taste."),
        "damn": (DUKE, "Aw, shit.", "That was my good shirt!", "Son of a bitch!"),
        "over": (DUKE, "Well, that sucked."),
    },
    "yuri": {
        "level": (MIND, "Your thoughts are very loud.", "Come closer. Do not be afraid.", "I already know what you will do."),
        "mind": (MIND, "Look at me. Now obey.", "Such small minds.", "You belong to me."),
        "pleased": (MIND, "Good. Very good.", "One more for my collection.", "It did not hurt, did it?"),
        "prime": (MIND, "All of you. Mine."),
        "death": (MIND, "No! My head!", "This was not in the plan."),
        "over": (MIND, "You lost. I read it in your mind an hour ago."),
    },
    "robot": {
        "level": (MACHINE, "Systems online.", "Scanning. Four targets.", "Hunt mode."),
        "power": (MACHINE, "Full power."),
        "down": (MACHINE, "Target down.", "One less.", "Remove."),
        "death": (MACHINE, "Power. Failing."),
        "cleared": (MACHINE, "Area clean."),
        "all": (MACHINE, "No targets remain."),
        "over": (MACHINE, "Shutdown."),
        "soldier-laugh": (("am_michael", 0.95), "Ha! Scrap metal!"),
        "soldier-chicken": (("am_michael", 0.95), "It's running! After it!"),
        "soldier-rude": (("am_michael", 0.95), "Back to the junk yard with you."),
        "soldier-death": (("am_michael", 0.95), "I'm hit!"),
        "scout-laugh": (("af_bella", 1), "Got you, tin can!"),
        "scout-chicken": (("af_bella", 1), "Over here! It's over here!"),
        "scout-rude": (("af_bella", 1), "Rust in peace."),
        "scout-death": (("af_bella", 1), "Fall back! Fall back!"),
        "sniper-laugh": (("bm_lewis", 0.95), "One shot. That's all."),
        "sniper-chicken": (("bm_lewis", 0.95), "I have it in my sights."),
        "sniper-rude": (("bm_lewis", 0.95), "Not so tough now, are you?"),
        "sniper-death": (("bm_lewis", 0.95), "It found me!"),
        "engineer-laugh": (("bf_emma", 0.95), "I built better toasters than you!"),
        "engineer-chicken": (("bf_emma", 0.95), "Come here, I only want your battery!"),
        "engineer-rude": (("bf_emma", 0.95), "Now that is what I call spare parts."),
        "engineer-death": (("bf_emma", 0.95), "Oh no, not my tools!"),
    },
}


def loud(sound, level=0.13):
    """All as loud as each other, softly kept from the edge."""
    spoken = sound[np.abs(sound) > 0.01]
    return np.tanh(sound * level / max(np.sqrt(np.mean(spoken**2)), 1e-4))


def trimmed(sound):
    """Without the silence before and after."""
    heard = np.flatnonzero(np.abs(sound) > 0.01)
    return sound[max(heard[0] - 200, 0) : heard[-1] + 1200]


def echo(sound, after, share, times):
    out = np.concatenate([sound, np.zeros(int(after * times * RATE))])
    for i in range(1, times + 1):
        start = int(after * i * RATE)
        out[start : start + len(sound)] += sound * share**i
    return out


def machine(sound):
    """A voice in a steel head: rung by a low tone, and a short echo as in a pipe."""
    time = np.arange(len(sound)) / RATE
    rung = sound * (0.55 + 0.45 * np.sign(np.sin(2 * np.pi * 52 * time)))
    return echo(echo(rung, 0.011, 0.55, 4), 0.09, 0.25, 2)


def main():
    model = pathlib.Path(sys.argv[1])
    speaker = Kokoro(str(model / "kokoro-v1.0.onnx"), str(model / "voices-v1.0.bin"))
    for theme in sys.argv[2:] or LINES:
        out = pathlib.Path("painted") / theme
        out.mkdir(parents=True, exist_ok=True)
        for name, ((voice, lower), *lines) in LINES[theme].items():
            for number, line in enumerate(lines, 1):
                sound, _ = speaker.create(line, voice=voice, speed=1.05 / lower, lang="en-us")
                sound = trimmed(np.asarray(sound, dtype=np.float64))
                sound = np.interp(np.arange(0, len(sound) - 1, lower), np.arange(len(sound)), sound)
                if voice == MACHINE[0] and lower == MACHINE[1]:
                    sound = machine(sound)
                if theme == "yuri":
                    sound = echo(sound, 0.17, 0.33, 3)
                file = out / f"{name}-{number}.ogg"
                soundfile.write(file, loud(sound), RATE, format="OGG", subtype="VORBIS")
                print(file, round(len(sound) / RATE, 2))


main()
