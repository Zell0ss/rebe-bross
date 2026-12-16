"""El fondo interior de la casa de la cebolla, los cojines y la merienda, pixel a pixel. `uv run --with pillow --with numpy python dibujar.py`
Hace los PNG, pasa el control y monta la hoja. Ficha: docs/arte/fichas/mazmorra.md."""
from pathlib import Path
import math,sys
AQUI=Path(__file__).resolve().parent;RZ=AQUI.parents[2];SP=AQUI.parents[1]
sys.path[:0]=[str(SP/'terreno'),str(SP/'comun')]
import bloques as B
from PIL import Image,ImageDraw,ImageFont
from reducir import C,INK,control,perfilar
import numpy as np
T=B.T;N=16
def c(h):return C(h)+(255,)
VENTANA=(84,100,17);FAROL=(232,96);CIRCULO=54
def interior():
    im=Image.new('RGBA',(320,240),c('2E2038'));p=im.load();W,H=46,24
    for y in range(240):
        fila=y//H;off=(fila%2)*W//2
        for x in range(320):
            u=(x+off)%W;v=y%H
            if u<2 or v<2:continue
            a,b=u-2,v-2;aw,bh=W-2,H-2;r=6
            ex=max(r-a-.5,a+.5-(aw-r),0);ey=max(r-b-.5,b+.5-(bh-r),0)
            if ex*ex+ey*ey>r*r:continue
            d=math.hypot(x-FAROL[0],(y-FAROL[1]-6)*1.05);dv=math.hypot(x-VENTANA[0],y-VENTANA[1])
            luz=d<CIRCULO or dv<VENTANA[2]+16
            p[x,y]=c('85607F' if luz else '553A5C')
    d=ImageDraw.Draw(im);x,y,r=VENTANA                                          # la ventanita redonda
    d.ellipse((x-r-3,y-r-3,x+r+3,y+r+3),fill=c('2E2038'));d.ellipse((x-r,y-r,x+r,y+r),fill=c('F6B680'));d.ellipse((x-r+6,y-r+6,x+r-6,y+r-6),fill=c('FBD9A8'))
    d.rectangle((x-1,y-r,x,y+r),fill=c('2E2038'));d.rectangle((x-r,y-1,x+r,y),fill=c('2E2038'))
    fx,fy=FAROL                                                                 # el farolillo, colgado del techo
    d.rectangle((fx,0,fx+1,fy-12),fill=c('2E2038'))
    d.polygon([(fx-9,fy-6),(fx+10,fy-6),(fx+5,fy-13),(fx-4,fy-13)],fill=c('2E2038'))
    d.rectangle((fx-7,fy-6,fx+8,fy+12),fill=c('2E2038'));d.rectangle((fx-5,fy-4,fx+6,fy+10),fill=c('F6B680'));d.rectangle((fx-2,fy-1,fx+3,fy+7),fill=c('FBD9A8'))
    d.rectangle((fx-4,fy+13,fx+5,fy+15),fill=c('2E2038'))
    return im
def cojin(base,sombra,inclina):
    """24x16, de sofá: lados metidos hacia dentro y las cuatro esquinas en pico, con el hundido y el botón en el centro."""
    im=Image.new('RGBA',(24,16),(0,0,0,0));p=im.load()
    for y in range(16):
        for x in range(24):
            u=(x-11.5)/11.6;v=(y-8-inclina*u*.5)/7.9
            if abs(u)<=1-.16*(1-min(1,v*v)) and abs(v)<=1-.2*(1-min(1,u*u)):
                p[x,y]=c(sombra if v>.42 or u>.72 else base)
    cy=8
    for i,j in((8,cy-3),(9,cy-2),(15,cy-3),(14,cy-2),(8,cy+3),(9,cy+2),(15,cy+3),(14,cy+2)):p[i,j]=c(sombra)   # los pliegues hacia el botón
    for i,j in((10,cy-1),(13,cy-1),(10,cy+1),(13,cy+1),(11,cy+1),(12,cy+1)):p[i,j]=c(sombra)
    for i,j in((11,cy-1),(12,cy-1),(11,cy),(12,cy)):p[i,j]=c('FFF4DC')
    return perfilar(np.asarray(im).copy(),'dentro')
V=dict(K='2B1408',w='FFF4DC',b='DDB98A',m='C97A28',g='7DB8A8',e='EE8A6A')
def mapa(filas):
    im=Image.new('RGBA',(16,16),(0,0,0,0));fs=filas.split();y0=16-len(fs)
    for j,f in enumerate(fs):
        for i,k in enumerate(f):
            if k!='.':im.putpixel((i,y0+j),c(V[k]))
    return im
PLATO='''.....KK..KK.....
....KmmKKmmK....
..KKKmmKKmmKKK..
.KwwwwwwwwwwwwK.
KwwwmwwwwwwmwwwK
KbwwwwwwwwwwwwbK
.KbbbbbbbbbbbbK.
..KKKKKKKKKKKK..'''
VASO='''...KKKKKKKKKK...
...KwwwwwwwwK...
...KggggggggK...
...KgwggggggK...
....KwggggggK...
....KwggggggK...
....KggggggK....
....KggggggK....
....KggggggK....
.....KggggK.....
.....KKKKKK.....'''
ENVOLTORIO='''..K..........K..
.KeK..KKKK..KeK.
.KeeKKeeeeKKeeK.
.KeeeKewweeKeeK.
..KeeKeeeeeKeK..
.KeeeKeeeeeKeeK.
.KeeKKeeeeKKeeK.
.KeK..KKKK..KeK.
..K..........K..'''
def todos():
    d={'interior':interior()}
    for i,(a,b,k) in enumerate((('CF5240','9C2F2A',0),('3C8582','23585C',.8),('8C9A3E','5C6B2A',-.8)),1):d[f'cojin_{i}']=cojin(a,b,k)
    for i,m in enumerate((PLATO,VASO,ENVOLTORIO),1):d[f'merienda_{i}']=mapa(m)
    return d
def hacer():
    mal=[]
    for n,im in todos().items():
        f=AQUI/f'mazmorra_{n}.png';(im.convert('RGB') if n=='interior' else im).save(f);mal+=control(f,im.size,None)
    if '4A2A1A' in {'%02X%02X%02X'%q for _,q in Image.open(AQUI/'mazmorra_interior.png').getcolors(1<<20)}:mal.append('el fondo usa 4A2A1A')
    return mal
def s(n):return Image.open(AQUI/f'mazmorra_{n}.png').convert('RGBA')
def img(ruta):return Image.open(SP/ruta).convert('RGBA')
def pantalla(c0,sobre):
    MAPA=(RZ/'niveles/N3.txt').read_text(encoding='utf8').split('mapa:\n')[1].splitlines()
    im=s('interior');f0=4
    filas=[''.join(k if k in '#%~' else '.' for k in r[c0-1:c0+19]) for r in MAPA[f0:f0+15]]
    t=T.montar(filas,0,cielo=B.F.HUECO,ox=c0-1).convert('RGBA')
    t.putdata([(0,0,0,0) if q[:3]==C(B.F.HUECO) else q for q in t.get_flattened_data()]);im.alpha_composite(t)
    for sp,x,pies in sobre:im.alpha_composite(sp,(x-sp.width//2,pies-sp.height+1))
    return im.convert('RGB')
def hoja():
    S=12*N;h=Image.new('RGB',(1320,2400),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None);return y+b.height
    d.text((20,10),'Mazmorra, intento 2. A tamaño real (x2) salvo donde se dice. Color a la izquierda, grises a la derecha',font=f,fill=INK)
    y=40
    def par(t,im):
        nonlocal y
        d.text((20,y),t,font=f,fill=INK);y+=24;y2=pon(im,20,y);pon(B.gris(im),676,y);y=y2+16
    h_=lambda n,a:T.heroe(n,a);E='enemigos/cebolla/'
    par('La sala, con la onda',pantalla(81,[(img(E+'cebolla1_ataque_onda_1.png'),268,S),(img(E+'onda_1.png'),190,S),(h_('rebe','quieto_1'),96,S),(h_('josem','quieto_1'),52,S)]))
    par('La sala, con la rama',pantalla(81,[(img(E+'cebolla2_ataque_rama_1.png'),268,S),(img(E+'rama_1.png'),176,S),(h_('rebe','salto_1'),120,S-50),(h_('josem','quieto_1'),52,S)]))
    par('La sala, con los aros',pantalla(81,[(img(E+'cebolla3_ataque_aros_1.png'),268,S),(img(E+'aro_1.png'),200,S-6),(img(E+'aro_2.png'),160,S-44),(img(E+'aro_4.png'),118,S-82),(h_('rebe','quieto_1'),84,S),(h_('josem','quieto_1'),46,S)]))
    caja=Image.new('RGBA',(14,26),c('CF5240'));ImageDraw.Draw(caja).rectangle((0,0,13,25),outline=c('2B1408'))
    O='objetos/cosa/cosa_';sob=[(s('cojin_1'),60,S),(s('cojin_2'),170,S),(s('cojin_3'),272,S),(s('merienda_1'),104,S),(s('merienda_2'),208,S),(s('merienda_3'),238,S),
         (caja,148,S-4),(caja,190,S-4),(h_('rebe','quieto_1'),40,S),(h_('josem','quieto_1'),84,S)]
    for i,n in enumerate(('futbol','baloncesto','consola','zapatilla','medalla','botella')):sob.append((img(f'{O}{n}.png'),(30,62,124,224,256,292)[i],S-(34,58,42,44,60,38)[i]))
    par('La mazmorra: cojines, merienda, los sobrinos (cajas) y las seis cosas',pantalla(101,sob))
    d.text((20,y),'Piezas x5',font=f,fill=INK);y+=24;x=20
    for n in('cojin_1','cojin_2','cojin_3','merienda_1','merienda_2','merienda_3'):
        im=s(n);b=Image.new('RGBA',im.size,c('85607F'));b.alpha_composite(im);pon(b.convert('RGB'),x,y,5);x+=im.width*5+16
    y+=96
    h.crop((0,0,1320,y)).save(AQUI/'hoja_mazmorra.png')
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
