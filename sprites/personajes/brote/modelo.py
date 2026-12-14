"""Brote, ficha docs/arte/fichas/brote.md. Abre el modelo de Josem (sin tocarlo), guarda aquí su copia y saca las capas:
cuerpo, y cada aleta por separado, quieta y juntas. `blender -b --python modelo.py`"""
import sys,math
from pathlib import Path
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parents[1]/'comun'))
import bpy
from blender_px import camara,tonos,RAIZ

bpy.ops.wm.open_mainfile(filepath=str(RAIZ/'sprites/sketches/brote/brote.blend'))
O=bpy.data.objects
for o in list(O):                                    # fuera el pedestal, la bola, sus luces y su cámara
    if o.name.startswith('Pedestal') or o.type in('CAMERA','LIGHT'):bpy.data.objects.remove(o)
camara(24,32);bpy.context.scene.world=None

PIEL=tonos('23585C','3C8582','7DB8A8',(0.2,0.68));BARRIGA=tonos('DDB98A','F3DDB3','F3DDB3',(0.25,0.7))
def viste(o,m):o.data.materials.clear();o.data.materials.append(m)
for n in('Brote_Cuerpo','Brote_Brazo_D','Brote_Brazo_I','Brote_Pie_D','Brote_Pie_I'):viste(O[n],PIEL)
viste(O['Brote_Barriga'],BARRIGA)

m=O['Mascota_Brote'];E=1.5
m.scale=(E,E,E);m.rotation_euler=(0,0,math.radians(32))            # tres cuartos, mirando a la derecha
m.location=(1.17,0,0.12-2.41*E)                                    # pies en la penúltima fila
bpy.context.view_layer.update()

def coloca(o,x,z,y,giro,escala):
    """En el mundo: x, z en píxeles/10 desde la esquina de abajo, y hacia el fondo, giro en grados."""
    o.parent=None;o.location=(x,y,z);o.rotation_euler=(0,math.radians(giro),0);o.scale=[a*b for a,b in zip(ORIGEN[o.name],escala)]
D,I=O['Brote_Brazo_D'],O['Brote_Brazo_I']                          # D es la de atrás (izquierda en pantalla)

CARA=('Brote_Ojo','Brote_Brillo','Brote_Mejilla','Brote_Sonrisa','Brote_Hoja','Brote_Tallo')   # se pintan por código
def capa(nombre,visibles):
    for o in O:
        if o.type in('MESH','CURVE'):o.hide_render=o.name not in visibles
    s=bpy.context.scene;s.render.filepath=str(AQUI/'renders'/f'{nombre}.png');bpy.ops.render.render(write_still=True)

(AQUI/'renders').mkdir(exist_ok=True);(AQUI/'renders'/'.gdignore').touch()
for o in(D,I):
    w=o.matrix_world.copy();o.parent=None;o.matrix_world=w
ORIGEN={o.name:tuple(o.scale) for o in(D,I)}
def aletas(quietas):
    if quietas:
        coloca(D,0.34,1.05,0.6,38,(1,1,0.95));coloca(I,2.04,1.05,-1.6,-38,(1,1,0.95))
    else:                                                          # juntas delante de la barriga
        coloca(D,1.02,0.82,-1.6,-68,(1,1,0.9));coloca(I,1.72,0.82,-1.7,68,(1,1,0.9))
for quietas,n in((True,'quieta'),(False,'junta')):
    aletas(quietas)
    capa(f'aleta_i_{n}',{D.name});capa(f'aleta_d_{n}',{I.name})
aletas(True)
capa('cuerpo',{'Brote_Cuerpo','Brote_Barriga','Brote_Pie_D','Brote_Pie_I'})
for n in('Brote_Cuerpo','Brote_Barriga','Brote_Pie_D','Brote_Pie_I',D.name,I.name):O[n].hide_render=False
bpy.ops.wm.save_as_mainfile(filepath=str(AQUI/'brote.blend'),compress=True,copy=True)
