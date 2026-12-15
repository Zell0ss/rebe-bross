"""El hojaldre, dibujado pixel a pixel (técnica «código»): una milhoja suelta. `uv run --with pillow --with numpy python dibujar.py`
Hace quieto, cruje_1..3, cae_1..4 (16x32) y vuelve_1..2, y pasa el control. Ficha: docs/arte/fichas/hojaldre.md."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun')]
from PIL import Image
from reducir import C,INK,perfilar,control
import numpy as np
K=dict(a=C('E8A33D'),d=C('FFD27A'),l=C('C97A28'),g=C('8A4513'),w=C('FFF4DC'))
CAPAS=[(5,6,'d'),(8,9,'a'),(11,12,'d'),(14,14,'a')]      # filas de cada lámina; entre ellas, una línea oscura (4, 7, 10, 13)
LO=[0,1,0,1];HI=[15,15,14,15]                               # cada lámina asoma un poco distinto: el lado sale dentado
def pon(im,x,y,k):
    if 0<=x<im.width and 0<=y<im.height:im.putpixel((x,y),K[k]+(255,))
def trozo(grietas=0,desp=(0,0,0,0),an=16,al=16):
    """El trozo entero en 16x16. grietas 0 a 3: cuántas se abren entre las láminas. desp: cuánto se corre cada lámina (px)."""
    im=Image.new('RGBA',(16,16),(0,0,0,0))
    for y in range(16):
        for x in range(16):
            r=(2 if y in(0,15) else 1 if y in(1,14) else 0)
            if x<r or x>15-r:continue
            if y<=3:
                k='l'
                if y==1 and x%3!=2:k='d'                           # el brillo de la costra
                if y in(1,2) and x in(3,7,12):k='w'               # el azúcar
                if y==3 and (x+1)%4==0:k='d'
            else:
                b=min((y-4)//3,3);fila=(y-4)%3
                if y==4:k='l'
                elif y>=14:k='a'
                elif fila==0:k='l'
                else:k=dict((c[2],c[2]) for c in CAPAS).get(CAPAS[b][2]) if CAPAS[b][0]<=y<=CAPAS[b][1] else 'l'
                s=desp[b] if b<4 else 0
                lo,hi=LO[b]+s,HI[b]+s
                if not(lo<=x<=hi) and y>4:continue
                if y in(7,10,13) and grietas:                      # la línea oscura se abre en grieta
                    tramo=[(6,11),(2,9),(0,15)][min(grietas,3)-1]
                    if tramo[0]<=x<=tramo[1] and (x+y)%(4-min(grietas,2))!=0:k='g'
            if grietas and y in(5,6,8,9,11,12) and ((x==5 and y in(5,6) and grietas>=1) or (x==10 and y in(8,9) and grietas>=2) or (x==3 and y in(11,12) and grietas>=2) or (x==8 and y in(5,6,8,9) and grietas>=3)):k='g'
            pon(im,x,y,k)
    return im
def con_borde(im):return perfilar(np.asarray(im).copy(),'dentro')
def pieza(an,al):
    """Un trozo más pequeño, centrado en 16x16: el hojaldre que se hincha al volver."""
    base=con_borde(trozo()).crop((0,0,16,16)).resize((an,al),Image.NEAREST)
    r=Image.new('RGBA',(16,16),(0,0,0,0));r.paste(base,((16-an)//2,(16-al)//2),base);return con_borde(r) if False else r
def cae(f):
    """16x32: el trozo está arriba y se rompe en láminas que caen; al acabar no queda nada. f=0..3"""
    im=Image.new('RGBA',(16,32),(0,0,0,0));src=con_borde(trozo(3,(0,0,0,0)))
    # cada lámina (filas, color) se corta en dos trozos que se separan y caen a ritmos distintos
    tiras=[(0,5),(5,8),(8,11),(11,14),(14,16)]
    caida=[(2,3,5,1),(3,4,3,2),(3,5,2,2),(4,6,1,3),(5,7,0,3)]       # (px por fotograma, px extra, vel. x, giro) simple
    for i,(y0,y1) in enumerate(tiras):
        v,e,vx,_=caida[i];dy=int(v*f*(f+1)/2*0.7+e*f)
        for mitad,(x0,x1) in enumerate(((0,8),(8,16))):
            sg=-1 if mitad==0 else 1;dx=sg*(f*vx//2+(f>0))
            ddy=dy+(f*1 if mitad else 0)
            if f==3 and i%2==0:continue                              # al final solo quedan migas
            if f==3 and mitad==1:continue
            for y in range(y0,y1):
                for x in range(x0,x1):
                    p=src.getpixel((x,y))
                    if p[3]:
                        X=x+dx;Y=y+ddy
                        if 0<=X<16 and 0<=Y<32:im.putpixel((X,Y),p)
    if f==3:                                                         # solo quedan unas migas, abajo del todo
        im=Image.new('RGBA',(16,32),(0,0,0,0))
        for x,y,k in((2,29,'d'),(3,29,'d'),(2,30,'a'),(3,30,'a'),(7,30,'a'),(8,30,'a'),(7,31,'l'),(12,29,'d'),(12,30,'a'),(13,30,'a')):pon(im,x,y,k)
        im=perfilar(np.asarray(im).copy(),'fuera').crop((0,0,16,32))
    return im
def todos():
    d={'quieto_1':con_borde(trozo())}
    for i,(g,s) in enumerate(((1,(0,0,0,0)),(2,(1,-1,1,-1)),(3,(-1,1,-1,1))),1):d[f'cruje_{i}']=con_borde(trozo(g,s))
    for f in range(4):d[f'cae_{f+1}']=cae(f)
    d['vuelve_1']=pieza(10,10);d['vuelve_2']=pieza(14,14)
    return d
def hacer():
    mal=[]
    for n,im in todos().items():
        f=AQUI/f'hojaldre_{n}.png';im.save(f);mal+=control(f,im.size,None)
    return mal
if __name__=='__main__':print('\n'.join(hacer()) or 'control: todo bien')
