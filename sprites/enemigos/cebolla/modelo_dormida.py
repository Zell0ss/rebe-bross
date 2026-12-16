"""La cebolla dormida: el cuerpo de la capa 3, recostado, con el brote caído. `blender -b --python modelo_dormida.py` rehace
renders/cebolla_dormida.png. El mantel y la cara, en dormida.py. Ficha: docs/arte/fichas/mantel.md."""
import sys
from pathlib import Path
AQUI=Path(__file__).resolve().parent;sys.path[:0]=[str(AQUI.parents[1]/'comun'),str(AQUI)]
import poses as PO, modelo as M
PO.POSES['dormir_1']=PO.P(dy=0,sq=.95,lean=18,brazos=[],piernas=[],ojos='cerrados',boca='cerrada')
base=PO.geometria
def geometria(capa,nombre):
    g=base(capa,nombre);x,y,ang,largo,cur=g['sprouts'][0];g['sprouts']=[(x+2,y+1,62,largo+2,1.7)];return g    # el brote, caído hacia la pared
PO.geometria=M.PO.geometria=geometria
M.construir('cebolla3','dormir_1')
import bpy
s=bpy.context.scene;s.render.filepath=str(AQUI/'renders'/'cebolla_dormida.png');bpy.ops.render.render(write_still=True)
bpy.ops.wm.save_as_mainfile(filepath=str(AQUI/'cebolla_dormida.blend'),compress=True,copy=True)
