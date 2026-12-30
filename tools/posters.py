"""Makes the still of every film (tools/film.py) for docs/films, and the moving picture of the README.

    py -3.14 tools/posters.py <folder with the films> docs
"""

import sys

import av
from PIL import Image
F, D = sys.argv[1:]
T="arcade kenney dungeoncrawl jungle robot stars elf plumber wow diablo2 warcraft3 aoe2 duke yuri tibsun generals keeper".split()
def frames(t,frm,to,step):
    c=av.open(f"{F}/{t}.mp4"); return [f.to_image() for i,f in enumerate(c.decode(video=0)) if frm<=i<to and (i-frm)%step==0]
# The first frame, as large as the film: nothing jumps when it begins to play.
for t in T:
    frames(t, 0, 1, 1)[0].save(f"{D}/films/{t}.jpg", quality=84)
out=[]
for t in "arcade robot jungle plumber stars dungeoncrawl".split():
    for im in frames(t,130,190,3):
        w,h=im.size; out.append(im.resize((345,round(h*345/w)),Image.LANCZOS))
out[0].save(f"{D}/omnomnibus.webp",save_all=True,append_images=out[1:],duration=100,loop=0,quality=52,method=4)
