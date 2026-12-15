"""Hoja de revisión del paraguas. Ficha: docs/arte/fichas/paraguas.md."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent
sys.path[:0]=[str(AQUI.parents[1]/'terreno'),str(AQUI.parents[1]/'comun')]
import bloques as B
from PIL import Image,ImageDraw,ImageFont
from reducir import C,INK
T=B.T;N=16
B.T.MAPA=(T.RAIZ/'niveles/N2.txt').read_text(encoding='utf8').split('mapa:\n')[1].splitlines();B.F.T.MAPA=B.T.MAPA
MAPA=B.T.MAPA
def s(n):return Image.open(AQUI/f'paraguas_{n}.png').convert('RGBA')
def gris(im):return im.convert('L').convert('RGB')
PC,PF=next((x+1,y) for y,f in enumerate(MAPA) for x,c in enumerate(f) if c=='P')     # el primer paraguas del mapa
def con_espalda(sp,cx,pies,pose,dx=-6,hombro=17):
    """Héroe con el paraguas a la espalda, detrás de él: (lista de piezas, en orden). cx: centro de los pies; pies: fila de píxel del suelo."""
    h=T.heroe(sp,pose);hx=cx-h.width//2;hy=pies-h.height+1;u=s('espalda_1')
    return [(u,cx-8+dx,hy+hombro-15),(h,hx,hy)]
def hoja():
    AN=1360;h=Image.new('RGB',(AN,2200),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None);return y+b.height
    d.text((20,10),'Paraguas, intento 1. A tamaño real (x2) salvo donde se dice. Color a la izquierda, grises a la derecha',font=f,fill=INK)
    y=40;suelo=PF*N-0                                                       # fila del paraguas: PF; el suelo empieza en la siguiente
    c0=PC-9;c1=PC+13;f0=PF-8;f1=PF+4
    def escena(piezas):return B.tramo(c0,c1,f0,f1,piezas)
    def par(im):
        nonlocal y
        d_=pon(im,20,y);pon(gris(im),20+im.width*2+16,y);y=d_+16
    d.text((20,y),f'R10 (columna {PC} de N2): el paraguas en el suelo (los dos fotogramas) con Rebeca acercándose',font=f,fill=INK);y+=26
    r=T.heroe('rebe','correr_2')
    for t in(1,2):
        par(escena([(s(f'suelo_{t}'),(PC-1)*N,PF*N+1),(r,(PC-6)*N-r.width//2+8,(PF+1)*N-r.height+1)]))
        if t==1:y-=0
    pies=(PF+1)*N;cx=lambda c:(c-1)*N+8
    d.text((20,y),'Rebeca y Josem con el paraguas a la espalda: quieto, correr y en el aire (Rebeca en segundo salto, Josem en carga)',font=f,fill=INK);y+=26
    piezas=[];
    for sp,pose,c,alto in(('rebe','quieto_1',PC-8,0),('josem','quieto_1',PC-5,0),('rebe','correr_3',PC-2,0),('josem','correr_3',PC+1,0),('rebe','segundo_salto_1',PC+4,26),('josem','carga_1',PC+8,0)):
        piezas+=con_espalda(sp,cx(c),pies-alto,pose)
    par(escena(piezas))
    d.text((20,y),'La secuencia de roto sobre el nivel: se da la vuelta y sale volando hacia arriba y atrás',font=f,fill=INK);y+=26
    pz=[];x0=cx(PC+8)
    for i,(dx,dy) in enumerate(((0,-8),(-18,-30),(-40,-44),(-66,-42))):pz.append((s(f'roto_{i+1}'),x0+dx-8,pies-16-12+dy))
    par(escena(pz))
    d.text((20,y),'La franja del marcador: tres corazones, dos cosas y el paraguas (x2, la franja entera)',font=f,fill=INK);y+=26
    P=AQUI.parent/'marcador';fr=Image.new('RGB',(320,16),C('2E2038'))
    for i in range(3):
        c=Image.open(P/'marcador_corazon.png').convert('RGBA');fr.paste(c,(4+i*14,2),c)
    u=s('marcador_1');fr.paste(u,(4+3*14+4,2),u)
    for i,n in enumerate(('futbol','baloncesto')):
        c=Image.open(AQUI.parent/'cosa'/f'cosa_{n}.png').convert('RGBA');fr.paste(c,(320-3*18-2+i*18,0),c)
    v=Image.open(P/'marcador_cosa_vacia.png').convert('RGBA');fr.paste(v,(320-3*18-2+2*18+2,2),v)
    par(fr)
    d.text((20,y),'Los fotogramas x8: suelo 1 y 2, espalda, roto 1 a 4 y marcador',font=f,fill=INK);y+=26
    x=20
    for n in('suelo_1','suelo_2','espalda_1','roto_1','roto_2','roto_3','roto_4','marcador_1'):
        c=Image.new('RGBA',(16,16),C('FBD9A8')+(255,));c.alpha_composite(s(n));pon(c.convert('RGB'),x,y,6);x+=16*6+8
    y+=16*6+16
    h.crop((0,0,AN,y)).save(AQUI/'hoja_paraguas.png')
    gif(escena)
def gif(escena):
    fr=[];x0=(PC+8)*N
    for t in range(32):
        k=t//2;dx=-k*5;dy=int(-60*(t/31)+ 40*(t/31)**2)
        im=escena([(s(f'roto_{k%4+1}'),x0+dx-8,(PF+1)*N-28+dy)]);fr.append(im.resize((im.width*2,im.height*2),0))
    fr[0].save(AQUI/'paraguas_roto.gif',save_all=True,append_images=fr[1:],duration=83,loop=0)
if __name__=='__main__':hoja()
