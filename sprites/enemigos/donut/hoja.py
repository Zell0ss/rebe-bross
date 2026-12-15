"""Hoja de revisión del donut: R12 y la columna de R14 del nivel 2, y el donut junto al caramelo y al croissant. Ficha: docs/arte/fichas/donut.md."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent
sys.path[:0]=[str(AQUI.parents[1]/'terreno'),str(AQUI.parents[1]/'comun')]
import bloques as B
from PIL import Image,ImageDraw,ImageFont
from reducir import C,INK
T=B.T;N=16
B.T.MAPA=(T.RAIZ/'niveles/N2.txt').read_text(encoding='utf8').split('mapa:\n')[1].splitlines()      # el mapa del nivel 2
B.F.T.MAPA=B.T.MAPA                                                                       # y el del fondo, que carga su propia copia
def s(n):return Image.open(AQUI/f'donut_{n}.png').convert('RGBA')
def don(col,fila,t=0):
    """El donut en su casilla (col desde 1, fila): lienzo de 24 centrado en la caja de 16."""
    im=s(f'volar_{t%4+1}');return (im,(col-1)*N+8-12,fila*N+8-12)
def gris(im):return im.convert('L').convert('RGB')
def hoja():
    AN=1330;h=Image.new('RGB',(AN,1900),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y));return y+b.height
    d.text((20,10),'Donut, intento 1. A tamaño real (x2) salvo donde se dice',font=f,fill=INK)
    r=T.heroe('rebe','salto_1');q=T.heroe('josem','quieto_1')
    y=40;d.text((20,y),'R12, columnas 131 a 145: los dos donuts sobre el caramelo, con Rebeca rebotando en uno (en el aire y pisando)',font=f,fill=INK);y+=26
    x1=136;x2=140                                       # columnas de los dos donuts (D en el mapa, desde 1)
    for k,(dy,t,rt) in enumerate(((-30,0,'salto_1'),(4,2,'caida_1'))):
        rr=T.heroe('rebe',rt);cx=(x1-1)*N+8
        im=B.tramo(129,150,7,18,[don(x1,14,t),don(x2,14,t+2),(rr,cx-rr.width//2,14*N+dy-rr.height+1)])
        pon(im,20+k*(im.width*2+16),y)
    y+=11*N*2+24
    d.text((20,y),'R14, la columna de tres, contra el fondo: en color y en grises',font=f,fill=INK);y+=26
    sob=[don(240,14,0),don(240,15,1),don(240,16,2)]
    im=B.tramo(232,254,8,19,sob+[(r,232*N+10,16*N-r.height+1)])
    pon(im,20,y);y=pon(gris(im),20+im.width*2+16,y)+20
    d.text((20,y),'El donut junto al caramelo y junto al croissant, en color y en grises',font=f,fill=INK);y+=26
    suelo=['.'*20]*5+['~~~~~~~~~~...#####....']+['#'*20]
    suelo=['.'*20]*4+['.'*20]+['.'*20]+['#'*20]
    f=['.'*20]*5+['~~~~~~~~..#########.']+['~~~~~~~~##########']
    mapa=['.'*20]*5+['#'*7+'.'*13]+['#'*20]
    mapa=['.'*20]*4+['.'*20]*2+['~'*8+'#'*12,'~'*8+'#'*12]
    im=T.montar(mapa,0,cielo='FBD9A8').convert('RGBA')
    im.paste(s('volar_2'),(2*N-4,3*N),s('volar_2'));im.paste(s('volar_1'),(12*N,3*N+8),s('volar_1'))
    cr=T.CRO;im.paste(cr,(15*N,6*N-cr.height+1),cr)
    im=im.convert('RGB');pon(im,20,y);y=pon(gris(im),20+im.width*2+16,y)+20
    d.text((20,y),'Los fotogramas x8: volar 1 a 4 y pisado',font=f,fill=INK) if False else None
    x=20
    for n in('volar_1','volar_2','volar_3','volar_4','pisado_1'):
        c=Image.new('RGBA',(24,24),C('FBD9A8')+(255,));c.alpha_composite(s(n));pon(c.convert('RGB'),x,y,8);x+=24*8+10
    y+=24*8+20
    h.crop((0,0,AN,y)).save(AQUI/'hoja_donut.png')
    gif()
def gif():
    fr=[]
    for t in range(40):
        c=B.tramo(129,150,7,18,[don(136,14,t//3),don(140,14,t//3+2)]);fr.append(c.resize((c.width*2,c.height*2),0))
    fr[0].save(AQUI/'donut_volar.gif',save_all=True,append_images=fr[1:],duration=100,loop=0)
if __name__=='__main__':hoja()
