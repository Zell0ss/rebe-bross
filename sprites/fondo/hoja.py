"""Control automático y hoja del fondo. `python hoja.py` escribe hoja_fondo.png y hoja_fondo.gif."""
from pathlib import Path
import importlib.util,math,sys
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parent/'personajes'))
from PIL import Image,ImageDraw,ImageFont
from figura import C,PAL,RAIZ
def carga(nombre,ruta):
    s=importlib.util.spec_from_file_location(nombre,ruta);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
F=carga('fondo_dibujar',AQUI/'dibujar.py');sys.path.insert(0,str(AQUI.parent/'terreno'));T=carga('terreno_hoja',AQUI.parent/'terreno/hoja.py')
N,AN,AL=16,320,240;P=F.piezas()
# capa: velocidad horizontal, velocidad vertical, fila de pantalla con la cámara arriba del todo (cámara y = 0)
CAPAS=dict(piruli=(.2,.1,41),lejos=(.2,.1,97),cerca=(.45,.2,130));PIRULI_X=872        # px desde el principio de la capa `lejos`
TAM=dict(cielo=(320,240),lejos=(640,120),piruli=(21,None),cerca=(640,110))
PERMITE=dict(cielo=('E88A5A','F6B680','FBD9A8','F3DDB3'),lejos=('85607F','B893A4'),piruli=('85607F','B893A4'),cerca=('5C6B2A','8C9A3E'))
def control():
    mal=[]
    for n,(an,al) in TAM.items():
        s=Image.open(AQUI/f'fondo_{n}.png').convert('RGBA');px={q for _,q in s.getcolors(1<<20)}
        if s.width!=an or (al and s.height!=al) or (n=='piruli' and s.height>110):mal.append(f'{n}: mide {s.size}')
        if {q[3] for q in px}-{0,255} or (n=='cielo' and {q[3] for q in px}!={255}):mal.append(f'{n}: transparencias')
        if {q[:3] for q in px if q[3]}-set(map(C,PERMITE[n])):mal.append(f'{n}: colores de fuera de la ficha')
        if n in('lejos','cerca'):
            alto=[next(y for y in range(al) if s.getpixel((x,y))[3]) for x in range(an)]
            if min(alto)==0:mal.append(f'{n}: se corta por arriba')
            if abs(alto[0]-alto[-1])>3:mal.append(f'{n}: no encaja consigo misma')
            if n=='lejos':print('lejos: cimas entre',min(alto),'y',max(alto),'| filas de pantalla con cámara 90:',min(alto)+88,max(alto)+88)
    return mal
def camara(px,py):
    """La de escenas/gimnasio.gd, con los 2 tiles hacia arriba del plan de la fase 2. px, py: pies del héroe."""
    an,al=len(T.MAPA[0])*N,len(T.MAPA)*N
    return min(max(round(px-AN/2),0),an-AN),min(max(round(py-14-AL/2-32),0),al-AL)
HUECO='7DB8A8'                                                    # color que el terreno no usa: se vuelve transparente
def escena(cx,cy,actores=(),paso=0,terreno=True):
    im=P['cielo'].convert('RGB')
    for n,(vx,vy,y0) in CAPAS.items():
        y=round(y0-cy*vy)
        if n=='piruli':im.paste(P[n],(round(PIRULI_X-cx*vx),y),P[n]);continue
        x=-round(cx*vx)%640-640
        while x<AN:im.paste(P[n],(x,y),P[n]);x+=640
        base=F.L1 if n=='lejos' else F.V1
        if y+P[n].height<AL:im.paste(base,(0,y+P[n].height,AN,AL))
    if terreno:
        c0,f0=max(0,cx//N-1),max(0,cy//N-1);t=T.montar(T.trozo(c0+1,c0+24,f0,min(24,f0+18)),paso,cielo=HUECO,ox=c0).convert('RGBA')
        t.putdata([(0,0,0,0) if q[:3]==C(HUECO) else q for q in t.get_flattened_data()]);im.paste(t,(c0*N-cx,f0*N-cy),t)
    for s,px,py in actores:im.paste(s,(round(px)-s.width//2-cx,round(py)-s.height+1-cy),s)
    return im
H=T.heroe;pie=lambda c,f:((c-1)*N+8,f*N)                          # columna contada desde 1; f: fila del suelo
def pantallas():
    L=[]
    def una(titulo,prota,otros,cam=None):
        s,c,f=prota;cx,cy=cam or camara(*pie(c,f));L.append((titulo,cx,cy,[(s,*pie(c,f))]+[(o,*pie(a,b)) for o,a,b in otros]))
    una('R4',(H('josem','carga_1'),122,16),[(H('rebe','correr_1'),118,16),(T.CRO,129,16)])
    una('R5, el río',(H('rebe','segundo_salto_1'),208,14),[(H('josem','quieto_1'),201,16),(T.CRO,216,16)])
    una('La balda de la cosa 2, cámara arriba',(H('rebe','quieto_1'),172,8),[(H('josem','salto_1'),168,11)])
    una('El banco, con el Pirulí',(H('josem','quieto_1'),219,16),[(H('rebe','correr_1'),215,16),(T.CRO,225,16)])
    una('Abajo: el escondite de R4',(H('josem','quieto_1'),138,19),[(T.CRO,134,16)])
    return L
def hoja(nota='intento 1'):
    h=Image.new('RGB',(2000,2000),C('F3DDB3'));d=ImageDraw.Draw(h);K=PAL[0]
    try:f=ImageFont.truetype('arial.ttf',17)
    except OSError:f=ImageFont.load_default(15)
    d.text((20,10),f'Fondo del nivel 1, {nota}. A tamaño real (x2)',font=f,fill=K)
    L=pantallas();E=[(t,escena(cx,cy,a)) for t,cx,cy,a in L]
    pos=[(20,62),(680,62),(1340,62),(20,582),(680,582)]
    for (t,e),(x,y) in zip(E,pos):d.text((x,y-24),t,font=f,fill=K);h.paste(e.resize((640,480),0),(x,y))
    x,y=1340,582;d.text((x,y-24),'El Pirulí: silueta x2, en color x2 y x4',font=f,fill=K);p=P['piruli']
    for k,n,dx in((2,True,10),(2,False,80),(4,False,150)):
        b=p.resize((p.width*k,p.height*k),0);h.paste(K if n else b,(x+dx,y+6),b)
    y=1102;d.text((20,y-24),'En grises (x1)',font=f,fill=K)
    for i,(t,e) in enumerate(E):h.paste(e.convert('L').convert('RGB'),(20+i*330,y))
    y=1380;d.text((20,y-24),'Capas sueltas (x1): lejos, cerca y cielo',font=f,fill=K)
    for i,n in enumerate(('lejos','cerca')):
        b=Image.new('RGB',(1280,P[n].height),C('F6B680'));b.paste(P[n],(0,0),P[n]);b.paste(P[n],(640,0),P[n]);h.paste(b,(20,y+i*130))
    h.paste(P['cielo'].convert('RGB'),(1320,y));y+=260
    b=Image.open(RAIZ/'docs/paletas/comparativa.png').convert('RGB').crop((24,82,624,442));d.text((1655,1356),'Boceto: escena A',font=f,fill=K);h.paste(b.resize((325,195)),(1655,1380))
    h.crop((0,0,2000,1640)).save(AQUI/'hoja_fondo.png')
def gif(c0=163,c1=229):
    """Rebeca corre a 7,5 tiles por segundo y salta los huecos. A x2 y 20 fotogramas por segundo."""
    Q=Image.new('P',(1,1));Q.putpalette([v for c in PAL for v in c]+list(PAL[0])*(256-len(PAL)));suelo=T.MAPA[16];fr=[]
    x=(c0-1)*N;i=0
    while x<(c1-1)*N:
        a=b=int(x//N);y=256;pose=f'correr_{int(i*.6)%6+1}'
        if suelo[a]!='#':
            while suelo[a-1]!='#':a-=1
            while suelo[b+1]!='#':b+=1
        # el salto empieza y acaba medio tile dentro de suelo firme
        for g0,g1 in HUECOS:
            t=(x-(g0*N-10))/((g1-g0)*N+20)
            if 0<t<1:y=256-4*(44+2.2*(g1-g0))*t*(1-t);pose='salto_1' if t<.3 else f'segundo_salto_{i//2%2+1}' if t<.6 else 'caida_1'
        cx,cy=camara(x,y);fr.append(escena(cx,cy,[(H('rebe',pose),x,y)],i*3).quantize(palette=Q,dither=0).resize((640,480),0));x+=6;i+=1
    fr[0].save(AQUI/'hoja_fondo.gif',save_all=True,append_images=fr[1:],duration=50,loop=0)
HUECOS=[]
_s=T.MAPA[16]+'#'
for _i in range(1,len(_s)):
    if _s[_i]!='#' and _s[_i-1]=='#':_a=_i
    if _s[_i]=='#' and _s[_i-1]!='#':HUECOS.append((_a,_i))
if __name__=='__main__':
    print('\n'.join(control()) or 'control: todo bien');hoja()
    if '--sin-gif' not in sys.argv:gif()
