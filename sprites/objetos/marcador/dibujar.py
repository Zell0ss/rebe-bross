"""Marcador, ficha docs/arte/fichas/marcador.md, píxel a píxel. `python dibujar.py` escribe los PNG, pasa el control y la hoja."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun'),str(AQUI.parents[1]/'terreno')]
from PIL import Image,ImageDraw,ImageFont
from reducir import control,perfilar,C,INK
import numpy as np
import bloques as B
PERMITE='2B1408 CF5240 9C2F2A FFF4DC 85607F 553A5C B893A4'
COL=dict(a=C('CF5240'),b=C('9C2F2A'),w=C('FFF4DC'),m=C('85607F'),d=C('553A5C'),p=C('B893A4'))

def lienzo(mapa,x0,y0):
    im=np.zeros((12,12,4),'uint8')
    for y,f in enumerate(mapa.split()):
        for x,c in enumerate(f):
            if c!='.':im[y0+y,x0+x]=(*COL[c],255)
    return im
# silueta de 10x9 en los dos: el contorno de tinta la deja en 12x11
LLENO='.aaa..aaa. awwaaaaaaa awaaaaaaab aaaaaaaaab aaaaaaaabb .aaaaaabb. ..aaaabb.. ...aabb... ....bb....'
VACIO='.mmm..mmm. mdddmmdddm mdddddddm. mddddddddm mddddddddm .mddddddm. ..mddddm.. ...mddm... ....mm....'
HUECO='....pp.... ..p....p.. .p......p. .......... p........p p........p .......... .p......p. ..p....p.. ....pp....'      # 8 puntos de 2 px
def piezas():
    vacio=VACIO.split();vacio[2]='mddddddddm';vacio=' '.join(vacio)
    return dict(corazon=perfilar(lienzo(LLENO,1,1),'fuera'),corazon_vacio=perfilar(lienzo(vacio,1,1),'fuera'),
                cosa_vacia=Image.fromarray(lienzo(HUECO,1,1),'RGBA'))
def hacer():
    mal=[]
    for n,im in piezas().items():
        f=AQUI/f'marcador_{n}.png';im.save(f);mal+=control(f,(12,12),PERMITE)
    a=np.asarray(Image.open(AQUI/'marcador_corazon.png'))[...,3];b=np.asarray(Image.open(AQUI/'marcador_corazon_vacio.png'))[...,3]
    if (a!=b).any():mal.append('los dos corazones no tienen la misma silueta')
    return mal
def franja(corazones,cosas):
    """320x16: corazones a la izquierda, las cosas a la derecha, cada 18 px."""
    im=Image.new('RGB',(320,16),C('2E2038'));P=piezas()
    def pon(s,x,y):im.paste(s,(x,y),s)
    for i in range(3):pon(P['corazon' if i<corazones else 'corazon_vacio'],4+i*14,2)
    for i,n in enumerate(('futbol','baloncesto','consola')):
        x=320-3*18-2+i*18
        if i<cosas:pon(Image.open(AQUI.parent/'cosa'/f'cosa_{n}.png').convert('RGBA'),x,0)
        else:pon(P['cosa_vacia'],x+2,2)
    return im
def hoja():
    h=Image.new('RGB',(1340,1100),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None)
    d.text((20,10),'Lote 6, marcador, intento 2. A tamaño real (x2) salvo donde se dice. Tres, dos y un corazón; ninguna, una y tres cosas',font=f,fill=INK)
    fondo=B.tramo(216,235,6,21);fondo=fondo.crop((0,0,320,240))
    E=[(3,0),(2,1),(1,3),(3,3)]
    y=40
    for i,(c,k) in enumerate(E):
        v=fondo.copy();v.paste(franja(c,k),(0,0));pon(v.crop((0,0,320,90)),20+(i%2)*660,y+(i//2)*190)
    y+=2*190+10;d.text((20,y),'En grises',font=f,fill=INK);y+=24
    for i,(c,k) in enumerate(E):pon(B.gris(franja(c,k)),20+(i%2)*660,y+(i//2)*40)
    y+=90;d.text((20,y),'x8: corazón, vacío y hueco de cosa, sobre la franja',font=f,fill=INK);y+=24
    for i,im in enumerate(piezas().values()):
        t=Image.new('RGB',(16,16),C('2E2038'));t.paste(im,(2,2),im);pon(t,20+i*140,y,8)
    balon=Image.open(AQUI.parent/'cosa'/'cosa_futbol.png').convert('RGBA')
    t=Image.new('RGB',(40,20),C('2E2038'));t.paste(balon,(2,2),balon);v=piezas()['cosa_vacia'];t.paste(v,(24,4),v)
    d.text((460,y-24),'El hueco junto al balón corregido, x2 y x8',font=f,fill=INK);pon(t,460,y);pon(t,560,y,8)
    h.crop((0,0,1340,y+150)).save(AQUI/'hoja_marcador.png')
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
