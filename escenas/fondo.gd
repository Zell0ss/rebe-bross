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

static var _abajo := {}                     # textura -> color de su última fila


## Esquinas de arriba a la izquierda, en píxeles enteros de pantalla: {piruli, lejos: [...], cerca: [...]}.
static func sitios(camara: Vector2) -> Dictionary:
	return {
		"piruli": Vector2(PIRULI_X - camara.x * VELOCIDAD_LEJOS.x, FILA_PIRULI - camara.y * VELOCIDAD_LEJOS.y).round(),
		"lejos": _repetida(camara, VELOCIDAD_LEJOS, FILA_LEJOS),
		"cerca": _repetida(camara, VELOCIDAD_CERCA, FILA_CERCA),
	}


## Las cuatro capas, sobre el lienzo que sea. Por debajo, lejos y cerca siguen con el color de su última fila.
static func pintar(lienzo: CanvasItem, sprites: Sprites, camara: Vector2, pantalla: Vector2) -> void:
	var cielo := sprites.textura("fondo", "cielo")
	if cielo:
		lienzo.draw_texture(cielo, Vector2.ZERO)
	var capas := sitios(camara)
	var piruli := sprites.textura("fondo", "piruli")
	if piruli:
		lienzo.draw_texture(piruli, capas.piruli)
	for capa in ["lejos", "cerca"]:
		var textura := sprites.textura("fondo", capa)
		if textura == null:
			continue
		for sitio in capas[capa]:
			lienzo.draw_texture(textura, sitio)
		var abajo: float = capas[capa][0].y + textura.get_height()
		if abajo < pantalla.y:
			lienzo.draw_rect(Rect2(0, abajo, pantalla.x, pantalla.y - abajo), _color_de_abajo(textura))


static func _color_de_abajo(textura: Texture2D) -> Color:
	if not _abajo.has(textura):
		var imagen := textura.get_image()
		_abajo[textura] = imagen.get_pixel(0, imagen.get_height() - 1)
	return _abajo[textura]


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
