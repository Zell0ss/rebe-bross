"""Hoja de revisión de la cebolla: la sala x2, los avisos de la capa 3 en color y en grises, la tira de cansancio y un GIF."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI)]
sys.path[:0]=[str(AQUI.parents[1]/'terreno'),str(AQUI.parents[1]/'comun')]
import bloques as B                       # el terreno trae su propio «dibujar»: se retira antes de cargar el de la cebolla
for k in [k for k in sys.modules if k=='dibujar']:del sys.modules[k]
sys.path[:]=[str(AQUI)]+[p for p in sys.path if p!=str(AQUI)]
from dibujar import *
import peligros as PE
T=B.T;N=16
def s(capa,anim,i=1):return Image.open(AQUI/f'{capa}_{anim}_{i}.png').convert('RGBA')
def fondo_sala(filas):
    """El fondo del nivel 1 (el que habrá detrás) con el suelo y la pared de la sala encima."""
    im=B.F.escena(600,0,terreno=False).convert('RGBA')
    t=T.montar(filas,0,cielo=B.F.HUECO).convert('RGBA')
    t.putdata([(0,0,0,0) if q[:3]==C(B.F.HUECO) else q for q in t.get_flattened_data()]);im.paste(t,(0,0),t);return im
def sala(capa,anim,dx=0):
    f=['.'*20]*14+['#'*20]
    f=[r[:19]+'#' for r in f[:14]]+['#'*20]
    im=fondo_sala(f)
    o=s(capa,anim);im.paste(o,(19*N-o.width+8+dx,14*N-o.height+1),o)
    for n,x in(('rebe',80),('josem',44)):
        h=T.heroe(n,'quieto_1');im.paste(h,(x-h.width//2,14*N-h.height+1),h)
    return im.convert('RGB')
def gris(im):return im.convert('L').convert('RGB')
def hoja():
    AN=1500;h=Image.new("RGB",(AN,3400),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None);return x+b.width,y+b.height
    d.text((20,10),'Cebolla, intento 2. A tamaño real (x2) salvo donde se dice',font=f,fill=INK)
    y=40;d.text((20,y),'La sala, con cada capa pegada a la pared derecha: quieto de las tres y la rendida abajo',font=f,fill=INK);y+=26
    x=20;fila=y
    for capa,anim in(('cebolla1','quieto'),('cebolla2','quieto'),('cebolla3','quieto')):
        x,y2=pon(sala(capa,anim),x,fila);x+=16
        if x+640>AN:x=20;fila=y2+16
    y=y2+16;x=20
    x,y3=pon(sala('cebolla_rinde','hablar'),x,y);pon(sala('cebolla1','herida'),x+16,y);y=y3+20
    d.text((20,y),'Los avisos de la capa 3: onda, rama, aros, y el bostezo. Color arriba, grises debajo. El tamaño es el del juego (x3)',font=f,fill=INK);y+=26
    av=[s('cebolla3',a) for a in('aviso_onda','aviso_rama','aviso_aros','bostezo')]
    ata=[s('cebolla3',a) for a in('ataque_onda','ataque_rama','ataque_aros')]
    for fila in(av+[None]+ata,):
        pass
    for g in(False,True):
        x=20
        for im in av+ata:
            c=Image.new('RGBA',(64,72),C('FBD9A8')+(255,));c.alpha_composite(im);c=c.convert('RGB');c=gris(c) if g else c
            x,_=pon(c,x,y,3);x+=10
        y+=72*3+12
    d.text((20,y),'aviso onda, aviso rama, aviso aros, bostezo, ataque onda, ataque rama, ataque aros',font=f,fill=INK);y+=30
    d.text((20,y),'Tira de cansancio: quieto de las tres capas y la rendida',font=f,fill=INK);y+=26
    x=20
    for capa,anim in(('cebolla1','quieto'),('cebolla2','quieto'),('cebolla3','quieto'),('cebolla_rinde','hablar')):
        c=Image.new('RGBA',(64,72),C('FBD9A8')+(255,));c.alpha_composite(s(capa,anim));x,_=pon(c.convert('RGB'),x,y,4);x+=12
    y+=72*4+20
    d.text((20,y),'Los peligros x4 (onda, rama, aros, capa): en el juego mide la mitad de esto. Fotogramas en fila',font=f,fill=INK);y+=26
    x=20
    for n,fr in PE.todos().items():
        for im in fr:
            c=Image.new('RGBA',im.size,C('FBD9A8')+(255,));c.alpha_composite(im);x,_=pon(c.convert('RGB'),x,y,4);x+=12
    y+=56*4+20
    d.text((20,y),'Una de cada (las tres pieles), ante Rebeca (a tamaño real x2), en color y en grises',font=f,fill=INK);y+=26
    sue=fondo_sala(['.'*20]*14+['#'*20])
    r=T.heroe('rebe','quieto_1');sue.paste(r,(40,14*N-r.height+1),r)
    for n,x0,y0 in(('onda',96,14*N-16),('rama',160,14*N-56),('aro',210,14*N-90),('capa',240,14*N-150),('capa2',250,14*N-110),('capa3',150,14*N-130)):
        im=PE.todos()[n][0];sue.paste(im,(x0,y0),im)
    c=sue.convert('RGB');_,y2=pon(c,20,y);pon(gris(c),20+640+16,y);y=y2+14
    h.crop((0,0,AN,y)).save(AQUI/'hoja_cebolla.png')
    gif()
def gif():
    sue=fondo_sala(['.'*20]*14+['#'*20]);fr=[]
    P=PE.todos()
    for t in range(48):
        c=sue.copy()
        for n,x0,y0,vx,k in(('onda',290,14*N-16,-3,2),('rama',100,14*N-56,0,2),('aro',230,14*N-40-(t%12)//3,-2,4),('capa',120,50,-1,1)):
            im=P[n][(t//k)%len(P[n])];x=x0+vx*t%200 if vx else x0;c.paste(im,(x%320 if n!='capa' else 100+(t*2)%160,y0+(int(6*__import__('math').sin(t/4)) if n=='capa' else 0)),im)
        fr.append(c.convert('RGB').resize((640,480),0))
    fr[0].save(AQUI/'peligros.gif',save_all=True,append_images=fr[1:],duration=83,loop=0)
if __name__=='__main__':hoja()
