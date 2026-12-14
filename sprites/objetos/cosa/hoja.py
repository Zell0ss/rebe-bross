"""Cosas: reduce los renders, pasa el control y monta la hoja. `blender -b --python modelo.py` y después `python hoja.py`."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun'),str(AQUI.parents[1]/'terreno')]
from PIL import Image,ImageDraw,ImageFont
from reducir import reducir,control,C,INK
import bloques as B
NOMBRES=('futbol','baloncesto','consola')
PERMITE='2B1408 FFF4DC DDB98A 553A5C C8604A E88A5A 16343A 7DB8A8 CF5240 3C8582'
def hacer():
    mal=[]
    for n in NOMBRES:
        f=AQUI/f'cosa_{n}.png';reducir(AQUI/'renders'/f'{n}.png','dentro',PERMITE).save(f);mal+=control(f,(16,16),PERMITE)
    return mal
def hoja():
    S=[Image.open(AQUI/f'cosa_{n}.png').convert('RGBA') for n in NOMBRES]
    h=Image.new('RGB',(1000,1200),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None)
    d.text((20,10),'Lote 2, las tres cosas, intento 2. A tamaño real (x2) salvo donde se dice',font=f,fill=INK)
    d.text((20,40),'Cada una en su sitio: columnas 132, 173 y 322',font=f,fill=INK)
    # (columna desde 1, fila de la O) y un héroe de referencia en el suelo que tenga debajo
    for i,((col,fila),sp) in enumerate(zip(((132,18),(173,7),(322,5)),S)):
        suelo=next(y for y in range(fila+1,24) if B.T.MAPA[y][col-1] in '#%')
        f0=max(0,min(suelo-9,13));quien='josem' if i==0 else 'rebe'
        v=B.tramo(col-4,col+4,f0,f0+11,[(sp,(col-1)*16,fila*16),B.heroe(quien,'quieto_1',col-(3 if i==2 else 2),suelo)],)
        pon(v,20+i*320,66)
    y=66+11*32+20;d.text((20,y),'Sobre la franja del marcador, 2E2038: color y grises',font=f,fill=INK);y+=24
    franja=Image.new('RGB',(72,20),C('2E2038'))
    for i,sp in enumerate(S):franja.paste(sp,(6+i*22,2),sp)
    pon(franja,20,y);pon(B.gris(franja),200,y);y+=60
    import io,subprocess
    viejo=Image.open(io.BytesIO(subprocess.check_output(['git','show','68837fe:sprites/objetos/cosa/cosa_futbol.png'],cwd=B.T.RAIZ))).convert('RGBA')
    d.text((20,y),'El fútbol en la franja, antes y después (x2), y a x8',font=f,fill=INK);y+=24
    for i,sp in enumerate((viejo,S[0])):
        t=Image.new('RGB',(28,20),C('2E2038'));t.paste(sp,(6,2),sp);pon(t,20+i*70,y);pon(t,180+i*240,y,8)
    y+=180
    d.text((20,y),'x8',font=f,fill=INK);y+=24
    for i,sp in enumerate(S):pon(sp,20+i*150,y,8)
    h.crop((0,0,1000,y+150)).save(AQUI/'hoja_cosas.png')
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
