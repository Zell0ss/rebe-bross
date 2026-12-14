"""Fondo del nivel 1: cielo, montañas de postre, colinas y el Pirulí. `python dibujar.py` escribe los PNG.
Ficha: docs/arte/fichas/fondo.md. Necesita Pillow."""
from pathlib import Path
import math,sys
from PIL import Image
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parent/'personajes'))
from figura import C
CI1,CI2,CI3,LUZ=map(C,('E88A5A','F6B680','FBD9A8','F3DDB3'))     # franjas del cielo; luz de sol y nubes
L1,L2=C('85607F'),C('B893A4')                                     # lejos y Pirulí
V1,V2=C('5C6B2A'),C('8C9A3E')                                     # cerca
AN,AL=320,240
FRANJAS=(52,114)                                                  # filas donde cambia el color del cielo

class Forma:
    """Una mancha de un tono con su luz. Si la capa se repite, lo que sale por un lado entra por el otro."""
    def __init__(s,im,tono,luz):s.im,s.q,s.tono,s.luz=im,im.load(),tono,luz
    def pon(s,m,claro=lambda x,y:False,borde=2,pie=999):
        """pie: fila donde se funde con la sierra; de ahí abajo, ni filo ni dibujo."""
        an,al=s.im.size
        for x,y in m:
            if not 0<=y<al:continue
            b=borde and ((x-borde,y) not in m or (x-1,y-borde) not in m) and (x+borde*2,y) in m    # filo de luz, arriba y a la izquierda
            s.q[x%an,y]=(*(s.luz if y<pie and (b or claro(x,y)) else s.tono),255)
fila=lambda cx,y,w:{(round(cx-w/2)+i,y) for i in range(round(w))}

# ---------- cielo ----------
def disco(im,cx,cy,r,col):
    q=im.load()
    for x in range(cx-r,cx+r+1):
        for y in range(cy-r,cy+r+1):
            if (x-cx)**2+(y-cy)**2<=(r+.3)**2 and 0<=x<im.width and 0<=y<im.height:q[x,y]=(*col,255)
def nube(im,x,y,bolas):
    """Algodón: bolas sobre una base plana. La panza, en el tono de abajo."""
    t=Image.new('RGBA',im.size)
    for dx,r in bolas:disco(t,x+dx,y-r//2,r,CI3)
    for dx,r in bolas:disco(t,x+dx-1,y-r//2-2,r-2,LUZ)
    t.paste((0,0,0,0),(0,y+1,im.width,im.height));im.paste(t,(0,0),t)
def cielo():
    im=Image.new('RGBA',(AN,AL),(*CI3,255));im.paste((*CI1,255),(0,0,AN,FRANJAS[0]));im.paste((*CI2,255),(0,FRANJAS[0],AN,FRANJAS[1]))
    disco(im,66,88,17,CI3);disco(im,66,88,13,LUZ)
    nube(im,128,44,((0,5),(9,9),(21,11),(33,8),(42,4)))
    nube(im,262,70,((0,4),(8,7),(18,8),(28,5)))
    nube(im,18,30,((0,4),(8,7),(17,5)))
    return im

# ---------- lejos ----------
def flan(f,cx,base,h,arriba,abajo,gotas=5):
    top=base-h;m=set()
    for i in range(h+60):
        t=min(1,i/h);w=arriba+(abajo-arriba)*t
        if i<4:w-=(10,5,2,1)[i]
        m|=fila(cx,top+i,w)
    salsa=lambda x,y:y-top<h*.2+h*.13*(1+math.sin((x-cx)/arriba*2*math.pi*gotas/2))*(.6+.4*math.cos((x-cx)*.21))   # el caramelo que chorrea
    f.pon(m,salsa,pie=base)
def merengue(f,cx,base,pisos,paso):
    """Pisos redondos que se estrechan y acaban en un rizo hacia la derecha."""
    n=len(pisos);tops=[base-paso*(i+1) for i in range(n)]
    yt=tops[-1];r=pisos[-1]
    rizo=set()
    for i in range(round(r*.55)):rizo|=fila(cx+max(0,3-i)*1.0,yt-round(r*.55)+i+3,1+i*1.5)
    f.pon(rizo)
    for i in range(n-1,-1,-1):
        w,t=pisos[i],tops[i];m=set()
        for j in range(paso+(90 if i==0 else 5)):
            k=min(1,(j+1)/(paso*.8));m|=fila(cx,t+j,w*(.72+.28*math.sqrt(1-(1-k)**2)))
        f.pon(m,lambda x,y,t=t,w=w:(x-cx+w*.28)**2/(w*.13)**2+(y-t-paso*.5)**2/(paso*.22)**2<1,pie=base)
def cucurucho(f,cx,base,h,w):
    m=set();top=base-h
    for i in range(h+60):m|=fila(cx,top+i,max(2,w*min(i,h+20)/h))
    f.pon(m,lambda x,y:((x-cx)+(y-top)*.5)%11<1 or ((x-cx)-(y-top)*.5)%11<1,pie=base)      # barquillo
def lejos():
    im=Image.new('RGBA',(640,120));f=Forma(im,L1,L2)
    sierra=set()
    for x in range(640):
        a=2*math.pi*x/640;y=round(35+4*math.sin(2*a+1)+3*math.sin(5*a)+1.5*math.sin(11*a+2))
        sierra|={(x,j) for j in range(y,120)}
    f.pon(sierra,borde=0)
    flan(f,62,62,48,70,104)
    cucurucho(f,158,60,56,50)
    merengue(f,322,64,(104,78,48),13)
    flan(f,412,62,34,50,78,4)
    cucurucho(f,496,60,44,42);cucurucho(f,528,62,32,34)
    merengue(f,598,62,(72,50,30),13)
    return im
PIRULI=[1]*13+[3]*8+[3]*7+[5]*7+[9,5,5,9,7,7,11,7,7,11,9,9]+[15,17]+[19]*5+[17,15,11,7]+[5]*46+[7]*6
def piruli():
    """Torrespaña: antena a tramos, pisos apilados, copa con su anillo y fuste. Medidas tomadas de fotos."""
    im=Image.new('RGBA',(21,len(PIRULI)));q=im.load()
    for y,w in enumerate(PIRULI):
        for i in range(w):
            x=10-w//2+i;luz=(i<w*.3 and w>=5) or (w in(15,17) and y<50)
            q[x,y]=(*(L2 if luz else L1),255)
    a=PIRULI.index(19)
    for x in range(1,20):q[x,a+2]=(*(L2 if x%3 else L1),255)                  # ventanas
    for x in range(1,6):q[x,a+1]=q[x,a+3]=(*L1,255)
    return im

# ---------- cerca ----------
def piruleta(f,x,y,alto,r):
    """Árbol de piruleta: palo y bola con su espiral."""
    f.pon({(x+i,j) for i in(0,1) for j in range(y-alto,y+4)},borde=0)
    cy=y-alto-r+2;m={(x+i,cy+j) for i in range(-r,r+1) for j in range(-r,r+1) if i*i+j*j<=(r+.3)**2}
    def espiral(px,py):
        d=math.hypot(px-x,py-cy);a=math.atan2(py-cy,px-x)
        return (d/r*2.1-a/(2*math.pi))%1>.45
    f.pon(m,espiral,borde=0)
def cerca():
    im=Image.new('RGBA',(640,110));f=Forma(im,V1,V2)
    def perfil(x,fase,amp,medio):
        a=2*math.pi*x/640;return medio+amp*math.sin(3*a+fase)+amp*.45*math.sin(5*a+fase*2)
    atras=lambda x:perfil(x,.4,5,34);delante=lambda x:perfil(x,3.1,6,48)
    for x,alto,r in((70,12,7),(92,8,5),(300,13,8),(452,9,6),(566,12,7)):piruleta(f,x,round(atras(x)),alto,r)
    for g in(atras,delante):
        m={(x,y) for x in range(-8,648) for y in range(round(g(x)),110)}
        for x,y in m:
            if 0<=x<640:
                sube=g(x-6)-g(x+6);gr=min(6,max(0,round(sube*2)))        # la luz cae en las laderas que miran a la izquierda
                im.putpixel((x,y),(*(V2 if y-round(g(x))<gr else V1),255))
    return im
def piezas():return dict(cielo=cielo(),lejos=lejos(),piruli=piruli(),cerca=cerca())
if __name__=='__main__':
    for n,s in piezas().items():s.save(AQUI/f'fondo_{n}.png')
