class_name Donut extends RefCounted
## Un donut: una caja de un tile que va y viene entre dos puntos. Lo mueve Partida.

const LADO := 16.0

var centro: Vector2                         # donde está ahora, sin contar lo que se hunde
var origen: Vector2
var destino: Vector2                        # igual que el origen si está quieto
var velocidad: float                        # píxeles por paso
var hacia_destino := true
var inofensivo: int                         # pasos que le quedan sin hacer daño ni rebotar, tras un pisotón
var duracion_inofensivo: int
var hundimiento: float                      # píxeles que baja, como máximo, al pisarlo


func copia() -> Donut:
	var d := Donut.new()
	d.centro = centro
	d.origen = origen
	d.destino = destino
	d.velocidad = velocidad
	d.hacia_destino = hacia_destino
	d.inofensivo = inofensivo
	d.duracion_inofensivo = duracion_inofensivo
	d.hundimiento = hundimiento
	return d


## Cuánto está hundido: baja y sube en triángulo mientras dura el pisotón.
func hundido() -> float:
	if inofensivo <= 0 or duracion_inofensivo <= 0:
		return 0.0
	var t := 1.0 - float(inofensivo) / duracion_inofensivo      # 0 al pisarlo, 1 al terminar
	return hundimiento * (1.0 - absf(2.0 * t - 1.0))


func caja() -> Rect2:
	return Rect2(centro.x - LADO / 2, centro.y - LADO / 2 + hundido(), LADO, LADO)


func pisar() -> void:
	inofensivo = duracion_inofensivo


func mover() -> void:
	inofensivo = maxi(inofensivo - 1, 0)
	var meta := destino if hacia_destino else origen
	var falta := meta - centro
	if falta.length() <= velocidad:
		centro = meta
		if destino != origen:
			hacia_destino = not hacia_destino
	else:
		centro += falta.normalized() * velocidad
