"""La punta de atrás de la bufanda de Rebe nueva, en el aire. Ficha: docs/arte/fichas/rebe-nuevo-bufanda.md.

Capa aparte (D9): capa_rebe_*.png se pone encima de lo que saque la fábrica.
  uv run --with pillow python retoque.py            # aplica las capas sobre ../rebe/ (se puede repetir: no cambia nada)
  uv run --with pillow python retoque.py capas      # vuelve a dibujar las capas a partir de los originales de la fábrica y monta la hoja
"""
from pathlib import Path
import io,subprocess,sys,math
AQUI=Path(__file__).resolve().parent;REBE=AQUI.parent/'rebe';RAIZ=AQUI.parents[3]
from PIL import Image,ImageDraw,ImageFont
FABRICA='cfe441f'                       # las animaciones de la fábrica aprobadas, sin retocar
C=lambda h:tuple(int(h[i:i+2],16) for i in (0,2,4))+(255,)
ROJO,SOMBRA,LUZ,TINTA,ABRIGO=C('CF5240'),C('9C2F2A'),C('EE8A6A'),C('2B1408'),C('2E2038')
# por fotograma: el recorrido de la punta, desde el nudo del cuello hacia atrás
TRAZOS={'caida_1':[(14,18),(11,17),(9,14),(8,10),(7,7),(8,4),(6,2)],
        'salto_1':[(14,17),(11,19),(9,22),(8,26),(6,29),(5,31)],
        'segundo_salto_1':[(14,17),(11,17),(8,15),(5,16),(2,18)],
        'segundo_salto_2':[(14,17),(11,16),(8,18),(5,17),(2,15)]}
def original(n):
    b=subprocess.check_output(['git','show',f'{FABRICA}:sprites/personajes/nuevo/rebe/rebe_{n}.png'],cwd=RAIZ)
    return Image.open(io.BytesIO(b)).convert('RGBA')
def puntos(tr):
    for (ax,ay),(bx,by) in zip(tr,tr[1:]):
        n=max(abs(bx-ax),abs(by-ay),1)
        for i in range(n+1):yield ax+(bx-ax)*i/n,ay+(by-ay)*i/n,abs(bx-ax)>=abs(by-ay)
def retocar(n):
    base=original(n);r=base.copy();W,H=r.size
    # 1. se quita la punta vieja, que colgaba pegada a la espalda (columnas 12 y 13, de los hombros abajo)
    for y in range(21,31):
        for x in(12,13):
            if base.getpixel((x,y)) in(ROJO,SOMBRA,LUZ,C('5E1B1B'),C('E88A5A')):r.putpixel((x,y),ABRIGO)
    # 2. la punta nueva, de 3 px: luz arriba, sombra abajo
    tira={}
    for x,y,tumbada in puntos(TRAZOS[n]):
        x,y=round(x),round(y)
        for k,col in((-1,LUZ),(0,ROJO),(1,SOMBRA)):
            p=(x,y+k) if tumbada else (x+k,y)
            if 1<=p[0]<W-1 and 1<=p[1]<H-1 and(p not in tira or col==ROJO):tira[p]=col
    def hueco(p):return base.getpixel(p)[3]==0 or (base.getpixel(p)==TINTA and p[0]<=15 and 14<=p[1]<=21)   # junto al nudo tapa la línea: no se separa del cuerpo
    puesta={p:c for p,c in tira.items() if hueco(p)}
    for p,c in puesta.items():r.putpixel(p,c)
    for x,y in puesta:
        for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
            q=(x+dx,y+dy)
            if 0<=q[0]<W and 0<=q[1]<H and q not in puesta and r.getpixel(q)[3]==0:r.putpixel(q,TINTA)
    capa=Image.new('RGBA',r.size,(0,0,0,0))
    for y in range(H):
        for x in range(W):
            if r.getpixel((x,y))!=base.getpixel((x,y)):capa.putpixel((x,y),r.getpixel((x,y)))
    return capa
def aplicar():
    for n in TRAZOS:
        f=REBE/f'rebe_{n}.png';im=Image.open(f).convert('RGBA');im.alpha_composite(Image.open(AQUI/f'capa_rebe_{n}.png').convert('RGBA'));im.save(f)
def control():
    pal={C(c) for c in (RAIZ/'mundo/paleta.hex').read_text().split()};mal=[]
    for n in TRAZOS:
        im=Image.open(REBE/f'rebe_{n}.png').convert('RGBA');W,H=im.size
        if im.size!=(38,36):mal.append(f'{n}: mide {im.size}')
        px={im.getpixel((x,y)) for x in range(W) for y in range(H)}
        if {p[3] for p in px}-{0,255}:mal.append(f'{n}: transparencias a medias')
        if {p for p in px if p[3]}-pal:mal.append(f'{n}: colores fuera de la paleta')
        capa=Image.open(AQUI/f'capa_rebe_{n}.png').convert('RGBA');b=capa.getbbox()
        if b[0]<0 or b[1]<0 or b[2]>37 or b[3]>35:mal.append(f'{n}: el retoque toca el borde {b}')
    return mal
def hoja():
    sys.path[:0]=[str(AQUI.parents[2]/'terreno'),str(AQUI.parents[2]/'comun')]
    import bloques as B
    T=B.T;N=16;suelo=next(y for y in range(24) if T.MAPA[y][7] in '#%')
    nuevo=lambda n:Image.open(REBE/f'rebe_{n}.png').convert('RGBA')
    def escena(sobre,c0=1,c1=20):return B.tramo(c0,c1,suelo-9,suelo+3,sobre)
    def en(im,x,alto):return (im,x-im.width//2,suelo*N-im.height+1-alto)
    h=Image.new('RGB',(1340,1500),C('B893A4')[:3]);d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None);return y+b.height
    d.text((20,10),'Bufanda de Rebe en el aire, intento 1. A tamaño real (x2) salvo donde se dice',font=f,fill=TINTA[:3])
    y=40;d.text((20,y),'Los cuatro fotogramas, antes y después (x6): salto, segundo salto 1 y 2, caída',font=f,fill=TINTA[:3]);y+=26
    orden=('salto_1','segundo_salto_1','segundo_salto_2','caida_1')
    for i,n in enumerate(orden):
        for j,im in enumerate((original(n),nuevo(n))):
            b=Image.new('RGBA',(38,36),C('FBD9A8'));b.alpha_composite(im);pon(b.convert('RGB'),20+i*330,y+j*228,6)
    y+=228*2+8
    for t,fn in(('Antes: salto, segundo salto y caída, saltando sobre el principio de N1',original),('Después',nuevo)):
        d.text((20,y),t,font=f,fill=TINTA[:3]);y+=24
        im=escena([en(fn('salto_1'),64,30),en(fn('segundo_salto_1'),144,58),en(fn('caida_1'),232,26)]);y=pon(im,20,y)+14
    h.crop((0,0,1340,y)).save(AQUI/'hoja_bufanda.png')
    sec=[('salto_1',k) for k in range(10)]+[(f'segundo_salto_{1+(k//6)%2}',10+k) for k in range(12)]+[('caida_1',22+k) for k in range(12)]
    alturas=[4,10,15,19,23,26,28,30,31,32, 36,40,44,47,50,52,54,55,56,56,55,54, 51,48,44,39,34,28,22,16,10,4,0,0]
    fr=[]
    for t,(n,_) in enumerate(sec):
        im=escena([en(nuevo(n),60+t*5,alturas[t])]);fr.append(im.resize((im.width*2,im.height*2),0))
    fr[0].save(AQUI/'bufanda.gif',save_all=True,append_images=fr[1:],duration=50,loop=0)
if __name__=='__main__':
    if sys.argv[1:]==['capas']:
        for n in TRAZOS:retocar(n).save(AQUI/f'capa_rebe_{n}.png')
    aplicar();mal=control();print('\n'.join(mal) or 'control: todo bien')
    if sys.argv[1:]==['capas']:hoja()
