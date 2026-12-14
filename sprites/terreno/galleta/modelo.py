"""Galleta, ficha docs/arte/fichas/galleta.md. `blender -b --python modelo.py` rehace galleta_*.blend y renders/."""
import sys,math
from pathlib import Path
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parents[1]/'comun'))
from blender_px import *
BASE,SOMBRA,LUZ='C97A28','8A4513','E8A33D'

def cuerpo(n,rizo):
    """Arriba plano; a los lados y abajo, rizado que muerde como mucho 1 px."""
    rect(1,0,n-2,n-1,plano(BASE),0);rect(0,0,n,4,plano(BASE),0)
    k=(n-2)//rizo
    for i in range(k):
        c=i*(n-2)/k+1+(n-2)/k/2
        disco(c,n-rizo/2,rizo/2,rizo/2,plano(BASE),0)
        disco(rizo/2,c,rizo/2,rizo/2,plano(BASE),0);disco(n-rizo/2,c,rizo/2,rizo/2,plano(BASE),0)
    # muescas entre rizos
    for i in range(1,k):
        c=round(i*(n-2)/k+1)
        rect(0,c-1,2,2,plano(SOMBRA),2);rect(n-2,c-1,2,2,plano(SOMBRA),2);rect(c-1,n-2,2,2,plano(SOMBRA),2)

def marco(n,d):
    """Surco hundido a `d` px: sombra arriba e izquierda, luz en la pared de enfrente."""
    l=n-2*d
    rect(d,d,l,1,plano(SOMBRA),3);rect(d,d,1,l,plano(SOMBRA),3);rect(d,d+l-1,l,1,plano(SOMBRA),3);rect(d+l-1,d,1,l,plano(SOMBRA),3)
    rect(d+1,d+1,l-2,1,plano(LUZ),4);rect(d+1,d+1,1,l-2,plano(LUZ),4)

def borde_luz(n):
    rect(2,3,n-4,1,plano(LUZ),3);rect(2,3,1,n-6,plano(LUZ),3)
    rect(2,n-3,n-4,1,plano(SOMBRA),3);rect(n-3,4,1,n-6,plano(SOMBRA),3)

def azucar(n):
    rect(0,1,n,2,plano('FFF4DC'),6)
    for x in range(3,n-3,5):rect(x,2,2,1,plano('F3DDB3'),7)

def agujero(x,y):
    rect(x,y,2,2,plano(SOMBRA),5);rect(x,y+2,2,1,plano(LUZ),5)

def espiga(cx,filas,arriba,paso_x):
    """Granos en píxeles enteros, iguales a los dos lados: luz arriba a la izquierda y sombra debajo."""
    def grano(forma,x,y):
        for j,f in enumerate(forma.split()):
            for i,c in enumerate(f):
                if c!='.':rect(x+i,y+j,1,1,plano(dict(l=LUZ,s=SOMBRA)[c]),8)
    IZQ,DER,TOP,d=arriba
    for y in filas:
        grano(IZQ,cx-paso_x-len(IZQ.split()[0]),y);grano(DER,cx+paso_x,y)
    grano(TOP,cx-len(TOP.split()[0])//2,filas[0]-d)

def grande():
    escena(48,48);cuerpo(48,4);borde_luz(48);marco(48,7);azucar(48)
    for y in(13,22,31):
        for x in(11,35):agujero(x,y)
    rect(23,18,1,20,plano(LUZ),7);rect(24,19,1,19,plano(SOMBRA),7)                   # tallo
    espiga(24,(17,23,29),('ll... llll. lllll .slll ..sss','...ll .llll lllll llls. sss..','.ll. llll llll llls .ss.',7),1)

def pequena():
    escena(32,32);cuerpo(32,4);borde_luz(32);marco(32,5);azucar(32)
    for y in(10,20):
        for x in(7,23):agujero(x,y)
    rect(15,13,1,13,plano(LUZ),7);rect(16,14,1,12,plano(SOMBRA),7)
    espiga(16,(13,18),('ll.. lll. slll .sss','..ll .lll llls sss.','.ll. llll llls .ss.',5),1)

for nombre,arma in(('grande',grande),('pequena',pequena)):
    arma();guardar_y_renderizar(AQUI/f'galleta_{nombre}.blend',AQUI/'renders'/f'{nombre}.png')
