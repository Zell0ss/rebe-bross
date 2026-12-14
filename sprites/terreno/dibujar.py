"""Terreno del Mundo Dulce: suelo, bizcocho y caramelo, en piezas de 16x16. `python dibujar.py` escribe los PNG.
Fichas: docs/arte/fichas/suelo.md, bizcocho.md y caramelo.md. Necesita Pillow."""
from pathlib import Path
import math,random,sys
from PIL import Image
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parent/'personajes'))
from figura import C
N=16
K,CH,BI=map(C,('2B1408','4A2A1A','6E4630'))            # contorno y junta, chocolate, bisel
AL1,AL2=C('94684A'),C('B98A5E')                         # almendra
N1,N2,N3=map(C,('FFF4DC','F3DDB3','DDB98A'))            # nata
B0,B1,B2,B3=map(C,('F3DDB3','FFD27A','E8A33D','C97A28'))  # bizcocho: luz, base, poros y sombra, corteza
G1,G2=C('6E4630'),C('4A2A1A')                           # grietas
R1,R2,R3,R4,R5=map(C,('CF5240','9C2F2A','EE8A6A','FFD27A','FFF4DC'))   # caramelo
def lienzo(n=N):return Image.new('RGBA',(n,n))
def pinta(im,puntos,col):
    q=im.load()
    for x,y in puntos:
        if 0<=x<im.width and 0<=y<im.height:q[x,y]=(*col,255)
def caja(im,x0,y0,x1,y1,col):pinta(im,[(x,y) for x in range(x0,x1+1) for y in range(y0,y1+1)],col)
def letras(im,x0,y0,txt,cols):
    for y,f in enumerate(txt.split()):
        for x,c in enumerate(f):
            if c!='.':pinta(im,[(x0+x,y0+y)],cols[c])

# ---------- suelo ----------
def suelo_interior(almendra=False):
    im=lienzo();caja(im,0,0,15,15,CH)
    for x in(0,8):
        for y in(0,8):
            caja(im,x+7,y,x+7,y+7,K);caja(im,x,y+7,x+7,y+7,K)      # junta
            caja(im,x+1,y+1,x+4,y+1,BI);pinta(im,[(x+1,y+2)],BI)   # brillo, solo en la esquina de la luz
    if almendra:letras(im,8,9,'.KKKK. KbbbaK KbaaaK .KKKK.',dict(K=K,a=AL1,b=AL2))
    return im
PERFIL=([5,5,5,6,8,8,6,5,5,5,5,6,6,5,5,5],[5,5,6,6,5,5,5,5,5,6,9,9,6,5,5,5])
def suelo_arriba(perfil):
    im=lienzo()
    for x,h in enumerate(perfil):
        caja(im,x,0,x,0,K);caja(im,x,1,x,2,N1);caja(im,x,3,x,h-1,N2);pinta(im,[(x,h)],N3);pinta(im,[(x,h+1)],K)
    return im
def suelo_fin(derecha):
    """Va encima de `arriba`: redondea el final de la nata. En un pilar de 1 caben los dos."""
    im=lienzo();letras(im,0,0,'KKKK KKnn Knnn Knmm Knmm Knmm Kmms KssK KKK.',dict(K=K,n=N1,m=N2,s=N3))
    return im.transpose(Image.FLIP_LEFT_RIGHT) if derecha else im
def suelo_borde(lado):
    im=lienzo()
    if lado=='izquierda':caja(im,0,0,0,15,K)
    if lado=='derecha':caja(im,15,0,15,15,K)
    if lado=='abajo':caja(im,0,14,15,15,K)
    return im

# ---------- bizcocho ----------
# Todas las grietas cruzan el borde en el mismo sitio (x=5 arriba y abajo, y=9 a los lados): siguen de un bloque a otro.
# En uno la grieta larga es vertical y en el otro horizontal, para que en tablero no salga una rejilla.
GRIETA=([[(5,0),(7,3),(5,6),(8,9),(6,12),(5,15)],[(0,9),(2,8),(3,10)],[(15,9),(13,10),(12,8)]],
        [[(0,9),(3,11),(6,8),(10,9),(12,7),(15,9)],[(5,0),(4,2),(5,4)],[(5,15),(6,13)]])
POROS=([(10,3),(1,11),(10,13)],[(8,2),(12,11),(0,4)]),([(2,2),(2,6),(13,6),(8,15),(11,0)],[(13,5),(1,14),(9,14),(6,5),(13,0)])   # grandes, pequeños
def segmento(a,b):
    n=max(abs(b[0]-a[0]),abs(b[1]-a[1]));return [(round(a[0]+(b[0]-a[0])*i/n),round(a[1]+(b[1]-a[1])*i/n)) for i in range(n+1)]
def bizcocho_interior(i):
    im=lienzo();caja(im,0,0,15,15,B1)
    g=[p for t in GRIETA[i] for a,b in zip(t,t[1:]) for p in segmento(a,b)]
    pinta(im,[(x,y-1) for x,y in g]+[(x-1,y) for x,y in g],B2)     # el trozo se hunde hacia la grieta
    for x,y in POROS[0][i]:letras(im,x,y,'.ee. eeee leel .ll.',dict(e=B2,l=B0))     # la luz da en el borde de abajo
    for x,y in POROS[1][i]:letras(im,x,y,'ee el',dict(e=B2,l=B0))
    larga=[p for a,b in zip(GRIETA[i][0],GRIETA[i][0][1:]) for p in segmento(a,b)]
    pinta(im,[(x+(i==0),y+(i==1)) for x,y in larga if 1<(y if i==0 else x)<14]+g,G1)     # la larga, de 2 px
    pinta(im,[(5,0),(5,15),(0,9),(15,9)]+[GRIETA[i][0][3]],G2)       # más oscuro solo en los cruces
    return im
def bizcocho_borde(lado):
    im=lienzo()
    if lado=='arriba':
        caja(im,0,0,15,0,K);caja(im,0,1,15,2,B3);pinta(im,[(x,3) for x in range(16) if x%5!=2],B2)     # corteza tostada
        pinta(im,[(5,1),(5,2),(5,3)],G1)
    if lado=='izquierda':caja(im,0,0,0,15,K)
    if lado=='derecha':caja(im,15,0,15,15,K)
    if lado=='abajo':
        caja(im,0,14,15,14,B2);caja(im,0,15,15,15,K)
        for x,a in((2,2),(10,3)):                            # migas
            caja(im,x-1,14,x+a,15,K);caja(im,x,13,x+a-1,13,K);caja(im,x,14,x+a-1,15,B1);pinta(im,[(x+a-1,15)],B2)
    return im
TROZOS=[('.KKKKKK. KllaaabK KlaabaaK KagaaabK KaaaabbK KbaabbgK .KKKKKK.',8,7),('.KKKKK. KllaabK KaagabK KaabbgK .KKKKK.',7,5),('.KKK. KlabK KabgK .KKK.',5,4)]
def bizcocho_romper(f):
    im=lienzo(32);cols=dict(K=K,l=B0,a=B1,b=B2,g=B3);rng=random.Random(7)
    for i in range(16):                                             # migas
        a=rng.uniform(0,2*math.pi);v=rng.uniform(.35,1);d=(7,11,14,15.5)[f]*v
        x,y=round(16+d*math.cos(a)),round(15-d*math.sin(a)+(0,0,2,4)[f])
        if f==3 and i%2:continue
        g=1 if f<3 else 0;caja(im,x,y,x+g,y+g,(B1,B2,B3)[i%3]);pinta(im,[(x+g,y+g)],B2)
    if f<3:
        t,w,h=TROZOS[f]                              # trozos: cuatro cuartos que se separan y encogen
        for i,a in enumerate((38,128,205,300)):
            r=(5,9,12.5)[f]+(0,1,1,-1)[i];a=math.radians(a);x,y=round(16+r*math.cos(a)-w/2),round(16-r*math.sin(a)-h/2+(0,0,2)[f])
            if i%2:t2=' '.join(q[::-1] for q in t.split())
            letras(im,x,y,t2 if i%2 else t,cols)
    return im

# ---------- caramelo ----------
def veta(im,y0,amp,fase,col,grosor=(1,2)):
    """Veta ondulada que encaja consigo misma a los lados; engorda en media onda."""
    for x in range(16):
        s=math.sin(2*math.pi*x/16+fase);y=round(y0+amp*s);g=grosor[math.cos(2*math.pi*x/16+fase)>.2]
        pinta(im,[(x,y+i) for i in range(g)],col)
def caramelo_superficie(f):
    im=lienzo();fase=lambda x:2*math.pi*(x/16-f/4)
    for x in range(16):
        y=2 if math.sin(fase(x))>0 else 3                          # 2 o 3 px por debajo del suelo
        caja(im,x,y,x,15,R1);caja(im,x,y,x,7+round(1.3*math.sin(fase(x)+1)),R3);pinta(im,[(x,y)],R4)
    pinta(im,[((3+4*f+i)%16,2) for i in(0,1)],R5)                  # brillo que viaja con la cresta
    pinta(im,[((8+4*f+i)%16,5) for i in range(4)],R4)              # reflejo de la onda
    veta(im,12,1.3,-math.pi*f/2+2,R3,(1,1))
    return im
def caramelo_interior(f):
    im=lienzo();caja(im,0,0,15,15,R1);d=f*math.pi/4
    veta(im,3,1.5,d,R3);veta(im,8,1.2,d+2.4,R2,(0,1));veta(im,12,1.5,d+4,R3,(1,1))
    return im
def caramelo_burbuja(f):
    """Suelta, para ponerla en alguna casilla y a destiempo. El lienzo va 8 px por encima de la casilla: su fila 10 es la superficie."""
    im=lienzo();c=dict(r=R3,R=R1,a=R4,b=R5)
    if f==0:letras(im,6,10,'.aa. arra',c)
    if f==1:letras(im,5,7,'..aa.. .arra. abrrRa arrrRa',c)
    if f==2:letras(im,3,4,'...aaa... .arrrrra. .arrrrRa. arbbrrrRa arbrrrrRa arrrrrRRa arrrrRRRa',c)
    if f==3:
        letras(im,2,9,'.a........a. araa....aara',c)
        for x,y in((2,5),(7,2),(12,4),(5,7),(10,7)):caja(im,x,y,x,y+1,R1);pinta(im,[(x,y)],R3)
    return im
def caramelo_salpicadura(f):
    """Base del lienzo = fila de la superficie. Corona que sube, se abre y cae."""
    im=lienzo(32)
    for x in range(32):                                            # corona
        d=abs(x-15.5);h=((7,9,5,0)[f]*max(0,1-((d-(3,6,9,0)[f])/3.2)**2)) if f<3 else 0
        if f<3 and d<(3,6,9)[f]:h=max(h,(3,4,2)[f])                # base entre los dos picos
        if h>=1:
            caja(im,x,31-round(h),x,31,R1);pinta(im,[(x,31-round(h))],R4)
            if h>3:caja(im,x,32-round(h),x,34-round(h),R3)
    caja(im,16-(6,9,12,9)[f],31,15+(6,9,12,9)[f],31,R3)
    for i,(v,alto) in enumerate(((-11,17),(-7,23),(-2,27),(3,25),(8,21),(12,15))):   # gotas
        t=(.18,.42,.68,.93)[f];x=round(15.5+v*(.35+t*.75));y=round(30-4*alto*t*(1-t))
        g=2 if f in(1,2) else 1
        caja(im,x,y,x+g-1,y+g,R1);pinta(im,[(x,y)],R4 if i%2 else R3)
    return im

def piezas():
    P={}
    P['suelo']=dict(interior=[suelo_interior(),suelo_interior(True)],arriba=[suelo_arriba(p) for p in PERFIL],
        arriba_fin_izquierda=[suelo_fin(False)],arriba_fin_derecha=[suelo_fin(True)],**{l:[suelo_borde(l)] for l in('abajo','izquierda','derecha')})
    P['bizcocho']=dict(interior=[bizcocho_interior(0),bizcocho_interior(1)],**{l:[bizcocho_borde(l)] for l in('arriba','abajo','izquierda','derecha')},
        romper=[bizcocho_romper(f) for f in range(4)])
    P['caramelo']=dict(superficie=[caramelo_superficie(f) for f in range(4)],interior=[caramelo_interior(f) for f in range(2)],
        burbuja=[caramelo_burbuja(f) for f in range(4)],salpicadura=[caramelo_salpicadura(f) for f in range(4)])
    return P
if __name__=='__main__':
    for n,v in piezas().items():
        for p,ims in v.items():
            for i,s in enumerate(ims):s.save(AQUI/n/(f'{n}_{p}_{i+1}.png' if len(ims)>1 else f'{n}_{p}.png'))
