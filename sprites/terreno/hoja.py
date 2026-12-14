"""Control automático, montaje de prueba y hoja del lote «terreno». `python hoja.py` escribe hoja_terreno.png y .gif."""
from pathlib import Path
import io,subprocess,sys
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI))
from PIL import Image,ImageDraw,ImageFont
from dibujar import piezas,N,C
from figura import PAL,RAIZ
P=piezas()
PIDE=dict(suelo=dict(interior=2,arriba=2,arriba_fin_izquierda=1,arriba_fin_derecha=1,abajo=1,izquierda=1,derecha=1),
          bizcocho=dict(interior=2,arriba=1,abajo=1,izquierda=1,derecha=1,romper=4),caramelo=dict(superficie=4,interior=2,burbuja=4,salpicadura=4))
GRANDE=('romper','salpicadura')
def viejas(commit='bd70c31'):
    """Las piezas del intento 1, sacadas de su commit, para comparar."""
    V={'suelo':P['suelo']}
    for n in('bizcocho','caramelo'):
        V[n]={}
        for p,t in PIDE[n].items():
            if p=='burbuja':continue
            F=[f'sprites/terreno/{n}/{n}_{p}_{i+1}.png' if t>1 else f'sprites/terreno/{n}/{n}_{p}.png' for i in range(t)]
            V[n][p]=[Image.open(io.BytesIO(subprocess.check_output(['git','show',f'{commit}:{f}'],cwd=RAIZ))).convert('RGBA') for f in F]
    return V
def control():
    mal=[]
    for n,v in PIDE.items():
        for p,t in v.items():
            F=[AQUI/n/(f'{n}_{p}_{i+1}.png' if t>1 else f'{n}_{p}.png') for i in range(t)]
            hay=len([f for f in(AQUI/n).glob(f'{n}_{p}*.png') if f.stem in(f'{n}_{p}',*(f'{n}_{p}_{i}' for i in range(1,10)))])
            if hay!=t:mal.append(f'{n} {p}: hay {hay}, pide {t}')
            for f in F:
                s=Image.open(f).convert('RGBA');m=32 if p in GRANDE else N
                if s.size!=(m,m):mal.append(f'{f.name}: mide {s.size}')
                px={q for _,q in s.getcolors()}
                if {a for *_,a in px}-{0,255}:mal.append(f'{f.name}: transparencias a medias')
                if {q[:3] for q in px if q[3]}-set(PAL):mal.append(f'{f.name}: colores de fuera')
                if p=='interior' and {a for *_,a in px}!={255}:mal.append(f'{f.name}: agujeros')
                if p=='superficie' and any(s.getpixel((x,y))[3]==0 for x in range(N) for y in range(4,N)):mal.append(f'{f.name}: líquido con agujeros')
    for v in P['bizcocho']['interior']:          # las grietas cruzan el borde por el mismo sitio
        q=v.load();g=C('4A2A1A')
        if not all(q[k][:3]==g for k in((5,0),(5,15),(0,9),(15,9))):mal.append('bizcocho: la grieta no casa con el vecino')
    return mal
def azar(x,y,n):return (x*73856093^y*19349663)%n
def montar(filas,paso=0,detras=(),delante=(),cielo='FBD9A8',ox=0,P=P):
    """Pinta un mapa con la regla del juego: interior y, encima, los bordes hacia lo que no sea del mismo material.
    Bajo el caramelo el suelo no lleva nata: ahí no se pisa.
    paso: pasos de 1/60 s. detras/delante: (sprite, x, y) en px. ox: columna del mapa, para el tablero."""
    al,an=len(filas),len(filas[0]);im=Image.new('RGB',(an*N,al*N),C(cielo))
    L=lambda x,y:filas[min(max(y,0),al-1)][min(max(x,0),an-1)]
    def pon(s,x,y):im.paste(s,(x*N,y*N),s)
    for s,x,y in detras:im.paste(s,(x,y),s)
    for y in range(al):
        for x in range(an):
            c=L(x,y)
            if c in '#%':
                m='suelo' if c=='#' else 'bizcocho';v=P[m];o=lambda dx,dy:L(x+dx,y+dy)!=c and not(dy==-1 and L(x,y-1)=='~')
                pon(v['interior'][(azar(x+ox,y,17)==0 and not o(0,-1)) if m=='suelo' else (x+ox+y)%2],x,y)
                if o(0,-1):pon(v['arriba'][azar(x+ox,y,2) if m=='suelo' else 0],x,y)
                for l,d in(('izquierda',(-1,0)),('derecha',(1,0)),('abajo',(0,1))):
                    if o(*d):pon(v[l][0],x,y)
                if m=='suelo' and o(0,-1):
                    if o(-1,0):pon(v['arriba_fin_izquierda'][0],x,y)
                    if o(1,0):pon(v['arriba_fin_derecha'][0],x,y)
            if c=='~':pon(P['caramelo']['superficie'][paso//10%4] if L(x,y-1)!='~' else P['caramelo']['interior'][paso//20%2],x,y)
    if 'burbuja' in P['caramelo']:                # en una de cada cuatro casillas más o menos, y a destiempo
        for y in range(al):
            for x in range(an):
                k=(paso//10+(x+ox)*5)%12
                if L(x,y)=='~' and L(x,y-1)!='~' and (x+ox)%7 in(1,4) and k<4:
                    s=P['caramelo']['burbuja'][k];im.paste(s,(x*N,y*N-8),s)
    for s,x,y in delante:im.paste(s,(x,y),s)
    return im
def heroe(n,a):return Image.open(RAIZ/f'sprites/personajes/{n}/{n}_{a}.png').convert('RGBA')
CRO=Image.open(RAIZ/'sprites/enemigos/croissant/croissant_andar_1.png').convert('RGBA')
def sobre(s,col,fila,hundir=0):return (s,col*N-(s.width-N)//2,fila*N-s.height+1+hundir)      # pies 1 px dentro del contorno
MAPA=(RAIZ/'niveles/N1.txt').read_text(encoding='utf8').split('mapa:\n')[1].splitlines()
def trozo(c0,c1,f0,f1):
    """Columnas contadas desde 1, como en el mapa. Lo que aún no tiene dibujo (letras) se queda en aire."""
    return [''.join(c if c in '#%~' else '.' for c in f[c0-1:c1]) for f in MAPA[f0:f1]]
RIO=MAPA[16].index('~',184)+1                                # primer caramelo desde R5, en columnas del mapa
CASOS=['........................','...#..........####......','...#....................','...#...#...........%....','...#...#..%%..%%%%.%....',
       '...#...#..%%..%%%%......','...#...#.%%%%.%%%%...#..','##########%%#.%%%%..##..','##########%%#######.###.','###################..###']
def rio(paso,n,ondas=0,P=P):
    """Un charco o río de n, con Josem hundido hasta la cintura."""
    f=['.'*(n+6)]*3+['###'+'~'*n+'###']*2;m=3+n//2
    sal=[]
    if ondas is not None:
        s=P['caramelo']['salpicadura'][ondas];sal=[(s,m*N-8,3*N+3-31)]
    return montar(f,paso,[sobre(heroe('josem','golpe_1'),m,3,17)],sal+[sobre(heroe('rebe','quieto_1'),1,3)],P=P)
PB=70                                        # paso en el que se ven burbujas en la hoja
def hoja():
    an,al=1544,2500;h=Image.new('RGB',(an,al),C('B893A4'));d=ImageDraw.Draw(h);T=PAL[0]
    try:f,g=(ImageFont.truetype('arial.ttf',k) for k in(17,13))
    except OSError:f=g=ImageFont.load_default(15)
    def pon(s,x,y,k):
        b=s.resize((s.width*k,s.height*k),0);h.paste(b,(x,y),b if b.mode=='RGBA' else None)
    d.text((20,10),'Lote «terreno», bizcocho y caramelo, intento 2; suelo, sin cambios. Todo a tamaño real (x2) salvo donde se dice',font=f,fill=T)
    d.text((20,38),'R4, columnas 116 a 162 de N1.txt. Lo que aún no tiene dibujo no sale',font=f,fill=T)
    r4=montar(trozo(116,162,7,20),0,[sobre(heroe('rebe','correr_1'),2,9),sobre(heroe('josem','carga_1'),12,9),sobre(CRO,30,9),sobre(heroe('rebe','salto_1'),22,6)],ox=115)
    pon(r4,20,62,2)
    y=62+r4.height*2+14;c0=RIO-5;r5f=trozo(c0,c0+17,9,20)
    d.text((20,y),f'R5, el río (columnas {c0} a {c0+17})',font=f,fill=T);d.text((620,y),'Casos: pared de 6, pilar de 1, baldas, bizcochos de 1x2 a 4x4, escalón y hoyo',font=f,fill=T)
    pon(montar(r5f,PB,[sobre(heroe('rebe','segundo_salto_1'),8,5),sobre(heroe('josem','quieto_1'),2,7)],ox=c0-1),20,y+24,2)
    casos=montar(CASOS,0,[sobre(heroe('josem','quieto_1'),5,7),sobre(CRO,1,7)]);pon(casos,620,y+24,2)
    y+=24+max(len(r5f),len(CASOS))*32+14
    d.text((20,y),'Charco de 3 y río de 9, con Josem hundido hasta la cintura (en movimiento, en el GIF)',font=f,fill=T);d.text((1000,y),'En grises',font=f,fill=T)
    pon(rio(PB,3,1),20,y+24,2);pon(rio(PB,9,2),340,y+24,2)
    G=montar(['..........','..%%..##..','..%%......','..%%...###','####~~####','####~~####']).convert('L').convert('RGB');pon(G,1000,y+24,2)
    y+=24+6*32+14;d.text((20,y),'Colores: intento 1 y nuevos, sobre los dos cielos',font=f,fill=T);y+=24
    m=['...........','.%%%%......','.%%%%......','.%%%%......','.%%%%......','######~~~~#','######~~~~#'];x=20
    for cielo in('FBD9A8','F6B680'):
        for Q,n in((viejas(),'intento 1'),(P,'nuevos')):
            pon(montar(m,PB,[sobre(heroe('josem','quieto_1'),5,5),sobre(CRO,9,3)],cielo=cielo,P=Q),x,y,2);d.text((x+6,y+4),n,font=g,fill=T);x+=374
    y+=34
    y+=24+6*32+14;d.text((20,y),'Piezas x4',font=f,fill=T);y+=26;x=20
    for n,v in P.items():
        for p,ims in v.items():
            if p in GRANDE:continue
            d.text((x,y),f'{n}',font=g,fill=T);d.text((x,y+14),p.replace('arriba_fin_','fin '),font=g,fill=T)
            for s in ims:pon(s,x,y+32,4);x+=70
            x+=14
            if x>an-160:x=20;y+=112
    y+=112;x=20
    for n,p in(('bizcocho','romper'),('caramelo','salpicadura')):
        d.text((x,y),f'{n} {p}, x4',font=g,fill=T)
        for s in P[n][p]:pon(s,x,y+18,4);x+=134
        x+=40
    y+=165;d.text((20,y),'Bocetos',font=f,fill=T);k=Image.open(RAIZ/'sprites/sketches/1797086293236.png').convert('RGB')
    for c,x,dy in(((205,130,762,226),20,24),((20,388,948,480),585,24),((20,770,400,862),20,126),((770,770,1130,862),410,126)):h.paste(k.crop(c),(x,y+dy))
    h.paste(Image.open(RAIZ/'sprites/sketches/1797086447307.png').convert('RGB').crop((15,355,1137,508)).resize((734,100)),(790,y+126))
    h.crop((0,0,an,y+235)).save(AQUI/'hoja_terreno.png')
def gif():
    """2 s a x2. Un fotograma son 2 pasos de 1/60 s (33 ms, que el GIF redondea a 30)."""
    fr=[];romp=P['bizcocho']['romper']
    for n in range(60):
        paso=n*2;im=Image.new('RGB',(24*N,11*N),C('FBD9A8'))
        s=paso//5%12;im.paste(rio(paso,9,s if s<4 else None),(0,0));im.paste(rio(paso,3,None),(15*N,0))
        roto=paso>=40;m=['.'*24]*4+['.........%%....%%.......' if not roto else '...............%%.......']*1+['#'*24]
        m=['.'*24]*3+[('.........%%....%%.......' if not roto else '...............%%.......')]*2+['#'*24]
        k=(paso-40)//4;tr=[(romp[k],x*N-8,y*N-8) for x in(9,10) for y in(3,4)] if roto and k<4 else []
        xj=min(paso*4,220)-N if paso<60 else 204
        pose='carga_%d'%(paso//4%2+1) if paso<55 else 'quieto_1'
        im.paste(montar(m,paso,[(heroe('josem',pose),xj-30 if paso<55 else 160,5*N-35)],tr),(0,5*N));fr.append(im)
    Q=Image.new('P',(1,1));Q.putpalette([v for c in PAL for v in c]+list(PAL[0])*(256-len(PAL)))
    fr=[v.quantize(palette=Q,dither=0).resize((v.width*2,v.height*2),0) for v in fr]
    fr[0].save(AQUI/'hoja_terreno.gif',save_all=True,append_images=fr[1:],duration=30,loop=0)
if __name__=='__main__':
    print('\n'.join(control()) or 'control: todo bien');hoja();gif()
