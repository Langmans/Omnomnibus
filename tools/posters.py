"""Makes the still of every film (tools/film.py) for docs/films, and the moving picture of the README.

    py -3.14 tools/posters.py <folder with the films> docs
"""

import sys

import av
from PIL import Image,ImageDraw
F, D = sys.argv[1:]
T="arcade kenney dungeoncrawl jungle robot stars elf plumber wow diablo2 warcraft3 aoe2 duke yuri keeper".split()
def frames(t,frm,to,step):
    c=av.open(f"{F}/{t}.mp4"); return [f.to_image() for i,f in enumerate(c.decode(video=0)) if frm<=i<to and (i-frm)%step==0]
for t in T:
    im=frames(t,150,151,1)[0]; w,h=im.size; im=im.resize((345,round(h*345/w)),Image.LANCZOS)
    d=ImageDraw.Draw(im,"RGBA"); x,y=172,im.size[1]//2; d.ellipse((x-30,y-30,x+30,y+30),fill=(0,0,0,150)); d.polygon([(x-10,y-16),(x-10,y+16),(x+18,y)],fill=(255,255,255,235)); im.save(f"{D}/films/{t}.jpg",quality=84)
out=[]
for t in "arcade robot jungle plumber stars dungeoncrawl".split():
    for im in frames(t,130,190,3):
        w,h=im.size; out.append(im.resize((345,round(h*345/w)),Image.LANCZOS))
out[0].save(f"{D}/omnomnibus.webp",save_all=True,append_images=out[1:],duration=100,loop=0,quality=52,method=4)
