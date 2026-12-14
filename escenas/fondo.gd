class_name Fondo
extends RefCounted
## Dónde va cada capa del fondo según la cámara (revisión de docs/arte/fichas/fondo.md).

const ANCHO_PANTALLA := 320.0
const ANCHO_CAPA := 640.0                   # lejos y cerca se repiten
const FILA_LEJOS := 97.0                    # fila de pantalla con la cámara arriba del todo
const FILA_PIRULI := 41.0
const FILA_CERCA := 130.0
const PIRULI_X := 872.0                     # una sola vez en el nivel
const VELOCIDAD_LEJOS := Vector2(0.2, 0.1)  # cuánto se mueve respecto al nivel
const VELOCIDAD_CERCA := Vector2(0.45, 0.2)


## Esquinas de arriba a la izquierda, en píxeles enteros de pantalla: {piruli, lejos: [...], cerca: [...]}.
static func sitios(camara: Vector2) -> Dictionary:
	return {
		"piruli": Vector2(PIRULI_X - camara.x * VELOCIDAD_LEJOS.x, FILA_PIRULI - camara.y * VELOCIDAD_LEJOS.y).round(),
		"lejos": _repetida(camara, VELOCIDAD_LEJOS, FILA_LEJOS),
		"cerca": _repetida(camara, VELOCIDAD_CERCA, FILA_CERCA),
	}


static func _repetida(camara: Vector2, velocidad: Vector2, fila: float) -> Array:
	var y := roundf(fila - camara.y * velocidad.y)
	var x := fposmod(-roundf(camara.x * velocidad.x), ANCHO_CAPA)
	if x > 0:
		x -= ANCHO_CAPA
	var sitios_capa := []
	while x < ANCHO_PANTALLA:
		sitios_capa.append(Vector2(x, y))
		x += ANCHO_CAPA
	return sitios_capa
