"""El donut: reduce los renders, pinta ojos y virutas por código, pasa el control y monta la hoja. Ficha: docs/arte/fichas/donut.md.
`blender -b --python modelo.py` y después `uv run --with pillow --with numpy python dibujar.py`."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun')]
from PIL import Image
from reducir import reducir,control,C,INK
PERMITE='2B1408 E8A33D C97A28 FFD27A EE8A6A CF5240 FFF4DC 7DB8A8 BFC668 DDB98A F3DDB3'
COL=dict(K=C('2B1408'),w=C('FFF4DC'),t=C('7DB8A8'),l=C('BFC668'))
def pix(im,x,y,mapa,sust=None):
    for j,fila in enumerate(mapa.split()):
        for i,c in enumerate(fila):
            if c!='.' and 0<=x+i<im.width and 0<=y+j<im.height:im.putpixel((x+i,y+j),COL[c]+(255,))
def contorno_agujero(im):
    """Una línea de tinta de 1 px alrededor del agujero (su claro y su sombra); lo de dentro no cambia."""
    p=im.load();W,H=im.size;claro=C('F3DDB3');som=C('DDB98A')
    ag={(x,y) for y in range(H) for x in range(W) if p[x,y][:3]==claro}
    ag|={(x+a,y+b) for x,y in list(ag) for a,b in((1,0),(-1,0),(0,1),(0,-1),(1,1),(-1,1),(1,-1),(-1,-1)) if 0<=x+a<W and 0<=y+b<H and p[x+a,y+b][:3]==som}
    for x,y in {(x+a,y+b) for x,y in ag for a,b in((1,0),(-1,0),(0,1),(0,-1)) if 0<=x+a<W and 0<=y+b<H}-ag:
        if p[x,y][3]:p[x,y]=C('2B1408')+(255,)
    return im
def piel(f):return contorno_agujero(reducir(AQUI/'renders'/f,'fuera',PERMITE).copy())
VIRUTAS=((5,9,'tt'),(17,8,'ww'),(11,5,'ll'),(15,6,'tt'),(7,5,'ww'),(18,11,'ll'))
def volar(i):
    im=piel(f'volar_{i}.png');dy=(0,-1,0,1)[i-1]
    for x,y,m in VIRUTAS:pix(im,x,y+dy,m)
    for x in(8,14):pix(im,x,8+dy,'wK KK')                                   # ojos alegres, con su brillo
    return im
def pisado():
    im=piel('pisado_1.png')
    for x in(7,15):pix(im,x,14,'KK')                                            # ojos cerrados de golpe
    for x,y,m in((5,13,'tt'),(18,14,'ll'),(11,12,'ww')):pix(im,x,y,m)
    return im
def hacer():
    mal=[]
    for i in range(1,5):
        im=volar(i);f=AQUI/f'donut_volar_{i}.png';im.save(f);mal+=control(f,(24,24),PERMITE)
    im=pisado();f=AQUI/'donut_pisado_1.png';im.save(f);mal+=control(f,(24,24),PERMITE)
    return mal
if __name__=='__main__':print('\n'.join(hacer()) or 'control: todo bien')
