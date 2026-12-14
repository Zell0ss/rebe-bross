"""Control automático y hoja de revisión de los héroes. `python hoja.py` escribe hoja_heroes.png y hoja_heroes.gif."""
from pathlib import Path
import importlib.util,sys
from PIL import Image,ImageDraw,ImageFont
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI))
from figura import C,PAL,RAIZ,AN,AL,SUELO
def carga(r):
    s=importlib.util.spec_from_file_location(r.replace('/','_'),AQUI/r/'poses.py');m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
J,R=carga('josem'),carga('rebe')
# fotogramas que pide la ficha y los que pisan el suelo
PIDE={'josem':dict(quieto=2,correr=6,salto=1,caida=1,carga_prep=1,carga=2,choque=1,golpe=1),
      'rebe':dict(quieto=2,correr=6,salto=1,caida=1,segundo_salto=2,golpe=1)}
PISA={'quieto':(0,1),'correr':(0,1,3,4),'carga_prep':(0,),'carga':(0,1),'choque':(0,)}
def leer(n,a,t):return [Image.open(AQUI/n/f'{n}_{a}_{i+1}.png').convert('RGBA') for i in range(t)]
def control():
    mal=[];avisos=[]
    for n,anims in PIDE.items():
        for a,t in anims.items():
            hay=len(list((AQUI/n).glob(f'{n}_{a}_[0-9].png')))
            if hay!=t:mal.append(f'{n} {a}: {hay} fotogramas, pide {t}')
            for i,s in enumerate(leer(n,a,min(hay,t))):
                q=s.load();op=[(x,y) for x in range(s.width) for y in range(s.height) if q[x,y][3]]
                if s.size!=(AN,AL):mal.append(f'{n} {a} {i+1}: mide {s.size}')
                if {q[k][3] for k in op}!={255}:mal.append(f'{n} {a} {i+1}: transparencias a medias')
                if {q[k][:3] for k in op}-set(PAL):mal.append(f'{n} {a} {i+1}: colores de fuera')
                if i in PISA.get(a,()) and max(y for _,y in op)!=SUELO+1:mal.append(f'{n} {a} {i+1}: no pisa la línea')
                corta=[k for k in op if (k[0] in(0,AN-1) or k[1] in(0,AL-1)) and q[k][:3]!=PAL[0]]
                if corta:avisos.append(f'{n} {a} {i+1}: sin contorno en el borde')
    return mal,avisos
NOMBRE=dict(quieto='quieto',correr='correr',salto='salto',caida='caída',carga_prep='prep.',carga='carga',choque='choque',golpe='golpe',segundo_salto='2.º salto')
def hoja():
    an,al=1500,1440;h=Image.new('RGB',(an,al),C('F6B680'));d=ImageDraw.Draw(h)
    try:f,g=(ImageFont.truetype('arial.ttf',k) for k in(17,13))
    except OSError:f=g=ImageFont.load_default(15)
    K=PAL[0]
    def pon(s,x,y,k=2,negro=False):
        b=s.resize((s.width*k,s.height*k),0);h.paste(K if negro else b,(x,y),b)
    def suelo(x0,x1,y):d.rectangle((x0,y,x1,y+9),fill=C('FFF4DC'));d.rectangle((x0,y+10,x1,y+26),fill=C('C97A28'))
    d.text((20,10),'Josem, intento 3. Rebeca, intento 2 sin cambios. A tamaño real (x2), junto al croissant aprobado',font=f,fill=K)
    cr=Image.open(RAIZ/'sprites/enemigos/croissant/croissant_andar_1.png').convert('RGBA')
    V=[('rebe','piel de ahora',R.animaciones('crema')),('rebe','piel nueva',R.animaciones('cielo')),
       ('josem','cejas de ahora',J.animaciones(cejas='altas')),('josem','cejas nuevas',J.animaciones())]
    for fila,(n,titulo,A) in enumerate(V):
        y=74+fila*124;suelo(20,an-20,y+AL*2-2);x=24
        d.text((an-165,y-18),titulo,font=g,fill=K)
        for a in PIDE[n]:
            d.text((x+8,y-18),NOMBRE[a],font=g,fill=K)
            for s in A[a]:pon(s,x,y);x+=86
        pon(cr,an-90,y+AL*2-cr.height*2)
    y=572;d.text((20,y),'Juntos, ampliado x5: piel de ahora  |  piel nueva',font=f,fill=K)
    for i,p in enumerate(('crema','cielo')):
        for j,s in enumerate((R.animaciones(p)['quieto'][0],J.animaciones(p)['quieto'][0])):pon(s,10+i*350+j*150,y+20,5)
    d.text((760,y),'Cejas x5: las de ahora  |  nuevas',font=f,fill=K)
    for i,c in enumerate(('altas','bajas')):
        A=J.animaciones(cejas=c);pon(A['quieto'][0],720+i*370,y+20,5);pon(A['carga'][0],860+i*370,y+20,5)
    y=785;d.text((20,y),'Josem, ampliado x5 (cejas nuevas): salto, preparación, carga A, carga B, choque, golpe',font=f,fill=K)
    A=V[3][2];L=[A['salto'][0],A['carga_prep'][0],*A['carga'],A['choque'][0],A['golpe'][0]]
    for i,s in enumerate(L):pon(s,20+i*215,y+20,5)
    y=1000;d.text((20,y),'Rebeca, ampliado x5 (piel nueva): salto, 2.º salto, caída, golpe',font=f,fill=K)
    A=V[1][2];L=[A['salto'][0],*A['segundo_salto'],A['caida'][0],A['golpe'][0]]
    for i,s in enumerate(L):pon(s,20+i*215,y+20,5)
    d.text((1120,y),'Siluetas (x2): correr, carga, choque',font=f,fill=K)
    A=V[3][2]
    for i,s in enumerate([A['correr'][0],*A['carga'],A['choque'][0]]):pon(s,1120+i*88,y+40,2,True)
    y=1225;d.text((20,y),'Bocetos',font=f,fill=K)
    k=Image.open(RAIZ/'sprites/sketches/1797071910301.png').convert('RGB')
    h.paste(k.crop((145,562,593,700)),(20,y+28));h.paste(k.crop((145,292,593,430)),(480,y+28))
    k=Image.open(RAIZ/'sprites/sketches/jose charge.jpeg').convert('RGB').crop((30,160,1330,600));h.paste(k.resize((500,169)),(950,y+22))
    h.save(AQUI/'hoja_heroes.png')
def gif():
    """Cada animación a la velocidad de la ficha, a x3. Un fotograma del GIF son 2 pasos de 1/60 s (40 ms: algo más lento)."""
    fr=[];A=dict(rebe=R.animaciones('cielo'),josem=J.animaciones())
    for n in range(60):
        t=n/30;im=Image.new('RGB',(AN*7,AL*2+8),C('F6B680'))
        for fila,h in enumerate(('rebe','josem')):
            a=A[h];c=n%20
            if h=='josem':
                fin=a['carga_prep'][0] if c==0 else a['carga'][(c-1)//2%2] if c<7 else a['choque'][0] if c<10 else a['quieto'][0]
                L=[a['quieto'][int(t*2)%2],a['correr'][int(t*12)%6],a['salto'][0],a['caida'][0],fin,a['choque'][0],a['golpe'][0]]
            else:L=[a['quieto'][int(t*2)%2],a['correr'][int(t*12)%6],a['salto'][0],a['segundo_salto'][int(t*10)%2],a['caida'][0],a['golpe'][0]]
            for i,s in enumerate(L):im.paste(s,(i*AN,fila*(AL+4)+2),s)
        fr.append(im)
    P=Image.new('P',(1,1));P.putpalette([v for c in PAL for v in c]+list(PAL[0])*(256-len(PAL)))
    fr=[v.quantize(palette=P,dither=0).resize((v.width*3,v.height*3),0) for v in fr]
    fr[0].save(AQUI/'hoja_heroes.gif',save_all=True,append_images=fr[1:],duration=40,loop=0)
if __name__=='__main__':
    mal,avisos=control();print('\n'.join(mal) or 'control: todo bien');print('\n'.join('aviso: '+a for a in avisos));hoja();gif()
