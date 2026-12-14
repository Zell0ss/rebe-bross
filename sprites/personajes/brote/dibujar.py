"""Brote: junta las capas de Blender, pinta hojas y cara, pasa el control y monta la hoja.
`blender -b --python modelo.py` y después `python dibujar.py`."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun'),str(AQUI.parents[1]/'terreno')]
from PIL import Image,ImageDraw,ImageFont
from reducir import reducir,control,C,INK,PAL
import bloques as B
PERMITE='2B1408 3C8582 7DB8A8 23585C F3DDB3 DDB98A 8C9A3E BFC668 5C6B2A FFF4DC EE8A6A'
COL=dict(K=INK,l=C('BFC668'),m=C('8C9A3E'),s=C('5C6B2A'),w=C('FFF4DC'),r=C('EE8A6A'))

def pix(im,x0,y0,mapa):
    q=im.load()
    for y,f in enumerate(mapa.split()):
        for x,c in enumerate(f):
            if c!='.':q[x0+x,y0+y]=(*COL[c],255)

# en uve, y abiertas al soltar el aire; la última fila es el tallo, sobre la coronilla
HOJAS=((5,1,'.KKK.......KKK. KlllKK...KKllmK KlmmmmK.KmmmmsK .KKsssmKmsssKK. ...KKKKsKKKK... ......KmK......'),
       (4,2,'.KKKK.......KKKK. KllllKK...KKlllmK KmmmmmmK.KmmmmmsK .KKKsssmKmsssKKK. ....KKKKsKKKK....'))
def cara(im,mirada=0,abierta=False):
    # ojos grandes, con su punto de luz; de reojo, el blanco asoma por el lado de los héroes y la pupila se va al otro
    for x in(8,14):pix(im,x,12,'.KK. KKww KKww .KK.' if mirada else '.KK. KwKK KKKK .KK.')
    pix(im,7,16,'rr');pix(im,17,16,'r')
    if abierta:pix(im,11,17,'KKKK KrrK .KK.')
    else:pix(im,11,17,'K..K .KK.')

CAPAS={}
def capa(n):
    if n not in CAPAS:CAPAS[n]=reducir(AQUI/'renders'/f'{n}.png','fuera',PERMITE)
    return CAPAS[n]
def pose(aletas,hojas,mirada=0,abierta=False):
    im=Image.new('RGBA',(24,32))
    for n in((f'aleta_i_{aletas}','cuerpo',f'aleta_d_{aletas}')if aletas=='quieta' else('cuerpo','aleta_i_junta','aleta_d_junta')):
        im.alpha_composite(capa(n))
    x,y,m=HOJAS[hojas];pix(im,x,y,m);cara(im,mirada,abierta);return im
def respira(im,corte=27):
    """Todo lo de encima de los pies baja 1 px."""
    o=im.copy();o.paste((0,0,0,0),(0,0,24,corte+1));o.alpha_composite(im.crop((0,0,24,corte)),(0,1));return o

def fotogramas():
    return dict(quieto=[pose('quieta',0),respira(pose('quieta',1))],
                hablar=[pose('junta',0),pose('junta',0,abierta=True),pose('junta',0,mirada=-2),pose('junta',0,abierta=True)])
def hacer():
    mal=[]
    for a,L in fotogramas().items():
        for i,im in enumerate(L,1):
            f=AQUI/f'brote_{a}_{i}.png';im.save(f);mal+=control(f,(24,32),PERMITE)
            px=im.load()
            if not any(px[x,31][3] for x in range(24)) or any(px[x,0][3] for x in range(24)):mal.append(f'{f.name}: pies fuera de la penúltima fila')
    return mal

def escena(brote,volteado=True,lados=(-3,3)):
    s=brote.transpose(Image.FLIP_LEFT_RIGHT) if volteado else brote
    pie=lambda c:((c-1)*16+8,16*16)
    h=B.heroe
    # Rebeca a la izquierda y Josem a la derecha, mirando a Brote
    jo=h('josem','quieto_1',412+lados[1],16);jo=(jo[0].transpose(Image.FLIP_LEFT_RIGHT),jo[1],jo[2])
    return B.tramo(403,418,9,19,[(s,pie(412)[0]-12,pie(412)[1]-31),h('rebe','quieto_1',412+lados[0],16),jo])
def hoja():
    F=fotogramas()
    h=Image.new('RGB',(1100,1400),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None)
    d.text((20,10),'Lote 3, Brote, intento 2. A tamaño real (x2) salvo donde se dice. En movimiento: hoja_brote.gif',font=f,fill=INK)
    d.text((20,40),'Columna 412: quieto, y la misma escena en grises',font=f,fill=INK)
    v=escena(F['quieto'][0]);pon(v,20,64);pon(B.gris(v),560,64)
    y=64+v.height*2+14;d.text((20,y),'Hablando, y sin voltear (mirando a la derecha)',font=f,fill=INK);y+=24
    pon(escena(F['hablar'][1]),20,y);pon(escena(F['hablar'][2],False),560,y);y+=v.height*2+14
    d.text((20,y),'quieto 1 y 2; hablar 1 a 4 (x6)',font=f,fill=INK);y+=26
    x=20
    for im in F['quieto']+F['hablar']:pon(im,x,y,6);x+=160+(20 if x==180 else 0)
    y+=32*6+16;d.text((20,y),'El modelo',font=f,fill=INK)
    k=Image.open(B.T.RAIZ/'sprites/sketches/brote/brote.png').convert('RGB').crop((260,190,540,480)).resize((224,232))
    h.paste(k,(20,y+24));h.crop((0,0,1100,y+270)).save(AQUI/'hoja_brote.png')
def gif():
    F=fotogramas();fr=[]
    def fondo(im):
        v=escena(im).crop((80,70,190,160));return v.resize((v.width*4,v.height*4),0)
    for t in range(72):                                      # pasos de 1/24 s: 1,5 s quieto y 1,5 hablando
        fr.append(fondo(F['quieto'][(t//12)%2] if t<36 else F['hablar'][((t-36)//4)%4]))
    fr[0].save(AQUI/'hoja_brote.gif',save_all=True,append_images=fr[1:],duration=42,loop=0)
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja();gif()
