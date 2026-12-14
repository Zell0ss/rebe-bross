"""Del render 8x al sprite, y el control automático. Necesita pillow y numpy (`uv run --with pillow --with numpy`)."""
from pathlib import Path
import numpy as np
from PIL import Image
RAIZ=Path(__file__).resolve().parents[2]
C=lambda h:tuple(int(h[i:i+2],16) for i in (0,2,4))
PAL=[C(c) for c in (RAIZ/'mundo/paleta.hex').read_text().split()]
INK=C('2B1408')

def reducir(png,contorno='dentro',colores=None):
    """Cada píxel toma el color que más se repite en su bloque de 8x8, ya llevado a la paleta: no salen mezclas.
    contorno: 'dentro' (piezas sólidas: el borde del lienzo y de la silueta pasa a tinta), 'fuera' (1 px alrededor) o None."""
    a=np.asarray(Image.open(png).convert('RGBA')).astype(int);P=np.array([C(c) for c in colores.split()] if colores else PAL)
    H,W=a.shape[0]//8,a.shape[1]//8;idx=((a[...,None,:3]-P)**2).sum(-1).argmin(-1);idx[a[...,3]<128]=-1
    o=np.zeros((H,W,4),'uint8')
    for y in range(H):
        for x in range(W):
            b=idx[y*8:y*8+8,x*8:x*8+8].ravel();v=b[b>=0]
            if v.size>=32:o[y,x]=(*P[np.bincount(v).argmax()],255)
    return perfilar(o,contorno)

def perfilar(o,contorno):
    op=o[...,3]>0;H,W=op.shape
    vec=((1,0),(-1,0),(0,1),(0,-1));dentro=lambda y,x:0<=y<H and 0<=x<W
    s=o.copy()
    for y in range(H):
        for x in range(W):
            if contorno=='dentro' and op[y,x] and any(not dentro(y+b,x+a) or not op[y+b,x+a] for a,b in vec):s[y,x]=(*INK,255)
            if contorno=='fuera' and not op[y,x] and any(dentro(y+b,x+a) and op[y+b,x+a] and tuple(o[y+b,x+a,:3])!=INK for a,b in vec):s[y,x]=(*INK,255)
    return Image.fromarray(s,'RGBA')

def control(png,medida,permitidos=None):
    """Lista de fallos: que exista, su tamaño, transparencias a medias y colores de fuera."""
    png=Path(png)
    if not png.exists():return [f'{png.name}: no está']
    s=Image.open(png).convert('RGBA');mal=[]
    if s.size!=medida:mal.append(f'{png.name}: mide {s.size}, pide {medida}')
    px={q for _,q in s.getcolors(1<<20)}
    if {q[3] for q in px}-{0,255}:mal.append(f'{png.name}: transparencias a medias')
    vale={C(c) for c in permitidos.split()} if permitidos else set(PAL)
    fuera={'%02X%02X%02X'%q[:3] for q in px if q[3] and q[:3] not in vale}
    if fuera:mal.append(f'{png.name}: colores de fuera {sorted(fuera)}')
    return mal
