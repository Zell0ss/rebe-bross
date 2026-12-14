"""Carteles, ficha docs/arte/fichas/cartel.md, píxel a píxel. `python dibujar.py` escribe los PNG, pasa el control y la hoja."""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun'),str(AQUI.parents[1]/'terreno')]
from PIL import Image,ImageDraw,ImageFont
from reducir import control,C,INK
import bloques as B
PERMITE='2B1408 F3DDB3 FFF4DC 6E4630 4A2A1A C97A28 E8A33D 553A5C 23585C 9C2F2A FBD9A8 F6B680 94684A'
COL={k:C(v) for k,v in dict(K='2B1408',c='F3DDB3',w='FFF4DC',h='6E4630',d='4A2A1A',p='C97A28',P='E8A33D',u='553A5C',t='23585C',
                            R='9C2F2A',f='FBD9A8',F='F6B680',H='94684A').items()}

def pix(im,x0,y0,mapa,col=None):
    q=im.load()
    for y,f in enumerate(mapa.split()):
        for x,ch in enumerate(f):
            if ch!='.':q[x0+x,y0+y]=(*COL[col or ch],255)
def caja(im,x0,y0,x1,y1,col):
    q=im.load()
    for x in range(x0,x1+1):
        for y in range(y0,y1+1):q[x,y]=(*COL[col],255)

# caras de 11x11, dibujadas para este tamaño
REBECA='...KKKKK... .KKhHHhhKK. KhHHhhhhhhK KhhffffffhK KhtttftttdK KhtwKtwKtdK KhfttfttfdK KhffffffFdK KhfRwwwRfdK KhKfFFFfKdK .KK.KKK.KK.'
JOSEM= '...KKKKK... .KKwwfffKK. .KwfffffFK. KfhhfffhhfK KftttftttfK KttwKtwKttK KffttfttffK KhfffffffhK KhhhKKKhhdK .KhhhhhhdK. ..KKKKKKK..'
LETRA=dict(B='####. #...# #...# ####. #...# #...# ####.',A='.###. #...# #...# ##### #...# #...# #...#')

def boton(im,x,y,letra,color):
    pix(im,x,y,'...KKKKK... .KK#####KK. .K#######K. K#########K K#########K K#########K K#########K K#########K .K#######K. .KK#####KK. ...KKKKK...'.replace('#',color))
    pix(im,x+3,y+2,LETRA[letra],'w')
def boton_r1(im,x,y):
    pix(im,x,y+1,'..KKKKKKK.. .KdddddddK. KdddddddddK KdddddddddK KdddddddddK KdddddddddK KdddddddddK .KdddddddK. ..KKKKKKK..')
    pix(im,x+2,y+3,'##. #.# ##. #.# #.#','w');pix(im,x+6,y+3,'.#. ##. .#. .#. ###','w')

def tabla():
    im=Image.new('RGBA',(48,40))
    # palo de barquillo
    caja(im,21,24,26,38,'K');caja(im,22,25,25,37,'p')
    for y in range(25,38):
        for x in range(22,26):
            if (x+y)%4==0 or x==22:pix(im,x,y,'P')
    # tabla: tinta, marco de chocolate y crema
    caja(im,2,3,45,24,'K');caja(im,1,4,46,23,'K')
    caja(im,2,4,45,23,'h');caja(im,2,23,45,23,'d');caja(im,45,4,45,23,'d')
    caja(im,3,5,44,22,'c');caja(im,3,5,44,5,'w');caja(im,3,5,3,22,'w')
    return im
def salto():
    im=tabla();boton(im,12,8,'B','d')
    pix(im,27,7,'....#.... ...###... ..#####.. .#######. ######### ...###... ...###... ...###... ...###... ...###... ...###... ...###...','R')
    return im
def cambio():
    im=tabla();pix(im,3,8,REBECA);pix(im,34,8,JOSEM);boton_r1(im,18,8)
    pix(im,15,11,'..# .## ### .## ..#','R');pix(im,29,11,'#.. ##. ### ##. #..','R')
    return im
def doble():
    im=tabla();pix(im,3,8,REBECA);boton(im,15,8,'B','u');boton(im,27,8,'B','u')
    flecha='..#.. .###. ##### .###. .###. .###.'
    pix(im,39,7,flecha,'R');pix(im,39,15,flecha,'R')
    return im
def carga():
    im=tabla();pix(im,4,8,JOSEM);boton(im,17,8,'A','t')
    # flecha gruesa
    pix(im,30,8,'.......#..... .......##.... .......###... ############. ############# ############# ############# ############. .......###... .......##.... .......#.....','R')
    return im
CARTELES=dict(salto=(salto,8),cambio=(cambio,88),doble=(doble,96),carga=(carga,119))

def hacer():
    mal=[]
    for n,(arma,_) in CARTELES.items():
        f=AQUI/f'cartel_{n}.png';arma().save(f);mal+=control(f,(48,40),PERMITE)
        s=Image.open(f).load()
        if not any(s[x,38][3] for x in range(48)) or any(s[x,39][3] for x in range(48)):mal.append(f'{f.name}: el palo no acaba en la penúltima fila')
    return mal
def hoja():
    h=Image.new('RGB',(1320,1500),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    def pon(im,x,y,k=2):
        b=im.resize((im.width*k,im.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None)
    d.text((20,10),'Lote 4, carteles, intento 1. A tamaño real (x2) salvo donde se dice. Columnas 8, 88, 96 y 119',font=f,fill=INK)
    y=40;vistas=[]
    for i,(n,(arma,col)) in enumerate(CARTELES.items()):
        s=Image.open(AQUI/f'cartel_{n}.png').convert('RGBA')
        suelo=next(f_ for f_ in range(10,24) if B.T.MAPA[f_][col-1] in '#%')
        quien='josem' if n=='carga' else 'rebe'
        v=B.tramo(col-7,col+9,suelo-9,suelo+2,[(s,(col-1)*16+8-24,suelo*16-39),B.heroe(quien,'correr_2',col+2,suelo,4)])
        vistas.append(v);pon(v,20+(i%2)*(v.width*2+16),y+(i//2)*(v.height*2+16))
    y+=2*(vistas[0].height*2+16)
    d.text((20,y),'Con un héroe delante, y en grises',font=f,fill=INK);y+=24
    s=Image.open(AQUI/'cartel_cambio.png').convert('RGBA')
    v=B.tramo(85,92,8,19,[(s,87*16+8-24,16*16-39),B.heroe('josem','correr_1',88,16,9)]);pon(v,20,y);pon(B.gris(vistas[1]),300,y);y+=v.height*2+16
    d.text((20,y),'x6',font=f,fill=INK);y+=24
    for i,n in enumerate(CARTELES):pon(Image.open(AQUI/f'cartel_{n}.png').convert('RGBA'),20+(i%4)*300,y,6)
    h.crop((0,0,1320,y+260)).save(AQUI/'hoja_cartel.png')
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
