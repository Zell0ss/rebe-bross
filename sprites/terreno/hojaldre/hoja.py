"""Hoja de revisión del hojaldre. Ficha: docs/arte/fichas/hojaldre.md."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent
sys.path[:0]=[str(AQUI.parent),str(AQUI.parents[1]/'comun')]
import bloques as B
from PIL import Image,ImageDraw,ImageFont
from reducir import C,INK
T=B.T;N=16
B.T.MAPA=(T.RAIZ/'niveles/N2.txt').read_text(encoding='utf8').split('mapa:\n')[1].splitlines();B.F.T.MAPA=B.T.MAPA
MAPA=B.T.MAPA
def s(n):return Image.open(AQUI/f'hojaldre_{n}.png').convert('RGBA')
def gris(im):return im.convert('L').convert('RGB')
def celdas():
    return [(x+1,y) for y,f in enumerate(MAPA) for x,c in enumerate(f) if c=='H']
def en(img,col,fila,dy=0):return (img,(col-1)*N,fila*N+dy)
def hoja():
    AN=1400;h=Image.new('RGB',(AN,2400),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None);return y+b.height
    d.text((20,10),'Hojaldre, intento 1. A tamaño real (x2) salvo donde se dice. Color a la izquierda, grises a la derecha',font=f,fill=INK)
    y=40
    def par(im):
        nonlocal y
        d_=pon(im,20,y);pon(gris(im),20+im.width*2+16,y);y=d_+16
    # 1. R9: una fila de hojaldre sobre caramelo
    d.text((20,y),'R9 (columnas 29 a 45): la fila sobre el caramelo: uno crujiendo bajo Rebeca, uno caído (sus láminas cayendo) y el siguiente volviendo',font=f,fill=INK);y+=26
    fila=16;cs=[c for c,r in celdas() if r==fila and 29<=c<=45]
    sobre=[]
    for i,c in enumerate(cs):
        n={2:'cruje_2',3:None,4:'vuelve_1',5:'vuelve_2'}.get(i,'quieto_1')
        if n:sobre.append(en(s(n),c,fila))
    sobre.append(en(s('cae_2'),cs[3],fila))
    r=T.heroe('rebe','quieto_1');sobre.append((r,(cs[2]-1)*N+8-r.width//2,fila*N-r.height+1))
    sobre.append(en(s('cae_3'),cs[6],fila))
    par(B.tramo(27,47,fila-7,fila+4,sobre))
    # 2. junto al suelo, al bizcocho y a la galleta
    d.text((20,y),'El hojaldre junto al suelo, al bizcocho y a la galleta (en color y en grises)',font=f,fill=INK);y+=26
    mapa=['.'*16]*3+['.'*16]+['.'*16]+['#'*4+'.'*12,'#'*4+'.'*12]
    mapa=['.'*16]*5+['..##..%%....','..##..%%....']
    mapa=['.'*14]*4+['..#.%.....'+'....','..#.%....'+'.....']
    mapa=['.'*14]*5+['.#.%.......'+'...']+['#'*14]
    im=T.montar(mapa,0,cielo='FBD9A8').convert('RGBA')
    ga=Image.open(AQUI.parent/'galleta'/'galleta_pequena.png').convert('RGBA')
    im.paste(s('quieto_1'),(5*N,5*N),s('quieto_1'));im.paste(ga,(8*N,4*N+0),ga)
    d.text((20,y),'de izquierda a derecha: bizcocho, hojaldre, galleta, y el suelo de chocolate debajo',font=f,fill=INK);y+=22
    par(im.convert('RGB'))
    # 3. la cosa 2 (columna 161)
    d.text((20,y),'La cosa 2 (columna 161): un hojaldre suelto en mitad del suelo de chocolate',font=f,fill=INK);y+=26
    par(B.tramo(153,174,fila-7,fila+4,[en(s('quieto_1'),163,fila)]))
    # 4. las animaciones x8
    d.text((20,y),'Los fotogramas x8: quieto, cruje 1 a 3, cae 1 a 4 (16x32), vuelve 1 y 2',font=f,fill=INK);y+=26
    x=20
    for n in('quieto_1','cruje_1','cruje_2','cruje_3','cae_1','cae_2','cae_3','cae_4','vuelve_1','vuelve_2'):
        im=s(n);c=Image.new('RGBA',im.size,C('FBD9A8')+(255,));c.alpha_composite(im);pon(c.convert('RGB'),x,y,6);x+=im.width*6+10
    y+=32*6+16
    h.crop((0,0,AN,y)).save(AQUI/'hoja_hojaldre.png')
    gif()
def gif():
    fila=16;fr=[];cs=[c for c,r in celdas() if r==fila and 29<=c<=45][:5]
    sec=['quieto_1']*4+['cruje_1']*2+['cruje_2']*2+['cruje_3']*2+['cae_1','cae_2','cae_3','cae_4']+['sin']*8+['vuelve_1']*2+['vuelve_2']*2
    for t in range(len(sec)):
        sobre=[]
        for i,c in enumerate(cs):
            k=(t-i*3)%len(sec);n=sec[k]
            if n!='sin':sobre.append(en(s(n),c,fila))
        im=B.tramo(27,47,fila-7,fila+4,sobre);fr.append(im.resize((im.width*2,im.height*2),0))
    fr[0].save(AQUI/'hojaldre.gif',save_all=True,append_images=fr[1:],duration=100,loop=0)
if __name__=='__main__':hoja()
