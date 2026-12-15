"""Cosas del nivel 2: reduce los renders, pasa el control y monta la hoja. `blender -b --python modelo_n2.py` y después `python hoja_n2.py`."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun'),str(AQUI.parents[1]/'terreno')]
from PIL import Image,ImageDraw,ImageFont
from reducir import reducir,control,C,INK
import bloques as B
B.T.MAPA=(B.T.RAIZ/'niveles/N2.txt').read_text(encoding='utf8').split('mapa:\n')[1].splitlines();B.F.T.MAPA=B.T.MAPA
NOMBRES=('zapatilla','medalla','botella')
PERMITE='2B1408 FFF4DC DDB98A B98A5E 3C8582 F3DDB3 E8A33D C97A28 FFD27A CF5240 7DB8A8'
STAR='..#.. ##### .###. .#.#.'
def estrella(im):
    """La estrella grabada en el disco: oscura, con su luz un píxel abajo a la derecha."""
    for (x0,y0),col in(((6,9),'FFD27A'),((5,8),'C97A28')):
        for j,fila in enumerate(STAR.split()):
            for i,c in enumerate(fila):
                if c=='#':im.putpixel((x0+i,y0+j),C(col)+(255,))
def hacer():
    mal=[]
    for n in NOMBRES:
        f=AQUI/f'cosa_{n}.png';im=reducir(AQUI/'renders'/f'n2_{n}.png','dentro',PERMITE).copy()
        if n=='medalla':estrella(im)
        im.save(f);mal+=control(f,(16,16),PERMITE)
    return mal
def hoja():
    S=[Image.open(AQUI/f'cosa_{n}.png').convert('RGBA') for n in NOMBRES]
    V=[Image.open(AQUI/f'cosa_{n}.png').convert('RGBA') for n in('futbol','baloncesto','consola')]
    M=B.T.MAPA;h=Image.new('RGB',(1100,1300),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None)
    d.text((20,10),'Cosas del nivel 2, intento 1. A tamaño real (x2) salvo donde se dice',font=f,fill=INK)
    d.text((20,40),'Cada una en su sitio: columnas 56, 168 y 246',font=f,fill=INK)
    for i,(col,sp) in enumerate(zip((56,168,246),S)):
        fila=next(y for y in range(24) if M[y][col-1]=='O')
        suelo=next(y for y in range(fila+1,24) if M[y][col-1] in '#%')
        f0=max(0,min(suelo-9,13))
        v=B.tramo(col-4,col+4,f0,f0+11,[(sp,(col-1)*16,fila*16),B.heroe('rebe' if i else 'josem','quieto_1',col-2,suelo)])
        pon(v,20+i*330,66)
    y=66+11*32+20;d.text((20,y),'Sobre la franja del marcador, 2E2038: las tres del nivel 2, y una franja mezclada con las del nivel 1. Color y grises',font=f,fill=INK);y+=24
    def franja(ss):
        im=Image.new('RGB',(len(ss)*22+6,20),C('2E2038'))
        for i,sp in enumerate(ss):im.paste(sp,(6+i*22,2),sp)
        return im
    for i,ss in enumerate((S,[V[0],S[0],V[1],S[1],V[2],S[2]])):
        fr=franja(ss);pon(fr,20,y+i*50);pon(B.gris(fr),20+fr.width*2+30,y+i*50)
    y+=110;d.text((20,y),'x8: zapatilla, medalla y botella',font=f,fill=INK);y+=24
    for i,sp in enumerate(S):pon(sp,20+i*150,y,8)
    h.crop((0,0,1100,y+150)).save(AQUI/'hoja_cosas_n2.png')
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
