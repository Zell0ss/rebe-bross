"""Hoja del retoque de la onda: sola (x8), en movimiento (GIF) y sobre el suelo de la sala. Ficha: docs/arte/fichas/cebolla.md."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent
import hoja as HO
from hoja import *
def hacer():
    h=Image.new('RGB',(1300,860),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17);F=PE.todos()['onda']
    d.text((20,10),'La onda, retoque: onda_1 y onda_2 a x8, a x2 sobre el suelo de la sala, y en grises',font=f,fill=INK)
    x=20
    for im in F:
        c=Image.new('RGBA',im.size,C('FBD9A8')+(255,));c.alpha_composite(im);b=c.resize((256,128),0);h.paste(b.convert('RGB'),(x,40));x+=276
    for k,g in enumerate((False,True)):
        sue=fondo_sala(['.'*20]*14+['#'*20])
        r=T.heroe('rebe','quieto_1');sue.paste(r,(40,14*N-r.height+1),r)
        for fr,x0 in((F[0],120),(F[1],200),(F[0],280)):sue.paste(fr,(x0,14*N-16+1),fr)
        c=sue.convert('RGB');c=gris(c) if g else c;b=c.resize((640,480),0);h.paste(b,(20+k*660,200))
    h.crop((0,0,1300,690)).save(AQUI/'hoja_onda.png')
    sue=fondo_sala(['.'*20]*14+['#'*20]);r=T.heroe('rebe','quieto_1');fr=[]
    for t in range(40):
        c=sue.copy();c.paste(r,(40,14*N-r.height+1),r);o=F[(t//3)%2];x=300-t*7%320;c.paste(o,(x,14*N-16+1),o);fr.append(c.convert('RGB').resize((640,480),0))
    fr[0].save(AQUI/'onda.gif',save_all=True,append_images=fr[1:],duration=83,loop=0)
if __name__=='__main__':hacer()
