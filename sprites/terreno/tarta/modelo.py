"""Tarta, ficha docs/arte/fichas/tarta.md. `blender -b --python modelo.py` rehace tarta_*.blend y renders/."""
import sys,math
from pathlib import Path
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parents[1]/'comun'))
from blender_px import *

def cuerpo(an,al,capas):
    y=0
    for h,col in capas:rect(0,y,an,h,plano(col),0);y+=h

def gota(x,y0,largo,ancho=4):
    """Nata que cae por delante, con la punta redonda y su sombra debajo."""
    rect(x,y0,ancho,largo,plano('F3DDB3'),2);disco(x+ancho/2,y0+largo,ancho/2,ancho/2,plano('F3DDB3'),2)
    rect(x,y0,ancho,largo,plano('B98A5E'),1);disco(x+ancho/2,y0+largo+1,ancho/2,ancho/2,plano('B98A5E'),1)

def guinda(cx,cy,r):
    disco(cx,cy+0.7,r+0.8,r+0.6,plano('DDB98A'),3)                                   # hueco en la nata: está hundida
    bola(cx,cy,r,r,tonos('5E1B1B','9C2F2A','9C2F2A'),5)
    n=2 if r>=3 else 1
    rect(math.floor(cx-r*0.55),math.floor(cy-r*0.6),n,n,plano('EE8A6A'),9)

def blonda(an,y,al,paso):
    rect(0,y,an,al-2,plano('FFF4DC'),4);rect(0,y,an,1,plano('B893A4'),5)
    for i in range(an//paso):
        cx=i*paso+paso/2
        disco(cx,y+al-2,paso/2,2.2,plano('FFF4DC'),4)
    for i in range(an//paso):
        rect(i*paso+paso//2-1,y+al-3,2,1,plano('B893A4'),5)                          # los calados

def grande():
    escena(64,32)
    cuerpo(64,32,[(4,'FFF4DC'),(4,'F3DDB3'),(1,'B98A5E'),(5,'DDB98A'),(1,'B98A5E'),(2,'FFF4DC'),(2,'CF5240'),(1,'F3DDB3'),(5,'DDB98A'),(2,'B98A5E')])
    for x,l in((3,3),(14,5),(19,2),(31,4),(44,5),(50,2),(59,3)):gota(x,7,l)
    for x in(10,24,40,54):guinda(x,5,3.6)
    for x,y in((6,12),(27,13),(37,11),(52,13),(58,11),(9,21),(22,22),(33,20),(47,22),(56,21),(15,20),(41,21)):
        rect(x,y,2,1,plano('B98A5E'),1)                                              # miga
    blonda(64,25,7,8)

def pequena():
    escena(32,16)
    cuerpo(32,16,[(3,'FFF4DC'),(2,'F3DDB3'),(2,'DDB98A'),(1,'FFF4DC'),(1,'CF5240'),(2,'DDB98A'),(1,'B98A5E'),(4,'FFF4DC')])
    for x,l in((4,1),(14,2),(27,1)):gota(x,4,l,3)
    for x in(9,22):guinda(x,3.5,2.6)
    for x in(3,17,29):rect(x,10,2,1,plano('B98A5E'),1)
    blonda(32,12,4,6)

for nombre,arma in(('grande',grande),('pequena',pequena)):
    arma();guardar_y_renderizar(AQUI/f'tarta_{nombre}.blend',AQUI/'renders'/f'{nombre}.png')
