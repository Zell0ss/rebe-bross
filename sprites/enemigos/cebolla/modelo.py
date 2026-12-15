"""La cebolla en Blender: un cuerpo, tres pieles. `blender -b --python modelo.py` rehace cebolla.blend y renders/.
Poses y medidas: poses.py. La cara, los brotes finos y los peligros, por código (dibujar.py)."""
import sys,math
from pathlib import Path
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun'),str(AQUI)]
from blender_px import *
import poses as PO

def tira(pts,ancho,mat,capa):
    """Una línea gruesa como polígono, de punto en punto."""
    izq=[];der=[]
    for i,(x,y) in enumerate(pts):
        a=pts[max(i-1,0)];b=pts[min(i+1,len(pts)-1)];dx,dy=b[0]-a[0],b[1]-a[1];l=math.hypot(dx,dy) or 1
        nx,ny=-dy/l,dx/l;w=ancho(i/(len(pts)-1))/2
        izq.append((x+nx*w,y+ny*w));der.append((x-nx*w,y-ny*w))
    return poligono(izq+der[::-1],mat,capa,'tira')

def brote(x,y,ang,largo,cur,verde):
    """Hoja curvada que sale hacia arriba; el ángulo es respecto a la vertical."""
    pts=[];a=math.radians(ang)
    for i in range(9):
        t=i/8;a_t=a+cur*t
        pts.append((x+math.sin(a)*largo*t+ (cur*largo*t*t*.5),y-math.cos(a)*largo*t))
    mat,luz=plano(PO.VERDE[1]),plano(PO.VERDE[2])
    tira(pts,lambda t:3.2*math.sin(math.pi*min(t*1.1,1)**.8)+.8,mat,2)
    tira([(px-.7,py) for px,py in pts[:6]],lambda t:1.0,luz,3)

def construir(capa,nombre):
    c=PO.CAPAS[capa];g=PO.geometria(capa,nombre);escena(PO.AN,PO.AL)
    piel=tonos(*c['tonos'][:3],c['tonos'][3]);vena=plano(c['vena'])
    if g['rama']:                                           # la rama, echada atrás, sale de su espalda
        r=[(48,56),(55,42),(59,28),(58,17),(53,9)]
        tira(r,lambda t:8-4*t,plano(PO.VERDE[1]),0);tira([(x-2,y) for x,y in r[:4]],lambda t:1.6,plano(PO.VERDE[2]),0)
        tira([(53,9),(49,5),(44,4)],lambda t:5-3.5*t,plano(PO.VERDE[1]),0)
    for x,y,rx,ry in g['piernas']:bola(x,y,rx,ry,piel,1)
    bx,by,rx,ry=g['body'];tx,ty,trx,try_,giro=g['tip']
    bola(bx,by,rx,ry,piel,3);bola(tx,ty,trx,try_,piel,3,giro)
    for pts in PO.venas(g):tira(pts,lambda t:1.7,vena,4)
    for x,y,rx,ry in g['mofletes']:disco(x,y,rx+.9,ry+.9,vena,5);bola(x,y,rx,ry,piel,5.5)
    for x,y,rx,ry,gi in g['brazos'][::-1]:disco(x,y,rx+.9,ry+.9,vena,6,gi);bola(x,y,rx,ry,piel,7,gi)
    for s in g['sprouts']:brote(*s,PO.VERDE)
    return g

if __name__=='__main__':
    (AQUI/'renders').mkdir(exist_ok=True);(AQUI/'renders'/'.gdignore').touch()
    for capa,anims in PO.ANIM.items():
        for anim,n in anims.items():
            for i in range(1,n+1):
                construir(capa,f'{anim}_{i}')
                s=bpy.context.scene;s.render.filepath=str(AQUI/'renders'/f'{capa}_{anim}_{i}.png');bpy.ops.render.render(write_still=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(AQUI/'cebolla.blend'),compress=True,copy=True)
