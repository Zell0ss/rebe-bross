"""Motor de poses de los héroes: una pose son ángulos y desplazamientos, un héroe son mapas de letras.
Ángulos en grados: 0 abajo, 90 delante (derecha), 180 arriba, -90 detrás. Necesita Pillow."""
from pathlib import Path
import math
from PIL import Image
RAIZ=Path(__file__).resolve().parents[2]
C=lambda h:tuple(int(h[i:i+2],16) for i in (0,2,4))
PAL=[C(c) for c in (RAIZ/'mundo/paleta.hex').read_text().split()]
AN,AL,OX=38,36,11                       # lienzo y origen del cuerpo
SUELO=34                                # fila de la suela; debajo va el contorno
CONTORNO=C('2B1408')
PIELES={'crema':('F3DDB3','DDB98A'),'cielo':('FBD9A8','F6B680')}     # base y sombra; los dos héroes usan la misma
PASOS=[(48,15),(15,-12),(-20,-35),(-32,-88),(12,-85),(55,-30)]   # muslo, espinilla de la carrera
BRAZOS=[-50,-25,15,50,30,-10]
mapa=lambda t:t.strip('\n').split('\n')
punta=lambda o,ang,l:(o[0]+math.sin(math.radians(ang))*l,o[1]+math.cos(math.radians(ang))*l)

def linea(p,a,b,col,g=2):
    n=max(abs(b[0]-a[0]),abs(b[1]-a[1]),1)*2
    for i in range(int(n)+1):
        x=a[0]+(b[0]-a[0])*i/n;y=a[1]+(b[1]-a[1])*i/n
        for dx in range(g):
            for dy in range(g):p[(round(x)+dx,round(y)+dy)]=col

def dibujar(h,oy,pierna,pierna2,brazo,brazo2,ox=OX,cabeza='normal',torso='normal',dc=(0,0),incl=0,
            dt=0,bufanda=(),encima=None,cadera=(0,0),planta=(0,0)):
    """h: héroe. pierna/brazo: los cercanos; pierna2/brazo2: los lejanos. brazo=(ángulo, ángulo[, largo, hombro x, mano dx, hombro y]).
    cadera: separación de cada pierna. planta: pie clavado en la línea del suelo (cercano, lejano).
    incl: inclinación del torso, en px de desplazamiento por fila. dc: cabeza. encima: mapa que tapa la cara."""
    T=h['colores'];p={}
    def pon(filas,x0,y0,sesgo=0):
        for y,r in enumerate(filas):
            for x,ch in enumerate(r):
                if ch!='.':p[(x0+x+round(sesgo*(len(filas)-1-y)),y0+y)]=T[ch]
    def pata(ang,col,sep,fijo):
        a,b=ang;o=(ox+7+sep,oy+22+dt);r=punta(o,a,4);q=punta(r,b,4)
        if fijo:q=(q[0],SUELO-2)
        linea(p,o,r,col,3);linea(p,r,q,col,2)
        x,y=round(q[0]),round(q[1])
        for i in range(4):p[(x+i,y+1)]=T['bota'];p[(x+i,y+2)]=T['bota2']
    def manga(b,col):
        a,c,l,hx,m,hy=(tuple(b)+(None,6,1,16)[len(b)-2:])[:6]
        l1,l2=(l,l) if l else (3.2,3)
        o=(ox+hx,oy+hy+dt);r=punta(o,a,l1);q=punta(r,c,l2);linea(p,o,r,col);linea(p,r,q,col)
        x,y=round(q[0]),round(q[1])
        for i in(0,1):
            for j in(0,1):p[(x+m+i,y+j)]=T['s']
    if brazo2:manga(brazo2,T['manga2'])
    pata(pierna2,T['pierna2'],cadera[1],planta[1])
    for x,y in bufanda:
        for d in(0,1):p[(ox+x,oy+y+d)]=T['y'] if d==0 else T['Y']
    pata(pierna,T['pierna'],cadera[0],planta[0])
    pon(h['torsos'][torso],ox,oy+13+dt,incl)
    pon(h['cabezas'][cabeza],ox+dc[0],oy+dc[1])
    if encima:pon(h['encima'][encima[0]],ox+encima[1],oy+encima[2])
    if brazo:
        b=dict(p);p.clear();manga(brazo,T['manga']);near=dict(p);p.clear();p.update(b)
        for x,y in near:                # separa el brazo del cuerpo
            for dx,dy in((1,0),(-1,0),(0,1)):
                k=(x+dx,y+dy)
                if k in p and k not in near and p[k] in h['separa']:p[k]=h['separa'][p[k]]
        p.update(near)
    im=Image.new('RGBA',(AN,AL));q=im.load()
    for x,y in p:
        for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
            if (x+dx,y+dy) not in p and 0<=x+dx<AN and 0<=y+dy<AL:q[x+dx,y+dy]=(*CONTORNO,255)
    for (x,y),c in p.items():
        if 0<=x<AN and 0<=y<AL:q[x,y]=(*c,255)
    im.fuera=[k for k in p if not(0<k[0]<AN-1 and 0<k[1]<AL-1)]
    return im

def carrera(h,f,alturas,**k):
    f%=6;g=(f+3)%6
    return dibujar(h,alturas[f],PASOS[f],PASOS[g],(BRAZOS[f],BRAZOS[f]+75),(BRAZOS[g],BRAZOS[g]+75),**k)

def guardar(carpeta,nombre,animaciones):
    for anim,ims in animaciones.items():
        tira=Image.new('RGBA',(AN*len(ims),AL))
        for i,s in enumerate(ims):
            s.save(carpeta/f'{nombre}_{anim}_{i+1}.png');tira.paste(s,(i*AN,0))
        if len(ims)>1:tira.save(carpeta/f'{nombre}_{anim}.png')
