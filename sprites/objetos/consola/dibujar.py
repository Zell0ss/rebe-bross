"""La consola en primer plano del final, pixel a pixel. `uv run --with pillow --with numpy python dibujar.py`
Hace consola_jugar_1/2.png (128x64), pasa el control y monta la hoja y el GIF. Ficha: docs/arte/fichas/consola.md."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;SP=AQUI.parents[1];sys.path[:0]=[str(SP/'comun')]
from PIL import Image,ImageDraw,ImageFont
from reducir import C,INK,control
def c(h):return C(h)+(255,)
PX,PY,PW,PH=36,12,56,40                                                          # la pantalla
def bicho(im,x,y,aire):
    """Rebeca en 6x9: pelo y abrigo 553A5C, cara FBD9A8 y la bufanda amarilla E8A33D."""
    m=['.mmmm.','mmmmmm','mmcccc','mmccKc','.bbbb.','bbmmm.','b.mmm.','..m.m.','..m.m.'] if not aire else \
      ['.mmmm.','mmmmmm','mmcccc','mmccKc','bbbbb.','b.mmm.','b.mmm.','..mmm.','.m...m']
    k=dict(m='553A5C',c='FBD9A8',b='E8A33D',K='2B1408')
    for j,f in enumerate(m):
        for i,q in enumerate(f):
            if q!='.':im.putpixel((x+i,y+j),c(k[q]))
def fotograma(f):
    im=Image.new('RGBA',(128,64),(0,0,0,0));d=ImageDraw.Draw(im)
    d.rounded_rectangle((0,0,127,63),radius=14,fill=c('553A5C'),outline=c('2B1408'))
    d.rounded_rectangle((1,1,126,59),radius=13,fill=c('B893A4'))
    d.rounded_rectangle((2,3,126,60),radius=12,fill=c('85607F'))
    d.rounded_rectangle((PX-4,PY-4,PX+PW+3,PY+PH+3),radius=4,fill=c('2B1408'))
    d.line((PX-1,PY-3,PX+PW-2,PY-3),fill=c('B893A4'));d.line((PX-3,PY-1,PX-3,PY+12),fill=c('B893A4'))   # el brillo del borde
    d.rectangle((PX,PY,PX+PW-1,PY+PH-1),fill=c('E88A5A'));d.rectangle((PX,PY+16,PX+PW-1,PY+PH-1),fill=c('F6B680'))
    d.ellipse((PX+38,PY+9,PX+49,PY+20),fill=c('FBD9A8'))
    d.rectangle((PX,PY+31,PX+PW-1,PY+PH-1),fill=c('4A2A1A'));d.rectangle((PX,PY+31,PX+PW-1,PY+32),fill=c('FFF4DC'))
    for x in range(PX+2,PX+PW-1,6):d.rectangle((x,PY+33,x+1,PY+33),fill=c('FFF4DC'))
    bicho(im,PX+16,PY+(31-9 if f==0 else 9),f==1)
    x,y=18,32                                                                    # la cruceta
    d.rectangle((x-4,y-12,x+4,y+12),fill=c('2E2038'));d.rectangle((x-12,y-4,x+12,y+4),fill=c('2E2038'))
    d.rectangle((x-1,y-1,x+1,y+1),fill=c('553A5C'))
    x,y=110,32
    for (dx,dy),col in zip(((0,-10),(10,0),(0,10),(-10,0)),('E8A33D','CF5240','8C9A3E','3C8582')):
        d.ellipse((x+dx-5,y+dy-5,x+dx+4,y+dy+4),fill=c(col),outline=c('2B1408'))
    return im
def hacer():
    mal=[]
    for i in(1,2):
        f=AQUI/f'consola_jugar_{i}.png';fotograma(i-1).save(f);mal+=control(f,(128,64),None)
    return mal
def hoja():
    fondo=Image.open(SP/'fondo/mazmorra/mazmorra_interior.png').convert('RGB')
    osc=Image.blend(fondo,Image.new('RGB',fondo.size,C('2E2038')),.65);fr=[]
    for i in(1,2):
        im=osc.copy();s=Image.open(AQUI/f'consola_jugar_{i}.png').convert('RGBA');im.paste(s,(96,88),s);fr.append(im.resize((640,480),0))
    fr[0].save(AQUI/'consola_jugar.gif',save_all=True,append_images=fr[1:],duration=333,loop=0)
    h=Image.new('RGB',(1340,540),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    d.text((20,10),'Consola, intento 1. A tamaño real (x2), sobre la mazmorra oscurecida en 2E2038: los dos fotogramas',font=f,fill=INK)
    for i,im in enumerate(fr):h.paste(im,(20+i*660,40))
    h.save(AQUI/'hoja_consola.png')
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
