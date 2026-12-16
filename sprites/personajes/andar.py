"""Rebeca y Josem andando, para la intro. Ficha: docs/arte/fichas/heroes-andar.md.
Usa el motor y los héroes aprobados sin tocarlos: solo escribe rebe_andar* y josem_andar*, y monta la hoja y el GIF.
`uv run --with pillow --with numpy python andar.py`"""
from pathlib import Path
import importlib.util,sys
AQUI=Path(__file__).resolve().parent;SP=AQUI.parent;sys.path[:0]=[str(AQUI),str(SP/'terreno'),str(SP/'comun')]
def carga(nombre,ruta):
    s=importlib.util.spec_from_file_location(nombre,ruta);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
R=carga('poses_rebe',AQUI/'rebe/poses.py');J=carga('poses_josem',AQUI/'josem/poses.py')
from figura import dibujar,guardar,PIELES
from reducir import control,C,INK
from PIL import Image,ImageDraw,ImageFont
CONTACTO=((26,8),(-22,-34));PASO=((2,-2),(18,-42))
# oy, pierna cercana, pierna lejana, pie clavado, ángulo del brazo cercano
CICLO=[(3,CONTACTO[0],CONTACTO[1],(1,0),-22),
       (2,PASO[0],PASO[1],(1,0),-2),
       (3,CONTACTO[1],CONTACTO[0],(0,1),24),
       (2,PASO[1],PASO[0],(0,1),2)]
def tira(h,**extra):
    out=[]
    for oy,p,q,planta,a in CICLO:
        k={n:(v(oy) if callable(v) else v) for n,v in extra.items()}
        out.append(dibujar(h,oy,p,q,(a,a+22,3.2,6),(-a,-a+22,3.2,10),cadera=(-1,1),planta=planta,**k))
    return out
def animaciones():
    s,S=PIELES['cielo'];r=dict(R.HEROE,colores=dict(R.T,s=C(s),S=C(S)))
    return {'rebe':tira(r,bufanda=[(3,14),(2,14),(1,15),(1,16),(0,17),(0,18),(0,19),(1,20)]),'josem':tira(J.heroe('cielo','anchas'))}
def hacer():
    mal=[]
    for n,ims in animaciones().items():
        guardar(AQUI/n,n,{'andar':ims})
        mal+=[f'{n}_andar {i+1}: se sale del lienzo {im.fuera}' for i,im in enumerate(ims) if im.fuera]
        for i in range(1,5):mal+=control(AQUI/n/f'{n}_andar_{i}.png',(38,36),None)
    return mal
def hoja():
    import bloques as B
    T=B.T;N=16
    suelo=next(y for y in range(24) if T.MAPA[y][7] in '#%')
    f0=suelo-9;f1=suelo+3
    def pon(n,anim,i,x,voltea):
        sp=T.heroe(n,f'{anim}_{i}')
        if voltea:sp=sp.transpose(Image.FLIP_LEFT_RIGHT)
        return (sp,x-sp.width//2,suelo*N-sp.height+1)
    def escena(anim,i,dx):
        return B.tramo(1,20,f0,f1,[pon('rebe',anim,i,150-dx,True),pon('josem',anim,i,190-dx,True)])
    h=Image.new('RGB',(1340,1300),C('B893A4'));d=ImageDraw.Draw(h);f=ImageFont.truetype('arial.ttf',17)
    d.text((20,10),'Héroes andando, intento 1. A tamaño real (x2) sobre el principio de N1, hacia la izquierda',font=f,fill=INK)
    a=escena('andar',1,0);b=escena('correr',1,0);w,al=a.width*2,a.height*2
    d.text((20,40),'andar',font=f,fill=INK);d.text((36+w,40),'correr',font=f,fill=INK)
    h.paste(a.resize((w,al),0),(20,66));h.paste(b.resize((w,al),0),(36+w,66))
    y=66+al+16;d.text((20,y),'andar, los cuatro fotogramas x5',font=f,fill=INK);y+=26
    for n in('rebe','josem'):
        for i in range(4):
            c=Image.new('RGBA',(38,36),C('85607F')+(255,));c.alpha_composite(T.heroe(n,f'andar_{i+1}'));h.paste(c.convert('RGB').resize((190,180),0),(20+i*202,y))
        y+=192
    h.crop((0,0,max(1340,56+2*w),y+8)).save(AQUI/'hoja_andar.png')
    fr=[]
    for t in range(32):
        im=escena('andar',t%4+1,t*2);fr.append(im.resize((im.width*2,im.height*2),0))
    fr[0].save(AQUI/'hoja_andar.gif',save_all=True,append_images=fr[1:],duration=125,loop=0)
if __name__=='__main__':
    print('\n'.join(hacer()) or 'control: todo bien');hoja()
