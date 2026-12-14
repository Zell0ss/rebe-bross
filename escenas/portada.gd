extends Node2D
## El nombre, el fondo del nivel pasando despacio y los dos héroes corriendo. Los dibujos son los del nivel.

const Nivel := preload("res://escenas/nivel.gd")
const TILE := Mapa.TILE
const PANTALLA := Vector2(320, 240)
const PERIODO := 12800.0                    # píxeles tras los que el fondo se repite sin salto

@export_file("*.ogg") var ruta_musica := ""
@export var musica_db := -2.0
@export var velocidad := 120.0              # px/s: lo que corren los héroes
@export var camara_inicio := Vector2(3060, 96)  # con el Pirulí asomando
@export var suelo_y := 200.0
@export var heroes_x := Vector2(130, 186)   # Rebeca y Josem
@export var parpadeo_pasos := 30            # del «Pulsa B»
@export var titulo_en := Vector2(48, 27)     # esquina del nombre dibujado

var musica: AudioStreamPlayer
var titulo: Texture2D                       # si falta, sale la letra
var _nivel: Node2D
var _pasos: int

@onready var _titulo: Label = $Titulo
@onready var _pulsa: Label = $Pulsa


## El nivel ya ha cargado los dibujos y la paleta.
func preparar(nivel: Node2D) -> void:
	_nivel = nivel
	for etiqueta in [_titulo, _pulsa]:
		etiqueta.add_theme_color_override("font_color", _nivel.color(Nivel.Tono.BORDE))
		etiqueta.add_theme_color_override("font_outline_color", _nivel.color(Nivel.Tono.CONTORNO))
	_poner_titulo()
	musica = Nivel.voz_en_bucle(ruta_musica, musica_db)
	add_child(musica)


func _poner_titulo() -> void:
	titulo = _nivel.sprites.textura("titulo", "portada")
	_titulo.visible = titulo == null
	queue_redraw()


func abrir() -> void:
	_pasos = 0
	visible = true
	_pulsa.visible = true
	if musica.stream:
		musica.play()
	queue_redraw()


func cerrar() -> void:
	visible = false
	musica.stop()


func paso() -> void:
	_pasos += 1
	_pulsa.visible = (_pasos / parpadeo_pasos) % 2 == 0
	queue_redraw()


func _draw() -> void:
	var recorrido := fposmod(_pasos * velocidad / Partida.PASOS_POR_SEGUNDO, PERIODO)
	draw_rect(Rect2(Vector2.ZERO, PANTALLA), _nivel.color(Nivel.Tono.CIELO))
	Fondo.pintar(self, _nivel.sprites, camara_inicio + Vector2(recorrido, 0), PANTALLA)
	_dibujar_suelo(recorrido)
	var i := 0
	for nombre in ["rebe", "josem"]:            # Josem, dos fotogramas por delante para que no vayan a una
		var n: int = _nivel.sprites.fotograma(nombre, "correr", _pasos + i * 10)
		var textura: Texture2D = _nivel.sprites.textura(nombre, "correr", n)
		if textura:
			draw_texture(textura, Nivel.esquina_apoyada(textura.get_size(), Vector2(heroes_x[i], suelo_y)))
		i += 1
	if titulo:
		draw_texture(titulo, titulo_en)


## Un suelo sin fin, con las mismas piezas que el del nivel.
func _dibujar_suelo(recorrido: float) -> void:
	var celda := func(_x: int, y: int) -> String: return Mapa.SUELO if y >= 0 else Mapa.AIRE
	var primera := floori(recorrido / TILE)
	var resto := roundf(recorrido - primera * TILE)
	for fila in ceili((PANTALLA.y - suelo_y) / TILE):
		for columna in ceili(PANTALLA.x / TILE) + 1:
			var sitio := Vector2(columna * TILE - resto, suelo_y + fila * TILE)
			for pieza in Terreno.solido(celda, primera + columna, fila):
				var textura: Texture2D = _nivel.sprites.textura(pieza[0], pieza[1], pieza[2])
				if textura:
					draw_texture(textura, sitio)
