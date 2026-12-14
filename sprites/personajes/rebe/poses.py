"""Rebeca: todas sus poses menos correr, que sigue en dibujar.py. Ficha: docs/arte/fichas/rebeca.md"""
from pathlib import Path
import ast,math,sys
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parent))
from PIL import Image
from figura import C,PIELES,mapa,dibujar,carrera,guardar
# La cabeza y el torso se leen de dibujar.py, que no se puede importar sin regenerar la escena.
M={n.targets[0].id:n.value.func.value.func.value.value for n in ast.parse((AQUI/'dibujar.py').read_text(encoding='utf8')).body
   if isinstance(n,ast.Assign) and getattr(n.targets[0],'id','') in('CABEZA','TORSO')}
CARA=mapa(M['CABEZA'])
GRITO=CARA[:10]+['.HHHhssssKKsss','.HHHhsssKKKKss','..hHHhSsKKKKs.']
T={k:C(v) for k,v in dict(K='2B1408',h='4A2A1A',H='6E4630',L='94684A',s='F3DDB3',S='DDB98A',g='23585C',w='FFF4DC',m='9C2F2A',
   y='E8A33D',Y='C97A28',c='2E2038',C='553A5C',l='85607F',manga='85607F',manga2='2E2038',pierna='3C8582',pierna2='23585C',
   bota='FFF4DC',bota2='B893A4').items()}
HEROE=dict(colores=T,cabezas=dict(normal=CARA,grito=GRITO),torsos=dict(normal=mapa(M['TORSO'])),separa={T['C']:T['c'],T['l']:T['c']})
viento=lambda f:[(3-i,14+round(1.4*math.sin(i*.8+f*math.pi/3))) for i in range(9)]
def animaciones(piel='crema'):
    s,S=PIELES[piel];H=dict(HEROE,colores=dict(T,s=C(s),S=C(S)))
    d=lambda oy,*a,**k:dibujar(H,oy,*a,**k)
    pies=dict(cadera=(-2,2),planta=(1,1))
    return {
     'quieto':[d(2,(0,0),(12,0),(-12,8),(10,14,3.2,10),**pies,bufanda=[(3,14),(2,14),(1,15),(1,16),(0,17),(0,18),(0,19),(1,20)]),
               d(3,(0,0),(12,0),(-12,8),(10,14,3.2,10),**pies,bufanda=[(3,14),(2,14),(1,15),(1,16),(0,17),(0,18),(0,19),(0,20)])],
     'correr':[carrera(H,f,(3,2,2,3,2,2),bufanda=viento(f)) for f in range(6)],
     'salto':[d(2,(62,-30),(-12,-45),(-35,20),(110,170,4,12,0),
               bufanda=[(3,14),(2,15),(1,16),(0,17),(-1,18),(-1,19),(-2,20),(-2,21),(-3,22)])],
     'caida':[d(2,(35,5),(-25,-10),(-95,-60,3.4,5,-1),(85,60,3.6,10,0),
               bufanda=[(3,14),(2,13),(1,12),(0,11),(-1,10),(-1,9),(-2,8),(-2,7),(-3,6),(-3,5)])],
     'segundo_salto':[d(3,(115,-25),(85,-60),(-100,-100,4.2,4,-1),(95,95,4.2,10,0),bufanda=b) for b in(
               [(3,13),(2,12),(1,11),(0,10),(-1,9),(-2,8),(-3,8),(-4,8),(-5,9),(-6,10),(-7,10),(-8,9)],
               [(3,15),(2,17),(1,18),(0,19),(-1,20),(-2,21),(-3,21),(-4,21),(-5,20),(-6,19),(-7,19),(-8,20)])],
     'golpe':[d(2,(20,-15),(80,50),(-110,-160,4,4,-1),(105,165,4,12,0),cabeza='grito',
               bufanda=[(3,14),(2,14),(1,15),(0,16),(-1,17),(-2,17),(-3,16),(-4,16)])],
    }
if __name__=='__main__':
    A=animaciones()
    for i,s in enumerate(A.pop('correr')):      # el motor tiene que dar la carrera ya hecha, píxel a píxel
        assert s.tobytes()==Image.open(AQUI/f'rebe_correr_{i+1}.png').convert('RGBA').tobytes(),f'correr {i+1} cambia'
    guardar(AQUI,'rebe',A)
