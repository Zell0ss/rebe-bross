"""Las tres cosas del nivel 2, ficha docs/arte/fichas/cosa-n2.md: zapatilla, medalla y botella. `blender -b --python modelo_n2.py`
rehace cosa_n2_*.blend y renders/. Las cosas del nivel 1 siguen en modelo.py: no se tocan."""
import sys
from pathlib import Path
AQUI=Path(__file__).resolve().parent;sys.path.insert(0,str(AQUI.parents[1]/'comun'))
from blender_px import *

def pix(x,y,mapa,col,capa):
    for j,f in enumerate(mapa.split()):
        for i,c in enumerate(f):
            if c=='#':rect(x+i,y+j,1,1,plano(col),capa)

def zapatilla():
    """15x9 de perfil, punta a la derecha. Lienzo: columnas 0 a 14, filas 4 a 12."""
    blanco=tonos('DDB98A','FFF4DC','FFF4DC',(.3,.8))
    poligono([(0,10),(15,10),(15,13),(0,13)],plano('B98A5E'),1)                              # la suela gruesa
    poligono([(0,10),(15,10),(15,11),(0,11)],plano('DDB98A'),2)                              # el borde claro de la suela
    poligono([(1,4),(5,4),(6,6.5),(9,7),(12,7.5),(15,9.5),(15,10),(1,10)],blanco,3)         # el cuerpo: caña alta atrás, bajando a la punta
    rect(2,8,12,1,plano('3C8582'),4)                                                         # la franja del lateral
    pix(7,6,'#. .# .#','F3DDB3',5);pix(10,7,'#.','F3DDB3',5)                                 # los cordones
    rect(2,4,3,1,plano('DDB98A'),5)                                                          # el borde de la caña
def medalla():
    """12x15 con la cinta: columnas 1 a 13, filas 0 a 14."""
    poligono([(1,0),(6,0),(9,8),(5,8)],plano('CF5240'),1);poligono([(8,0),(13,0),(9,8),(5,8)],plano('3C8582'),1)
    poligono([(5,0),(8,0),(9,6),(5,6)],plano('CF5240'),1)
    bola(7,9.8,4.9,4.9,tonos('C97A28','E8A33D','FFD27A',(.28,.85)),3)
    # la estrella grabada se pinta por código en hoja_n2.py: a 1 px el render la emborrona
def botella():
    """8x15 de pie: columnas 4 a 11, filas 0 a 14."""
    rect(6,0,4,3,plano('CF5240'),3)                                                          # tapón de boquilla
    rect(5,3,6,2,plano('3C8582'),1)                                                          # cuello
    rect(4,5,8,10,tonos('3C8582','7DB8A8','7DB8A8',(.33,.8)),2)                              # cuerpo
    rect(5,6,6,2,plano('FFF4DC'),4)                                                          # la franja clara: el agua
    rect(4,10,8,3,plano('F3DDB3'),5)                                                         # etiqueta lisa
for nombre,arma in(('zapatilla',zapatilla),('medalla',medalla),('botella',botella)):
    escena(16,16);arma();guardar_y_renderizar(AQUI/f'cosa_n2_{nombre}.blend',AQUI/'renders'/f'n2_{nombre}.png')
