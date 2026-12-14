class_name Pieza extends RefCounted
## Un rectángulo sólido que se mueve en píxeles, fuera de la cuadrícula (D20). La mueve Partida.

enum Tipo { TARTA, GALLETA }
enum Estado { QUIETA, TIEMBLA, CAE, DESLIZA }

var tipo: Tipo
var estado := Estado.QUIETA
var caja: Rect2                             # en píxeles
var pasos: int                              # los que le quedan de temblor
var destino: float                          # x donde acaba el deslizamiento


static func nueva(que: Tipo, celdas: Rect2i) -> Pieza:
	var z := Pieza.new()
	z.tipo = que
	z.caja = Rect2(celdas.position * Mapa.TILE, celdas.size * Mapa.TILE)
	return z


func copia() -> Pieza:
	var z := Pieza.new()
	z.tipo = tipo
	z.estado = estado
	z.caja = caja
	z.pasos = pasos
	z.destino = destino
	return z
