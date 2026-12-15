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
    """32x16, pero baja y larga: una ola de tierra de chocolate que corre hacia la izquierda. Cresta de 8 px a la izquierda,
    cola de 1 px a la derecha; las ondulaciones del lomo se desplazan de un fotograma a otro."""
    im=lienzo(32,16);p=im.load();clar,som,luz=H('94684A'),H('6E4630'),H('FFF4DC')
    for x in range(32):
        t=x/31
        base=11*(1-t)**1.1+1.5 if t>.1 else 12.5*(t/.1)**.5                       # el frente sube en seco y la cola se alarga
        alto=int(round(base+1.2*math.sin((x+f*3)*1.25)*(1-t)))
        alto=max(2,min(alto,12))
        for y in range(16-alto,16):
            r=(15-y)/alto
            p[x,y]=luz if (y==16-alto and t<.55 and (x+f)%2==0 and alto>3) else (som if (r<.3 or (x+f*2)%6==0 and r<.6) else clar)
    for x,y in((1,3+f),(3,1+f)):                                              # salpicaduras delante de la cresta
        p[x,y]=som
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

def capa(n=1):
    """48x24: una piel de cebolla arrancada: media luna fina y curva, sin bultos; por dentro (arriba, cóncavo) más clara que por fuera."""
    fuera,dentro,som={1:('E8A33D','FFD27A','C97A28'),2:('DDB98A','F3DDB3','B98A5E'),3:('FFF4DC','FFF4DC','B893A4')}[n]
    im=lienzo(48,24);p=im.load()
    for x in range(1,47):
        t=(x-1)/45;sag=12*(1-(2*t-1)**2)**.9                                 # el arco: la media luna
        g=6.5*math.sin(math.pi*t)**.7+1                                    # gruesa en medio, en punta en los extremos
        yc=19-sag;y0=int(round(yc-g/2));y1=int(round(yc+g/2))
        for y in range(max(y0,0),min(y1+1,24)):
            r=(y-y0)/max(y1-y0,1)
            p[x,y]=H(dentro) if (r<.45 and n!=3) else (H(som) if r>.8 or (n==3 and r>.5) else H(fuera))
    return borde(im)

def todos():
    return {'onda':[onda(i) for i in range(2)],'rama':[rama(i) for i in range(2)],'aro':[aro(i) for i in range(4)],'capa':[capa(1)],'capa2':[capa(2)],'capa3':[capa(3)]}
def hacer():
    from reducir import control
    mal=[];med=dict(onda=(32,16),rama=(16,56),aro=(16,16),capa=(48,24),capa2=(48,24),capa3=(48,24))
    for n,fr in todos().items():
        for i,im in enumerate(fr,1):
            f=AQUI/(f'{n}_{i}.png' if len(fr)>1 else f'{n}.png');im.save(f);mal+=control(f,med[n],None)
    return mal
if __name__=='__main__':print('\n'.join(hacer()) or 'control: todo bien')
