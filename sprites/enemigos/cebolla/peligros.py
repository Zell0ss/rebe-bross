"""Los cuatro peligros de la cebolla, dibujados por código: onda, rama, aro y capa. Ficha: docs/arte/fichas/cebolla.md."""
from pathlib import Path
import math,sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI),str(AQUI.parents[1]/'comun')]
from PIL import Image,ImageDraw
from reducir import C,perfilar
H=lambda h:C(h)+(255,)
def lienzo(an,al):return Image.new('RGBA',(an,al),(0,0,0,0))
def borde(im):return perfilar(__import__('numpy').asarray(im).copy(),'dentro')

def onda(f):
    """32x16: una ola de polvo crema que corre hacia la izquierda; cresta alta a la izquierda, cola baja a la derecha."""
    im=lienzo(32,16);p=im.load();clar,som,luz=H('F3DDB3'),H('DDB98A'),H('FFF4DC')
    for x in range(32):
        t=x/31;alto=(14*math.sin(math.pi*min(1,(t*1.15)))**.7)*(1-.25*t)+(1 if (x+f*2)%4<2 and 3<x<26 else 0)
        alto=int(round(max(2,alto)))
        for y in range(16-alto,16):
            r=(16-y)/alto
            p[x,y]=luz if (r>.75 and (x+y+f)%3==0) else (som if (r<.38 or (x+f)%7==0 and r<.6) else clar)
    for x,y in((4+f,5),(9-f,3),(14,6+f),(19+f,4)):                       # terrones que saltan
        if 0<=y<16:p[x,y]=som;p[x+1,y]=som;p[x,y+1]=som
    return borde(im)

def rama(f):
    """16x56: una cebolleta gigante de pie: raíces, bulbo blanco, tallo verde y puntas deshilachadas."""
    im=lienzo(16,56);d=ImageDraw.Draw(im);v,vl,vs,bl,bs=H('8C9A3E'),H('BFC668'),H('5C6B2A'),H('FFF4DC'),H('B893A4')
    s=1 if f else -1
    d.rectangle((5,52,10,55),fill=bl)                                       # bulbo
    d.rectangle((4,44,11,51),fill=bl);d.rectangle((9,44,11,55),fill=bs)
    for x in(3,5,7,9,11):d.point((x,55),fill=bs)
    d.rectangle((5,24,10,43),fill=v);d.rectangle((5,24,6,43),fill=vl);d.rectangle((9,24,10,43),fill=vs)   # tallo
    d.polygon([(5,24),(10,24),(10+s*2,12),(8+s*2,4),(5+s*2,12)],fill=v)
    d.polygon([(6,24),(7,24),(6+s*2,10),(5+s*2,12)],fill=vl)
    d.polygon([(8+s*2,4),(6+s*2,0),(10+s*2,1),(11+s*2,5)],fill=v)           # punta
    d.polygon([(10,30),(15,25),(14,32),(10,34)],fill=v);d.polygon([(5,36),(0,32),(1,39),(5,40)],fill=vl)  # hojas sueltas
    d.line([(10,43),(10,44)],fill=vs)
    return borde(im)

def aro(f):
    """16x16: un aro rebozado que gira: de cara, oblicuo, de canto, oblicuo."""
    im=lienzo(16,16);d=ImageDraw.Draw(im);o,d1,s=H('E8A33D'),H('FFD27A'),H('C97A28')
    rx=(7.5,5.2,2.0,5.2)[f];hx=(3.8,2.4,0,2.4)[f]
    for y in range(16):
        for x in range(16):
            u=(x-7.5)/max(rx,.5);w=(y-7.5)/7.5;r=u*u+w*w
            if r<=1.0:
                hu=(x-7.5)/max(hx,.4) if hx else 9
                if hx and hu*hu+(w/.5)**2<1.0:continue
                im.putpixel((x,y),d1 if (x+y)%3==0 and y<8 else (s if y>10 or (f==2 and x%2) else o))
    return borde(im)

def capa(f=0):
    """48x24: una piel de cebolla arrancada, una tira ondulada de punta a punta, con vetas a lo largo y las puntas rotas."""
    im=lienzo(48,24);p=im.load();o,d1,s,v=H('E8A33D'),H('FFD27A'),H('C97A28'),H('8A4513')
    for x in range(1,47):
        t=(x-1)/45;c=12+6*math.sin(t*math.pi*2.2+.6);g=4.5+2.5*math.sin(math.pi*t)
        if x<5 or x>42:g-=(1 if x%2 else 3)                                 # las puntas, a dientes
        y0=int(round(c-g));y1=int(round(c+g))
        for y in range(max(y0,0),min(y1,24)):
            r=(y-y0)/max(y1-y0,1);p[x,y]=d1 if r<.18 else (s if r>.78 else (v if abs(r-.5)<.09 and 4<x<43 and x%4!=1 else o))
    return borde(im)

def todos():
    return {'onda':[onda(i) for i in range(2)],'rama':[rama(i) for i in range(2)],'aro':[aro(i) for i in range(4)],'capa':[capa()]}
def hacer():
    from reducir import control
    mal=[];med=dict(onda=(32,16),rama=(16,56),aro=(16,16),capa=(48,24))
    for n,fr in todos().items():
        for i,im in enumerate(fr,1):
            f=AQUI/(f'{n}_{i}.png' if len(fr)>1 else f'{n}.png');im.save(f);mal+=control(f,med[n],None)
    return mal
if __name__=='__main__':print('\n'.join(hacer()) or 'control: todo bien')
