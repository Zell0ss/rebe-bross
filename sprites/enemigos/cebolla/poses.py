"""La cebolla: capas, poses y la geometría de cada una. Sin bpy ni PIL: lo leen modelo.py (Blender) y dibujar.py.
Lienzo de 64x72, pies en la fila 70, mira a la izquierda. Coordenadas en píxeles, y hacia abajo.
Ficha: docs/arte/fichas/cebolla.md."""
import math
AN,AL,PIES=64,72,71
# k: cuánto baja de alto cada capa (48x56 → 48x44). tonos: sombra, base, luz y los cortes del toon
CAPAS=dict(
    cebolla1=dict(k=56/56,tonos=('C97A28','E8A33D','FFD27A',(.22,.66)),vena='8A4513',brotes=3,piel='dorada'),
    cebolla2=dict(k=52/56,tonos=('DDB98A','F3DDB3','FFF4DC',(.25,.68)),vena='B98A5E',brotes=2,piel='crema'),
    cebolla3=dict(k=48/56,tonos=('B893A4','FFF4DC','FFF4DC',(.3,.7)),vena='85607F',brotes=1,piel='blanca'),
    cebolla_rinde=dict(k=44/56,tonos=('B893A4','FFF4DC','FFF4DC',(.3,.7)),vena='85607F',brotes=0,piel='blanca'))
VERDE=('5C6B2A','8C9A3E','BFC668')
# animaciones por capa: nombre → fotogramas
ANIM=dict(
    cebolla1=dict(quieto=2,hablar=2,aviso_onda=1,ataque_onda=1,bostezo=2,herida=1),
    cebolla2=dict(quieto=2,aviso_onda=1,ataque_onda=1,aviso_rama=1,ataque_rama=1,bostezo=2,herida=1),
    cebolla3=dict(quieto=2,aviso_onda=1,ataque_onda=1,aviso_rama=1,ataque_rama=1,aviso_aros=1,ataque_aros=1,bostezo=2,herida=1),
    cebolla_rinde=dict(hablar=2))
# la pose: dy (sube o baja el cuerpo), sq (aplastado), lean (inclina la punta, grados, + hacia la derecha),
# brazos y piernas relativos al cuerpo: (dx,dy,giro) y (dx,dy). Cara: ojos y boca.
BRAZOS=[(-20,3,12),(20,3,-12)]                      # el cercano (izquierda de la pantalla) y el lejano
PIERNAS=[(-8,0),(8,0)]
P=lambda **k:k
POSES={
 'quieto_1':P(ojos='n',boca='cerrada'),
 'quieto_2':P(dy=1,sq=.97,ojos='n',boca='cerrada'),
 'hablar_1':P(ojos='n',boca='cerrada',brazos=[(-21,0,25),(20,3,-12)]),
 'hablar_2':P(ojos='n',boca='habla',brazos=[(-22,-4,40),(20,3,-12)]),
 'aviso_onda_1':P(dy=-3,sq=1.02,brazos=[(-21,-1,30),(21,-1,-30)],piernas=[(-11,-6),(11,-6)],ojos='n',boca='cerrada'),
 'ataque_onda_1':P(sq=.9,brazos=[(-22,6,-10),(22,6,10)],piernas=[(-13,0),(13,0)],ojos='aprieta',boca='habla'),
 'aviso_rama_1':P(lean=8,brazos=[(-19,4,10),(21,-12,-35)],rama=True,ojos='n',boca='cerrada'),
 'ataque_rama_1':P(lean=-12,dx=-1,brazos=[(-24,3,78),(-14,6,82)],ojos='aprieta',boca='habla'),
 'aviso_aros_1':P(sq=1.02,mofletes=True,brazos=[(-19,5,8),(19,5,-8)],ojos='n',boca='puff'),
 'ataque_aros_1':P(lean=-6,brazos=[(-21,0,35),(21,0,-35)],ojos='aprieta',boca='soplo'),
 'bostezo_1':P(dy=-1,sq=1.03,brazos=[(-20,-6,35),(20,-6,-35)],ojos='cerrados',boca='bostezo'),
 'bostezo_2':P(brazos=[(-20,-2,25),(20,-2,-25)],ojos='cerrados',boca='bostezo2'),
 'herida_1':P(dx=3,lean=12,sq=.97,brazos=[(-21,-8,-30),(22,-8,35)],piernas=[(-8,0),(9,-4)],ojos='sorpresa',boca='o'),
}
# la capa 1 bosteza tapándose la boca con la mano
TAPA=[(-9,8,78),(20,-2,-25)]
# la rendida: sentada, con las patas hacia delante
RINDE=dict(
 hablar_1=P(dy=5,sq=.9,brazos=[(-12,12,60),(19,10,-15)],piernas=[(-17,-1),(-6,-3)],sentada=True,ojos='medio',boca='cerrada'),
 hablar_2=P(dy=5,sq=.9,brazos=[(-12,12,60),(19,10,-15)],piernas=[(-17,-1),(-6,-3)],sentada=True,ojos='medio',boca='habla'))

TAPA_X=-9
def pose(capa,nombre):
    if capa=='cebolla_rinde':return RINDE[nombre]
    p=dict(POSES[nombre])
    if capa=='cebolla1' and nombre.startswith('bostezo'):p['brazos']=TAPA;p['boca']='tapada' if nombre=='bostezo_1' else 'bostezo2t'
    if capa!='cebolla1' and 'rama' in nombre:p['rama']=p.get('rama',False)
    return p

def geometria(capa,nombre):
    """Todo lo que hay que poner, ya en píxeles y con la capa aplicada."""
    c=CAPAS[capa];k=c['k'];p=pose(capa,nombre)
    dx,dy,sq,lean=p.get('dx',0),p.get('dy',0),p.get('sq',1),p.get('lean',0)
    sc=lambda y:PIES+(y-PIES)*k
    rx,ry=19.0,17.5*k*sq;fondo=sc(65.5)+dy*k
    cx=32+dx;cy=fondo-ry
    sentada=p.get('sentada',False)
    tip_ry=11.0*k;tip_rx=8.0;tcy=cy-ry+2.5*k
    tcx=cx-1+math.sin(math.radians(lean))*3
    g=dict(capa=capa,pose=nombre,k=k,body=(cx,cy,rx,ry),tip=(tcx,tcy,tip_rx,tip_ry,lean*.6),cara=(cx-5+lean*.15,cy-2*k),
           mofletes=[],rama=bool(p.get('rama')),sprouts=[],ojos=p.get('ojos','n'),boca=p.get('boca','cerrada'),sentada=sentada)
    # piernas: pies de 5x4 en la línea del suelo
    g['piernas']=[(cx+px,PIES-4*k+py*k+(-0 if not sentada else 0),5.0 if not sentada else 6.5,4.0*k) for px,py in p.get('piernas',PIERNAS)]
    if sentada:g['piernas']=[(cx+px,PIES-4*k+py*k,8.0,4.0*k) for px,py in p['piernas']]
    g['brazos']=[(cx+bx,cy+by*k,4.2,8.0*k,gi) for bx,by,gi in p.get('brazos',BRAZOS)]
    if p.get('mofletes'):g['mofletes']=[(g['cara'][0]-12,g['cara'][1]+3*k,6.5*k+.8,6.5*k+.8),(g['cara'][0]+11,g['cara'][1]+3*k,6.0*k+.5,6.5*k+.8)]
    # brotes: (base x, base y, ángulo, largo, curva): salen de la punta
    top=tcy-tip_ry;bx=tcx;n=c['brotes']
    if n==3:S=[(-3,-42,14,-.55),(0,-4,15,.35),(2,36,12,.7)]
    elif n==2:S=[(-2,-55,11,-.7),(1,32,10,.6)]
    elif n==1:S=[(0,-75,10,-1.0)]
    else:S=[]
    g['sprouts']=[(bx+sx*.15,top+2.5*k,ang,l*(.85 if capa=='cebolla3' else 1),cur) for sx,ang,l,cur in S]
    return g

def ancho_en(g,y):
    """Medio ancho de la silueta (cuerpo y punta) en la fila y."""
    w=0
    for cx,cy,rx,ry,*_ in(g['body'],g['tip']):
        d=(y-cy)/ry
        if abs(d)<1:w=max(w,rx*math.sqrt(1-d*d))
    return w
def centro_en(g,y):
    for cx,cy,rx,ry,*_ in(g['tip'],g['body']):
        if abs((y-cy)/ry)<1:return cx
    return g['body'][0]
def venas(g,fases=(-62,-28,8,44,78)):
    """Meridianos de la cebolla: listas de puntos (x,y) de la punta al culo."""
    top=g['tip'][1]-g['tip'][3]+3;bot=g['body'][1]+g['body'][3]-2;L=[]
    for f in fases:
        pts=[];y=top
        while y<=bot:
            pts.append((centro_en(g,y)+ancho_en(g,y)*math.sin(math.radians(f))*.93,y));y+=1.5
        L.append(pts)
    return L
