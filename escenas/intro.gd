extends Node2D
## La intro: cuatro que se mueven solos según mundo/intro.cfg. Sin física y fuera de la partida.

const Nivel := preload("res://escenas/nivel.gd")
const TILE := Mapa.TILE
const PANTALLA := Vector2(320, 240)
const QUIENES: Array[String] = ["rebeca", "josem", "sobrino1", "sobrino2"]
const SPRITES := {"rebeca": "rebe", "josem": "josem", "sobrino1": "sobrinoa", "sobrino2": "sobrinob"}
const ACCIONES_QUE_SALTAN: Array[String] = ["carga", "pausa"]

@export_file("*.cfg") var ruta_guion := "res://mundo/intro.cfg"
@export var caja_sobrino := Vector2(12, 22)  # px, mientras no tengan dibujo
@export var camara := Vector2(0, 96)         # de dónde se saca el fondo

var guion := {}                             # quién -> pasos
var duracion: float
var fundido: float                          # segundo en que empieza a oscurecerse
var suelo: float                            # y de los pies, en pantalla
var errores: PackedStringArray

var _nivel: Node2D
var _pasos: int
var _antes := {}


func _ready() -> void:
	leer(ruta_guion)


func leer(ruta: String) -> void:
	errores = PackedStringArray()
	guion = {}
	var archivo := ConfigFile.new()
	if not FileAccess.file_exists(ruta) or archivo.load(ruta) != OK:
		errores.append("no se puede leer " + ruta)
		printerr("INTRO ", errores[0])
		return
	duracion = archivo.get_value("escena", "duracion", 0.0)
	fundido = archivo.get_value("escena", "fundido", duracion)
	suelo = archivo.get_value("escena", "suelo", 0)
	for quien in QUIENES:
		var pasos: Array = archivo.get_value(quien, "pasos", [])
		if pasos.is_empty() or not pasos.all(func(p: Variant) -> bool: return p is Array and p.size() in [4, 5]):
			errores.append("%s: cada paso es [segundo, x, animacion, mira] y, en un salto, su alto" % quien)
		else:
			guion[quien] = pasos


func abrir(nivel: Node2D) -> void:
	_nivel = nivel
	_pasos = 0
	visible = true
	_antes.clear()
	for accion in ACCIONES_QUE_SALTAN:      # solo la salta una pulsación que empiece durante ella
		_antes[accion] = Input.is_action_pressed(accion)
	queue_redraw()


## Un paso. Verdadero cuando se ha acabado o la han saltado.
func paso() -> bool:
	_pasos += 1
	queue_redraw()
	var saltada := false
	for accion in ACCIONES_QUE_SALTAN:
		var ahora := Input.is_action_pressed(accion)
		saltada = saltada or (ahora and not _antes[accion])
		_antes[accion] = ahora
	var fin := saltada or not errores.is_empty() or _pasos >= roundi(duracion * Partida.PASOS_POR_SEGUNDO)
	if fin:
		visible = false
	return fin


## Dónde está alguien en ese segundo: {x, y, animacion, mira}.
func estado_de(quien: String, segundo: float) -> Dictionary:
	var pasos: Array = guion[quien]
	var i := 0
	while i + 1 < pasos.size() and pasos[i + 1][0] <= segundo:
		i += 1
	var p: Array = pasos[i]
	var x := float(p[1])
	var y := suelo
	if i + 1 < pasos.size():
		var q: Array = pasos[i + 1]
		var u := clampf((segundo - p[0]) / (q[0] - p[0]), 0.0, 1.0)
		x = lerpf(p[1], q[1], u)
		if p.size() == 5:
			y -= p[4] * TILE * 4.0 * u * (1.0 - u)
	return {"x": x, "y": y, "animacion": p[2], "mira": p[3]}


func _draw() -> void:
	if _nivel == null:
		return
	draw_rect(Rect2(Vector2.ZERO, PANTALLA), _nivel.color(Nivel.Tono.CIELO))
	Fondo.pintar(self, _nivel.sprites, camara, PANTALLA)
	var celda := func(_x: int, y: int) -> String: return Mapa.SUELO if y >= 0 else Mapa.AIRE
	for fila in ceili((PANTALLA.y - suelo) / TILE):
		for columna in ceili(PANTALLA.x / TILE):
			var sitio := Vector2(columna * TILE, suelo + fila * TILE)
			for pieza in Terreno.solido(celda, columna, fila):
				var textura: Texture2D = _nivel.sprites.textura(pieza[0], pieza[1], pieza[2])
				if textura:
					draw_texture(textura, sitio)
	var segundo := float(_pasos) / Partida.PASOS_POR_SEGUNDO
	for quien in guion:
		_dibujar(quien, estado_de(quien, segundo))
	if segundo > fundido and duracion > fundido:
		draw_rect(Rect2(Vector2.ZERO, PANTALLA), Color(0, 0, 0, clampf((segundo - fundido) / (duracion - fundido), 0, 1)))


## Sprite, animación y fotograma con que sale alguien.
func dibujo_de(quien: String, animacion: String) -> Array:
	var sprites: Sprites = _nivel.sprites
	var nombre: String = SPRITES[quien]
	var pasos := _pasos
	if not sprites.tiene(nombre, animacion):
		if animacion == "andar":             # sin dibujo de andar, correr a la mitad
			pasos /= 2
		animacion = "correr" if animacion == "andar" else "quieto"
	return [nombre, animacion, sprites.fotograma(nombre, animacion, pasos)]


func _dibujar(quien: String, e: Dictionary) -> void:
	var pies := Vector2(e.x, e.y).round()
	var sprites: Sprites = _nivel.sprites
	if SPRITES.has(quien):
		var dibujo := dibujo_de(quien, e.animacion)
		var textura := sprites.textura(dibujo[0], dibujo[1], dibujo[2])
		if textura:
			var medida := textura.get_size()
			var esquina := Nivel.esquina_apoyada(medida, pies)
			var rect := Rect2(esquina, Vector2(medida.x * e.mira, medida.y))   # ancho negativo: volteado
			draw_texture_rect(textura, rect, false)
			return
	var r := Rect2(pies - Vector2(caja_sobrino.x / 2, caja_sobrino.y), caja_sobrino)
	draw_rect(r, _nivel.color(Nivel.Tono.CONTORNO))
	draw_rect(r.grow(-1), _nivel.color(Nivel.Tono.COSA if quien == "sobrino1" else Nivel.Tono.JOSEM))
	draw_rect(Rect2(Vector2(pies.x + e.mira * 3 - 1, r.position.y + 5), Vector2(3, 3)), _nivel.color(Nivel.Tono.BORDE))
