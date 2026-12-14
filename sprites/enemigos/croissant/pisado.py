"""Animación `pisado`, ficha docs/arte/fichas/croissant-pisado.md. No toca la fuente de `andar`: abre croissant.blend,
lo aplasta y guarda croissant_pisado.blend. `blender -b croissant.blend --python pisado.py`"""
import bpy
from pathlib import Path
AQUI=Path(__file__).resolve().parent
O=bpy.data.objects;S=bpy.context.scene
for n in list(O.keys()):
    if n.startswith(('Pata','Boca','Cara_Ojo','Ceja')):bpy.data.objects.remove(O[n])
cuerpo=O['Croissant_Cuerpo'];cuerpo.animation_data_clear()
for n in('Pie_D','Pie_I'):O[n].animation_data_clear()
claro=bpy.data.materials['Croi_Claro']

def caja(nombre,col,fila,an,al,mat,capa):
    """En píxeles del sprite: col desde la izquierda y fila desde arriba."""
    x0,x1=-1.2+col*.1,-1.2+(col+an)*.1;z1,z0=2.3-fila*.1,2.3-(fila+al)*.1
    me=bpy.data.meshes.new(nombre);me.from_pydata([(x0,-capa,z0),(x1,-capa,z0),(x1,-capa,z1),(x0,-capa,z1)],[],[[0,1,2,3]])
    me.materials.append(mat);o=bpy.data.objects.new(nombre,me);S.collection.objects.link(o);return o

# las capas se abren por los lados
for n,o in [(o.name,o) for o in O if o.name.startswith('Croissant_Gajo')]:
    i=int(n.split('_')[2])
    if i>1:o.location.x*=1.18 if i<6 else 1.06
    if i in(2,3,4,5):o.location.z-=.04*(i//2)          # las capas caen hacia los lados y se ven una a una
for n in('Croissant_Gajo_1','Croissant_Gajo_1_Junta'):O[n].scale.x*=.86      # el centro, más estrecho: asoman las capas
(AQUI/'renders').mkdir(exist_ok=True)
# ancho, alto; migas (col, fila); pies (x). Los ojos > < se pintan en pisado_hoja.py: a 1 px, el render los emborrona
FOTOS=[(1.04,.74,[(2,13),(20,12),(0,16),(22,17)],.62),
       (1.08,.62,[(1,11),(21,10),(0,14),(23,15)],.70)]
piezas=[]
for f,(ancho,alto,migas,pie) in enumerate(FOTOS,1):
    for o in piezas:bpy.data.objects.remove(o)
    cuerpo.scale=(ancho,1,alto);cuerpo.location=(0,0,.12-.27*alto)
    for n,s in(('Pie_D',1),('Pie_I',-1)):O[n].location=(pie*s,-.9,.08)
    piezas=[]
    for i,(col,fl) in enumerate(migas):piezas.append(caja('miga',col,fl,2 if i<2 else 1,1,claro,2))
    S.frame_set(f);S.render.filepath=str(AQUI/'renders'/f'pisado_{f}.png');bpy.ops.render.render(write_still=True)
bpy.ops.wm.save_as_mainfile(filepath=str(AQUI/'croissant_pisado.blend'),compress=True,copy=True)
