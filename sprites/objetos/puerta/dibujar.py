"""Las dos puertas de la sala de la cebolla, pixel a pixel (técnica «código»). `uv run --with pillow --with numpy python dibujar.py`
Hace los PNG de 16x48, pasa el control y monta la hoja. Ficha: docs/arte/fichas/puerta.md."""
from pathlib import Path
import math,sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'terreno'),str(AQUI.parents[1]/'comun')]
import bloques as B
from PIL import Image,ImageDraw,ImageFont
from reducir import C,INK,control
T=B.T;N=16;AN,AL=16,48
V={k:C(v)+(255,) for k,v in dict(K='2B1408',b='DDB98A',q='B98A5E',l='F3DDB3',t='94684A',s='6E4630',c='3C8582',g='7DB8A8',o='F6B680',p='FBD9A8').items()}
def nuevo():return Image.new('RGBA',(AN,AL),(0,0,0,0))
def pon(im,x,y,k):
    if 0<=x<AN and 0<=y<AL:im.putpixel((x,y),V[k])
def reja(bajo):
    """La reja de barquillo, colgando desde arriba hasta la fila `bajo`, incluida. Recogida (bajo<8) es un rollo."""
    im=nuevo()
    if bajo<8:
        for y in range(5):
            for x in range(AN):
                if (y in(0,4) and x in(0,15)):continue
                k='K' if y in(0,4) or x in(0,15) else ('l' if y==1 else 'q' if y==3 or x%4==3 else 'b');pon(im,x,y,k)
        return im
    off=47-bajo                                        # la cuadrícula baja con la reja
    for y in range(bajo+1):
        for x in range(AN):
            a=(x+y+off)%8;d=(x-y-off)%8
            if x in(0,15) or y>=bajo-3:
                k='K' if x in(0,15) or y in(bajo-3,bajo) else ('l' if y==bajo-2 else 'q')
            elif a<2 or d<2:
                k='l' if (a==0 and d>=2) or (d==0 and a>=2) else ('q' if (a==1 and d>=2) or (d==1 and a>=2) else 'b')
            else:continue
            pon(im,x,y,k)
    return im
def arco(x,y):
    return y>=8 or (x-7.5)**2+(y-8)**2<=8.2**2
def hoja_puerta(sube=0,cerrojo=(0,0)):
    """Los tablones con el cerrojo, subidos `sube` px; fuera del arco no se pinta."""
    im=nuevo()
    for y in range(AL):
        for x in range(AN):
            yy=y+sube
            if not arco(x,y) or yy>=AL:continue
            borde=not all(0<=x+a<AN and arco(x+a,y+b) for a,b in((1,0),(-1,0),(0,-1)))
            k='K' if borde or yy==AL-1 else ('s' if x in(5,10) or x==14 or yy in(14,37) else 't')
            pon(im,x,y,k)
    cx,cy=cerrojo;y0=24-sube+cy
    m=['KKKKKKKKKK','KggggggggK','KgccccccgK','KccKKKKccK','KccKKKKccK','KccccccccK','KKKKKKKKKK']
    for j,f in enumerate(m):
        for i,k in enumerate(f):
            x,y=3+i+cx,y0+j
            if 0<=x<AN and 0<=y<AL and arco(x,y):pon(im,x,y,k)
    return im
def luz():
    im=nuevo()
    for y in range(AL):
        for x in range(AN):
            if not arco(x,y):continue
            borde=not all(0<=x+a<AN and arco(x+a,y+b) for a,b in((1,0),(-1,0),(0,-1)))
            r=((x-7.5)/6)**2+((y-28)/17)**2
            pon(im,x,y,'K' if borde else ('p' if r<1 else 'o'))
    return im
def abrir(i):
    if i==0:return hoja_puerta(0,(2,-3))                # el cerrojo salta
    im=luz();h=hoja_puerta((18,34)[i-1],(2,-3));im.alpha_composite(h);return im
def todos():
    d={'puerta_sala_abierta_1':reja(4),'puerta_sala_cerrada_1':reja(47),'puerta_salida_cerrada_1':hoja_puerta(),'puerta_salida_abierta_1':luz()}
    for i,b in enumerate((14,27,40),1):d[f'puerta_sala_cerrar_{i}']=reja(b)
    for i in range(3):d[f'puerta_salida_abrir_{i+1}']=abrir(i)
    return d
def hacer():
    mal=[]
    for n,im in todos().items():
        f=AQUI/f'{n}.png';im.save(f);mal+=control(f,(AN,AL),None)
    return mal
def mapa_n3():
    return (T.RAIZ/'niveles/N3.txt').read_text(encoding='utf8').split('mapa:\n')[1].splitlines()
def sala(sobre,c0=79,c1=102):
    f0,f1=4,19;im=B.F.escena(600,0,terreno=False).convert('RGBA').resize((320,240))
    lienzo=Image.new('RGBA',((c1-c0+1)*N,(f1-f0)*N))
    for x in range(0,lienzo.width,320):lienzo.paste(im,(x,0))
    filas=[''.join(c if c in '#%~' else '.' for c in r[c0-1:c1]) for r in mapa_n3()[f0:f1]]
    t=T.montar(filas,0,cielo=B.F.HUECO,ox=c0-1).convert('RGBA')
    t.putdata([(0,0,0,0) if q[:3]==C(B.F.HUECO) else q for q in t.get_flattened_data()]);lienzo.alpha_composite(t)
    for s,x,y in sobre:lienzo.alpha_composite(s,(x-(c0-1)*N,y-f0*N))
    return lienzo.convert('RGB')
def puerta(n,col):return (Image.open(AQUI/f'{n}.png').convert('RGBA'),(col-1)*N,13*N+1)
def quien(im,col,dx=0):return (im,(col-1)*N+8-im.width//2+dx,16*N-im.height+1)
def hoja():
    h=Image.new('RGB',(1660,3000),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    d.text((20,10),'Puertas, intento 1. A tamaño real (x2) salvo donde se dice. Columnas 79 a 102 de N3, fondo provisional',font=f,fill=INK)
    y=40
    def pon_(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y));return y+b.height
    R=lambda:T.heroe('rebe','correr_2');J=lambda:T.heroe('josem','correr_2')
    ce=Image.open(AQUI.parents[1]/'enemigos/cebolla/cebolla1_quieto_1.png').convert('RGBA')
    ri=Image.open(AQUI.parents[1]/'enemigos/cebolla/cebolla_rinde_hablar_1.png').convert('RGBA')
    E=(('Los héroes entrando, con la reja abierta',[puerta('puerta_sala_abierta_1',81),puerta('puerta_salida_cerrada_1',100),quien(R(),82),quien(J(),80)]),
       ('La reja cerrada detrás de ellos; la cebolla en su sitio y la salida cerrada detrás de ella',[puerta('puerta_sala_cerrada_1',81),puerta('puerta_salida_cerrada_1',100),quien(ce,98,-10),quien(R(),87),quien(J(),84)]),
       ('La cebolla rendida a un lado y la salida abierta',[puerta('puerta_sala_cerrada_1',81),puerta('puerta_salida_abierta_1',100),quien(ri,94),quien(R(),89),quien(J(),86)]))
    for t,s in E:
        d.text((20,y),t,font=f,fill=INK);y+=24;im=sala(s);y2=pon_(im,20,y);pon_(B.gris(im),20+im.width*2+16,y);y=y2+16
    d.text((20,y),'Los fotogramas x4: reja abierta, cerrar 1 a 3, cerrada; salida cerrada, abrir 1 a 3, abierta',font=f,fill=INK);y+=26
    x=20
    for n in('sala_abierta_1','sala_cerrar_1','sala_cerrar_2','sala_cerrar_3','sala_cerrada_1','salida_cerrada_1','salida_abrir_1','salida_abrir_2','salida_abrir_3','salida_abierta_1'):
        im=Image.open(AQUI/f'puerta_{n}.png').convert('RGBA');c=Image.new('RGBA',(AN,AL),C('85607F')+(255,));c.alpha_composite(im);pon_(c.convert('RGB'),x,y,4);x+=AN*4+12
    y+=AL*4+16
    h.crop((0,0,1660,y)).save(AQUI/'hoja_puertas.png')
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
