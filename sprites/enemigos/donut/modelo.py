"""El donut alado en Blender: masa, glaseado con gotas, agujero y alas. `blender -b --python modelo.py` rehace donut.blend y renders/.
Los ojos y las virutas se pintan por código (dibujar.py): a 1 px el render los emborrona. Ficha: docs/arte/fichas/donut.md."""
import sys,math
from pathlib import Path
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun')]
from blender_px import *
AN=AL=24
# fotograma: (bamboleo del cuerpo en px, altura de las alas, giro de las alas en grados)
VOLAR=[(0,6.0,-50),(-1,9.0,-10),(0,12.0,40),(1,9.0,-10)]
PISADO=dict(dy=0,ry=4.6,rx=9.2)

def alas(dy,altura,giro):
    cre=tonos('DDB98A','FFF4DC','FFF4DC',(.32,.9))
    for lado in(-1,1):
        cx=12+lado*9.0;o=bola(cx,altura+dy,3.3,1.9,cre,0.5,giro=-lado*giro,nombre='ala')
        o.scale.y*=1.0
def donut(dy=0,rx=8.0,ry=7.0,aplastado=False):
    masa=tonos('C97A28','E8A33D','FFD27A',(.24,.7));gla=tonos('CF5240','EE8A6A','FFF4DC',(.34,.9))
    cy=13.0+dy+(3.5 if aplastado else 0)
    bola(12,cy,rx,ry,masa,3,fondo=6,nombre='masa')
    bola(12,cy-1.6*(ry/7),rx-.6,ry*.68,gla,4,fondo=6,nombre='glaseado')
    for x,y,r in((6.2,cy+3.1,1.5),(10.2,cy+3.9,1.3),(17.0,cy+3.2,1.6)):          # las gotas que caen por el borde
        if not aplastado:bola(x,y,r,r*1.35,gla,4.2,nombre='gota')
    disco(12,cy+.5,3.5*(rx/8),2.5*(ry/7),plano('DDB98A'),12,nombre='hueco_sombra')
    disco(12,cy+.9,2.9*(rx/8),1.8*(ry/7),plano('F3DDB3'),12.5,nombre='hueco')
if __name__=='__main__':
    (AQUI/'renders').mkdir(exist_ok=True);(AQUI/'renders'/'.gdignore').touch()
    for i,(dy,alt,giro) in enumerate(VOLAR,1):
        escena(AN,AL);alas(dy,alt,giro);donut(dy)
        s=bpy.context.scene;s.render.filepath=str(AQUI/'renders'/f'volar_{i}.png');bpy.ops.render.render(write_still=True)
    escena(AN,AL);alas(3.5,13.0,70);donut(0,PISADO['rx'],PISADO['ry'],True)
    s=bpy.context.scene;s.render.filepath=str(AQUI/'renders'/'pisado_1.png');bpy.ops.render.render(write_still=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(AQUI/'donut.blend'),compress=True,copy=True)
