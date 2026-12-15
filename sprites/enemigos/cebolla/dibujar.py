"""La cebolla: reduce los renders, le pinta la cara por código, hace los peligros, pasa el control y monta las hojas.
`blender -b --python modelo.py` y después `python dibujar.py`. Ficha: docs/arte/fichas/cebolla.md."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI),str(AQUI.parents[1]/'comun'),str(AQUI.parents[1]/'terreno')]
from PIL import Image,ImageDraw,ImageFont
import poses as PO
from reducir import reducir,control,perfilar,C,INK
import numpy as np
PERMITE=('2B1408 E8A33D C97A28 8A4513 FFD27A F3DDB3 DDB98A B98A5E FFF4DC B893A4 85607F 8C9A3E BFC668 5C6B2A')
COL={k:C(v) for k,v in dict(K='2B1408',w='FFF4DC',o='85607F',g='8C9A3E',l='BFC668',s='5C6B2A',a='E8A33D',b='C97A28',v='8A4513',d='FFD27A',
                            c='F3DDB3',e='DDB98A',f='B98A5E').items()}
def pix(im,x0,y0,mapa,col=None):
    q=im.load()
    for y,f in enumerate(mapa.split()):
        for x,ch in enumerate(f):
            if ch!='.' and 0<=x0+x<im.width and 0<=y0+y<im.height:q[x0+x,y0+y]=(*COL[col or ch],255)

# ---------- la cara (mira a la izquierda, en tres cuartos) ----------
ABIERTO='.KKKK. KKwwKK KKwKKK KKKKKK KKKKKK .KKKK.'
CERRADO='...... ...... KKKKKK .KKKK. ...... ......'
SORPRESA='.KKKK. KwwwwK KwKKwK KwKKwK KwwwwK .KKKK.'
MEDIO='KKKKKK KKwwKK KKKKKK ...... ...... ......'
CAIDO='KKKKKK KKKKKK KKwwKK ...... ...... ......'
def ojos(im,fx,fy,tipo,capa):
    xs=(fx-9,fx+3)                                    # izquierda y derecha, 6 de ancho
    mapa={'n':{'cebolla1':ABIERTO,'cebolla2':MEDIO,'cebolla3':CAIDO,'cebolla_rinde':CAIDO}[capa],
          'cerrados':CERRADO,'sorpresa':SORPRESA,'aprieta':None,'medio':CAIDO}[tipo]
    for i,x in enumerate(xs):
        x=round(x);y=round(fy-3)
        if tipo=='aprieta':
            pix(im,x,y,'KK.... ..KK.. ....KK ..KK.. KK.... ......' if i==0 else '....KK ..KK.. KK.... ..KK.. ....KK ......','K')
        else:pix(im,x,y,mapa)
    # cejas y ojeras: cuanto más agotada, más ojeras y cejas más caídas
    if capa=='cebolla1' and tipo in('n','aprieta'):
        pix(im,round(xs[0])-1,round(fy-7),'KK..... .KKKK.. ....KKK');pix(im,round(xs[1])+0,round(fy-7),'.....KK ..KKKK. KKK....')
    if capa=='cebolla2':
        for x in xs:pix(im,round(x),round(fy+4 if tipo!='cerrados' else fy+2),'oooooo .oooo.','o')
        if tipo=='n':pix(im,round(xs[0])-1,round(fy-6),'KKKKKK');pix(im,round(xs[1]),round(fy-6),'KKKKKK')
    if capa in('cebolla3','cebolla_rinde'):
        for x in xs:pix(im,round(x)-1,round(fy+4),'oooooooo .oooooo.','o')
        if tipo=='n':pix(im,round(xs[0])-1,round(fy-6),'...KKKK KK.....');pix(im,round(xs[1])+1,round(fy-6),'KKKK... .....KK')
BOCAS=dict(
    cerrada='.KKKKK. K.....K',habla='.KKKKK. KKKKKKK .KKKKK.',puff='.KKK. K...K',soplo='.KKK. KKKKK KKKKK .KKK.',
    bostezo='..KKKK.. .KKKKKK. KKKKKKKK KKKKKKKK KKKKKKKK KKKKKKKK .KKKKKK. ..KKKK..',
    bostezo2='.KKKKKK. KKKKKKKK .KKKKKK. ..KKKK..',o='.KKK. KKKKK KKKKK .KKK.',tapada='',bostezo2t='.KKKKKK. KKKKKKKK .KKKKKK. ..KKKK..')
def boca(im,fx,fy,tipo):
    m=BOCAS[tipo]
    if not m:return
    w=len(m.split()[0]);pix(im,round(fx-w/2-3),round(fy+7),m,'K')
def cara(im,g,capa):
    fx,fy=g['cara'];ojos(im,fx,fy,g['ojos'],capa);boca(im,fx,fy,g['boca'])

def piel_lista(capa,nombre):
    im=reducir(AQUI/'renders'/f'{capa}_{nombre}.png','fuera',PERMITE).copy()
    return im
def frames():
    out={}
    for capa,anims in PO.ANIM.items():
        for anim,n in anims.items():
            for i in range(1,n+1):
                nombre=f'{anim}_{i}';im=piel_lista(capa,nombre);cara(im,PO.geometria(capa,nombre),capa);out[(capa,anim,i)]=im
    return out
def nombre(capa,anim,i):return f'{capa}_{anim}_{i}.png'
def hacer():
    mal=[]
    for (capa,anim,i),im in frames().items():
        f=AQUI/nombre(capa,anim,i);im.save(f);mal+=control(f,(64,72),PERMITE)
        b=im.getbbox()
        if b[3]!=72 and anim not in('aviso_onda','herida'):mal.append(f'{f.name}: los pies acaban en la fila {b[3]-1} y no en la 71')
    return mal
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien')
