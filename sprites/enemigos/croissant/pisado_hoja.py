"""Normaliza `pisado` con las funciones de normalizar.py, pasa el control y monta la hoja. Después de pisado.py."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun'),str(AQUI.parents[1]/'terreno')]
from PIL import Image,ImageDraw,ImageFont
from reducir import control,C,INK
import bloques as B
# solo las funciones: el resto del guion reescribiría `andar`, que está aprobado
N={'__file__':str(AQUI/'normalizar.py')};exec((AQUI/'normalizar.py').read_text(encoding='utf8').split('R=[small(')[0],N)
PERMITE='2B1408 4A2A1A 8A4513 C97A28 E8A33D FFD27A'
def ojos(s,fila):
    """> <, con un píxel claro alrededor para que no se peguen a las juntas."""
    px=s.load()
    for col,mapa in((8,('##.','..#','##.')),(13,('.##','#..','.##'))):
        for y in range(-1,4):
            for x in range(-1,4):
                if px[col+x,fila+y][3] and y<4:px[col+x,fila+y]=(*C('FFD27A'),255) if 0<=y<3 else (*C('E8A33D'),255)
        for y,f in enumerate(mapa):
            for x,c in enumerate(f):
                if c=='#':px[col+x,fila+y]=(*INK,255)
def hacer():
    mal=[]
    for i in(1,2):
        f=AQUI/f'croissant_pisado_{i}.png';s=N['clean'](N['small'](Image.open(AQUI/'renders'/f'pisado_{i}.png'))).copy();ojos(s,14+i);s.save(f)
        mal+=control(f,(24,24),PERMITE)
        s=Image.open(f);suelo=s.getbbox()[3];ref=Image.open(AQUI/'croissant_andar_1.png').getbbox()[3]
        if suelo!=ref:mal.append(f'{f.name}: el suelo está en la fila {suelo} y en `andar` en la {ref}')
        print(f.name,'caja',s.getbbox())
    return mal
def abre(n):return Image.open(AQUI/n).convert('RGBA')
def escena(cro,rebe=None,dy=0):
    col,suelo=62,16
    s=[(cro,(col-1)*16+8-12,suelo*16-23)]
    if rebe:
        h=B.T.heroe('rebe',rebe);s.append((h,(col-1)*16+8-h.width//2,suelo*16-h.height-6+dy))
    return B.tramo(57,67,9,19,s)
def secuencia():
    return [('último de `andar`, con Rebeca cayendo',escena(abre('croissant_andar_4.png'),'caida_1',-4)),
            ('pisado 1',escena(abre('croissant_pisado_1.png'),'caida_1',5)),('pisado 2, y Rebeca rebota',escena(abre('croissant_pisado_2.png'),'salto_1',-12))]
def hoja():
    h=Image.new('RGB',(1100,1100),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None)
    d.text((20,10),'Lote 5, croissant pisado, intento 1. A tamaño real (x2) salvo donde se dice. En movimiento: hoja_pisado.gif',font=f,fill=INK)
    S=secuencia()
    for i,(t,v) in enumerate(S):
        d.text((20+i*360,40),t,font=f,fill=INK);pon(v,20+i*360,64)
    y=64+S[0][1].height*2+20;d.text((20,y),'En grises',font=f,fill=INK)
    for i,(_,v) in enumerate(S):pon(B.gris(v),20+i*360,y+24)
    y+=24+S[0][1].height*2+20;d.text((20,y),'andar 1, andar 4, pisado 1 y pisado 2 (x8)',font=f,fill=INK)
    for i,n in enumerate(('andar_1','andar_4','pisado_1','pisado_2')):pon(abre(f'croissant_{n}.png'),20+i*220,y+24,8)
    h.crop((0,0,1100,y+230)).save(AQUI/'hoja_pisado.png')
def gif():
    """A x4: anda, lo pisan (2 fotogramas a 8 por segundo) y desaparece."""
    def v(cro,rebe,dy):
        s=escena(cro,rebe,dy) if cro else B.tramo(57,67,9,19,[(B.T.heroe('rebe',rebe),61*16+8-B.T.heroe('rebe',rebe).width//2,16*16-32-6+dy)])
        s=s.crop((40,60,136,128));return s.resize((s.width*4,s.height*4),0)
    fr=[];d=[]
    for i,dy in enumerate((-34,-28,-21,-13)):fr.append(v(abre(f'croissant_andar_{i+1}.png'),'caida_1',dy));d.append(100)
    for n,rebe,dy in(('croissant_pisado_1.png','caida_1',5),('croissant_pisado_2.png','salto_1',-6)):fr.append(v(abre(n),rebe,dy));d.append(125)
    for dy in(-16,-25,-31):fr.append(v(None,'salto_1',dy));d.append(100)
    d[-1]=900
    fr[0].save(AQUI/'hoja_pisado.gif',save_all=True,append_images=fr[1:],duration=d,loop=0)
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja();gif()
