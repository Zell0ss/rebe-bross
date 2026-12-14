"""Banco y farola, ficha docs/arte/fichas/banco.md. `blender -b --python modelo.py` rehace banco_*.blend y renders/.
Lienzo de 32x40; los pies, en la fila 38."""
import sys
from pathlib import Path
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parents[1]/'comun'))
from blender_px import *
LISTON,LUZ,SOMBRA='6E4630','94684A','4A2A1A'

def liston(x,y,an,al):
    rect(x,y,an,al,plano(LISTON),3);rect(x,y,an,1,plano(LUZ),4);rect(x,y+al-1,an,1,plano(SOMBRA),4)

def banco():
    for x in(11,28):rect(x,22,2,17,plano(SOMBRA),1)          # montantes y patas traseras
    liston(9,23,22,3);liston(9,27,22,3)                      # respaldo
    liston(8,32,24,3)                                        # asiento
    for x in(9,29):rect(x,35,2,4,plano(SOMBRA),2)            # patas

def farola(encendida):
    rect(4,9,2,30,plano(SOMBRA),2);rect(2,37,6,2,plano(SOMBRA),3)      # poste y pie
    rect(2,8,6,1,plano(SOMBRA),3)        # copa y remate
    if encendida:
        disco(5,4.5,3.6,3.6,plano('FFD27A'),4);disco(5,4.5,2.4,2.4,plano('FFF4DC'),5)
    else:
        disco(5,4.5,3.6,3.6,plano('85607F'),4);rect(3,3,2,1,plano('B893A4'),5);rect(3,4,1,1,plano('B893A4'),5)

def mantel():
    # encima del asiento, colgando por delante en pico
    for y in range(30,37):
        for x in range(12,28):
            if y>=35 and not(12+(y-34)*2<=x<28-(y-34)*2):continue
            rect(x,y,1,1,plano('3C8582' if((x-12)//2+(y-30)//2)%2 else 'FFF4DC'),8)

for nombre,encendida in(('libre',False),('apuntado',True)):
    escena(32,40);banco();farola(encendida)
    if encendida:mantel()
    guardar_y_renderizar(AQUI/f'banco_{nombre}.blend',AQUI/'renders'/f'{nombre}.png')
