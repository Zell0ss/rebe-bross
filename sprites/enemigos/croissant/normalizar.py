from PIL import Image, ImageDraw, ImageFont
from pathlib import Path
AQUI=Path(__file__).resolve().parent
BOCETO=AQUI.parents[1]/'sketches'/'1797073220085.png'
import numpy as np, colorsys
from collections import deque
PAL=np.array([[int(h[i:i+2],16) for i in (0,2,4)] for h in "2B1408 4A2A1A 8A4513 C97A28 E8A33D FFD27A".split()])
INK=PAL[0]
def small(im,n=24):
    a=np.asarray(im.convert('RGBA')).astype(float);k=a.shape[0]//n
    a=a[:n*k,:n*k].reshape(n,k,n,k,4);w=a[...,3:]
    al=w.mean((1,3));rgb=(a[...,:3]*w).sum((1,3))/np.maximum(w.sum((1,3)),1)
    return np.concatenate([rgb,al],2)
def raw(s): return Image.fromarray(s.round().astype('uint8'),'RGBA')
def clean(s):
    op=s[...,3]>=128
    idx=((s[...,None,:3]-PAL)**2).sum(-1).argmin(-1);o=np.zeros(s.shape,'uint8')
    o[op,:3]=PAL[idx[op]];o[op,3]=255
    fill=op&(idx!=0);H,W=op.shape
    for y in range(H):
        for x in range(W):
            if not op[y,x] and any(0<=y+b<H and 0<=x+a<W and fill[y+b,x+a] for a,b in((1,0),(-1,0),(0,1),(0,-1))):
                o[y,x]=(*INK,255)
    return Image.fromarray(o,'RGBA')
def recorte(box,n=24):
    c=Image.open(BOCETO).convert('RGB').crop(box)
    a=np.asarray(c).astype(int);m=(a[...,0]-a[...,2]>45)
    # componente mayor
    H,W=m.shape;seen=np.zeros_like(m);best=[]
    for y,x in zip(*np.where(m)):
        if seen[y,x]:continue
        q=deque([(y,x)]);seen[y,x]=1;cc=[]
        while q:
            i,j=q.popleft();cc.append((i,j))
            for p,r in((i+1,j),(i-1,j),(i,j+1),(i,j-1)):
                if 0<=p<H and 0<=r<W and m[p,r] and not seen[p,r]:seen[p,r]=1;q.append((p,r))
        if len(cc)>len(best):best=cc
    k=np.zeros_like(m)
    for i,j in best:k[i,j]=1
    # rellenar huecos (cara)
    ext=np.zeros_like(m);q=deque([(0,0)]);ext[0,0]=1
    while q:
        i,j=q.popleft()
        for p,r in((i+1,j),(i-1,j),(i,j+1),(i,j-1)):
            if 0<=p<H and 0<=r<W and not k[p,r] and not ext[p,r]:ext[p,r]=1;q.append((p,r))
    k=~ext;ys,xs=np.where(k)
    rg=np.dstack([a,k*255]).astype('uint8')[ys.min():ys.max()+1,xs.min():xs.max()+1]
    t=Image.fromarray(rg,'RGBA');w=n-2;h=round(t.height*w/t.width)
    big=t.resize((w*8,h*8),Image.LANCZOS);sq=Image.new('RGBA',(n*8,n*8));sq.paste(big,(8,(n-1-h)*8));return sq
R=[small(Image.open(AQUI/'renders'/f'render_{f}.png')) for f in range(1,5)]
G=[small(recorte(b)) for b in((24,114,154,200),(163,114,293,200))]
rows=[("Tu hoja, reducida tal cual",[raw(s) for s in G]),("Tu hoja, paleta + contorno",[clean(s) for s in G]),
("Blender, reducido tal cual",[raw(s) for s in R]),("Blender, paleta + contorno",[clean(s) for s in R])]
for i,s in enumerate(rows[3][1],1): s.save(AQUI/f'croissant_andar_{i}.png')
tira=Image.new('RGBA',(96,24))
for i,s in enumerate(rows[3][1]):tira.paste(s,(i*24,0))
tira.save(AQUI/'croissant_andar.png')
fr=[]
for s in rows[3][1]:
    b=Image.new('RGB',(192,192),(246,196,150));z=s.resize((192,192),0);b.paste(z,(0,0),z);fr.append(b)
fr[0].save(AQUI/'croissant_andar.gif',save_all=True,append_images=fr[1:],duration=125,loop=0)
F=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',18)
S=Image.new('RGB',(1000,4*178+10),(246,196,150));d=ImageDraw.Draw(S)
for r,(t,ss) in enumerate(rows):
    y=r*178+5;d.text((10,y),t,fill=(40,20,10),font=F)
    for i,s in enumerate(ss):
        z=s.resize((144,144),0);S.paste(z,(10+i*154,y+28),z)
        z=s.resize((48,48),0);S.paste(z,(680+i*70,y+100),z)
    d.text((680,y+60),"tamaño real en consola (×2)",fill=(90,50,30),font=F)
S.save(AQUI/'hoja_comparativa.png')
for s in rows[3][1]:
    a=np.asarray(s);print(s.size,s.getbbox(),'colores',len({tuple(p) for p in a[a[...,3]>0][:,:3]}))
