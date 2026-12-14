class_name Croissant extends RefCounted
## Datos de un croissant. Lo mueve Partida.

const ANCHO := 20.0
const ALTO := 18.0

var pos: Vector2                            # centro de los pies
var direccion: int = -1
var vivo: bool = true


func copia() -> Croissant:
	var c := Croissant.new()
	c.pos = pos
	c.direccion = direccion
	c.vivo = vivo
	return c


func caja() -> Rect2:
	return Rect2(pos.x - ANCHO / 2, pos.y - ALTO, ANCHO, ALTO)
