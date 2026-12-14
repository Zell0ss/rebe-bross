"""Banco: reduce, pone los rayos del farol, pasa el control y monta la hoja. Después de modelo.py."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun'),str(AQUI.parents[1]/'terreno')]
from PIL import Image,ImageDraw,ImageFont
from reducir import reducir,control,C,INK
import bloques as B
PERMITE='2B1408 6E4630 94684A 4A2A1A 85607F B893A4 FFF4DC FFD27A 3C8582'
RAYOS=[(0,4),(10,4),(11,4),(0,0),(1,1),(10,0),(9,1),(0,8),(10,8)]           # alrededor del farol, sin contorno
def hacer():
    mal=[]
    for n in('libre','apuntado'):
        s=reducir(AQUI/'renders'/f'{n}.png','fuera',PERMITE)
        if n=='apuntado':
            for x,y in RAYOS:s.putpixel((x,y),(*C('FFF4DC'),255))
        f=AQUI/f'banco_{n}.png';s.save(f);mal+=control(f,(32,40),PERMITE)
        px=s.load()
        if not any(px[x,38][3] for x in range(32)):mal.append(f'{f.name}: no apoya en la penúltima fila')
    a=Image.open(AQUI/'banco_libre.png').load();b=Image.open(AQUI/'banco_apuntado.png').load()
    fuera=[(x,y) for x in range(32) for y in range(40) if a[x,y]!=b[x,y] and not((x<=11 and y<=10) or(11<=x<=28 and 29<=y<=37))]
    if fuera:mal.append(f'cambia algo más que el farol y el mantel: {fuera[:6]}')
    return mal
def abre(n):return Image.open(AQUI/f'banco_{n}.png').convert('RGBA')
def escena(n,rebe=None):
    col,suelo=219,16;s=[(abre(n),(col-1)*16+8-16,suelo*16-39)]
    if rebe is not None:s.append(B.heroe('rebe','quieto_1',col,suelo,rebe))
    return B.tramo(212,227,9,19,s)
def hoja():
    h=Image.new('RGB',(1100,1400),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None)
    d.text((20,10),'Lote 6, banco, intento 1. A tamaño real (x2) salvo donde se dice. Columna 219: libre y apuntado',font=f,fill=INK)
    y=40
    for rebe in(None,0):
        for i,n in enumerate(('libre','apuntado')):v=escena(n,rebe);pon(v,20+i*(v.width*2+20),y)
        y+=v.height*2+12
    d.text((20,y),'En grises, con Rebeca delante',font=f,fill=INK);y+=24
    for i,n in enumerate(('libre','apuntado')):v=B.gris(escena(n,0));pon(v,20+i*(v.width*2+20),y)
    y+=v.height*2+12;d.text((20,y),'x6',font=f,fill=INK);y+=24
    pon(abre('libre'),20,y,6);pon(abre('apuntado'),240,y,6)
    h.crop((0,0,1100,y+260)).save(AQUI/'hoja_banco.png')
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
