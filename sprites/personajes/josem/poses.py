"""Josem: mapas, colores y poses. `python poses.py` escribe los PNG. Ficha: docs/arte/fichas/josem.md"""
from pathlib import Path
import sys
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parent))
from figura import C,PIELES,mapa,dibujar,carrera,guardar
BARBA=('6E4630','94684A')               # lados, bigote y cejas; barbilla
# s/S piel, w brillo y blanco del ojo, G gafas, K pupila y boca, B/b barba, D mangas y capucha, t/j/J chaleco, X/x camiseta
ARRIBA="""
....ssssss....
...sswsssssS..
..Sswwsssssss.
"""
# dos filas de cejas. Altas: las del intento 2. Bajas: pegadas a la montura. Decididas: bajas e inclinadas hacia la nariz
CEJAS=dict(altas=""".SSssBBBssBBBs
.SSsssssssssss
""",bajas=""".SSsssssssssss
.SSssBBBssBBBs
""",decididas=""".SSssBBsssssBB
.SSssssBBsBBss
""")
OJOS="""SSSsssGGsssGGs
SGGGGGwKGGGwKG
.SSssGwKGsGwKG
.BSsssGGsssGGs
.BBsssssssSsss
.BBBBsBBBBBBBB
"""
CARA=OJOS+""".BBBBBBBKKKKBB
..BBBBbbbbbbB.
...BBbbbbbbB..
"""
GRITO=OJOS+""".BBBBBBKKKKKBB
..BBBBKKKKKbB.
...BBbbbbbbB..
"""
MUECA=ARRIBA+"""..SsssBBBsssss
.SSsssssssssss
SSSsssGGsssBBB
SGGGGGKKGsssss
SsSsssGGsGsGGs
.SSsssssssGKKG
.BSssssssssGGs
.BBssssssssSSs
.BBBBBBBBBBBBB
.BBBwwKwwKwwBB
..BBBwwKwwKwB.
...BBbbbbbbB..
"""
def cara(cejas,resto):return mapa(ARRIBA+"..Ssssssssssss\n"+CEJAS[cejas]+resto)
TORSO="""
..DDDDjxxxj...
..DDDjjxxxjj..
...tttjxxxjj..
...jjjjXXXjj..
...JJJJXXxJJ..
...jjjjXXxjj..
...jjjjXXxjj..
...JJJJXXxJJ..
...jjjjXxxjj..
...JJJJxxxJJ..
"""
HOMBRO="""
...KKKK..
..KttjjK.
.KtjjjJDK
.KjjjJDDD
jjJJJDDDD
jKKKKJDDD
KssKJDDD.
KssJDDD..
.KKKKK...
"""
MURO="""
.....Kss
.....Kss
.KKKKKDD
KttjjJDD
KtjjjJDD
KjjjJJDD
KJJJDDDD
.KKDDDD.
"""
def heroe(piel,cejas):
    B,b=BARBA;s,S=PIELES[piel]
    T={k:C(v) for k,v in dict(s=s,S=S,w='FFF4DC',G='16343A',K='2B1408',B=B,b=b,D='16343A',t='7DB8A8',j='3C8582',
       J='23585C',X='DDB98A',x='B98A5E',manga='16343A',manga2='16343A',pierna='553A5C',pierna2='2E2038',bota='6E4630',bota2='4A2A1A').items()}
    return dict(colores=T,cabezas=dict(normal=cara(cejas,CARA),carga=cara('decididas' if cejas=='bajas' else cejas,CARA),mueca=mapa(MUECA),grito=cara(cejas,GRITO)),torsos=dict(normal=mapa(TORSO)),
       encima=dict(hombro=mapa(HOMBRO),muro=mapa(MURO)),separa={T['j']:T['J'],T['t']:T['J']})
def animaciones(piel='cielo',cejas='bajas'):
    h=heroe(piel,cejas);d=lambda oy,*a,**k:dibujar(h,oy,*a,**k)
    emb=lambda p,q,n:d(5,p,q,None,(-70,-40,3.5,5),ox=8,dt=1,incl=.7,dc=(6,6),cabeza='carga',encima=('hombro',14,15),planta=(n,1-n))
    pies=dict(cadera=(-2,2),planta=(1,1))
    return {
     'quieto':[d(2,(0,0),(12,0),(-12,8),(10,14,3.2,10),**pies),
               d(3,(0,0),(12,0),(-12,8),(10,14,3.2,10),**pies)],
     'correr':[carrera(h,f,(3,2,2,3,2,2)) for f in range(6)],
     'salto':[d(2,(62,-30),(-12,-45),(-65,-110,3.5,5,0),(110,170,4,12,0))],
     'caida':[d(2,(35,5),(-25,-10),(-100,-135,4,4,-1),(85,120,4,10,0))],
     'carga_prep':[d(6,(10,-45),(70,0),(-40,85,3.6,5),(20,125,3.2,10),dt=-1,incl=.35,dc=(4,1),cabeza='carga',cadera=(-3,1),planta=(1,1))],
     'carga':[emb((72,5),(-48,-70),1),emb((-25,-95),(50,10),0)],
     'choque':[d(4,(-45,-40),(45,-5),None,(-60,-35,3.5,5),ox=9,incl=.5,dc=(4,2),cabeza='mueca',encima=('muro',13,11),planta=(1,1))],
     'golpe':[d(2,(20,-15),(80,50),(-110,-160,4,4,-1),(105,165,4,12,0),cabeza='grito')],
    }
if __name__=='__main__':guardar(AQUI,'josem',animaciones())
