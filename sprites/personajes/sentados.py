"""Rebeca y Josem sentados, para el final. Ficha: docs/arte/fichas/heroes-sentados.md.
Usa el motor y los héroes aprobados (figura.py y sus poses.py) sin tocarlos: solo escribe rebe_sentado_* y josem_sentado_*, y monta la hoja.
`uv run --with pillow --with numpy python sentados.py`"""
from pathlib import Path
import importlib.util,sys
AQUI=Path(__file__).resolve().parent;SP=AQUI.parent;sys.path[:0]=[str(AQUI),str(SP/'terreno'),str(SP/'comun')]
def carga(nombre,ruta):
    s=importlib.util.spec_from_file_location(nombre,ruta);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
R=carga('poses_rebe',AQUI/'rebe/poses.py');J=carga('poses_josem',AQUI/'josem/poses.py')
from figura import dibujar,guardar,mapa,PIELES
from reducir import control,C,INK
from PIL import Image,ImageDraw,ImageFont
OY=9
BUFANDA="""
.yy.
.yy.
.yY.
.yY.
.yY.
YyY.
"""
def animaciones():
    s,S=PIELES['cielo']
    r=dict(R.HEROE,colores=dict(R.T,s=C(s),S=C(S)),encima=dict(bufanda=mapa(BUFANDA)))
    j=J.heroe('cielo','anchas');cara=list(j['cabezas']['normal'])
    i=next(k for k,f in enumerate(cara) if 'KKKK' in f);cara[i]=cara[i].replace('BKKKKB','KwwwwK')       # Josem, contento
    j['cabezas']['feliz']=cara
    def rebe(b):
        return dibujar(r,OY,(128,28),(115,38),(20,78,3.3,6),(25,85,3.2,10),dt=b,dc=(0,b),cadera=(-1,2),planta=(1,1),encima=('bufanda',8,13+b))
    def josem(b):
        return dibujar(j,OY,(128,28),(115,38),(42,70,3.6,6),(48,78,3.4,10),dt=b,dc=(0,b),cabeza='feliz',cadera=(-1,2),planta=(1,1))
    return {'rebe':[rebe(0),rebe(-1)],'josem':[josem(0),josem(-1)]}
def hacer():
    mal=[]
    for n,ims in animaciones().items():
        guardar(AQUI/n,n,{'sentado':ims})
        for i in(1,2):mal+=control(AQUI/n/f'{n}_sentado_{i}.png',(38,36),None)
    return mal
def hoja():
    import bloques as B
    T=B.T;N=16;M=SP/'fondo/mazmorra'
    MAPA=(T.RAIZ/'niveles/N3.txt').read_text(encoding='utf8').split('mapa:\n')[1].splitlines()
    def img(p):return Image.open(p).convert('RGBA')
    def escena(f):
        im=img(M/'mazmorra_interior.png');f0=4;c0=101
        filas=[''.join(k if k in '#%~' else '.' for k in q[c0-1:c0+19]) for q in MAPA[f0:f0+15]]
        t=T.montar(filas,0,cielo=B.F.HUECO,ox=c0-1).convert('RGBA')
        t.putdata([(0,0,0,0) if q[:3]==C(B.F.HUECO) else q for q in t.get_flattened_data()]);im.alpha_composite(t)
        S=12*N
        def pon(sp,x):im.alpha_composite(sp,(x-sp.width//2,S-sp.height+1))
        for k,x in((1,30),(3,284)):pon(img(M/f'mazmorra_cojin_{k}.png'),x)
        pon(img(M/'mazmorra_merienda_1.png'),152)
        pon(img(AQUI/f'josem/josem_sentado_{f}.png'),76);pon(img(AQUI/f'rebe/rebe_sentado_{f}.png'),116)
        for x,col in((192,'CF5240'),(232,'3C8582')):
            c=Image.new('RGBA',(16,21),C(col)+(255,));ImageDraw.Draw(c).rectangle((0,0,15,20),outline=INK+(255,));pon(c,x)
        return im.convert('RGB')
    h=Image.new('RGB',(1340,1100),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    d.text((20,10),'Héroes sentados, intento 1. A tamaño real (x2) en la mazmorra, con los sobrinos en cajas. Color y grises; abajo, x6',font=f,fill=INK)
    a=escena(1);h.paste(a.resize((640,480),0),(20,40));h.paste(B.gris(a).resize((640,480),0),(676,40))
    x=20
    for n in('josem','rebe'):
        for i in(1,2):
            b=Image.new('RGBA',(38,36),C('85607F')+(255,));b.alpha_composite(img(AQUI/n/f'{n}_sentado_{i}.png'));h.paste(b.convert('RGB').resize((228,216),0),(x,540));x+=244
    h.crop((0,0,1340,776)).save(AQUI/'hoja_sentados.png')
    fr=[escena(i).resize((640,480),0) for i in(1,2)]
    fr[0].save(AQUI/'hoja_sentados.gif',save_all=True,append_images=fr[1:],duration=500,loop=0)
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
