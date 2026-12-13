"""Dibuja a Rebe (pixel art, paleta A) y la escena del atropello al croissant. Necesita Pillow."""
from pathlib import Path
import math, random
from PIL import Image, ImageDraw
AQUI=Path(__file__).resolve().parent; RAIZ=AQUI.parents[2]
C=lambda h:tuple(int(h[i:i+2],16) for i in (0,2,4))
PAL=[C(c) for c in (RAIZ/'mundo/paleta.hex').read_text().split()]
T={k:C(v) for k,v in dict(K='2B1408',h='4A2A1A',H='6E4630',L='94684A',s='F3DDB3',S='DDB98A',g='23585C',w='FFF4DC',
 m='9C2F2A',y='E8A33D',Y='C97A28',c='2E2038',C='553A5C',l='85607F',j='3C8582',J='23585C',z='FFF4DC',Z='B893A4').items()}
CABEZA="""
.....HHHHHH...
...HHHLLHHHHH.
..HHLLHHHHHHHH
.HHLHHHHHHHHhH
.HHHHHHHHhsssH
.HHHHHHhssssss
.HHHHhsggggggg
.HHHhsgwKgwKgs
.HHHhsgwKgwKgs
.HHHhSsggsggss
.HHHhsssssssss
.HHHhsssmwwwms
..hHHhSssmmms.""".strip('\n').split('\n')
TORSO="""
....yyyyyyyy..
....YyyyyyyY..
....CCCYyyCC..
....CCCYyCCl..
....CCCYyCCl..
....cCCYyCCl..
....cCCCcCCl..
....cCCCcCCC..
....cCCCcCCC..
....cCCCcCCC..""".strip('\n').split('\n')
AN,AL,OX,OY=38,36,11,2          # lienzo y origen del cuerpo
def linea(p,a,b,col,g=2):
    n=max(abs(b[0]-a[0]),abs(b[1]-a[1]),1)*2
    for i in range(int(n)+1):
        x=a[0]+(b[0]-a[0])*i/n;y=a[1]+(b[1]-a[1])*i/n
        for dx in range(g):
            for dy in range(g):p[(round(x)+dx,round(y)+dy)]=col
punta=lambda o,ang,l:(o[0]+math.sin(math.radians(ang))*l,o[1]+math.cos(math.radians(ang))*l)
PASOS=[(48,15),(15,-12),(-20,-35),(-32,-88),(12,-85),(55,-30)]   # muslo, espinilla
def rebe(f):
    p={};f%=6;alto=1 if f in(2,5) else 0;ox,oy=OX,OY+1-alto
    def pierna(k,col):
        a,b=PASOS[k%6];o=(ox+7,oy+22);r=punta(o,a,4);q=punta(r,b,4);linea(p,o,r,col,3);linea(p,r,q,col,2)
        x,y=round(q[0]),round(q[1])
        for i in range(4):p[(x+i,y+1)]=T['z'];p[(x+i,y+2)]=T['Z']
    def brazo(k,col):
        a=[-50,-25,15,50,30,-10][k%6];o=(ox+6,oy+16);r=punta(o,a,3.2);q=punta(r,a+75,3);linea(p,o,r,col);linea(p,r,q,col)
        x,y=round(q[0]),round(q[1])
        for i in(0,1):
            for j in(0,1):p[(x+1+i,y+j)]=T['s']
    brazo(f+3,T['c']);pierna(f+3,T['J'])
    for i in range(9):                                   # bufanda al viento
        y=oy+14+round(1.4*math.sin(i*.8+f*math.pi/3))
        for d in(0,1):p[(ox+3-i,y+d)]=T['y'] if d==0 else T['Y']
    pierna(f,T['j'])
    for filas,y0 in((TORSO,13),(CABEZA,0)):
        for y,r in enumerate(filas):
            for x,ch in enumerate(r):
                if ch!='.':p[(ox+x,oy+y0+y)]=T[ch]
    b=dict(p);p.clear();brazo(f,T['l']);near=dict(p);p.clear();p.update(b)
    for (x,y) in near:                                   # separa el brazo del abrigo
        for dx,dy in((1,0),(-1,0),(0,1)):
            if (x+dx,y+dy) in p and (x+dx,y+dy) not in near and p[(x+dx,y+dy)] in(T['C'],T['l']):p[(x+dx,y+dy)]=T['c']
    p.update(near)
    im=Image.new('RGBA',(AN,AL));q=im.load()
    for x,y in p:
        for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
            if (x+dx,y+dy) not in p and 0<=x+dx<AN and 0<=y+dy<AL:q[x+dx,y+dy]=(*T['K'],255)
    for (x,y),c in p.items():
        if 0<=x<AN and 0<=y<AL:q[x,y]=(*c,255)
    return im
R=[rebe(i) for i in range(6)]
tira=Image.new('RGBA',(AN*6,AL))
for i,s in enumerate(R):s.save(AQUI/f'rebe_correr_{i+1}.png');tira.paste(s,(i*AN,0))
tira.save(AQUI/'rebe_correr.png')

# ---------- escena ----------
W,H,SUELO=320,240,208;CX,CY,CW,CH=40,60,240,180
def fondo():
    b=Image.new('RGB',(W,H));d=ImageDraw.Draw(b)
    for i,c in enumerate(("C8604A","E88A5A","F6B680","FBD9A8")):d.rectangle((0,60+i*27,W,H),fill=C(c))
    for x in range(W):
        d.line((x,int(150+14*math.sin(x/33)+5*math.sin(x/13)),x,H),fill=C("85607F"))
        d.line((x,int(178+8*math.sin(x/24+2)),x,H),fill=C("5C6B2A"))
    for x in range(0,W,16):
        for y in(SUELO,SUELO+16):
            d.rectangle((x,y,x+15,y+15),fill=C("C97A28"));d.line((x+15,y,x+15,y+15),fill=C("8A4513"))
            for a,e in((3,9),(11,8),(7,12)):d.rectangle((x+a,y+e,x+a+1,y+e+1),fill=C("8A4513"))
    d.rectangle((0,SUELO,W,SUELO+4),fill=C("FFF4DC"));d.line((0,SUELO+5,W,SUELO+5),fill=C("DDB98A"));return b
BG=fondo()
CR=[Image.open(RAIZ/f'sprites/enemigos/croissant/croissant_andar_{i}.png').convert('RGBA') for i in range(1,5)]
def mareado(t):
    s=CR[0].copy();q=s.load()
    for y in range(10,18):
        for x in range(10,19):
            if q[x,y][:3] in(T['K'],T['h']):q[x,y]=(*T['y'],255)
    for x0 in(10,15):
        for i,(x,y) in enumerate([(0,0),(1,0),(2,0),(2,1),(2,2),(1,2),(0,2),(0,1)]):
            q[x0+x,11+y]=(*(T['K'] if (i+t)%8<5 else T['w']),255)
        q[x0+1,12]=(*T['w'],255)
    for i in range(5):q[12+i,16+(i%2)]=(*T['K'],255)
    return s
def espiral(d,x,y,r,fase,col,borde=None):
    pts=[(x+r*a/11*math.cos(a+fase),y+r*a/11*math.sin(a+fase)) for a in [i*.25 for i in range(45)]]
    if borde:d.line([(round(a)+1,round(b)+1) for a,b in pts],fill=borde)
    d.line([(round(a),round(b)) for a,b in pts],fill=col)
def estrella(d,x,y,r,col):
    d.polygon([(x+(r if i%2==0 else r*.42)*math.cos(i*math.pi/8+.2),y+(r if i%2==0 else r*.42)*math.sin(i*math.pi/8+.2)) for i in range(16)],fill=col)
rng=random.Random(20261213)
migas=[(rng.uniform(-3.2,3.2),rng.uniform(-5.5,-1.5),rng.choice(("E8A33D","FFD27A","C97A28"))) for _ in range(22)]
CHOQUE,PAUSA,VUELO,N=44,6,46,190
XR0,VR=10,3;xc=XR0+CHOQUE*VR+30                     # punto de choque (centro del croissant)
fr=[]
for n in range(N):
    f=BG.copy();d=ImageDraw.Draw(f)
    quieto=CHOQUE<=n<CHOQUE+PAUSA
    nr=n if n<CHOQUE else CHOQUE if quieto else n-PAUSA
    xr=XR0+nr*VR;t=n-CHOQUE-PAUSA
    if n<CHOQUE+PAUSA:
        k=min(n,CHOQUE);s=CR[(k//3)%4].transpose(Image.FLIP_LEFT_RIGHT)
        x=xc+(CHOQUE-k)*2;f.paste(s,(x-12,SUELO-23),s)
    if n>=CHOQUE and t<4:
        r=(7,13,18,20,18,15,12,9,6,3)[n-CHOQUE];estrella(d,xc-6,SUELO-16,r+3,T['K']);estrella(d,xc-6,SUELO-16,r+1,C("FFD27A"));estrella(d,xc-6,SUELO-16,r*.55,T['w'])
    if t>=0:
        pos=lambda u:(xc-u*1.9,SUELO-11-(u*(VUELO-u))*4*108/VUELO**2)
        if t<VUELO:
            for u in range(max(0,t-20),t):              # estela en tirabuzón
                for v in(0,.2,.4,.6,.8):
                    a,b=pos(u+v);g=4+(t-u)*.2;x,y=a+g*math.cos((u+v)*.9),b+g*math.sin((u+v)*.9)
                    d.rectangle((x,y,x+(1 if t-u<14 else 0),y+(1 if t-u<14 else 0)),fill=T['w'] if u%4<2 else C("FFD27A"))
            x,y=pos(t);s=mareado(t//2).rotate((t//2)*45,resample=0)
            f.paste(s,(round(x)-12,round(y)-12),s)
        else:
            u=t-VUELO;x=pos(VUELO)[0]-min(u,16)*.8;sal=4*13*u*(16-u)/256 if u<16 else 0
            s=mareado(t//2)
            if u<16:s=s.rotate(-(u//2)*45,resample=0)
            f.paste(s,(round(x)-12,round(SUELO-23-sal)),s)
            if u>=16:
                for i in range(3):
                    a=u*.16+i*2.094;espiral(d,x+15*math.cos(a),SUELO-29+4*math.sin(a),4,u*.35,T['w'],T['K'])
        for vx,vy,c in migas:
            x,y=xc+vx*t,SUELO-14+vy*t+.17*t*t
            if y<SUELO-1:d.rectangle((x,y,x+1,y+1),fill=C(c))
    if xr<W+30:
        s=R[(nr//2)%6];f.paste(s,(xr-AN//2,SUELO-AL+1),s)
    tem=(0,3,-3,2,-2,1)[n-CHOQUE] if quieto else 0
    v=Image.new('RGB',(CW,CH));v.paste(f,(-CX,-CY+tem))
    if tem>0:v.paste(f.crop((CX,60,CX+CW,60+tem)),(0,0))
    if tem<0:v.paste(f.crop((CX,H+tem,CX+CW,H)),(0,CH+tem))
    fr.append(v)
P=Image.new('P',(1,1));P.putpalette([v for c in PAL for v in c]+list(PAL[0])*(256-len(PAL)))
g=[v.quantize(palette=P,dither=0).resize((CW*3,CH*3),0) for v in fr]
g[0].save(AQUI/'rebe_contra_croissant.gif',save_all=True,append_images=g[1:],duration=40,loop=0)
if __name__=='__main__':
    import sys
    if len(sys.argv)>1:
        h=Image.new('RGB',(1440,1000),C("F6B680"))
        z=tira.resize((AN*6*6,AL*6),0);h.paste(z,(20,10),z)
        for i,k in enumerate((25,47,64,82,97,150)):h.paste(fr[k].resize((480,360),0),((i%3)*480,240+(i//3)*370))
        h.save(sys.argv[1])
    usados={c[:3] for s in R for _,c in s.getcolors() if c[3]}
    print('fotogramas',len(fr),'segundos',len(fr)*.04,'colores Rebe',len(usados),'fuera de paleta',usados-set(PAL))
