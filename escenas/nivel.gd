extends Node2D
## Cualquier nivel, con cajas: lee botones, llama a Partida.paso() y dibuja. Las reglas están en nucleo/ (D15).
## Con "-- --auto" corre solo hacia la derecha y sale con 0 (hay partida y avanza) o 1.

const RUTA_PARAMETROS := "res://mundo/parametros.tres"
const RUTA_PALETA := "res://mundo/paleta.hex"
const RUTA_SONIDO := "res://sonidos/%s.wav"
const SONIDOS: Array[StringName] = [
	&"salto", &"salto_doble", &"carga", &"bizcocho", &"cambio_rebeca", &"cambio_josem", &"golpe", &"croissant",
	&"caramelo", &"banco", &"cosa", &"brote", &"tarta_cae", &"empuje",
]
const PANTALLA := Vector2(320, 240)
const TILE := Mapa.TILE
const ERRORES_A_LA_VISTA := 6
const FIN_SIN_TEXTOS := "FIN"
const TAMANO_LETRA := 10

enum Cierre { NO, FRASES, PANTALLA }        # qué se ve al llegar a Brote

## Puesto de cada color en mundo/paleta.hex: ocho rampas de cuatro, de oscuro a claro (docs/estilo.md).
enum Tono {
	CONTORNO = 0, TINTA = 2, SUELO_OSCURO = 4, SUELO = 5, CROISSANT = 6, GALLETA = 7, GRIETA = 8,
	BIZCOCHO = 10, BORDE = 11, CIELO = 14, MARCA = 15, HOJA = 17, BROTE = 18, CARAMELO = 21, CORAZON = 22,
	TARTA = 23, JOSEM = 25, COSA = 27, FRANJA = 28, REBECA = 29,
	TOTAL = 32,
}

@export_file("*.txt") var ruta_mapa := "res://niveles/gimnasio.txt"
@export_file("*.txt") var ruta_textos := ""  # vacío: el nivel no tiene
@export var mostrar_medidas := true          # alto y largo del último salto, para el gimnasio
@export var permitir_reiniciar := true       # Select vuelve al principio
@export var mirar_arriba_tiles := 2          # la cámara apunta más arriba que el héroe
@export var final_espera_s := 1.0            # entre las dos líneas de la pantalla final
@export var marcas_cielo_tiles := 4         # cada cuántos tiles hay una línea en el cielo
@export_group("Romper bizcocho")
@export var temblor_px := 2.0
@export var temblor_s := 0.1
@export var migas := 4
@export var migas_s := 0.5
@export var migas_velocidad := 90.0          # px/s
@export var migas_gravedad := 500.0          # px/s²
@export var migas_lado := 3.0                # px
@export var semilla := 20261214
@export_group("Parpadeo")
@export var parpadeo_pasos := 4              # pasos visible y pasos invisible
@export_group("Consola")
@export var auto_s := 3.0                    # lo que corre con --auto
@export var informe_fps_s := 5.0             # cada cuánto escribe los fps en el registro
@export_group("Sonido")
@export var voces_por_sonido := 4            # veces que puede sonar a la vez consigo mismo

var partida: Partida                        # null si hay errores
var errores: PackedStringArray
var voces := {}                             # evento -> AudioStreamPlayer; si falta el fichero, no está
var textos: Textos                          # null si el nivel no tiene
var automatico: bool

var _salida: Vector2                        # dónde empezó el modo automático
var _pasos_auto: int
var _fotogramas: int                        # desde el último informe de fps
var _reloj_us: int
var _peor_us: int
var _previo_us: int
var _paleta: PackedColorArray
var _pausado: bool
var _cierre := Cierre.NO
var _frases: PackedStringArray
var _frase: int
var _pasos_final: int
var _b_antes: bool
var _soltar_b: bool                         # tras reiniciar, B no vale hasta que se suelte
var _reloj: int                             # pasos jugados, para lo que se mueve solo en el dibujo
var _pausa_antes: bool
var _reiniciar_antes: bool
var _saltando: bool                         # hay un salto midiéndose
var _despegue: Vector2
var _alto_salto: float                      # píxeles
var _largo_salto: float
var _temblor: int                           # pasos que quedan
var _migas: Array[Dictionary] = []          # {pos, vel}
var _migas_quedan: int
var _pausa_caramelo: int                    # pasos que dura el hundimiento en curso
var _rng := RandomNumberGenerator.new()

@onready var _marcador: Label = $Marcador
@onready var _aviso: Label = $Aviso
@onready var _frase_label: Label = $Frase


func _ready() -> void:
	automatico = "--auto" in OS.get_cmdline_user_args()
	_cargar_sonidos()
	cargar(ruta_mapa, load(RUTA_PARAMETROS) as Parametros, ruta_textos)


func cargar(mapa_ruta: String, parametros: Parametros, textos_ruta := "") -> void:
	partida = null
	textos = null
	errores = _leer_paleta()
	var mapa := Mapa.desde_archivo(mapa_ruta)
	errores.append_array(mapa.errores)
	if not textos_ruta.is_empty():
		textos = Textos.desde_archivo(textos_ruta)
		errores.append_array(textos.errores)
	if parametros == null:
		errores.append("no se puede leer " + RUTA_PARAMETROS)
	else:
		errores.append_array(parametros.errores())
	if errores.is_empty():
		partida = Partida.new(mapa, parametros)
		_salida = partida.pos
	_pausado = false
	_empezar_de_nuevo()
	for etiqueta in [_marcador, _aviso, _frase_label]:
		etiqueta.add_theme_color_override("font_color", _color(Tono.BORDE))
	_escribir()
	queue_redraw()


func leer_entrada() -> Entrada:
	if automatico:
		return Entrada.de(1)
	var direccion := int(Input.is_action_pressed("derecha")) - int(Input.is_action_pressed("izquierda"))
	var saltar := Input.is_action_pressed("saltar")
	_soltar_b = _soltar_b and saltar
	return Entrada.de(direccion, saltar and not _soltar_b,
		Input.is_action_pressed("carga"), Input.is_action_pressed("cambiar"))


## Píxeles que se dibuja por debajo de donde está, mientras lo traga el caramelo.
func hundido() -> float:
	if partida == null or partida.quemandose == 0:
		return 0.0
	return Partida.ALTO * (1.0 - float(partida.quemandose) / _pausa_caramelo)


## Start+Select, como en los demás juegos de la consola.
func quiere_salir() -> bool:
	return Input.is_action_pressed("pausa") and Input.is_action_pressed("reiniciar")


## Píxeles hacia la derecha desde el principio; 0 si no hay partida.
func avance_auto() -> float:
	return partida.pos.x - _salida.x if partida else 0.0


## Toca lo que tenga voz. Lo demás es silencio, no un error.
func sonar(eventos: Array[StringName]) -> void:
	for evento in eventos:
		if evento == &"golpe" and &"caramelo" in eventos:
			continue                        # el caramelo suena en su lugar
		if voces.has(evento):
			voces[evento].play()


## Esquina de arriba a la izquierda de lo que se ve, en píxeles del mapa.
func camara() -> Vector2:
	var tope := Vector2(partida.mapa.ancho, partida.mapa.alto) * TILE - PANTALLA
	var centro := partida.caja().get_center() - Vector2(0, mirar_arriba_tiles * TILE)
	return (centro - PANTALLA / 2).round().clamp(Vector2.ZERO, tope)


## Con el reloj de verdad: el `delta` que da Godot viene suavizado y escondería los tirones.
func _process(_delta: float) -> void:
	var ahora := Time.get_ticks_usec()
	if _previo_us > 0:
		_fotogramas += 1
		_reloj_us += ahora - _previo_us
		_peor_us = maxi(_peor_us, ahora - _previo_us)
	_previo_us = ahora
	if _reloj_us >= informe_fps_s * 1e6:
		print("NIVEL fps=%.1f peor_ms=%.1f" % [_fotogramas * 1e6 / _reloj_us, _peor_us / 1000.0])
		_fotogramas = 0
		_reloj_us = 0
		_peor_us = 0


func _physics_process(_delta: float) -> void:
	if quiere_salir():
		get_tree().quit()
		return
	if automatico:
		_pasos_auto += 1
		if _pasos_auto > roundi(auto_s * Partida.PASOS_POR_SEGUNDO):
			_acabar_auto()
			return
	var pausa := Input.is_action_pressed("pausa")
	var reiniciar := permitir_reiniciar and Input.is_action_pressed("reiniciar")
	var pulsa_pausa := pausa and not _pausa_antes
	var pulsa_reiniciar := reiniciar and not _reiniciar_antes
	_pausa_antes = pausa
	_reiniciar_antes = reiniciar
	if partida == null:
		return
	if pulsa_pausa:
		_pausado = not _pausado
	if pulsa_reiniciar:
		partida.reiniciar()
		_empezar_de_nuevo()
	elif not _pausado and _cierre != Cierre.NO:
		_seguir_cierre()
	elif not _pausado:
		_reloj += 1
		var antes := partida.pos
		partida.paso(leer_entrada())
		sonar(partida.eventos)              # solo tras un paso: reiniciar() no vacía los eventos
		_medir_salto(antes)
		_mover_efectos()
		if partida.fin:
			_empezar_cierre()
	_escribir()
	queue_redraw()


func _cargar_sonidos() -> void:
	for evento in SONIDOS:
		var ruta := RUTA_SONIDO % evento
		if not ResourceLoader.exists(ruta):
			continue
		var voz := AudioStreamPlayer.new()
		voz.stream = load(ruta)
		voz.max_polyphony = voces_por_sonido
		add_child(voz)
		voces[evento] = voz


func _acabar_auto() -> void:
	for error in errores:
		printerr("NIVEL ", error)
	print("NIVEL mapa=%s avance=%.0f" % [partida.mapa.nombre if partida else "ninguno", avance_auto()])
	get_tree().quit(0 if avance_auto() > 0 else 1)


# --- Final del nivel ---

func _empezar_cierre() -> void:
	_frases = textos.frases(partida.cogidas.count(true)) if textos else PackedStringArray()
	_frase = 0
	_pasos_final = 0
	_b_antes = Input.is_action_pressed("saltar")     # si ya venía pulsado, hay que soltarlo
	_cierre = Cierre.PANTALLA if _frases.is_empty() else Cierre.FRASES


## B pasa de frase. En la pantalla final, cuando ya salen las dos líneas, empieza el nivel otra vez.
func _seguir_cierre() -> void:
	var b := Input.is_action_pressed("saltar")
	var pulsa := b and not _b_antes
	_b_antes = b
	if _cierre == Cierre.FRASES:
		if pulsa:
			_frase += 1
			if _frase >= _frases.size():
				_cierre = Cierre.PANTALLA
		return
	_pasos_final += 1
	if pulsa and _final_completo():
		partida.reiniciar()
		_empezar_de_nuevo()
		_soltar_b = true


func _final_completo() -> bool:
	return _pasos_final >= roundi(final_espera_s * Partida.PASOS_POR_SEGUNDO)


func _lineas_finales() -> PackedStringArray:
	var lineas := textos.finales if textos else PackedStringArray([FIN_SIN_TEXTOS])
	return lineas if _final_completo() or lineas.is_empty() else lineas.slice(0, 1)


func _empezar_de_nuevo() -> void:
	_cierre = Cierre.NO
	_soltar_b = false
	_reloj = 0
	_saltando = false
	_alto_salto = 0
	_largo_salto = 0
	_temblor = 0
	_pausa_caramelo = 0
	_migas.clear()
	_rng.seed = semilla


## Alto y largo del último salto, medidos en los pies, del despegue al suelo.
func _medir_salto(antes: Vector2) -> void:
	if &"salto" in partida.eventos:
		_saltando = true
		_despegue = antes
		_alto_salto = 0
		_largo_salto = 0
	if &"golpe" in partida.eventos or partida.quemandose > 0:
		_saltando = false
	if _saltando:
		_alto_salto = maxf(_alto_salto, _despegue.y - partida.pos.y)
		_largo_salto = absf(partida.pos.x - _despegue.x)
		_saltando = not partida.en_suelo


func _mover_efectos() -> void:
	_pausa_caramelo = maxi(_pausa_caramelo, partida.quemandose) if partida.quemandose > 0 else 0
	_temblor = maxi(_temblor - 1, 0)
	_migas_quedan = maxi(_migas_quedan - 1, 0)
	if _migas_quedan == 0:
		_migas.clear()
	for miga in _migas:
		miga.vel.y += migas_gravedad * Partida.DT
		miga.pos += miga.vel * Partida.DT
	if &"bizcocho" in partida.eventos:
		_temblor = roundi(temblor_s * Partida.PASOS_POR_SEGUNDO)
		_migas_quedan = roundi(migas_s * Partida.PASOS_POR_SEGUNDO)
		var origen := partida.caja().get_center() + Vector2(partida.mirando * TILE, 0)
		for i in migas:
			var angulo := _rng.randf_range(-PI, 0)
			_migas.append({"pos": origen, "vel": Vector2.from_angle(angulo) * migas_velocidad})


func _escribir() -> void:
	_marcador.visible = partida != null and _cierre != Cierre.PANTALLA
	_frase_label.visible = partida != null and _cierre == Cierre.FRASES and not _pausado
	_aviso.visible = partida == null or _pausado or _cierre == Cierre.PANTALLA
	if partida == null:
		_aviso.text = "\n".join(errores.slice(0, ERRORES_A_LA_VISTA))
		if errores.size() > ERRORES_A_LA_VISTA:
			_aviso.text += "\ny %d mas" % (errores.size() - ERRORES_A_LA_VISTA)
		return
	_aviso.text = "PAUSA" if _pausado else "\n".join(_lineas_finales())
	if _cierre == Cierre.FRASES:
		_frase_label.text = _frases[_frase]
	_marcador.text = "Josem" if partida.heroe == Partida.Heroe.JOSEM else "Rebeca"
	if mostrar_medidas:
		_marcador.text += "   alto %.1f   largo %.1f" % [_alto_salto / TILE, _largo_salto / TILE]


# --- Dibujo ---

func _draw() -> void:
	if partida == null or _cierre == Cierre.PANTALLA:
		draw_rect(Rect2(Vector2.ZERO, PANTALLA), _color(Tono.FRANJA))
		return
	draw_rect(Rect2(Vector2.ZERO, PANTALLA), _color(Tono.CIELO))
	var origen := camara()
	if _temblor > 0:
		origen.x += temblor_px if _temblor % 2 == 0 else -temblor_px
	draw_set_transform(-origen)
	_dibujar_marcas(origen)
	_dibujar_objetos()                      # detrás del héroe, para no taparle la cara
	_dibujar_heroe()                        # antes que el mapa, para que el caramelo lo tape
	_dibujar_mapa(origen)
	_dibujar_piezas()
	for c in partida.croissants:
		if c.vivo:
			_caja(c.caja(), Tono.CROISSANT)
			_ojo(c.caja(), c.direccion)
	for miga in _migas:
		draw_rect(Rect2(miga.pos.round(), Vector2.ONE * migas_lado), _color(Tono.BIZCOCHO))
	draw_set_transform(Vector2.ZERO)
	_dibujar_franja()
	if _cierre == Cierre.FRASES:
		_caja(_frase_label.get_rect(), Tono.FRANJA)


## Líneas fijas al mapa: con la cámara centrada, sin ellas no se nota que se corre.
func _dibujar_marcas(origen: Vector2) -> void:
	var cada := marcas_cielo_tiles * TILE
	for i in range(ceili(origen.x / cada), ceili((origen.x + PANTALLA.x) / cada)):
		draw_rect(Rect2(i * cada, origen.y, 1, PANTALLA.y), _color(Tono.MARCA))


func _dibujar_mapa(origen: Vector2) -> void:
	var primera := Vector2i((origen / TILE).floor())
	var ultima := Vector2i(((origen + PANTALLA) / TILE).ceil())
	for y in range(primera.y, ultima.y):
		for x in range(primera.x, ultima.x):
			var r := Rect2(x * TILE, y * TILE, TILE, TILE)
			match partida.celda(x, y):
				Mapa.SUELO:
					draw_rect(r, _color(Tono.SUELO if (x + y) % 2 == 0 else Tono.SUELO_OSCURO))
					if partida.celda(x, y - 1) == Mapa.AIRE:
						draw_rect(Rect2(r.position, Vector2(TILE, 3)), _color(Tono.BORDE))
				Mapa.CARAMELO:
					draw_rect(r, _color(Tono.CARAMELO))
				Mapa.BIZCOCHO:
					_caja(r, Tono.BIZCOCHO)
					var grieta := PackedVector2Array([Vector2(4, 1), Vector2(8, 6), Vector2(6, 10), Vector2(11, 15)])
					for i in grieta.size():
						grieta[i] += r.position
					draw_polyline(grieta, _color(Tono.GRIETA), 1)


func _dibujar_heroe() -> void:
	if partida.quemandose == 0 and (partida.invulnerable / parpadeo_pasos) % 2 == 1:
		return
	var r := partida.caja()
	r.position = (r.position + Vector2(0, hundido())).round()
	_caja(r, Tono.JOSEM if partida.heroe == Partida.Heroe.JOSEM else Tono.REBECA)
	_ojo(r, partida.mirando)


func _caja(r: Rect2, tono: Tono) -> void:
	var entera := Rect2(r.position.round(), r.size)
	draw_rect(entera, _color(Tono.CONTORNO))
	draw_rect(entera.grow(-1), _color(tono))


## Un ojo en el lado hacia el que mira.
func _ojo(r: Rect2, direccion: int) -> void:
	var x := r.end.x - 5 if direccion > 0 else r.position.x + 2
	draw_rect(Rect2(Vector2(x, r.position.y + 5).round(), Vector2(3, 3)), _color(Tono.BORDE))


## Corazones a la izquierda y, si el nivel las tiene, un hueco por cosa perdida a la derecha.
func _dibujar_franja() -> void:
	draw_rect(Rect2(0, 0, PANTALLA.x, TILE), _color(Tono.FRANJA))
	for i in partida.corazones:
		draw_rect(Rect2(4 + i * 12, 4, 8, 8), _color(Tono.CORAZON))
	var total := partida.cogidas.size()
	for i in total:
		var centro := Vector2(PANTALLA.x - 8 - (total - 1 - i) * 14, TILE / 2.0)
		draw_circle(centro, 5, _color(Tono.BORDE))
		draw_circle(centro, 4, _color(Tono.COSA if partida.cogidas[i] else Tono.FRANJA))


# --- Cajas del nivel ---

func _dibujar_objetos() -> void:
	var m := partida.mapa
	for c in m.carteles:
		_dibujar_cartel(c, m.carteles[c])
	for b in m.bancos:
		_dibujar_banco(b, b == partida.banco)
	for i in m.cosas.size():
		if not partida.cogidas[i]:
			var centro := Vector2(m.cosas[i] * TILE) + Vector2.ONE * TILE / 2
			centro.y += roundf(sin(_reloj * 0.08) * 1.5)
			draw_circle(centro, 7, _color(Tono.CONTORNO))
			draw_circle(centro, 6, _color(Tono.BORDE))
			draw_circle(centro, 4, _color(Tono.COSA))
	if m.brote != Mapa.NINGUNA:
		_dibujar_brote(m.brote)


func _dibujar_piezas() -> void:
	for z in partida.piezas:
		if z.tipo == Pieza.Tipo.TARTA:
			_dibujar_tarta(z)
		else:
			_dibujar_galleta(z)


## El botón de la consola que hay que usar: 0 B · 1 R1 · 2 B dos veces (Rebeca) · 3 A (Josem).
func _dibujar_cartel(celda: Vector2i, numero: int) -> void:
	var suelo := Vector2((celda.x + 0.5) * TILE, (celda.y + 1) * TILE)
	draw_rect(Rect2(suelo + Vector2(-1, -12), Vector2(3, 12)), _color(Tono.TINTA))
	_caja(Rect2(suelo + Vector2(-15, -28), Vector2(30, 17)), Tono.BORDE)
	var centro := suelo + Vector2(0, -20)
	match numero:
		0:
			_boton(centro, "B", Tono.TINTA)
		1:
			_caja(Rect2(centro - Vector2(10, 6), Vector2(20, 12)), Tono.TINTA)
			_letra(centro, "R1", Tono.BORDE)
		2:
			_boton(centro - Vector2(7, 0), "B", Tono.REBECA)
			_boton(centro + Vector2(7, 0), "B", Tono.REBECA)
		3:
			_boton(centro, "A", Tono.JOSEM)


func _boton(centro: Vector2, letra: String, tono: Tono) -> void:
	draw_circle(centro, 6.5, _color(tono))
	_letra(centro, letra, Tono.BORDE)


func _letra(centro: Vector2, letra: String, tono: Tono) -> void:
	var fuente := ThemeDB.fallback_font
	var ancho := fuente.get_string_size(letra, HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANO_LETRA - 1).x
	draw_string(fuente, centro + Vector2(-ancho / 2, 3).round(), letra, HORIZONTAL_ALIGNMENT_LEFT, -1,
		TAMANO_LETRA - 1, _color(tono))


## Apuntado, le sale una bandera.
func _dibujar_banco(celda: Vector2i, apuntado: bool) -> void:
	var p := Vector2(celda.x * TILE, (celda.y + 1) * TILE)
	_caja(Rect2(p + Vector2(-4, -9), Vector2(24, 4)), Tono.TINTA)
	_caja(Rect2(p + Vector2(-4, -16), Vector2(24, 4)), Tono.TINTA)
	for x in [-1, 14]:
		draw_rect(Rect2(p + Vector2(x, -5), Vector2(3, 5)), _color(Tono.CONTORNO))
	if apuntado:
		draw_rect(Rect2(p + Vector2(7, -34), Vector2(2, 18)), _color(Tono.CONTORNO))
		draw_colored_polygon(PackedVector2Array([p + Vector2(9, -34), p + Vector2(22, -30), p + Vector2(9, -26)]),
			_color(Tono.BROTE))


func _dibujar_brote(celda: Vector2i) -> void:
	var p := Vector2((celda.x + 0.5) * TILE, (celda.y + 1) * TILE)
	_caja(Rect2(p + Vector2(-8, -20), Vector2(16, 20)), Tono.BROTE)
	for lado in [-1, 1]:
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -20), p + Vector2(lado * 11, -30), p + Vector2(lado * 3, -20)]),
			_color(Tono.HOJA))
		draw_rect(Rect2(p + Vector2(lado * 4 - 1, -15), Vector2(3, 3)), _color(Tono.BORDE))


## Rosa con nata y guindas. Antes de caer tiembla, y suelta migas mientras tiembla y cae.
func _dibujar_tarta(z: Pieza) -> void:
	var r := z.caja
	if z.estado == Pieza.Estado.TIEMBLA:
		r.position.x += 1 if _reloj % 4 < 2 else -1
	_caja(r, Tono.TARTA)
	draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(r.size.x - 2, 5)), _color(Tono.BORDE))
	for x in range(8, int(r.size.x), TILE):
		draw_circle(r.position + Vector2(x, 3), 2.5, _color(Tono.CARAMELO))
	if z.estado == Pieza.Estado.TIEMBLA or z.estado == Pieza.Estado.CAE:
		for i in migas:
			var x := z.caja.position.x + 4 + i * (z.caja.size.x - 8) / maxi(migas - 1, 1)
			var y := z.caja.end.y + (_reloj * 2 + i * 9) % 20
			draw_rect(Rect2(Vector2(x, y).round(), Vector2.ONE * migas_lado), _color(Tono.BIZCOCHO))


func _dibujar_galleta(z: Pieza) -> void:
	_caja(z.caja, Tono.GALLETA)
	_caja(z.caja.grow(-3), Tono.GALLETA)
	for y in range(9, int(z.caja.size.y) - 4, 11):
		for x in range(8, int(z.caja.size.x) - 4, 11):
			draw_circle(z.caja.position + Vector2(x + (y % 2) * 4, y), 2, _color(Tono.TINTA))


# --- Paleta ---

func _leer_paleta() -> PackedStringArray:
	_paleta.clear()
	for linea in FileAccess.get_file_as_string(RUTA_PALETA).split("\n", false):
		_paleta.append(Color(linea.strip_edges()))
	if _paleta.size() != Tono.TOTAL:
		return PackedStringArray(["%s tiene %d colores y hacen falta %d" % [RUTA_PALETA, _paleta.size(), Tono.TOTAL]])
	return PackedStringArray()


## Sin paleta, blanco: al menos el error se puede leer.
func _color(tono: Tono) -> Color:
	return _paleta[tono] if tono < _paleta.size() else Color.WHITE
