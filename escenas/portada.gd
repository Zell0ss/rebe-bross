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
@export_group("Textos")
@export var texto_empezar := "Pulsa B"
@export var opciones: PackedStringArray = ["Seguir", "Empezar de cero"]
@export var marca_si := "> %s <"
@export var marca_no := "  %s  "
@export var separacion := "   "
@export var texto_aspecto_elegido := "Aspecto: < %s >"
@export var texto_aspecto_suelto := "Aspecto:   %s  "
@export var nombres_de_aspecto: PackedStringArray = ["Clásico", "Nuevo"]   # en el orden de Guardado.ASPECTOS
@export_file("*.cfg") var ruta_aspecto := "res://mundo/animaciones.cfg"
@export_multiline var texto_seguro := "¿Seguro? Se borra lo guardado\nA borrar   B volver"

var con_menu: bool                          # hay partida guardada: «Seguir» y «Empezar de cero» (D26)
var opcion: int
var confirmando: bool
var fila := 0                               # 0, la de siempre; 1, la del aspecto
var aspecto := "clasico"                    # el elegido; solo cambia si hay_nuevo
var hay_nuevo: bool                         # el aspecto nuevo está completo (D29)
var _antes := {}                            # acción -> si estaba pulsada en el paso anterior

var musica: AudioStreamPlayer
var titulo: Texture2D                       # si falta, sale la letra
var _nivel: Node2D
var _pasos: int

@onready var _titulo: Label = $Titulo
@onready var _pulsa: Label = $Pulsa
@onready var _aspecto: Label = $Aspecto


## El nivel ya ha cargado los dibujos y la paleta.
func preparar(nivel: Node2D) -> void:
	usar(nivel)
	var faltan := Sprites.faltan_del_aspecto_nuevo(ruta_aspecto)
	hay_nuevo = faltan.is_empty()
	for falta in faltan:
		printerr("ASPECTO no se ofrece el nuevo: ", falta)
	for etiqueta in [_titulo, _pulsa, _aspecto]:
		etiqueta.add_theme_color_override("font_color", _nivel.color(Nivel.Tono.BORDE))
		etiqueta.add_theme_color_override("font_outline_color", _nivel.color(Nivel.Tono.CONTORNO))
	_poner_titulo()
	musica = Nivel.voz_en_bucle(ruta_musica, musica_db)
	add_child(musica)


## Al cambiar de nivel: el anterior ya no existe.
func usar(nivel: Node2D) -> void:
	_nivel = nivel


func _poner_titulo() -> void:
	titulo = _nivel.sprites.textura("titulo", "portada")
	_titulo.visible = titulo == null
	queue_redraw()


func abrir(hay_guardado := false) -> void:
	_pasos = 0
	visible = true
	con_menu = hay_guardado
	opcion = 0
	confirmando = false
	fila = 0
	for accion in ["saltar", "carga", "izquierda", "derecha", "arriba", "abajo"]:     # hay que soltarlos antes
		_antes[accion] = Input.is_action_pressed(accion)
	_pulsa.visible = true
	_escribir()
	if musica.stream:
		musica.play()
	queue_redraw()


func cerrar() -> void:
	visible = false
	musica.stop()


## Lo que se ve debajo del nombre.
func texto() -> String:
	return _pulsa.text


## La fila de abajo; vacía si no hay dos aspectos que elegir.
func texto_aspecto() -> String:
	return _aspecto.text if _aspecto.visible else ""


## Un paso de la portada. Devuelve lo que se ha elegido: &"empezar", &"seguir", &"de_cero", &"aspecto", o nada todavía.
func paso() -> StringName:
	_pasos += 1
	_pulsa.visible = con_menu or (_pasos / parpadeo_pasos) % 2 == 0
	queue_redraw()
	var pulsa := {}
	for accion in _antes:
		var ahora := Input.is_action_pressed(accion)
		pulsa[accion] = ahora and not _antes[accion]
		_antes[accion] = ahora
	var elegido := &""
	if not confirmando and hay_nuevo and (pulsa.arriba or pulsa.abajo):
		fila = 1 if pulsa.abajo else 0
	elif fila == 1 and (pulsa.izquierda or pulsa.derecha):
		var cual: String = Guardado.ASPECTOS[1 if pulsa.derecha else 0]
		if cual != aspecto:
			aspecto = cual
			elegido = &"aspecto"
	elif not con_menu:
		if pulsa.saltar:
			elegido = &"empezar"
	elif confirmando:
		if pulsa.saltar:
			confirmando = false
		elif pulsa.carga:
			elegido = &"de_cero"
	elif fila == 1:
		pass                                # en la del aspecto, A no elige nada
	elif pulsa.izquierda or pulsa.derecha:
		opcion = 1 if pulsa.derecha else 0
	elif pulsa.carga:
		if opcion == 0:
			elegido = &"seguir"
		else:
			confirmando = true
	_escribir()
	return elegido


func _escribir() -> void:
	_aspecto.visible = hay_nuevo and not confirmando
	var plantilla := texto_aspecto_elegido if fila == 1 else texto_aspecto_suelto
	_aspecto.text = plantilla % nombres_de_aspecto[Guardado.ASPECTOS.find(aspecto)]
	if not con_menu:
		_pulsa.text = texto_empezar
	elif confirmando:
		_pulsa.text = texto_seguro
	else:
		var partes := PackedStringArray()
		for i in opciones.size():
			partes.append((marca_si if i == opcion and fila == 0 else marca_no) % opciones[i])
		_pulsa.text = separacion.join(partes)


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
