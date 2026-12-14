"""Josem: mapas, colores y poses. `python poses.py` escribe los PNG. Ficha: docs/arte/fichas/josem.md"""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parent))
from figura import C,mapa,dibujar,carrera,guardar
BARBAS={'gris':('85607F','B893A4'),'castana':('6E4630','94684A')}
# s/S piel, w brillo y blanco del ojo, G gafas, K pupila y boca, B/b barba, D mangas y capucha, t/j/J chaleco, X/x camiseta
ARRIBA="""
.....ssssss...
...SsssssssS..
..Ssswwssssss.
.SSsswssssssss
.SSsssssssssss
"""
LENTES=""".SSsssssssssss
SsSGGGGsGGGGss
SSGGwKGGGwKGss
.SSGwKGsGwKGss
.BBGGGGsGGGGss
"""
CARA=ARRIBA+LENTES+""".BBSssssssssSs
.BBBSBBBBBBBB.
..BBBbKKKbbB..
..BBBbbbbbbb..
....BBbbbb....
"""
MUECA=ARRIBA+""".SSsGGGGssssss
SSGGGKKGGsssss
SsSsGssGGGGGG.
.SSsGGGGsGKKG.
.BBSsssssGssG.
.BBSsssssGGGG.
.BBBBBBBBBBBB.
..BBwwKwwKwB..
..BBbwwKwwbb..
....BBbbbb....
"""
GRITO=ARRIBA+LENTES+""".BBSssssssssSs
.BBBSBBBBBBBB.
..BBBKKKKKbB..
..BBBKKKKKbb..
...BBbbbbbb...
"""
TORSO="""
..DDDDjXXXj...
..DDDjjXXXjj..
...tttjXXXjj..
...jjjjXXXjj..
...JJJJXXxJJ..
...jjjjXXxjj..
...jjjjXXxjj..
...JJJJXXxJJ..
...jjjjXxxjj..
...JJJJxxxJJ..
"""
HOMBRO="""
......KKKK...
....KKttjjJ..
...KttjjjjJD.
..KtjjjjjJDDD
.KjjjjjjjJDDD
jjjJJjjjJDDDD
jjjjjJJJDDDDD
JJJKKKKDDDDD.
.jKssJJDDDD..
..KssDDDD....
"""
def heroe(barba='gris'):
    B,b=BARBAS[barba]
    T={k:C(v) for k,v in dict(s='F3DDB3',S='DDB98A',w='FFF4DC',G='16343A',K='2B1408',B=B,b=b,D='16343A',t='7DB8A8',j='3C8582',
       J='23585C',X='DDB98A',x='B98A5E',manga='16343A',manga2='16343A',pierna='553A5C',pierna2='2E2038',bota='6E4630',bota2='4A2A1A').items()}
    return dict(colores=T,cabezas=dict(normal=mapa(CARA),mueca=mapa(MUECA),grito=mapa(GRITO)),torsos=dict(normal=mapa(TORSO)),
       encima=dict(hombro=mapa(HOMBRO)),separa={T['j']:T['J'],T['t']:T['J']})
def animaciones(barba='gris'):
    h=heroe(barba);d=lambda oy,*a,**k:dibujar(h,oy,*a,**k)
    emb=lambda p,q,n:d(5,p,q,None,(-70,-40,3.5,5),ox=8,dt=1,incl=.7,dc=(6,5),encima=('hombro',12,14),planta=(n,1-n))
    pies=dict(cadera=(-2,2),planta=(1,1))
    return {
     'quieto':[d(2,(0,0),(12,0),(-12,8),(10,14,3.2,10),**pies),
               d(3,(0,0),(12,0),(-12,8),(10,14,3.2,10),**pies)],
     'correr':[carrera(h,f,(3,2,2,3,2,2)) for f in range(6)],
     'salto':[d(2,(62,-30),(-12,-45),(-65,-110,3.5,5,0),(110,170,4,12,0))],
     'caida':[d(2,(35,5),(-25,-10),(-100,-135,4,4,-1),(85,120,4,10,0))],
     'carga_prep':[d(6,(10,-45),(70,0),(-40,85,3.6,5),(20,125,3.2,10),dt=-1,incl=.35,dc=(4,1),cadera=(-3,1),planta=(1,1))],
     'carga':[emb((72,5),(-48,-70),1),emb((-25,-95),(50,10),0)],
     'choque':[d(3,(-20,-20),(45,5),(-45,95,3.6,4),(50,150,3.4,10),dt=0,incl=-.2,dc=(-2,1),cabeza='mueca',cadera=(-1,1),planta=(1,1))],
     'golpe':[d(2,(20,-15),(80,50),(-110,-160,4,4,-1),(105,165,4,12,0),cabeza='grito')],
    }
if __name__=='__main__':guardar(AQUI,'josem',animaciones())
