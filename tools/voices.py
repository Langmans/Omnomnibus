"""Makes the spoken lines in painted/duke, painted/keeper, painted/robot, painted/warcraft3, painted/yuri, painted/tibsun and painted/generals, for who does not have the game.

    <python of the model> tools/voices.py <folder of the model> [themes]

The model is Kokoro (https://github.com/thewh1teagle/kokoro-onnx, Apache 2.0) with its own voices: nobody who exists.
The words are Omnomnibus's own. A line gets lower by being played slower, so it is spoken faster first.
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
# The computers of the two sides, a driver and a carrier.
TOWER = ("af_sarah", 0.96)
ORACLE = ("bm_george", 0.8)
DRIVER = ("am_michael", 0.9)
CARRIER = ("bm_lewis", 1.05)
MACHINE = ("am_onyx", 0.74)
CELLAR = ("bm_lewis", 0.76)
DEVIL = ("am_fenrir", 0.6)
PEON = ("am_fenrir", 0.7)
PEASANT = ("bm_lewis", 1)
ACOLYTE = ("bm_fable", 0.76)
LINES = {
    "duke": {
        "level": (DUKE, "Time to chew some gum. All of it.", "Four ugly aliens, and only one of me. Bad luck for them.",
                  "Knock knock, you slimy bastards!", "Nobody hogs my city."),
        "get": (DUKE, "Oh yeah. Now we're talking.", "Run, you ugly bastards!", "My turn, assholes."),
        "gloat": (DUKE, "Damn, that felt good.", "Next!", "One ugly bastard less.", "That's gonna leave a mark.",
                  "And stay down, shithead."),
        "king": (DUKE, "Too damn easy.", "Keep the change."),
        "idle": (DUKE, "Are we gonna stand here all damn day?", "I'm getting old here.", "Hello? Any asses left to kick?",
                 "This gum is losing its taste."),
        "damn": (DUKE, "Aw, shit.", "That was my good shirt!", "Son of a bitch!"),
        "over": (DUKE, "Well, that sucked."),
    },
    "keeper": {
        "level": (CELLAR, "Ah, you are back. The rats have missed you.", "Visitors, master. They forgot to wipe their feet.",
                  "Your cellar is open for business."),
        "reaper": (DEVIL, "Who woke me?", "Finally. Work.", "Run. I like it when they run."),
        "gloat": (DEVIL, "Ha!", "Next.", "Delicious."),
        "death": (("am_puck", 1.35), "Eeeek!", "Not the face!"),
        "damn": (CELLAR, "That one was new. I will send for another.", "I have seen carrots with more courage.",
                 "Shall I bring a broom?"),
        "cleared": (CELLAR, "Every last coin. I am almost proud.", "The cellar is ours again."),
        "extraLife": (CELLAR, "Another imp has reported for duty."),
        "king": (CELLAR, "All four. Somebody start the music!"),
        "idle": (CELLAR, "Take your time. The spiders are also still thinking.", "Hello? The torches do cost money."),
        "chat": (CELLAR, "One of your imps can do you perfectly. Even the ears.", "It is damp down here. Do something about it.",
                 "I could be haunting a castle right now."),
        "over": (CELLAR, "We are closing. Mind the step."),
        "knight-laugh": (("bm_george", 1), "Victory! And before lunch!"),
        "knight-chicken": (("bm_george", 1), "Have at you, vermin!"),
        "knight-rude": (("bm_george", 1), "You smell of basement, sir."),
        "knight-death": (("bm_george", 1), "Tell my horse... I lied!"),
        "guard-laugh": (("am_michael", 0.93), "Move along. Nothing left to see."),
        "guard-chicken": (("am_michael", 0.93), "Halt! No digging here!"),
        "guard-rude": (("am_michael", 0.93), "Do you have a permit for those ears?"),
        "guard-death": (("am_michael", 0.93), "And I was off duty in an hour!"),
        "thief-laugh": (("am_puck", 1), "Too easy. I kept your purse."),
        "thief-chicken": (("am_puck", 1), "Psst. Behind you."),
        "thief-rude": (("am_puck", 1), "I have robbed better cellars."),
        "thief-death": (("am_puck", 1), "I'll give it all back!"),
        "dwarf-laugh": (("am_fenrir", 0.82), "Ha! And that's how you use a pickaxe!"),
        "dwarf-chicken": (("am_fenrir", 0.82), "I smell gold! And imp!"),
        "dwarf-rude": (("am_fenrir", 0.82), "You call that a tunnel?"),
        "dwarf-death": (("am_fenrir", 0.82), "Not the beard!"),
        "archer-laugh": (("bf_emma", 1.02), "Right between the horns."),
        "archer-chicken": (("bf_emma", 1.02), "Hold still, little one."),
        "archer-rude": (("bf_emma", 1.02), "Has it ever seen the sun?"),
        "archer-death": (("bf_emma", 1.02), "I hate cellars!"),
        "wizard-laugh": (("bm_fable", 0.92), "Precisely as I calculated!"),
        "wizard-chicken": (("bm_fable", 0.92), "Now, which one was the fireball?"),
        "wizard-rude": (("bm_fable", 0.92), "I have read books scarier than you."),
        "wizard-death": (("bm_fable", 0.92), "Mind the hat!"),
        "monk-laugh": (("bm_daniel", 0.95), "Peace be with what is left of you."),
        "monk-chicken": (("bm_daniel", 0.95), "Repent! Or at least stop."),
        "monk-rude": (("bm_daniel", 0.95), "This place needs a good sweep."),
        "monk-death": (("bm_daniel", 0.95), "Forgive them. Or don't."),
        "bile-laugh": (("am_onyx", 0.6), "Hur hur hur. Squashed."),
        "bile-chicken": (("am_onyx", 0.6), "Snack!"),
        "bile-rude": (("am_onyx", 0.6), "Is that all? I am still hungry."),
        "bile-death": (("am_onyx", 0.6), "Ooh. My belly."),
        "goblin-laugh": (("am_puck", 1.25), "Hee hee! Got the boss!"),
        "goblin-chicken": (("am_puck", 1.25), "Get it! Get it! Get it!"),
        "goblin-rude": (("am_puck", 1.25), "We quit! And we keep the gold!"),
        "goblin-death": (("am_puck", 1.25), "Aaah! I want my mum!"),
        "skeleton-laugh": (("bm_daniel", 1.12), "Humerus, isn't it?"),
        "skeleton-chicken": (("bm_daniel", 1.12), "I have a bone to pick with you."),
        "skeleton-rude": (("bm_daniel", 1.12), "You have no guts. Me neither."),
        "skeleton-death": (("bm_daniel", 1.12), "Not again!"),
        "warlock-laugh": (("bm_fable", 0.78), "I shall write this down."),
        "warlock-chicken": (("bm_fable", 0.78), "Quiet! I am trying to read."),
        "warlock-rude": (("bm_fable", 0.78), "You are overdue, little imp."),
        "warlock-death": (("bm_fable", 0.78), "My books! Save my books!"),
    },
    "warcraft3": {
        "peon-level": (PEON, "Me dig.", "New hole? Good hole."),
        "peon-rage": (PEON, "Now me angry!", "Raaah! Run, little men!"),
        "peon-pleased": (PEON, "Ha! Flat.", "Me did that?"),
        "peon-damn": (PEON, "Ow. That was my good head."),
        "peon-what": (PEON, "Huh?", "Boss?"),
        "peon-chat": (PEON, "Shiny. Shiny. Shiny."),
        "peon-poke": (PEON, "Stop that.", "Finger not nice.", "Me tell the shaman.", "Me go lie down now."),
        "peon-death": (PEON, "Oof!"),
        "peasant-level": (PEASANT, "Gold, gold and more gold.", "Another day underground."),
        "peasant-rage": (PEASANT, "That's it! I've had enough!", "Come here, the lot of you!"),
        "peasant-pleased": (PEASANT, "And I'm not even paid for that.", "One less at the inn."),
        "peasant-damn": (PEASANT, "I should have been a baker."),
        "peasant-what": (PEASANT, "What is it now?", "Your grace?"),
        "peasant-chat": (PEASANT, "My back. My poor back."),
        "peasant-poke": (PEASANT, "Do you mind?", "I have a wife for that.", "Next time you carry the bags.", "Right. I'm calling the guild."),
        "peasant-death": (PEASANT, "Tell the cow I loved her!"),
        "acolyte-level": (ACOLYTE, "The dark has a price.", "The dead need coin too."),
        "acolyte-rage": (ACOLYTE, "Feel the hunger!", "The shadows are with me!"),
        "acolyte-pleased": (ACOLYTE, "Get up. You work for us now.", "How delightfully cold."),
        "acolyte-damn": (ACOLYTE, "Dying. How very tiresome."),
        "acolyte-what": (ACOLYTE, "You called?", "Speak, mortal."),
        "acolyte-chat": (ACOLYTE, "I do miss the crypt."),
        "acolyte-poke": (ACOLYTE, "Do not touch the robe.", "It took me years to get this pale.", "I know where you will be buried.",
                         "I am going to whisper about you. All night."),
        "acolyte-death": (ACOLYTE, "Finally."),
    },
    "tibsun": {
        "gdi-level": (TOWER, "All systems online. Good hunting.", "Field map loaded."),
        "gdi-pleased": (TOWER, "One of ours is down.", "Contact lost."),
        "gdi-damn": (TOWER, "Target removed."),
        "gdi-idle": (TOWER, "No movement detected.", "The field is waiting."),
        "gdi-cleared": (TOWER, "The field is clean."),
        "gdi-extraLife": (TOWER, "Another one has joined you."),
        "gdi-over": (TOWER, "Connection closed."),
        "gdi-storm": (TOWER, "Warning. The sky is charged."),
        "nod-level": (ORACLE, "I see you, little blob.", "This will be brief."),
        "nod-pleased": (ORACLE, "A part. I have more parts.", "Interesting."),
        "nod-damn": (ORACLE, "As I calculated."),
        "nod-idle": (ORACLE, "Are you out of order?", "I can wait. I do not age."),
        "nod-cleared": (ORACLE, "Impossible. Calculating again."),
        "nod-extraLife": (ORACLE, "A second one. How untidy."),
        "nod-over": (ORACLE, "Filed under waste."),
        "nod-storm": (ORACLE, "Look up. The weather is mine."),
        "harvester-level": (DRIVER, "Big wheels, coming through.", "Another day, another field."),
        "harvester-power": (DRIVER, "Blue ones! That's overtime!", "Full tank. Full speed."),
        "harvester-pleased": (DRIVER, "That was just a bump.", "Nobody parks there."),
        "harvester-idle": (DRIVER, "Engine's running, boss.", "Which way?"),
        "harvester-chat": (DRIVER, "Green. Green. More green.", "I can't see a thing from up here."),
        "harvester-death": (DRIVER, "There goes my bonus!"),
    },
    "generals": {
        "level": (CARRIER, "Good morning. My feet are cold.", "So many boxes today.", "I carry, you shoot. Fair."),
        "shoes": (CARRIER, "They even match!", "Now watch me run!", "So soft. So very soft."),
        "thanks": (CARRIER, "New shoes! For everybody!"),
        "pleased": (CARRIER, "I am sorry! Are you all right?", "You stood in my way."),
        "damn": (CARRIER, "That was my good foot.", "Slowly. I am only one man."),
        "idle": (CARRIER, "Is it lunch already?", "My feet say thank you.", "I will wait here, then."),
        "chat": (CARRIER, "One box. Two boxes.", "Sand in my toes again.", "Somebody should build a road."),
        "death": (CARRIER, "My back!", "I quit!"),
        "over": (CARRIER, "I am going home. On foot."),
    },
    "yuri": {
        "level": (MIND, "Your thoughts are very loud.", "Come closer. Do not be afraid.", "I already know what you will do."),
        "mind": (MIND, "Look at me. Now obey.", "Such small minds.", "You belong to me."),
        "pleased": (MIND, "Good. Very good.", "One more for my collection.", "It did not hurt, did it?"),
        "prime": (MIND, "All of you. Mine."),
        "death": (MIND, "No! My head!", "This was not in the plan."),
        "over": (MIND, "You lost. I read it in your mind an hour ago."),
        "damn": (MIND, "Curious. I did not read that.", "You will forget this ever happened."),
        "idle": (MIND, "You hesitate. I can hear it.", "Shall I walk for you?"),
        "chat": (MIND, "So much ore. So little thought.", "Do not think so loud."),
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
                if theme == "keeper" and (voice, lower) in (CELLAR, DEVIL):
                    sound = echo(sound, 0.11, 0.3, 4)
                if (voice, lower) == TOWER:
                    sound = echo(sound, 0.018, 0.3, 2)
                if (voice, lower) == ORACLE:
                    sound = machine(sound)
                if theme == "warcraft3" and (voice, lower) == ACOLYTE:
                    sound = echo(sound, 0.13, 0.3, 3)
                if theme == "yuri":
                    sound = echo(sound, 0.17, 0.33, 3)
                file = out / f"{name}-{number}.ogg"
                soundfile.write(file, loud(sound), RATE, format="OGG", subtype="VORBIS")
                print(file, round(len(sound) / RATE, 2))


main()
