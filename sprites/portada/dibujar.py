"""Título de la portada, ficha docs/arte/fichas/titulo.md. Letras propias, sin fuente.
`python dibujar.py` escribe titulo_portada.png, pasa el control y monta hoja_titulo.png."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parent/'comun'),str(AQUI.parent/'terreno')]
from PIL import Image,ImageDraw,ImageFont
from reducir import control,C,INK
import bloques as B
PERMITE='2B1408 4A2A1A 6E4630 FFF4DC F3DDB3 DDB98A 9C2F2A EE8A6A'
AN,AL,BASE=224,64,54                      # lienzo y fila de apoyo (la primera que ya no es letra)
ALTA,BAJA,HUECO,PALABRAS=36,26,2,10

# ---------- las letras: cajas redondeadas que suman (+) o quitan (-) ----------
def caja(M,x0,y0,x1,y1,r=(0,0,0,0),v=True):
    """Esquinas r: arriba-izq, arriba-der, abajo-der, abajo-izq. x1 e y1 incluidos."""
    for y in range(y0,y1+1):
        for x in range(x0,x1+1):
            fuera=False
            for rad,cx,cy,dx,dy in((r[0],x0+r[0],y0+r[0],-1,-1),(r[1],x1+1-r[1],y0+r[1],1,-1),(r[2],x1+1-r[2],y1+1-r[2],1,1),(r[3],x0+r[3],y1+1-r[3],-1,1)):
                px,py=x+.5-cx,y+.5-cy
                if rad and px*dx>0 and py*dy>0 and px*px+py*py>rad*rad:fuera=True
            if not fuera:
                if v:M.add((x,y))
                else:M.discard((x,y))
def quita(M,*a,**k):caja(M,*a,v=False,**k)

def R():
    M=set();caja(M,0,0,6,35,(2,0,2,2));caja(M,0,0,23,21,(2,10,10,0))
    for y in range(18,36):                                   # pata
        x=9+round((y-18)*.55);caja(M,x,y,x+8,y,(0,0,0,0))
    quita(M,24,34,30,35);quita(M,8,7,16,14,(1,4,4,1));return M,26
def Be():
    M=set();caja(M,0,0,6,35,(2,0,0,2));caja(M,0,0,21,19,(2,9,8,0));caja(M,0,15,23,35,(0,9,10,2))
    quita(M,8,7,14,13,(1,3,3,1));quita(M,8,22,16,28,(1,3,3,1));return M,24
def b():
    M=set();caja(M,0,0,6,35,(2,3,0,2));caja(M,0,10,20,35,(0,10,11,2));quita(M,7,17,13,28,(3,3,3,3));return M,21
def e():
    M=set();caja(M,0,0,20,25,(10,10,3,10))
    quita(M,6,6,14,11,(3,3,0,0));quita(M,6,16,20,19);quita(M,19,20,20,20);return M,21
def r():
    M=set();caja(M,0,0,6,25,(2,0,2,2));caja(M,0,0,15,11,(2,9,3,0));quita(M,7,9,9,11,(3,0,0,0));return M,16
def o():
    M=set();caja(M,0,0,20,25,(10,10,10,10));quita(M,7,7,13,18,(3,3,3,3));return M,21
def s():
    M=set();caja(M,0,0,18,15,(8,4,6,6));caja(M,0,10,18,25,(6,7,8,5))
    quita(M,7,6,18,9,(2,0,0,2));quita(M,0,16,11,19,(0,2,2,0));return M,19

# nata: (columna, cuánto cuelga de más, ancho) de cada gota, a distinta altura y sin entrar en los huecos
GOTAS=[((1,9,4),(19,4,3)),((1,5,3),(16,1,3)),((1,12,4),(14,2,3)),((2,2,3),(15,6,3)),
       ((1,6,4),(18,2,3)),((1,10,4),),((3,3,3),(15,7,3)),((2,4,3),(14,1,3)),((1,2,3),(15,5,3))]
PALABRA=((R,e,b,e),(Be,r,o,s,s))

def letras():
    L=[];x=0
    for palabra in PALABRA:
        for i,f in enumerate(palabra):
            M,an=f();al=max(y for _,y in M)+1;L.append((M,x,BASE-al,an,al));x+=an+HUECO
        x+=PALABRAS-HUECO
    ancho=x-PALABRAS;x0=(AN-ancho)//2
    return [(M,x+x0,y,an,al) for M,x,y,an,al in L],ancho

def nata(px,M,x0,y0,gotas):
    """Capa de 4 px desde 2 px por encima de la letra; las gotas bajan más. Fuera de la letra solo pinta por arriba."""
    tapa={}
    for x in {x for x,_ in M}:
        y=min(j for i,j in M if i==x)
        if y<=6:tapa[x]=y
    cuelga={x:2 for x in tapa}
    for gx,largo,an in gotas:
        for k in range(an):
            if gx+k in cuelga:cuelga[gx+k]=2+largo-(1 if k in(0,an-1) else 0)
    for x,y in tapa.items():
        fin=y+cuelga[x];ultimo=None
        for j in range(y-2,fin+1):
            if j>=y and (x,j) not in M:break
            px[x0+x,y0+j]=(*C('FFF4DC' if j<=y else 'F3DDB3'),255);ultimo=j
        if ultimo is None:continue
        px[x0+x,y0+ultimo]=(*C('DDB98A'),255)
        if (x,ultimo+1) in M:px[x0+x,y0+ultimo+1]=(*INK,255)

def guinda(px,cx,cy):
    for y in range(-5,6):
        for x in range(-5,6):
            if x*x+y*y<=27:px[cx+x,cy+y]=(*C('9C2F2A'),255)
    for x,y in((-3,-2),(-2,-3),(-2,-2),(-1,-3)):px[cx+x,cy+y]=(*C('EE8A6A'),255)

def fuera_de(px):
    """Lo transparente que se alcanza desde el borde: los huecos de las letras no cuentan."""
    visto={(0,0)};cola=[(0,0)]
    while cola:
        x,y=cola.pop()
        for a,b in((1,0),(-1,0),(0,1),(0,-1)):
            q=(x+a,y+b)
            if 0<=q[0]<AN and 0<=q[1]<AL and q not in visto and not px[q][3]:visto.add(q);cola.append(q)
    return visto
def rodea(im,col,solo_fuera=False):
    px=im.load();op={(x,y) for x in range(AN) for y in range(AL) if px[x,y][3]};vale=fuera_de(px) if solo_fuera else None
    for x,y in{(x+a,y+b) for x,y in op for a,b in((1,0),(-1,0),(0,1),(0,-1))}-op:
        if 0<=x<AN and 0<=y<AL and(vale is None or(x,y) in vale):px[x,y]=(*C(col),255)

def titulo(halo=True):
    im=Image.new('RGBA',(AN,AL));px=im.load();L,_=letras()
    for (M,x0,y0,an,al),gotas in zip(L,GOTAS):
        for x,y in M:
            # bisel de onza: una línea clara a 1 px del canto de arriba y de la izquierda
            luz=(x-1,y) in M and (x,y-1) in M and((x-2,y) not in M or (x,y-2) not in M)
            px[x0+x,y0+y]=(*C('6E4630' if luz else '4A2A1A'),255)
    # guinda sobre la R, con su contorno antes de la nata de delante
    M,x0,y0,an,al=L[0];g=Image.new('RGBA',(AN,AL));guinda(g.load(),x0+11,y0-6);rodea(g,'2B1408')
    for (M_,x_,y_,*_),gotas in zip(L,GOTAS):nata(px,M_,x_,y_,gotas)
    im.alpha_composite(g);rodea(im,'2B1408')
    if halo:rodea(im,'FFF4DC',True)
    return im

def hacer():
    mal=[];f=AQUI/'titulo_portada.png';titulo().save(f);mal+=control(f,(AN,AL),PERMITE)
    caja_=Image.open(f).getbbox();_,ancho=letras()
    print('nombre:',ancho,'px de ancho; dibujo',caja_)
    if caja_[0]<=0 or caja_[2]>=AN or caja_[1]<=0:mal.append('el título toca el borde del lienzo')
    return mal

# ---------- la portada, montada como escenas/portada.gd ----------
def portada(tit,recorrido=0,pasos=0):
    cx=int(3060+recorrido);im=B.F.escena(cx,96,terreno=False).convert('RGB')
    suelo=B.T.montar(['.'*22]+['#'*22]*2,0,cielo='7DB8A8',ox=int(recorrido//16)).convert('RGBA')
    suelo.putdata([(0,0,0,0) if q[:3]==C('7DB8A8') else q for q in suelo.get_flattened_data()])
    im.paste(suelo,(-int(recorrido%16),200-16),suelo)
    for n,x,k in(('rebe',130,0),('josem',186,2)):
        h=B.T.heroe(n,f'correr_{(pasos+k)%6+1}');im.paste(h,(x-h.width//2,200-h.height+1),h)
    y0=27;im.paste(tit,((320-AN)//2,y0),tit)
    d=ImageDraw.Draw(im);f=ImageFont.truetype('arialbd.ttf',12)
    d.text((160,106),'Pulsa B',font=f,fill=C('FFF4DC'),stroke_width=2,stroke_fill=INK,anchor='mm')
    return im
def hoja():
    h=Image.new('RGB',(1340,2400),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        z=im.resize((im.width*k,im.height*k),0);h.paste(z,(x,y),z if z.mode=='RGBA' else None)
    d.text((20,10),'Título de la portada, intento 1. A tamaño real (x2) salvo donde se dice. «Pulsa B» va imitado con otra letra',font=f,fill=INK)
    A,Bb=titulo(True),titulo(False)
    d.text((20,40),'A, con segundo contorno claro (la que entrego)',font=f,fill=INK);d.text((680,40),'B, solo contorno oscuro',font=f,fill=INK)
    pon(portada(A),20,64);pon(portada(Bb),680,64)
    y=64+480+14;d.text((20,y),'El Pirulí detrás de las letras, en dos sitios (A). El sol y las nubes son fijos: salen detrás en los tres momentos',font=f,fill=INK);y+=24
    pon(portada(A,500,2),20,y);pon(portada(A,1100,4),680,y)
    y+=494;d.text((20,y),'En grises: A y B',font=f,fill=INK);y+=24
    pon(B.gris(portada(A,500,2)),20,y);pon(B.gris(portada(Bb,500,2)),680,y)
    y+=494;d.text((20,y),'x6',font=f,fill=INK);y+=24
    c=Image.new('RGB',(AN,AL),C('F6B680'));c.paste(A,(0,0),A);pon(c,0,y,6)
    h.crop((0,0,1340,y+AL*6+10)).save(AQUI/'hoja_titulo.png')
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
