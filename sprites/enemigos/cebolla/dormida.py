"""La cebolla dormida: reduce el render, le pinta la cara y el mantel por código, pasa el control y monta la hoja.
`blender -b --python modelo_dormida.py` y después `uv run --with pillow --with numpy python dormida.py`. Ficha: docs/arte/fichas/mantel.md."""
from pathlib import Path
import sys,math
AQUI=Path(__file__).resolve().parent;SP=AQUI.parents[1];sys.path[:0]=[str(SP/'terreno'),str(SP/'comun')]
import bloques as B
from PIL import Image,ImageDraw,ImageFont
from reducir import reducir,control,perfilar,C,INK
import numpy as np
PERMITE='2B1408 FFF4DC B893A4 85607F 8C9A3E BFC668 5C6B2A 3C8582 23585C'
def c(h):return C(h)+(255,)
def pix(im,x,y,mapa,col):
    for j,f in enumerate(mapa.split()):
        for i,q in enumerate(f):
            if q!='.':im.putpixel((x+i,y+j),c(col))
def fotograma(sube):
    im=reducir(AQUI/'renders/cebolla_dormida.png','fuera',PERMITE).copy()
    fx,fy=30,48
    for x in(fx-9,fx+3):
        pix(im,x,fy,'K....K .KKKK.','2B1408')                                  # ojos cerrados, contentos
        pix(im,x,fy+4,'oooooo .oooo.','85607F')                                # ojeras
    pix(im,fx-2,fy+6,'K...K .KKK.','2B1408')                                   # la sonrisa
    m=Image.new('RGBA',im.size,(0,0,0,0));p=m.load()
    for x in range(2,62):
        t=(x-31)/29;top=round(58-sube+9*t*t-1.2*math.sin(x*.55))
        for y in range(top,72):
            cuadro=((x//4)+((y+sube)//4))%2
            pliegue=abs(x-15)<1 or abs(x-31)<1 or abs(x-47)<1
            p[x,y]=c('23585C' if (cuadro and (pliegue or y>68)) else '3C8582' if cuadro else 'FFF4DC')
    borde=perfilar(np.asarray(m).copy(),'dentro');a=np.asarray(borde).copy();o=np.asarray(m)
    a[-1]=o[-1]                                                                # abajo, contra el suelo, sin línea
    im.alpha_composite(Image.fromarray(a,'RGBA'));return im
def hacer():
    mal=[]
    for i in(1,2):
        f=AQUI/f'cebolla_dormida_dormir_{i}.png';fotograma(i-1).save(f);mal+=control(f,(64,72),PERMITE)
    return mal
def hoja():
    T=B.T;N=16
    MAPA=(T.RAIZ/'niveles/N3.txt').read_text(encoding='utf8').split('mapa:\n')[1].splitlines()
    def sala(sp):
        im=Image.open(SP/'fondo/mazmorra/mazmorra_interior.png').convert('RGBA');f0=4;c0=81
        filas=[''.join(k if k in '#%~' else '.' for k in r[c0-1:c0+19]) for r in MAPA[f0:f0+15]]
        t=T.montar(filas,0,cielo=B.F.HUECO,ox=c0-1).convert('RGBA')
        t.putdata([(0,0,0,0) if q[:3]==C(B.F.HUECO) else q for q in t.get_flattened_data()]);im.alpha_composite(t)
        im.alpha_composite(sp,(268-32,12*N-sp.height+1))
        for n,x in(('rebe',96),('josem',52)):
            h=T.heroe(n,'quieto_1');im.alpha_composite(h,(x-h.width//2,12*N-h.height+1))
        return im.convert('RGB')
    h=Image.new('RGB',(1340,1600),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y));return y+b.height
    d.text((20,10),'Cebolla dormida, intento 1. A tamaño real (x2) salvo donde se dice. Color a la izquierda, grises a la derecha',font=f,fill=INK)
    y=40
    S=lambda n:Image.open(AQUI/n).convert('RGBA')
    for t,n in(('La cebolla rendida (cebolla_rinde)','cebolla_rinde_hablar_1.png'),('La dormida, en el mismo sitio','cebolla_dormida_dormir_1.png')):
        d.text((20,y),t,font=f,fill=INK);y+=24;im=sala(S(n));y2=pon(im,20,y);pon(B.gris(im),676,y);y=y2+16
    d.text((20,y),'Los dos fotogramas x6: el mantel sube 1 px',font=f,fill=INK);y+=24
    for i in(1,2):
        b=Image.new('RGBA',(64,72),c('85607F'));b.alpha_composite(S(f'cebolla_dormida_dormir_{i}.png'));pon(b.convert('RGB'),20+(i-1)*400,y,6)
    y+=72*6+16
    h.crop((0,0,1340,y)).save(AQUI/'hoja_dormida.png')
    fr=[sala(S(f'cebolla_dormida_dormir_{i}.png')).resize((640,480),0) for i in(1,2)]
    fr[0].save(AQUI/'cebolla_dormida.gif',save_all=True,append_images=fr[1:],duration=500,loop=0)
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
