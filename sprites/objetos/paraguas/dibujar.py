"""El paraguas, dibujado pixel a pixel (técnica «código»): una sombrilla de cóctel. `uv run --with pillow --with numpy python dibujar.py`
Hace suelo_1/2, espalda_1, roto_1..4 y marcador_1 y pasa el control. Ficha: docs/arte/fichas/paraguas.md."""
from pathlib import Path
import math,sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun')]
from PIL import Image
from reducir import C,INK,perfilar,control
import numpy as np
V=dict(a=C('3C8582'),s=C('23585C'),l=C('7DB8A8'),c=C('FFF4DC'),d=C('F3DDB3'),p=C('DDB98A'),q=C('B98A5E'),r=C('CF5240'))
def pon(im,x,y,k):
    if 0<=x<im.width and 0<=y<im.height:im.putpixel((x,y),V[k]+(255,))
def palillo(im,x0,y0,x1,y1):
    """El palillo, de un punto a otro: claro, con sombra al lado."""
    n=max(abs(x1-x0),abs(y1-y0),1)
    for i in range(n+1):
        x=round(x0+(x1-x0)*i/n);y=round(y0+(y1-y0)*i/n);pon(im,x,y,'p')
def cupula(im,cx,cy,w,h,brillo=False,gajos=6,invertida=False):
    """Una cúpula de `w` de ancho y `h` de alto cuyo borde de abajo (arriba, si `invertida`) está en la fila cy.
    Gajos alternos verde azulado y crema, luz arriba a la izquierda, sombra abajo a la derecha y el borde del papel, festoneado."""
    x0=cx-w/2
    for yy in range(h+1):
        y=cy-(h-yy)                                                          # yy=h es el borde festoneado
        f=(h-yy)/h;hw=w/2*math.sqrt(max(0,1-f*f)) if yy<h else w/2
        for x in range(math.floor(cx-hw),math.ceil(cx+hw)):
            u=(x+.5-x0)/w
            if yy==h and abs(((u*gajos)%1)-.5)>.32:continue               # el borde festoneado: sube y baja en cada gajo
            g=int(u*gajos);teal=g%2==0
            s=(x+.5-cx)/(w/2)*.55+(yy/h)*.55
            tono=(0 if s<.02 else 2 if s>.78 else 1)
            k=('l','a','s')[tono] if teal else ('c','c','d')[tono]
            if brillo and teal and g==2 and yy in(1,2):k='c'
            ya=2*cy-y if invertida else y
            pon(im,x,ya,k)
def con_borde(im,dentro=False):
    """Contorno de 1 px por fuera; en el borde inferior del lienzo no se pinta (el palillo toca el suelo)."""
    g=Image.new('RGBA',(im.width,im.height+1),(0,0,0,0));g.paste(im,(0,0))
    return perfilar(np.asarray(g).copy(),'fuera').crop((0,0,im.width,im.height))
def bolita(im,x,y):
    for dx,dy in((0,0),(1,0),(0,1),(1,1)):pon(im,x+dx,y+dy,'r')
def suelo(f):
    """16x16: abierta y clavada, inclinada a la derecha. El palillo acaba en la fila de abajo."""
    im=Image.new('RGBA',(16,16),(0,0,0,0));palillo(im,6,15,8,9)
    cupula(im,8.5,9,13,6,brillo=bool(f));bolita(im,8,1)
    if f:                                                                      # el brillo: una chispa que parpadea
        for x,y in((13,1),(13,3),(12,2),(14,2)):pon(im,x,y,'c')
    return con_borde(im)
def espalda():
    """16x16: pequeña, inclinada hacia atrás (a la izquierda), con la punta del palillo en el centro de la fila de abajo."""
    im=Image.new('RGBA',(16,16),(0,0,0,0));palillo(im,8,15,6,8)
    cupula(im,6,8,9,4);bolita(im,5,2)
    return con_borde(im)
def roto(i):
    """Vuelta del revés, con los gajos hacia arriba (un cuenco) y el palillo debajo; gira a saltos de 90 grados."""
    im=Image.new('RGBA',(16,16),(0,0,0,0));palillo(im,8,8,8,14)
    cupula(im,8,8,12,5,invertida=True)
    for k in(0,1):pon(im,7+k,14,'r');pon(im,7+k,15,'r')                       # la bolita, ahora abajo, con el palillo
    b=im.getbbox();im=im.crop(b);c=Image.new('RGBA',(16,16),(0,0,0,0));c.paste(im,((16-im.width)//2,(16-im.height)//2));im=c.rotate(-90*i,resample=Image.NEAREST)   # centrado, para que gire sin salirse y el contorno quepa
    return con_borde(im)
def marcador():
    """12x12 para la franja: de frente y derecha, que se lea sin color."""
    im=Image.new('RGBA',(12,12),(0,0,0,0));palillo(im,6,11,6,7)
    cupula(im,6,7,10,5);bolita(im,5,1)
    return con_borde(im)
def todos():
    d={f'suelo_{i+1}':suelo(i) for i in range(2)};d['espalda_1']=espalda()
    for i in range(4):d[f'roto_{i+1}']=roto(i)
    d['marcador_1']=marcador();return d
def hacer():
    mal=[]
    for n,im in todos().items():
        f=AQUI/f'paraguas_{n}.png';im.save(f);mal+=control(f,im.size if n!='marcador_1' else (12,12),None)
    return mal
if __name__=='__main__':print('\n'.join(hacer()) or 'control: todo bien')
