class_name Entrada extends RefCounted
## Botones MANTENIDOS en un paso. Quién los acaba de pulsar lo deduce Partida.

var direccion: int                          # -1, 0, 1
var saltar: bool
var carga: bool
var cambiar: bool


static func de(d := 0, s := false, c := false, r := false) -> Entrada:
	var e := Entrada.new()
	e.direccion = d
	e.saltar = s
	e.carga = c
	e.cambiar = r
	return e
