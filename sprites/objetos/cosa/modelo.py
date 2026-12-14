"""Las tres cosas perdidas, ficha docs/arte/fichas/cosa.md. `blender -b --python modelo.py` rehace cosa_*.blend y renders/."""
import sys
from pathlib import Path
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parents[1]/'comun'))
from blender_px import *

def pix(x,y,mapa,col,capa):
    """Píxeles sueltos: '#' pinta, '.' deja ver."""
    for j,f in enumerate(mapa.split()):
        for i,c in enumerate(f):
            if c=='#':rect(x+i,y+j,1,1,plano(col),capa)

def balon(sombra,base,luz):
    bola(8,8,7,7,tonos(sombra,base,luz,(0.3,0.75)),0)

def futbol():
    balon('DDB98A','FFF4DC','FFF4DC')
    pix(6,6,'.##. #### #### .##.','2E2038',20)                    # la mancha entera
    pix(6,2,'#### .##.','2E2038',20)                              # trozos en el borde
    pix(2,6,'#. ## ## #.','2E2038',20);pix(12,6,'.# ## ## .#','2E2038',20)
    pix(4,11,'## .#','2E2038',20);pix(10,11,'## #.','2E2038',20)

def baloncesto():
    balon('C8604A','C8604A','E88A5A')
    rect(7,1,1,14,plano('2B1408'),20);rect(1,7,14,1,plano('2B1408'),20)
    for y,x in enumerate((3,4,4,5,5,5,5,5,4,4,3),2):
        rect(x,y,1,1,plano('2B1408'),20);rect(14-x,y,1,1,plano('2B1408'),20)

def consola():
    # 16x10, de la fila 3 a la 12
    pix(0,3,'.###'+' ####'*8+' .###','CF5240',1);pix(12,3,'###.'+' ####'*8+' ###.','3C8582',1)
    rect(4,3,8,10,plano('2B1408'),2);rect(5,4,6,8,plano('16343A'),3)
    pix(6,5,'..# .#. #..','7DB8A8',5)                              # reflejo
    rect(2,5,1,2,plano('2B1408'),6);rect(13,9,1,2,plano('2B1408'),6)   # las palancas, cambiadas de altura

for nombre,arma in(('futbol',futbol),('baloncesto',baloncesto),('consola',consola)):
    escena(16,16);arma();guardar_y_renderizar(AQUI/f'cosa_{nombre}.blend',AQUI/'renders'/f'{nombre}.png')
