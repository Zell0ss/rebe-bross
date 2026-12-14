"""Tarta y galleta: reduce los renders, pasa el control y monta la hoja del lote 1.
`blender -b --python tarta/modelo.py` y `.../galleta/modelo.py`, y después `python bloques.py`."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI),str(AQUI.parent/'comun'),str(AQUI.parent/'fondo'),str(AQUI.parent/'personajes')]
from PIL import Image,ImageDraw,ImageFont
import importlib.util
from reducir import reducir,control,C,INK
def carga(nombre,ruta):
    s=importlib.util.spec_from_file_location(nombre,ruta);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
T=carga('terreno_hoja',AQUI/'hoja.py');F=carga('fondo_hoja',AQUI.parent/'fondo/hoja.py')
N=16
MEDIDAS=dict(tarta=dict(grande=(64,32),pequena=(32,16)),galleta=dict(grande=(48,48),pequena=(32,32)))
PERMITE=dict(tarta='2B1408 FFF4DC F3DDB3 DDB98A B98A5E CF5240 9C2F2A EE8A6A 5E1B1B B893A4',galleta='2B1408 C97A28 8A4513 E8A33D FFF4DC F3DDB3')
def hacer():
    mal=[]
    for n,v in MEDIDAS.items():
        for a,m in v.items():
            f=AQUI/n/f'{n}_{a}.png';reducir(AQUI/n/'renders'/f'{a}.png','dentro',PERMITE[n]).save(f);mal+=control(f,m,PERMITE[n])
            s=Image.open(f);px=s.load();an,al=m
            if any(px[x,0][3]==0 or px[x,0][:3]!=INK for x in range(an)):mal.append(f'{f.name}: el borde de arriba no es plano')
            esquinas=[px[x,y][3] for x in(1,an-2) for y in(1,al-2)]
            if not all(esquinas):mal.append(f'{f.name}: esquinas vacías')
    return mal
S={}
def s(n,a):return Image.open(AQUI/n/f'{n}_{a}.png').convert('RGBA')
def piezas(letra):
    """Rectángulos de una letra en el mapa: (columna desde 1, fila, ancho, alto) en tiles."""
    visto=set();R=[]
    for y,f in enumerate(T.MAPA):
        for x,c in enumerate(f):
            if c!=letra or(x,y) in visto:continue
            an=1
            while x+an<len(f) and f[x+an]==letra:an+=1
            al=1
            while y+al<len(T.MAPA) and T.MAPA[y+al][x]==letra:al+=1
            visto|={(i,j) for i in range(x,x+an) for j in range(y,y+al)};R.append((x+1,y,an,al))
    return R
def tramo(c0,c1,f0,f1,sobre=(),quita=()):
    """Trozo del nivel con el fondo, el terreno y encima `sobre`: (sprite, x, y) en px del mapa. quita: celdas sin pintar."""
    viejo=T.MAPA
    T.MAPA=[''.join('.' if (x+1,y) in quita else c for x,c in enumerate(f)) for y,f in enumerate(viejo)]
    cx,cy=(c0-1)*N,f0*N;an,al=(c1-c0+1)*N,(f1-f0)*N;lienzo=Image.new('RGB',(an,al))
    cam=min(90,cy)                                   # la altura de la cámara del juego, para que el fondo caiga donde caerá
    cam=max(cam,f1*N-240)
    for ox in range(0,an,320):
        lienzo.paste(F.escena(cx+ox,cam,terreno=True).crop((0,cy-cam,320,cy-cam+al)),(ox,0))
    T.MAPA=viejo
    for im,x,y in sobre:lienzo.paste(im,(x-cx,y-cy),im)
    return lienzo
def en(sp,col,fila,dx=0,dy=0):return (sp,(col-1)*N+dx,fila*N+dy)
def heroe(n,a,col,fila,dx=0):
    """Pies en el centro de la columna, sobre la fila de suelo `fila`."""
    h=T.heroe(n,a);return (h,(col-1)*N+8-h.width//2+dx,fila*N-h.height+1)
def gris(im):return im.convert('L').convert('RGB')
def hoja():
    tp,tg=sorted(piezas('T'),key=lambda r:r[2]);gp,gg=piezas('G')[0],piezas('G')[-1];print('tartas',piezas('T'),'galletas',piezas('G'))
    TA,TB=s('tarta','grande'),s('tarta','pequena');GA,GB=s('galleta','grande'),s('galleta','pequena')
    suelo6=next(y for y in range(tp[1],24) if T.MAPA[y][tp[0]-1] in '#%')
    r6=lambda extra,q=():tramo(226,262,7,19,[en(TB,tp[0],tp[1])]+extra,q)
    a=r6([en(TA,tg[0],tg[1]),heroe('josem','quieto_1',244,16),heroe('rebe','quieto_1',236,16)])
    b=r6([en(TA,tg[0],tg[1],dy=(16-tg[1]-tg[3])*N),heroe('rebe','quieto_1',tg[0]+1,16-tg[3]),heroe('josem','quieto_1',243,16)],
         {(x,y) for x in range(tg[0],tg[0]+tg[2]) for y in range(tg[1]+tg[3],16)})
    r7p=tramo(262,298,8,19,[en(GB,gp[0],gp[1]),en(GA,gg[0],gg[1]),heroe('josem','carga_1',gg[0]-2,17,6),heroe('rebe','quieto_1',272,16)])
    pared=next(x for x in range(gg[0]+gg[2],420) if T.MAPA[gg[1]][x-1] in '#%')
    r7g=tramo(298,334,8,19,[en(GA,pared-gg[2],gg[1]),heroe('rebe','quieto_1',pared-2,gg[1]),heroe('josem','quieto_1',pared-7,17)])
    juntos=T.montar(['............','............','.%%%........','.%%%........','.%%%........','############','############'],0,cielo='FBD9A8').convert('RGBA')
    juntos.paste(GA,(5*N,2*N),GA);juntos.paste(TB,(9*N,4*N),TB)
    juntos=juntos.convert('RGB')
    an=1244;h=Image.new('RGB',(an,3800),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None);return y+b.height
    d.text((20,10),'Lote 1, tarta y galleta, intento 1. A tamaño real (x2) salvo donde se dice',font=f,fill=INK)
    y=40
    for t,im in(('R6, columnas 226 a 262: las dos sobre su bizcocho',a),('R6: la grande ya caída, con Rebeca encima',b),
                ('R7: la pequeña en la boca del túnel y Josem empujando la grande',r7p),('R7: la grande contra la pared, con Rebeca encima',r7g),
                ('R6 y R7 en grises',None)):
        d.text((20,y),t,font=f,fill=INK);y+=24
        if im is None:
            y=pon(gris(a),20,y)+8;y=pon(gris(r7p),20,y)+14
        else:y=pon(im,20,y)+14
    d.text((20,y),'Bizcocho, galleta y suelo juntos, en color y en grises',font=f,fill=INK);y+=24
    pon(juntos,20,y);y=pon(gris(juntos),430,y)+14
    d.text((20,y),'Piezas x6 y bocetos',font=f,fill=INK);y+=26;x=20
    for im in(TA,TB,GA,GB):pon(im,x,y,6);x+=im.width*6+24
    y+=48*6+30
    k=Image.open(T.RAIZ/'sprites/sketches/1797086293236.png').convert('RGB')
    h.paste(k.crop((20,135,200,226)),(20,y));h.paste(k.crop((20,515,390,605)),(230,y))
    h.crop((0,0,an,y+110)).save(AQUI/'hoja_bloques.png')
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
