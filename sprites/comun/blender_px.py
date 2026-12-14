"""Modelar en Blender en píxeles de sprite: 1 px = 0,1 unidades, origen arriba a la izquierda, x a la derecha, y abajo.
`capa` es la profundidad: cuanto más alta, más cerca de la cámara. Método: sprites/sketches/automation.md."""
import bpy,bmesh,math
from pathlib import Path
U=0.1
RAIZ=Path(__file__).resolve().parents[2]
AN=AL=0

def lineal(h):
    f=lambda c:c/12.92 if c<=0.04045 else ((c+0.055)/1.055)**2.4
    return (*(f(int(h[i:i+2],16)/255) for i in (0,2,4)),1.0)

def escena(an,al):
    bpy.ops.wm.read_factory_settings(use_empty=True);camara(an,al)

def camara(an,al):
    """Cámara, sol y ajustes de render sobre la escena abierta, para un lienzo de an x al píxeles."""
    global AN,AL;AN,AL=an,al;s=bpy.context.scene
    cam=bpy.data.cameras.new('Camara');cam.type='ORTHO';cam.ortho_scale=max(an,al)*U
    o=bpy.data.objects.new('Camara',cam);o.location=(an*U/2,-20,al*U/2);o.rotation_euler=(math.pi/2,0,0)
    s.collection.objects.link(o);s.camera=o
    sol=bpy.data.lights.new('Sol','SUN');sol.energy=3.2
    o=bpy.data.objects.new('Sol',sol);o.rotation_euler=tuple(map(math.radians,(39.8,0,-36.9)))      # la del croissant
    s.collection.objects.link(o)
    s.render.engine='BLENDER_EEVEE';r=s.render;r.resolution_x,r.resolution_y=an*8,al*8;r.resolution_percentage=100
    r.film_transparent=True;r.filter_size=0.01;s.eevee.taa_render_samples=8;s.view_settings.view_transform='Standard'
    r.image_settings.file_format='PNG';r.image_settings.color_mode='RGBA'

def _material(nombre,arma):
    m=bpy.data.materials.get(nombre)
    if m:return m
    m=bpy.data.materials.new(nombre);m.use_nodes=True;t=m.node_tree;t.nodes.clear()
    out=t.nodes.new('ShaderNodeOutputMaterial');em=t.nodes.new('ShaderNodeEmission')
    t.links.new(em.outputs[0],out.inputs[0]);arma(t,em);return m

def plano(h):
    return _material('plano_'+h,lambda t,em:setattr(em.inputs['Color'],'default_value',lineal(h)))

def tonos(sombra,base,luz,cortes=(0.22,0.62)):
    """Tres tonos planos según la luz, como el croissant."""
    def arma(t,em):
        d=t.nodes.new('ShaderNodeBsdfDiffuse');d.inputs['Color'].default_value=(1,1,1,1)
        rgb=t.nodes.new('ShaderNodeShaderToRGB');ramp=t.nodes.new('ShaderNodeValToRGB');cr=ramp.color_ramp
        cr.interpolation='CONSTANT';cr.elements[0].position=0;cr.elements[0].color=lineal(sombra)
        cr.elements[1].position=cortes[0];cr.elements[1].color=lineal(base);cr.elements.new(cortes[1]).color=lineal(luz)
        t.links.new(d.outputs[0],rgb.inputs[0]);t.links.new(rgb.outputs[0],ramp.inputs[0]);t.links.new(ramp.outputs[0],em.inputs['Color'])
    return _material(f'tonos_{sombra}_{base}_{luz}_{cortes[0]}_{cortes[1]}',arma)

def _pon(nombre,malla,mat):
    malla.materials.append(mat);o=bpy.data.objects.new(nombre,malla);bpy.context.scene.collection.objects.link(o);return o

def poligono(puntos,mat,capa=0,nombre='poli'):
    """Plano de frente, con los vértices en esquinas de píxel."""
    me=bpy.data.meshes.new(nombre)
    me.from_pydata([(x*U,-capa*U,(AL-y)*U) for x,y in puntos],[],[list(range(len(puntos)))[::-1]])
    me.update();return _pon(nombre,me,mat)

def rect(x,y,an,al,mat,capa=0,nombre='rect'):
    return poligono([(x,y),(x+an,y),(x+an,y+al),(x,y+al)],mat,capa,nombre)

def bola(cx,cy,rx,ry,mat,capa=0,giro=0,fondo=None,nombre='bola'):
    """Elipsoide: coge volumen con `tonos`. giro en grados, positivo a la derecha."""
    bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=48,v_segments=24,radius=1)
    for f in bm.faces:f.smooth=True
    me=bpy.data.meshes.new(nombre);bm.to_mesh(me);bm.free();o=_pon(nombre,me,mat)
    o.location=(cx*U,-capa*U,(AL-cy)*U);o.scale=(rx*U,(fondo or min(rx,ry))*U*0.5,ry*U);o.rotation_euler=(0,math.radians(giro),0)
    return o

def disco(cx,cy,rx,ry,mat,capa=0,giro=0,n=48,nombre='disco'):
    g=math.radians(giro)
    P=[]
    for i in range(n):
        a=2*math.pi*i/n;x,y=rx*math.cos(a),ry*math.sin(a)
        P.append((cx+x*math.cos(g)-y*math.sin(g),cy+x*math.sin(g)+y*math.cos(g)))
    return poligono(P,mat,capa,nombre)

def guardar_y_renderizar(blend,png):
    s=bpy.context.scene;Path(png).parent.mkdir(exist_ok=True);(Path(png).parent/'.gdignore').touch()
    bpy.ops.wm.save_as_mainfile(filepath=str(blend),compress=True)
    s.render.filepath=str(png);bpy.ops.render.render(write_still=True)
