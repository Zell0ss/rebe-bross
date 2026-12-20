extends Node2D
## Cualquier nivel: lee botones, llama a Partida.paso() y dibuja. Las reglas están en nucleo/ (D15).
## Con "-- --auto" corre solo hacia la derecha y sale con 0 (hay partida y avanza) o 1.

signal musica_cambiada(suena: bool)       # desde la pausa; quien guarda lo apunta
signal llegado                              # a Brote o a los sobrinos, antes de que hablen
signal terminado                             # tras la pantalla final, con el nivel ya como nuevo

const RUTA_PARAMETROS := "res://mundo/parametros.tres"
const RUTA_PALETA := "res://mundo/paleta.hex"
const RUTA_SONIDO := "res://sonidos/%s.wav"
const RUTA_ANIMACIONES := "res://mundo/animaciones.cfg"
const NOMBRES := {Partida.Heroe.REBECA: "rebe", Partida.Heroe.JOSEM: "josem"}
const SONIDOS: Array[StringName] = [
	&"salto", &"salto_doble", &"carga", &"bizcocho", &"cambio_rebeca", &"cambio_josem", &"golpe", &"croissant",
	&"caramelo", &"banco", &"cosa", &"brote", &"tarta_cae", &"empuje",
	&"aviso", &"ataque", &"capa", &"paraguas", &"paraguas_roto",
	&"donut", &"hojaldre_tiembla", &"hojaldre_cae",
]
const BUS_MUSICA := &"Musica"              # toda la música sale por él y los efectos no (default_bus_layout.tres)
const PANTALLA := Vector2(320, 240)
const TILE := Mapa.TILE
const ERRORES_A_LA_VISTA := 6
const FIN_SIN_TEXTOS := "FIN"
const TAMANO_LETRA := 10
const COSAS: Array[String] = ["futbol", "baloncesto", "consola"]   # de izquierda a derecha en el mapa
const CARTELES: Array[String] = ["salto", "cambio", "doble", "carga"]   # por el número del mapa
const CAPAS: Array[Tono] = [Tono.CEBOLLA_1, Tono.CEBOLLA_2, Tono.CEBOLLA_3]   # el color de la cebolla según las capas que le quedan
const PIELES: Array[String] = ["capa", "capa2", "capa3"]   # la que sale volando con cada capa
const PELIGROS := {&"onda": "onda", &"rama": "rama", &"aros": "aro"}   # el dibujo de lo que lanza cada ataque
const PIEZA_GRANDE := {Pieza.Tipo.TARTA: 64.0, Pieza.Tipo.GALLETA: 48.0}   # ancho desde el que es la grande

enum Cierre { NO, FRASES, PANTALLA, SENTADOS, CONSOLA }   # qué se ve al llegar; las dos últimas, solo con los sobrinos

## Puesto de cada color en mundo/paleta.hex: nueve rampas de cuatro, de oscuro a claro (docs/estilo.md).
enum Tono {
	CONTORNO = 0, TINTA = 2, SUELO_OSCURO = 4, SUELO = 5, CROISSANT = 6, GALLETA = 7, GRIETA = 8,
	BIZCOCHO = 10, BORDE = 11, CIELO = 14, MARCA = 15, HOJA = 17, BROTE = 18, CARAMELO = 21, CORAZON = 22,
	TARTA = 23, JOSEM = 25, COSA = 27, FRANJA = 28, REBECA = 29,
	CEBOLLA_1 = 31, CEBOLLA_2 = 30, CEBOLLA_3 = 3,          # una por capa, de lila a piel seca
	AZUL_SOMBRA = 32, AZUL_OSCURO = 33, AZUL = 34, AZUL_CLARO = 35,   # D28
	TOTAL = 36,
}

@export_file("*.txt") var ruta_mapa := "res://niveles/gimnasio.txt"
@export_file("*.txt") var ruta_textos := ""  # vacío: el nivel no tiene
@export var nombres_cosas: Array[String] = COSAS   # sus dibujos, de izquierda a derecha; "" = sin dibujo todavía
@export var mostrar_medidas := true          # alto y largo del último salto, para el gimnasio
@export var permitir_reiniciar := true       # Select vuelve al principio
@export var mirar_arriba_tiles := 2          # la cámara apunta más arriba que el héroe
@export var final_espera_s := 1.0            # entre las dos líneas de la pantalla final
@export var marcas_cielo_tiles := 4         # cada cuántos tiles hay una línea en el cielo
@export var frase_en := Rect2(16, 18, 288, 32)   # dónde se habla: bajo el marcador, que abajo tapa a quien está de pie
@export var nombre_x := 46.0                 # dónde empieza el nombre, tras los corazones
@export var nombre_hueco_paraguas := 18.0    # lo que se aparta para dejar sitio a su icono
@export_group("Bizcocho y tarta")
@export var temblor_px := 2.0
@export var temblor_s := 0.1
@export var migas := 4
@export var migas_lado := 3.0                # px
@export_group("Cámara")
@export var pan_px := 6.0                    # lo que se mueve por paso al cambiar de sitio, p. ej. al cerrarse la puerta
@export_group("Cebolla")
@export var cebolla_ancla := Vector2(32, 70)  # sus pies dentro del lienzo de 64x72
@export var piel_vuelo := Vector2(-1.2, -1.0) # px por paso de la piel arrancada
@export_group("Paraguas")
@export var paraguas_espalda := Vector2(-6, 2)   # del centro de los pies, mirando a la derecha, y de lo alto del dibujo del héroe
@export var paraguas_vuelo := Vector2(-2.5, -3.5) # px por paso al romperse: atrás y arriba
@export var paraguas_vuelo_s := 1.0          # lo que tarda en salirse
@export_group("Mazmorra")
@export var caja_sobrino := Vector2(20, 28)  # px que ocupa cada uno, sentado
@export var sobrinos_x: PackedFloat32Array = [-2, 22]    # px desde el centro de la S
@export var heroes_sentados_x: PackedFloat32Array = [-54, -28]   # Rebeca y Josem, al sentarse con ellos
@export var cosas_x_tiles: PackedFloat32Array = [-5.25, 3.5, -6.5, 4.75, -7.75, 6]   # dónde va cada cosa recogida, desde la S
@export var caja_cosa := Vector2(16, 16)
@export var cosas_de_antes: Array[String] = ["futbol", "baloncesto", "consola", "zapatilla", "medalla", "botella"]   # tres por nivel
@export var cojines_x: PackedFloat32Array = [-148, -76, 48]
@export var merienda_x: PackedFloat32Array = [-163, 108, 126]
@export_group("Final")
@export var atajo_tiles := 8.0               # con --final, a cuántos tiles de los sobrinos se empieza
@export var sentados_s := 5.0                # los cuatro juntos, antes de la consola
@export var consola_s := 5.0                 # el primer plano, antes de «FIN»
@export var minimo_escena_s := 1.0           # hasta que B puede adelantar cada uno
@export_group("Parpadeo")
@export var parpadeo_pasos := 4              # pasos visible y pasos invisible
@export_group("Consola")
@export var auto_s := 3.0                    # lo que corre con --auto
@export_file("*.txt") var ruta_medida := "res://pruebas/recorridos/N1.txt"   # lo que rejuega «-- --medir»
@export var informe_fps_s := 5.0             # cada cuánto escribe los fps en el registro
@export_group("Sonido")
@export var voces_por_sonido := 4            # veces que puede sonar a la vez consigo mismo
@export_group("Voz de Brote")
@export var letras_por_s := 30.0
@export var letras_por_silaba := 2
@export var voz_hz := Vector2(230, 380)      # entre qué tonos sale cada sílaba
@export var voz_cebolla_hz := Vector2(120, 210)   # la de Brote, más grave
@export var voz_base_hz := 300.0             # el de brote.wav (herramientas/sonidos.py)
@export var semilla_voz := 20261214
@export_group("Música")
@export_file("*.ogg") var ruta_musica := ""   # vacío: sin música
@export_file("*.ogg") var ruta_musica_pelea := ""   # con la sala cerrada; vacío: sigue la del nivel
@export_file("*.ogg", "*.wav") var ruta_musica_final := ""   # con la salida abierta y hasta «FIN»; vacío: sigue la del nivel
@export var musica_db := -10.0               # por debajo de los efectos
@export var musica_pausa_db := -20.0

var partida: Partida                        # null si hay errores
var errores: PackedStringArray
var voces := {}                             # evento -> AudioStreamPlayer; si falta el fichero, no está
var textos: Textos                          # null si el nivel no tiene
var musica: AudioStreamPlayer
var silabas := 0                            # las que ha dicho Brote en este final
var automatico: bool
var sprites: Sprites                        # los dibujos; lo que falte sale como caja
var aspecto := "clasico"                    # el de los héroes (D29)
var postura := Postura.new()
var efectos: Array[Dictionary] = []         # se animan una vez: {sprite, animacion, edad} y pos, o pies y direccion

var _ruta_sonando: String                   # la canción que tiene puesta el reproductor
var _cosas_guardadas: Array[String] = []    # las de los niveles anteriores, para la mazmorra
var _pasos_escena: int                      # los que lleva SENTADOS o CONSOLA
var _sala_cerrandose := -1                  # pasos desde que bajó la reja; -1, abierta
var _salida_abriendose := -1                # lo mismo con la puerta de salida
var _salida: Vector2                        # dónde empezó el modo automático
var _pasos_auto: int
var trozos: Trozos                          # D31: el suelo, ya dibujado, en tiras
var _detras: Node2D                         # lo que va por debajo del suelo; el nivel dibuja lo de encima
var _c: CanvasItem                          # sobre qué se está dibujando ahora
var _caramelo_en := {}                      # columna -> filas de caramelo, de una vez al cargar
var _puertas_vistas := [false, false]       # sala cerrada, salida abierta: cambian el suelo
var _medida: Array[String] = []             # con «--medir»: una línea de botones por paso
var _paso_medida := 0
var _medidos := 0                           # fotogramas y microsegundos de toda la medida
var _medidos_us := 0
var _fotogramas: int                        # desde el último informe de fps
var _reloj_us: int
var _peor_us: int
var _previo_us: int
var _paleta: PackedColorArray
var _pausado: bool
var _cierre := Cierre.NO
var _charla: bool                           # la cebolla está hablando, con el nivel en marcha
var _vista: Vector2                         # esquina de lo que se ve, que persigue a camara()
var _frases: PackedStringArray
var _frase: int
var _pasos_frase: int                       # los que lleva escribiéndose
var _a_la_vista: int                        # caracteres de la frase que ya salen
var _letras: int                            # de esos, los que suenan
var _voz_rng := RandomNumberGenerator.new()
var _pasos_final: int
var _b_antes: bool
var _soltar_b: bool                         # tras reiniciar, B no vale hasta que se suelte
var _hay_que_avisar: bool                   # de que ha terminado
var _reloj: int                             # pasos jugados, para lo que se mueve solo en el dibujo
var _pausa_antes: bool
var _izquierda_antes: bool
var _derecha_antes: bool
var _reiniciar_antes: bool
var _saltando: bool                         # hay un salto midiéndose
var _despegue: Vector2
var _alto_salto: float                      # píxeles
var _largo_salto: float
var _temblor: int                           # pasos que quedan
var _pausa_caramelo: int                    # pasos que dura el hundimiento en curso
var _corazones_enteros: int                 # los que se tienen al empezar
var _vivos: Array[bool] = []                # croissants vivos en el paso anterior
var _crujiendo := {}                        # celda de hojaldre -> pasos que lleva crujiendo
var _hinchando := {}                        # celda de hojaldre -> pasos que lleva volviendo
var _caidos := {}                           # celdas de hojaldre que no estaban en el paso anterior

@onready var _marcador: Label = $Marcador
@onready var _aviso: Label = $Aviso
@onready var _frase_label: Label = $Frase


func _ready() -> void:
	automatico = "--auto" in OS.get_cmdline_user_args()
	if "--medir" in OS.get_cmdline_user_args():
		poner_medida(FileAccess.get_file_as_string(ruta_medida))
	_cargar_sonidos()
	_cargar_dibujos()
	_frase_label.position = frase_en.position
	_frase_label.size = frase_en.size
	_frase_label.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING   # las letras no se mueven
	musica = voz_en_bucle(ruta_musica, musica_db)
	_ruta_sonando = ruta_musica
	add_child(musica)
	_c = self
	_detras = Node2D.new()
	_detras.show_behind_parent = true
	_detras.draw.connect(_dibujar_detras)
	add_child(_detras)
	trozos = Trozos.new()
	_detras.add_child(trozos)
	cargar(ruta_mapa, load(RUTA_PARAMETROS) as Parametros, ruta_textos)
	if "--final" in OS.get_cmdline_user_args():
		ir_al_final()


## Atajo para mirar el final sin jugar el juego entero: la cebolla vencida, todo recogido y a unos pasos de los sobrinos.
func ir_al_final() -> void:
	if partida == null or partida.mapa.sobrinos == Mapa.NINGUNA:
		return
	partida.sala_cerrada = true
	partida.salida_abierta = true
	if partida.cebolla:
		partida.cebolla.estado = Cebolla.Estado.RENDIDA
	var s := partida.mapa.sobrinos
	partida.pos = Vector2((s.x - atajo_tiles) * TILE, (s.y + 1) * TILE)
	_cosas_guardadas = cosas_de_antes.duplicate()
	_vista = camara()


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
	errores.append_array(errores_de_la_cebolla(mapa, load(Partida.RUTA_CEBOLLA) as ParametrosCebolla))
	if errores.is_empty():
		partida = Partida.new(mapa, parametros)
		_corazones_enteros = parametros.corazones
		_salida = partida.pos
	_pausado = false
	_preparar_suelo()
	_empezar_de_nuevo()
	for etiqueta in [_marcador, _aviso, _frase_label]:
		etiqueta.add_theme_color_override("font_color", _color(Tono.BORDE))
	_escribir()
	_redibujar()


## Los números de la cebolla solo importan si el mapa la tiene.
func errores_de_la_cebolla(mapa: Mapa, numeros: ParametrosCebolla) -> PackedStringArray:
	if mapa.cebolla == Mapa.NINGUNA:
		return PackedStringArray()
	if numeros == null:
		return PackedStringArray(["no se puede leer " + Partida.RUTA_CEBOLLA])
	return numeros.errores()


## Desde la portada: el nivel entero otra vez, con su música desde el principio.
func empezar() -> void:
	if partida == null:
		return
	partida.reiniciar()
	_empezar_de_nuevo()
	_pausado = false
	_soltar_b = true                        # el B que ha empezado no es un salto
	_pausa_antes = Input.is_action_pressed("pausa")    # ni el Start que ha saltado la intro, una pausa
	_previo_us = 0                          # lo que ha estado parado no cuenta como fotograma lento
	_fotogramas = 0
	_reloj_us = 0
	_peor_us = 0
	musica.stop()
	_escribir()
	_redibujar()


func callar() -> void:
	musica.stop()


## Un reproductor de una canción que no acaba. Si falta el fichero, se queda mudo.
static func voz_en_bucle(ruta: String, volumen_db: float) -> AudioStreamPlayer:
	var voz := AudioStreamPlayer.new()
	voz.bus = BUS_MUSICA
	voz.volume_db = volumen_db
	if not ruta.is_empty() and ResourceLoader.exists(ruta):
		voz.stream = _cancion_en_bucle(ruta)
	return voz


## Un OGG se pone en bucle aquí; un WAV lo trae de su importación.
static func _cancion_en_bucle(ruta: String) -> AudioStream:
	var cancion := load(ruta) as AudioStream
	if cancion is AudioStreamOggVorbis:
		cancion.loop = true
	return cancion


## La de la pelea con la puerta cerrada, la del final desde que se abre la salida y, si no, la del nivel.
func musica_que_toca() -> String:
	if partida and partida.salida_abierta and not ruta_musica_final.is_empty():
		return ruta_musica_final
	if partida and partida.sala_cerrada and not partida.salida_abierta and not ruta_musica_pelea.is_empty():
		return ruta_musica_pelea
	return ruta_musica


## No se reinicia al perder los corazones; baja en pausa y se calla en la pantalla final, salvo la del final del juego.
func _sonar_musica() -> void:
	musica.volume_db = musica_pausa_db if _pausado else musica_db
	var toca := musica_que_toca()
	if toca != _ruta_sonando and ResourceLoader.exists(toca):
		musica.stop()
		musica.stream = _cancion_en_bucle(toca)
		_ruta_sonando = toca
	var es_la_del_final := not ruta_musica_final.is_empty() and _ruta_sonando == ruta_musica_final
	if partida == null or (_cierre == Cierre.PANTALLA and not es_la_del_final):
		musica.stop()
	elif not musica.playing and musica.stream and not automatico:   # sola, no la oye nadie
		musica.play()


## D30: se quita y se pone callando el bus de la música.
static func poner_la_musica(suena: bool) -> void:
	var bus := AudioServer.get_bus_index(BUS_MUSICA)
	if bus >= 0:
		AudioServer.set_bus_mute(bus, not suena)


static func la_musica_suena() -> bool:
	var bus := AudioServer.get_bus_index(BUS_MUSICA)
	return bus < 0 or not AudioServer.is_bus_mute(bus)


## En la pausa, ← → cambian la fila de la música; el juego está parado y no las usa.
func _cambiar_la_musica(izquierda: bool, derecha: bool) -> void:
	var pulsa := (izquierda and not _izquierda_antes) or (derecha and not _derecha_antes)
	_izquierda_antes = izquierda
	_derecha_antes = derecha
	if pulsa and _pausado:
		poner_la_musica(not la_musica_suena())
		musica_cambiada.emit(la_musica_suena())


## «-- --medir»: en vez de los botones, la grabación del bot (la de pruebas/recorridos, "20 ds" = 20 pasos).
func poner_medida(texto: String) -> void:
	_medida.clear()
	_paso_medida = 0
	for linea in texto.split("\n", false):
		var l := linea.strip_edges()
		var botones := l.get_slice(" ", 1) if " " in l else ""
		for i in int(l.get_slice(" ", 0)):
			_medida.append(botones)


func medida_acabada() -> bool:
	return not _medida.is_empty() and _paso_medida >= _medida.size()


func leer_entrada() -> Entrada:
	if not _medida.is_empty():
		var l := _medida[mini(_paso_medida, _medida.size() - 1)]
		_paso_medida += 1
		return Entrada.de(int("d" in l) - int("i" in l), "s" in l, "c" in l, "r" in l)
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
		if evento == &"brote":
			continue                        # su voz suena mientras escribe
		if voces.has(evento):
			voces[evento].play()


## Esquina de arriba a la izquierda de lo que se ve, en píxeles del mapa.
func camara() -> Vector2:
	var tope := Vector2(partida.mapa.ancho, partida.mapa.alto) * TILE - PANTALLA
	if partida.sala_cerrada and not partida.salida_abierta:   # la pelea se ve entera, quieta
		return Vector2(partida.mapa.sala().position.x, _altura_de_la_sala()).clamp(Vector2.ZERO, tope)
	var centro := partida.caja().get_center() - Vector2(0, mirar_arriba_tiles * TILE)
	return (centro - PANTALLA / 2).round().clamp(Vector2.ZERO, tope)


## La altura con la que el suelo de la sala (la fila de debajo de la última | ) queda en la última fila de la pantalla.
func _altura_de_la_sala() -> float:
	var ultima := 0
	for celda in partida.mapa.puerta_sala:
		ultima = maxi(ultima, celda.y)
	return (ultima + 2) * TILE - PANTALLA.y


## Con el reloj de verdad: el `delta` que da Godot viene suavizado y escondería los tirones.
func _process(_delta: float) -> void:
	var ahora := Time.get_ticks_usec()
	if _previo_us > 0:
		_fotogramas += 1
		_reloj_us += ahora - _previo_us
		_peor_us = maxi(_peor_us, ahora - _previo_us)
		_medidos += 1
		_medidos_us += ahora - _previo_us
	_previo_us = ahora
	if _reloj_us >= informe_fps_s * 1e6:
		print("NIVEL fps=%.1f peor_ms=%.1f" % [_fotogramas * 1e6 / _reloj_us, _peor_us / 1000.0])
		_fotogramas = 0
		_reloj_us = 0
		_peor_us = 0
	_actualizar_suelo()


func _physics_process(_delta: float) -> void:
	if quiere_salir():
		get_tree().quit()
		return
	if medida_acabada() or (not _medida.is_empty() and partida != null and partida.fin):   # la grabación acaba en Brote
		print("NIVEL medida fps=%.1f fotogramas=%d" % [_medidos * 1e6 / maxi(_medidos_us, 1), _medidos])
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
	_cambiar_la_musica(Input.is_action_pressed("izquierda"), Input.is_action_pressed("derecha"))
	if pulsa_reiniciar:
		partida.reiniciar()
		_empezar_de_nuevo()
	elif not _pausado and _cierre != Cierre.NO:
		_reloj += 1                         # Brote sigue moviéndose mientras habla
		_seguir_cierre()
	elif not _pausado:
		_reloj += 1
		var antes := partida.pos
		partida.paso(leer_entrada())
		sonar(partida.eventos)              # solo tras un paso: reiniciar() no vacía los eventos
		if trozos and &"reinicio" in partida.eventos:    # aquí y no en _process: un fotograma saltado lo perdería
			trozos.ensuciar_todo()          # los muros rotos vuelven a estar
		postura.paso(partida)
		_medir_salto(antes)
		_mover_efectos()
		_lanzar_efectos()
		_seguir_hojaldres()
		_seguir_puertas()
		if partida.fin:
			_empezar_cierre()
		elif _charla:
			_seguir_charla()
		else:
			_mirar_si_habla_la_cebolla()
	if partida:
		_vista = _vista.move_toward(camara(), pan_px)
	_escribir()
	_redibujar()
	if _hay_que_avisar:                     # al final del paso: quien escuche puede parar el nivel
		_hay_que_avisar = false
		terminado.emit()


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


## Desde la portada: los héroes, con el otro aspecto. Nada más cambia.
func poner_aspecto(cual: String) -> void:
	if cual == aspecto:
		return
	aspecto = cual
	_cargar_dibujos()
	_redibujar()


func _cargar_dibujos() -> void:
	sprites = Sprites.desde_archivo(RUTA_ANIMACIONES, aspecto)
	for error in sprites.errores:
		printerr("NIVEL dibujo: ", error)


func _acabar_auto() -> void:
	for error in errores:
		printerr("NIVEL ", error)
	print("NIVEL mapa=%s avance=%.0f" % [partida.mapa.nombre if partida else "ninguno", avance_auto()])
	get_tree().quit(0 if avance_auto() > 0 else 1)


# --- Final del nivel ---

func _empezar_cierre() -> void:
	llegado.emit()
	_frases = textos.frases(partida.cogidas.count(true)) if textos else PackedStringArray()
	_frase = 0
	_pasos_final = 0
	silabas = 0
	_voz_rng.seed = semilla_voz
	_empezar_frase()
	_b_antes = Input.is_action_pressed("saltar")     # si ya venía pulsado, hay que soltarlo
	_cierre = Cierre.PANTALLA if _frases.is_empty() else Cierre.FRASES


func _empezar_frase() -> void:
	_pasos_frase = 0
	_a_la_vista = 0
	_letras = 0


func _escribiendo() -> bool:
	return (_cierre == Cierre.FRASES or _charla) and _a_la_vista < _frases[_frase].length()


## Las letras que toquen en este paso y, cada pocas, una sílaba.
func _escribir_frase() -> void:
	var frase := _frases[_frase]
	_pasos_frase += 1
	var hasta := mini(floori(_pasos_frase * letras_por_s / Partida.PASOS_POR_SEGUNDO), frase.length())
	var habla := false
	while _a_la_vista < hasta:
		var letra := frase[_a_la_vista]
		_a_la_vista += 1
		if letra.to_lower() != letra.to_upper() or letra.is_valid_int():   # ni espacios ni signos
			habla = habla or _letras % letras_por_silaba == 0
			_letras += 1
	if habla:
		_decir_silaba()


func _decir_silaba() -> void:
	silabas += 1
	if voces.has(&"brote"):
		var hz := voz_cebolla_hz if _charla else voz_hz
		voces[&"brote"].pitch_scale = _voz_rng.randf_range(hz.x, hz.y) / voz_base_hz
		voces[&"brote"].play()


## B completa la frase a medias o pasa a la siguiente. En la pantalla final, cuando ya salen las dos líneas, empieza el nivel otra vez.
func _seguir_cierre() -> void:
	if _cierre == Cierre.FRASES:
		if _seguir_frases():
			_cierre = Cierre.SENTADOS if partida.mapa.sobrinos != Mapa.NINGUNA else Cierre.PANTALLA
			_pasos_escena = 0
		return
	var b := Input.is_action_pressed("saltar")
	var pulsa := b and not _b_antes
	_b_antes = b
	if _cierre != Cierre.PANTALLA:
		_seguir_escena(pulsa)
		return
	_pasos_final += 1
	if pulsa and _final_completo():
		partida.reiniciar()
		_empezar_de_nuevo()
		_soltar_b = true
		_hay_que_avisar = true


## Los cuatro sentados y luego la consola: cada una dura lo suyo o hasta que se pulse B.
func _seguir_escena(pulsa: bool) -> void:
	_pasos_escena += 1
	var dura := sentados_s if _cierre == Cierre.SENTADOS else consola_s
	var adelanta := pulsa and _pasos_escena > roundi(minimo_escena_s * Partida.PASOS_POR_SEGUNDO)
	if adelanta or _pasos_escena >= roundi(dura * Partida.PASOS_POR_SEGUNDO):
		_cierre = Cierre.CONSOLA if _cierre == Cierre.SENTADOS else Cierre.PANTALLA
		_pasos_escena = 0


## Un paso de frases: B completa la que se escribe o pasa a la siguiente. Verdadero al acabar la última.
func _seguir_frases() -> bool:
	var b := Input.is_action_pressed("saltar")
	var pulsa := b and not _b_antes
	_b_antes = b
	if pulsa and _escribiendo():
		_a_la_vista = _frases[_frase].length()
		if voces.has(&"brote"):
			voces[&"brote"].stop()
	elif pulsa:
		_frase += 1
		_empezar_frase()
		return _frase >= _frases.size()
	elif _escribiendo():
		_escribir_frase()
	return false


# --- La cebolla habla ---

## Al cerrarse la puerta y al rendirse. Mientras habla el nivel sigue: Partida no deja moverse al héroe.
func _mirar_si_habla_la_cebolla() -> void:
	var c := partida.cebolla
	if c == null or not (c.estado == Cebolla.Estado.PRESENTA or c.estado == Cebolla.Estado.RINDE):
		return
	var clave := "cebolla_rinde"
	if c.estado == Cebolla.Estado.PRESENTA:
		clave = "cebolla_entra" if partida.veces_en_sala <= 1 else "cebolla_vuelve"
	_frases = textos.de_la_cebolla(clave) if textos else PackedStringArray()
	_frase = 0
	silabas = 0
	_voz_rng.seed = semilla_voz
	_empezar_frase()
	_b_antes = Input.is_action_pressed("saltar")     # si ya venía pulsado, hay que soltarlo
	_charla = not _frases.is_empty()
	if not _charla:
		_callar_a_la_cebolla()


func _seguir_charla() -> void:
	if _seguir_frases():
		_charla = false
		_callar_a_la_cebolla()


func _callar_a_la_cebolla() -> void:
	partida.callar()
	sonar(partida.eventos)


func _final_completo() -> bool:
	return _pasos_final >= roundi(final_espera_s * Partida.PASOS_POR_SEGUNDO)


func _lineas_finales() -> PackedStringArray:
	var lineas := textos.finales if textos else PackedStringArray([FIN_SIN_TEXTOS])
	return lineas if _final_completo() or lineas.is_empty() else lineas.slice(0, 1)


func _empezar_de_nuevo() -> void:
	_cierre = Cierre.NO
	_charla = false
	if partida:
		_vista = camara()
	_soltar_b = false
	_reloj = 0
	_saltando = false
	_alto_salto = 0
	_largo_salto = 0
	_temblor = 0
	_pausa_caramelo = 0
	efectos.clear()
	_crujiendo.clear()
	_hinchando.clear()
	_caidos.clear()
	_sala_cerrandose = -1
	_salida_abriendose = -1
	if trozos:
		trozos.ensuciar_todo()
		_puertas_vistas = [false, false]
	postura.reiniciar()
	_vivos.clear()
	if partida:
		for c in partida.croissants:
			_vivos.append(c.vivo)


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


## El temblor y lo que se anima una vez y desaparece.
func _mover_efectos() -> void:
	_pausa_caramelo = maxi(_pausa_caramelo, partida.quemandose) if partida.quemandose > 0 else 0
	_temblor = maxi(_temblor - 1, 0)
	for efecto in efectos:
		efecto.edad += 1
	efectos = efectos.filter(func(e: Dictionary) -> bool: return e.edad < _duracion(e))


func _lanzar_efectos() -> void:
	if not partida.rotos_ahora.is_empty():
		_temblor = roundi(temblor_s * Partida.PASOS_POR_SEGUNDO)
	for celda in partida.rotos_ahora:          # 32x32 centrado en el bloque
		_efecto("bizcocho", "romper", Vector2(celda * TILE) - Vector2(TILE, TILE) / 2)
	if &"caramelo" in partida.eventos:
		_salpicar()
	if &"capa" in partida.eventos:
		_soltar_piel()
	if &"paraguas_roto" in partida.eventos:
		efectos.append({"sprite": "paraguas", "animacion": "roto", "edad": 0,
			"pos": rect_de_espalda().position,
			"vuelo": Vector2(paraguas_vuelo.x * partida.mirando, paraguas_vuelo.y),
			"dura": roundi(paraguas_vuelo_s * Partida.PASOS_POR_SEGUNDO)})
	for i in partida.croissants.size():
		var c := partida.croissants[i]
		if _vivos[i] and not c.vivo:
			efectos.append({"sprite": "croissant", "animacion": "pisado", "pies": c.pos, "direccion": c.direccion, "edad": 0})
		_vivos[i] = c.vivo


## Sale volando la piel que se acaba de arrancar, cada una de su color.
func _soltar_piel() -> void:
	var c := partida.cebolla
	var sprite: String = PIELES[clampi(c.capa - 1, 0, PIELES.size() - 1)]
	var medida := Vector2.ZERO
	var textura := sprites.textura(sprite, Sprites.SOLO)
	if textura:
		medida = textura.get_size()
	efectos.append({"sprite": sprite, "animacion": Sprites.SOLO, "edad": 0, "vuelo": piel_vuelo,
		"pos": c.caja().get_center() - medida / 2})


## La base del lienzo va sobre la superficie, a 3 px del borde del bloque.
func _salpicar() -> void:
	var c := partida.caja()
	var y := floori((partida.pos.y - 1) / TILE)
	for px in [partida.pos.x, c.position.x, c.end.x - 1]:
		var x := floori(px / TILE)
		for fila in [y, y + 1]:
			if partida.celda(x, fila) != Mapa.CARAMELO:
				continue
			while partida.celda(x, fila - 1) == Mapa.CARAMELO:
				fila -= 1
			_efecto("caramelo", "salpicadura", Vector2(roundf(partida.pos.x) - TILE, fila * TILE - 28))
			return


func _efecto(sprite: String, animacion: String, pos: Vector2) -> void:
	efectos.append({"sprite": sprite, "animacion": animacion, "pos": pos, "edad": 0})


## En pasos, lo que tarda en dar una vuelta entera.
func _duracion(e: Dictionary) -> int:
	if e.has("dura"):
		return e.dura
	var velocidad := sprites.velocidad(e.sprite, e.animacion)
	if velocidad <= 0:
		return 0
	return ceili(sprites.fotogramas(e.sprite, e.animacion) * Partida.PASOS_POR_SEGUNDO / velocidad)


func _escribir() -> void:
	_sonar_musica()
	_marcador.visible = partida != null and not _cierre in [Cierre.PANTALLA, Cierre.CONSOLA]
	var hablan := _cierre == Cierre.FRASES or _charla
	_frase_label.visible = partida != null and hablan and not _pausado
	_aviso.visible = partida == null or _pausado or _cierre == Cierre.PANTALLA
	if partida == null:
		_aviso.text = "\n".join(errores.slice(0, ERRORES_A_LA_VISTA))
		if errores.size() > ERRORES_A_LA_VISTA:
			_aviso.text += "\ny %d mas" % (errores.size() - ERRORES_A_LA_VISTA)
		return
	_aviso.text = "PAUSA\nMúsica: < %s >" % ("Sí" if la_musica_suena() else "No") if _pausado else "\n".join(_lineas_finales())
	if hablan:
		_frase_label.text = _frases[_frase]
		_frase_label.visible_characters = _a_la_vista
	_marcador.position.x = nombre_x + (nombre_hueco_paraguas if partida.paraguas else 0.0)
	_marcador.text = "Josem" if partida.heroe == Partida.Heroe.JOSEM else "Rebeca"
	if mostrar_medidas:
		_marcador.text += "   alto %.1f   largo %.1f" % [_alto_salto / TILE, _largo_salto / TILE]


# --- Dibujo ---

func _draw() -> void:
	_c = self
	if partida == null or _cierre == Cierre.PANTALLA:
		_c.draw_rect(Rect2(Vector2.ZERO, PANTALLA), _color(Tono.FRANJA))
		return
	if _cierre == Cierre.CONSOLA:
		_dibujar_consola()
		return
	_c.draw_set_transform(-_origen_con_temblor())
	var hundiendose := partida.quemandose > 0
	_dibujar_hojaldres()
	_dibujar_puertas()
	_dibujar_piezas()
	_dibujar_cebolla()
	if _cierre == Cierre.SENTADOS:
		_dibujar_heroes_sentados()
	elif not hundiendose:
		_dibujar_heroe()                    # por delante: el dibujo es más ancho que la caja
	_dibujar_peligros()
	_dibujar_caramelo(_origen_con_temblor())
	for c in partida.croissants:
		if c.vivo:
			_dibujar_croissant(c)
	for d in partida.donuts:
		_dibujar_donut(d)
	for e in efectos:
		var n := sprites.fotograma(e.sprite, e.animacion, e.edad)
		var textura := sprites.textura(e.sprite, e.animacion, n)
		if textura == null:
			continue
		if e.has("pies"):
			_pintar_apoyado(textura, e.pies, e.direccion)
		else:
			_c.draw_texture(textura, (e.pos + e.get("vuelo", Vector2.ZERO) * e.edad).round())
	_c.draw_set_transform(Vector2.ZERO)
	_dibujar_franja()
	if _cierre == Cierre.FRASES or _charla:
		_caja(_frase_label.get_rect(), Tono.FRANJA)


## Líneas fijas al mapa: en el gimnasio sirven para calcular distancias.
## Lo que va por debajo del suelo: cielo, fondo, interior, marcas, objetos y quien se hunde.
func _dibujar_detras() -> void:
	if partida == null or _cierre == Cierre.PANTALLA or _cierre == Cierre.CONSOLA:
		return
	_c = _detras
	_c.draw_rect(Rect2(Vector2.ZERO, PANTALLA), _color(Tono.CIELO))
	Fondo.pintar(_c, sprites, _vista, PANTALLA)
	_dibujar_interior(_vista)
	var origen := _origen_con_temblor()
	_c.draw_set_transform(-origen)
	_dibujar_marcas(origen)
	_dibujar_objetos()                      # detrás del héroe, para no taparle la cara
	if partida.quemandose > 0:
		_dibujar_heroe()                    # detrás de todo lo que hay abajo, para que se hunda
	_c.draw_set_transform(Vector2.ZERO)
	_c = self


func _origen_con_temblor() -> Vector2:
	var origen := _vista
	if _temblor > 0:
		origen.x += temblor_px if _temblor % 2 == 0 else -temblor_px
	return origen


## Dibuja los dos nodos: el nivel y lo de por debajo. El suelo, no: se guarda y solo se rehace si cambia.
func _redibujar() -> void:
	queue_redraw()
	if _detras:
		_detras.queue_redraw()


func _dibujar_marcas(origen: Vector2) -> void:
	if marcas_cielo_tiles <= 0:
		return
	var cada := marcas_cielo_tiles * TILE
	for i in range(ceili(origen.x / cada), ceili((origen.x + PANTALLA.x) / cada)):
		_c.draw_rect(Rect2(i * cada, origen.y, 1, PANTALLA.y), _color(Tono.MARCA))


## Las casillas que se ven, con una de margen.
func _casillas(origen: Vector2) -> Rect2i:
	var primera := Vector2i((origen / TILE).floor())
	return Rect2i(primera, Vector2i(((origen + PANTALLA) / TILE).ceil()) - primera)


## Fuera del mapa se repite la celda del borde, como en montar().
func _celda_dibujo(x: int, y: int) -> String:
	return partida.celda(clampi(x, 0, partida.mapa.ancho - 1), clampi(y, 0, partida.mapa.alto - 1))


## Una tira del suelo (la llama Trozos al dibujarla): las celdas de las columnas desde..hasta, de arriba abajo.
func dibujar_suelo(lienzo: CanvasItem, desde: int, hasta: int) -> void:
	_c = lienzo
	for y in range(-1, partida.mapa.alto + 1):
		for x in range(desde, hasta):
			for pieza in Terreno.solido(_celda_dibujo, x, y):
				_dibujar_casilla(pieza, Vector2(x * TILE, y * TILE))
	_c = self


func _preparar_suelo() -> void:
	_caramelo_en.clear()
	if partida == null:
		return
	trozos.preparar(self, partida.mapa.ancho)
	for x in range(-1, partida.mapa.ancho + 1):
		for y in range(-1, partida.mapa.alto + 2):
			if Terreno.caramelo(_celda_dibujo, x, y, 0, sprites).size() > 0:
				if not _caramelo_en.has(x):
					_caramelo_en[x] = []
				_caramelo_en[x].append(y)


## Cada fotograma: lo que ha cambiado del suelo (bizcochos rotos, puertas) y dónde está la cámara.
func _actualizar_suelo() -> void:
	if partida == null or trozos == null:
		return
	for celda in partida.rotos_ahora:
		trozos.ensuciar_celda(celda)
	var ahora := [partida.sala_cerrada, partida.salida_abierta]
	if ahora != _puertas_vistas:
		for i in 2:
			if ahora[i] != _puertas_vistas[i]:
				for celda in (partida.mapa.puerta_sala if i == 0 else partida.mapa.puerta_salida):
					trozos.ensuciar_celda(celda)
		_puertas_vistas = ahora
	trozos.actualizar(_origen_con_temblor(), PANTALLA, TILE)


## Las celdas de caramelo de esas casillas (la fila de más abajo incluida, como al dibujar), sin mirar las demás.
func caramelos_en(vista: Rect2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for x in range(vista.position.x, vista.end.x):
		for y: int in _caramelo_en.get(x, []):
			if y >= vista.position.y and y <= vista.end.y:
				r.append(Vector2i(x, y))
	return r


## Aparte y después del héroe: el líquido va por delante de quien se hunde. Las burbujas, encima.
func _dibujar_caramelo(origen: Vector2) -> void:
	var burbujas := []
	for celda in caramelos_en(_casillas(origen)):
		var x := celda.x
		var y := celda.y
		var pieza := Terreno.caramelo(_celda_dibujo, x, y, _reloj, sprites)
		if pieza.is_empty():
			continue
		_dibujar_casilla(pieza, Vector2(x * TILE, y * TILE))
		var k := Terreno.burbuja(_celda_dibujo, x, y, _reloj, sprites)
		if k >= 0:
			burbujas.append([k, Vector2(x * TILE, y * TILE - TILE / 2)])
	for b in burbujas:
		var textura := sprites.textura("caramelo", "burbuja", b[0])
		if textura:
			_c.draw_texture(textura, b[1])


func _dibujar_casilla(pieza: Array, sitio: Vector2) -> void:
	var textura := sprites.textura(pieza[0], pieza[1], pieza[2])
	if textura:
		_c.draw_texture(textura, sitio)
		return
	if pieza[1] == "interior" or pieza[1] == "superficie":
		var tonos := {"suelo": Tono.SUELO, "bizcocho": Tono.BIZCOCHO, "caramelo": Tono.CARAMELO}
		_c.draw_rect(Rect2(sitio, Vector2(TILE, TILE)), _color(tonos[pieza[0]]))


## Esquina de un dibujo que se apoya en el suelo: centrado en los pies y con su última fila 1 px más abajo.
static func esquina_apoyada(medida: Vector2, pies: Vector2) -> Vector2:
	return Vector2(roundf(pies.x) - floorf(medida.x / 2), roundf(pies.y) + 1 - medida.y)


## Dibujados mirando a la derecha; con un ancho negativo, Godot los voltea en su sitio.
func _pintar_apoyado(textura: Texture2D, pies: Vector2, direccion: int) -> void:
	var medida := textura.get_size()
	_c.draw_texture_rect(textura, Rect2(esquina_apoyada(medida, pies), Vector2(medida.x * direccion, medida.y)), false)


## Dónde va el paraguas que se lleva. Con el ancho negativo, volteado.
func rect_de_espalda() -> Rect2:
	var textura := sprites.textura("paraguas", "espalda")
	var medida := textura.get_size() if textura else Vector2.ONE * TILE
	var cuerpo := sprites.textura(NOMBRES[partida.heroe], "quieto")
	var alto := cuerpo.get_size().y if cuerpo else Partida.ALTO
	var pies := partida.pos.round() + Vector2(0, roundf(hundido()))
	var esquina := Vector2(pies.x + paraguas_espalda.x * partida.mirando - floorf(medida.x / 2), pies.y + 1 - alto + paraguas_espalda.y)
	return Rect2(esquina, Vector2(medida.x * partida.mirando, medida.y))


func _dibujar_heroe() -> void:
	if partida.quemandose == 0 and (partida.invulnerable / parpadeo_pasos) % 2 == 1:
		return
	if partida.paraguas:                    # detrás de él
		var paraguas := sprites.textura("paraguas", "espalda")
		if paraguas:
			_c.draw_texture_rect(paraguas, rect_de_espalda(), false)
	var nombre: String = NOMBRES[partida.heroe]
	var n := sprites.fotograma(nombre, postura.animacion, postura.pasos)
	var textura := sprites.textura(nombre, postura.animacion, n)
	if textura:
		_pintar_apoyado(textura, partida.pos + Vector2(0, hundido()), partida.mirando)
		return
	var r := partida.caja()
	r.position = (r.position + Vector2(0, hundido())).round()
	_caja(r, Tono.JOSEM if partida.heroe == Partida.Heroe.JOSEM else Tono.REBECA)
	_ojo(r, partida.mirando)


## Lleva la cuenta de lo que hace cada hojaldre, que es solo dibujo: cruje, cae y vuelve.
func _seguir_hojaldres() -> void:
	for h: Vector2i in partida.mapa.hojaldres:
		var esta := partida.celda(h.x, h.y) == Mapa.HOJALDRE
		if not esta:
			if not _caidos.has(h):
				_caidos[h] = true
				_efecto("hojaldre", "cae", Vector2(h * TILE))
			_crujiendo.erase(h)
			_hinchando.erase(h)
			continue
		if _caidos.erase(h):
			_hinchando[h] = 0
		elif _hinchando.has(h):
			_hinchando[h] += 1
			if _hinchando[h] >= _duracion({"sprite": "hojaldre", "animacion": "vuelve"}):
				_hinchando.erase(h)
		if not partida.hojaldre_tiembla(h):
			_crujiendo.erase(h)
		elif _crujiendo.has(h):
			_crujiendo[h] += 1
		else:
			_crujiendo[h] = 0


## Sprite, animación y fotograma de un hojaldre; vacío mientras está caído.
func dibujo_de_hojaldre(h: Vector2i) -> Array:
	if partida.celda(h.x, h.y) != Mapa.HOJALDRE:
		return []
	for momento in [["cruje", _crujiendo], ["vuelve", _hinchando]]:
		if momento[1].has(h):               # de una pasada: se queda en el último
			var ultimo := _duracion({"sprite": "hojaldre", "animacion": momento[0]}) - 1
			return ["hojaldre", momento[0], sprites.fotograma("hojaldre", momento[0], mini(momento[1][h], maxi(ultimo, 0)))]
	return ["hojaldre", "quieto", 0]


func _dibujar_hojaldres() -> void:
	for h in partida.mapa.hojaldres:
		var dibujo := dibujo_de_hojaldre(h)
		if dibujo.is_empty():
			continue
		var textura := sprites.textura(dibujo[0], dibujo[1], dibujo[2])
		if textura:
			_c.draw_texture(textura, Vector2(h * TILE))
		else:
			_caja(Rect2(Vector2(h * TILE), Vector2.ONE * TILE), Tono.TARTA)


func dibujo_de_donut(d: Donut) -> Array:
	var animacion := "pisado" if d.inofensivo > 0 else "volar"
	return ["donut", animacion, sprites.fotograma("donut", animacion, _reloj)]


## Centrado en su caja. Con el ancho negativo, volteado: mira hacia donde va.
func rect_de_donut(d: Donut) -> Rect2:
	var dibujo := dibujo_de_donut(d)
	var textura := sprites.textura(dibujo[0], dibujo[1], dibujo[2])
	var medida := textura.get_size() if textura else d.caja().size
	var rumbo := (d.destino.x - d.origen.x) * (1 if d.hacia_destino else -1)
	var esquina := (d.caja().get_center() - medida / 2).round()
	return Rect2(esquina, Vector2(-medida.x if rumbo < 0 else medida.x, medida.y))


func _dibujar_donut(d: Donut) -> void:
	var dibujo := dibujo_de_donut(d)
	var textura := sprites.textura(dibujo[0], dibujo[1], dibujo[2])
	if textura:
		_c.draw_texture_rect(textura, rect_de_donut(d), false)
	else:
		_caja(d.caja(), Tono.CORAZON)


func _dibujar_croissant(c: Croissant) -> void:
	var textura := sprites.textura("croissant", "andar", sprites.fotograma("croissant", "andar", _reloj))
	if textura:
		_pintar_apoyado(textura, c.pos, c.direccion)
		return
	_caja(c.caja(), Tono.CROISSANT)
	_ojo(c.caja(), c.direccion)


func _caja(r: Rect2, tono: Tono) -> void:
	var entera := Rect2(r.position.round(), r.size)
	_c.draw_rect(entera, _color(Tono.CONTORNO))
	_c.draw_rect(entera.grow(-1), _color(tono))


## Un ojo en el lado hacia el que mira.
func _ojo(r: Rect2, direccion: int) -> void:
	var x := r.end.x - 5 if direccion > 0 else r.position.x + 2
	_c.draw_rect(Rect2(Vector2(x, r.position.y + 5).round(), Vector2(3, 3)), _color(Tono.BORDE))


## Qué va en la franja y dónde (marcador/dibujar.py): [sprite, animación, esquina]. Corazones a la izquierda,
## también los perdidos, y a la derecha un hueco por cosa, con la cosa cuando ya está.
func piezas_del_marcador() -> Array:
	var lista := []
	for i in _corazones_enteros:
		lista.append(["marcador", "corazon" if i < partida.corazones else "corazon_vacio", Vector2(4 + i * 14, 2)])
	if partida.paraguas:
		lista.append(["paraguas", "marcador", Vector2(4 + _corazones_enteros * 14 + 2, 2)])
	var total := partida.cogidas.size()
	for i in total:
		var x := PANTALLA.x - total * 18 - 2 + i * 18
		if partida.cogidas[i] and i < nombres_cosas.size() and not nombres_cosas[i].is_empty():
			lista.append(["cosa", nombres_cosas[i], Vector2(x, 0)])
		else:
			lista.append(["marcador", "cosa_vacia", Vector2(x + 2, 2)])
	return lista


func _dibujar_franja() -> void:
	_c.draw_rect(Rect2(0, 0, PANTALLA.x, TILE), _color(Tono.FRANJA))
	for pieza in piezas_del_marcador():
		if _pintar_en([pieza[0], pieza[1]], pieza[2]):
			continue
		match pieza[1]:
			"corazon": _c.draw_rect(Rect2(pieza[2] + Vector2(2, 2), Vector2(8, 8)), _color(Tono.CORAZON))
			"cosa_vacia": _c.draw_circle(pieza[2] + Vector2(6, 6), 4, _color(Tono.BORDE))
			"marcador":
				_c.draw_rect(Rect2(pieza[2] + Vector2(1, 2), Vector2(10, 4)), _color(Tono.CORAZON))
				_c.draw_rect(Rect2(pieza[2] + Vector2(5, 6), Vector2(2, 6)), _color(Tono.BORDE))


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
			if i < nombres_cosas.size() and _pintar_en(["cosa", nombres_cosas[i]], centro - Vector2.ONE * TILE / 2):
				continue
			_c.draw_circle(centro, 7, _color(Tono.CONTORNO))
			_c.draw_circle(centro, 6, _color(Tono.BORDE))
			_c.draw_circle(centro, 4, _color(Tono.COSA))
	if m.brote != Mapa.NINGUNA:
		_dibujar_brote(m.brote)
	if m.paraguas != Mapa.NINGUNA and partida.paraguas_suelo:
		_dibujar_paraguas(m.paraguas)
	_dibujar_mazmorra()


## Lo recogido en los niveles 1 y 2 sale alrededor de los sobrinos.
func ensenar_mazmorra(guardado: Guardado) -> void:
	_cosas_guardadas = []
	for numero in [1, 2]:
		var cogidas: Array = guardado.cogidas.get(numero, [])
		for i in cogidas.size():
			var cual: int = (numero - 1) * 3 + i
			if cogidas[i] and i < 3 and cual < cosas_de_antes.size():
				_cosas_guardadas.append(cosas_de_antes[cual])


func nombres_de_la_mazmorra() -> Array[String]:
	return _cosas_guardadas.duplicate()


func cajas_de_sobrinos() -> Array[Rect2]:
	var cajas: Array[Rect2] = []
	if partida == null or partida.mapa.sobrinos == Mapa.NINGUNA:
		return cajas
	for x in sobrinos_x:
		cajas.append(_apoyada_en(partida.mapa.sobrinos, x, caja_sobrino))
	return cajas


func cosas_de_la_mazmorra() -> Array[Rect2]:
	var cajas: Array[Rect2] = []
	if partida == null or partida.mapa.sobrinos == Mapa.NINGUNA:
		return cajas
	for i in mini(_cosas_guardadas.size(), cosas_x_tiles.size()):
		cajas.append(_apoyada_en(partida.mapa.sobrinos, cosas_x_tiles[i] * TILE, caja_cosa))
	return cajas


## Cojines y merienda: [animación, fotograma, pies].
func atrezo_de_la_mazmorra() -> Array:
	var lista := []
	if partida == null or partida.mapa.sobrinos == Mapa.NINGUNA:
		return lista
	var s := partida.mapa.sobrinos
	for grupo in [["cojin", cojines_x], ["merienda", merienda_x]]:
		for i in grupo[1].size():
			lista.append([grupo[0], i, Vector2((s.x + 0.5) * TILE + grupo[1][i], (s.y + 1) * TILE)])
	return lista


func _apoyada_en(celda: Vector2i, x: float, medida: Vector2) -> Rect2:
	var pies := Vector2((celda.x + 0.5) * TILE + x, (celda.y + 1) * TILE)
	return Rect2(pies - Vector2(medida.x / 2, medida.y), medida)


## Levantan la cabeza mientras hablan; antes y después, juegan.
func dibujo_de_sobrino(i: int) -> Array:
	var sprite: String = ["sobrinoa", "sobrinob"][i]
	if _cierre == Cierre.FRASES:
		return [sprite, "hablar", sprites.fotograma(sprite, "hablar", _reloj) if _escribiendo() else 0]
	return [sprite, "jugar", sprites.fotograma(sprite, "jugar", _reloj)]


## [sprite, pies] de Rebeca y Josem sentados.
func heroes_sentados() -> Array:
	var lista := []
	var s := partida.mapa.sobrinos
	for i in heroes_sentados_x.size():
		lista.append([["rebe", "josem"][i], Vector2((s.x + 0.5) * TILE + heroes_sentados_x[i], (s.y + 1) * TILE)])
	return lista


func _dibujar_heroes_sentados() -> void:
	for h in heroes_sentados():
		_pintar_en_el_suelo([h[0], "sentado"], h[1])


func _dibujar_mazmorra() -> void:
	for pieza in atrezo_de_la_mazmorra():
		var textura := sprites.textura("mazmorra", pieza[0], pieza[1])
		if textura:
			_pintar_apoyado(textura, pieza[2], 1)
	var cosas := cosas_de_la_mazmorra()
	for i in cosas.size():
		var textura := sprites.textura("cosa", _cosas_guardadas[i])
		if textura:
			_c.draw_texture(textura, cosas[i].position.round())
		else:
			_caja(cosas[i], Tono.COSA)
	var sitios := cajas_de_sobrinos()
	for i in sitios.size():
		var dibujo := dibujo_de_sobrino(i)
		var textura := sprites.textura(dibujo[0], dibujo[1], dibujo[2])
		if textura:                         # sentados miran a la izquierda y no se voltean
			_pintar_apoyado(textura, Vector2(sitios[i].get_center().x, sitios[i].end.y), 1)
		else:
			_caja(sitios[i], Tono.JOSEM)
			_ojo(sitios[i], -1)


## La parte de la pantalla que es dentro de la casa: de la reja en adelante.
func rect_de_interior(origen: Vector2) -> Rect2:
	if partida == null or partida.mapa.puerta_sala.is_empty():
		return Rect2()
	var x := maxf(partida.mapa.puerta_sala[0].x * TILE - roundf(origen.x), 0.0)
	if x >= PANTALLA.x:
		return Rect2()
	return Rect2(x, 0, PANTALLA.x - x, PANTALLA.y)


## Fijo a la pantalla: se recorta, no se mueve.
func _dibujar_interior(origen: Vector2) -> void:
	var r := rect_de_interior(origen)
	var textura := sprites.textura("mazmorra", "interior")
	if r.has_area() and textura:
		_c.draw_set_transform(Vector2.ZERO)
		_c.draw_texture_rect_region(textura, r, r)


func _dibujar_consola() -> void:
	_c.draw_set_transform(Vector2.ZERO)
	_c.draw_rect(Rect2(Vector2.ZERO, PANTALLA), _color(Tono.FRANJA))
	var textura := sprites.textura("consola", "jugar", sprites.fotograma("consola", "jugar", _reloj))
	if textura:
		_c.draw_texture(textura, ((PANTALLA - textura.get_size()) / 2).floor())


## Sin dibujo: un sombrero rojo sobre un palo.
func _dibujar_paraguas(celda: Vector2i) -> void:
	var p := _pies(celda)
	if _pintar_en_el_suelo(["paraguas", "suelo"], p):
		return
	_c.draw_rect(Rect2(p + Vector2(-1, -12), Vector2(2, 12)), _color(Tono.CONTORNO))
	_caja(Rect2(p + Vector2(-8, -17), Vector2(16, 7)), Tono.CORAZON)


func _dibujar_piezas() -> void:
	for z in partida.piezas:
		if z.tipo == Pieza.Tipo.TARTA:
			_dibujar_tarta(z)
		else:
			_dibujar_galleta(z)


## El botón de la consola que hay que usar: 0 B · 1 R1 · 2 B dos veces (Rebeca) · 3 A (Josem).
func _dibujar_cartel(celda: Vector2i, numero: int) -> void:
	var suelo := _pies(celda)
	if numero < CARTELES.size() and _pintar_en_el_suelo(["cartel", CARTELES[numero]], suelo):
		return
	_c.draw_rect(Rect2(suelo + Vector2(-1, -12), Vector2(3, 12)), _color(Tono.TINTA))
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
	_c.draw_circle(centro, 6.5, _color(tono))
	_letra(centro, letra, Tono.BORDE)


func _letra(centro: Vector2, letra: String, tono: Tono) -> void:
	var fuente := ThemeDB.fallback_font
	var ancho := fuente.get_string_size(letra, HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANO_LETRA - 1).x
	_c.draw_string(fuente, centro + Vector2(-ancho / 2, 3).round(), letra, HORIZONTAL_ALIGNMENT_LEFT, -1,
		TAMANO_LETRA - 1, _color(tono))


func dibujo_de_banco(celda: Vector2i) -> Array:
	return ["banco", "apuntado" if celda == partida.banco else "libre"]


## Sin dibujo, apuntado le sale una bandera.
func _dibujar_banco(celda: Vector2i, apuntado: bool) -> void:
	if _pintar_en_el_suelo(dibujo_de_banco(celda), _pies(celda)):
		return
	var p := Vector2(celda.x * TILE, (celda.y + 1) * TILE)
	_caja(Rect2(p + Vector2(-4, -9), Vector2(24, 4)), Tono.TINTA)
	_caja(Rect2(p + Vector2(-4, -16), Vector2(24, 4)), Tono.TINTA)
	for x in [-1, 14]:
		_c.draw_rect(Rect2(p + Vector2(x, -5), Vector2(3, 5)), _color(Tono.CONTORNO))
	if apuntado:
		_c.draw_rect(Rect2(p + Vector2(7, -34), Vector2(2, 18)), _color(Tono.CONTORNO))
		_c.draw_colored_polygon(PackedVector2Array([p + Vector2(9, -34), p + Vector2(22, -30), p + Vector2(9, -26)]),
			_color(Tono.BROTE))


func dibujo_de_brote() -> Array:
	return ["brote", "hablar" if _escribiendo() else "quieto"]


## Siempre hacia el héroe.
func direccion_de_brote() -> int:
	return 1 if partida.pos.x > _pies(partida.mapa.brote).x else -1


func _dibujar_brote(celda: Vector2i) -> void:
	var p := _pies(celda)
	if _pintar_en_el_suelo(dibujo_de_brote(), p, direccion_de_brote()):
		return
	_caja(Rect2(p + Vector2(-8, -20), Vector2(16, 20)), Tono.BROTE)
	for lado in [-1, 1]:
		_c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -20), p + Vector2(lado * 11, -30), p + Vector2(lado * 3, -20)]),
			_color(Tono.HOJA))
		_c.draw_rect(Rect2(p + Vector2(lado * 4 - 1, -15), Vector2(3, 3)), _color(Tono.BORDE))


## El sprite y la animación de una tarta o galleta. El lienzo es su caja entera.
func dibujo_de_pieza(z: Pieza) -> Array:
	var sprite := "tarta" if z.tipo == Pieza.Tipo.TARTA else "galleta"
	return [sprite, "grande" if z.caja.size.x >= PIEZA_GRANDE[z.tipo] else "pequena"]


## Rosa con nata y guindas. Antes de caer tiembla, y suelta migas mientras tiembla y cae.
func _dibujar_tarta(z: Pieza) -> void:
	var r := z.caja
	if z.estado == Pieza.Estado.TIEMBLA:
		r.position.x += 1 if _reloj % 4 < 2 else -1
	if not _pintar_en(dibujo_de_pieza(z), r.position):
		_caja(r, Tono.TARTA)
		_c.draw_rect(Rect2(r.position + Vector2(1, 1), Vector2(r.size.x - 2, 5)), _color(Tono.BORDE))
		for x in range(8, int(r.size.x), TILE):
			_c.draw_circle(r.position + Vector2(x, 3), 2.5, _color(Tono.CARAMELO))
	if z.estado == Pieza.Estado.TIEMBLA or z.estado == Pieza.Estado.CAE:
		for i in migas:
			var x := z.caja.position.x + 4 + i * (z.caja.size.x - 8) / maxi(migas - 1, 1)
			var y := z.caja.end.y + (_reloj * 2 + i * 9) % 20
			_c.draw_rect(Rect2(Vector2(x, y).round(), Vector2.ONE * migas_lado), _color(Tono.BIZCOCHO))


func _dibujar_galleta(z: Pieza) -> void:
	if _pintar_en(dibujo_de_pieza(z), z.caja.position):
		return
	_caja(z.caja, Tono.GALLETA)
	_caja(z.caja.grow(-3), Tono.GALLETA)
	for y in range(9, int(z.caja.size.y) - 4, 11):
		for x in range(8, int(z.caja.size.x) - 4, 11):
			_c.draw_circle(z.caja.position + Vector2(x + (y % 2) * 4, y), 2, _color(Tono.TINTA))


## Pinta con la esquina de arriba a la izquierda en «sitio». Falso si no hay dibujo.
func _pintar_en(dibujo: Array, sitio: Vector2) -> bool:
	var textura := sprites.textura(dibujo[0], dibujo[1], sprites.fotograma(dibujo[0], dibujo[1], _reloj))
	if textura:
		_c.draw_texture(textura, sitio.round())
	return textura != null


## Lo mismo, para lo que se apoya en el suelo.
func _pintar_en_el_suelo(dibujo: Array, pies: Vector2, direccion := 1) -> bool:
	var textura := sprites.textura(dibujo[0], dibujo[1], sprites.fotograma(dibujo[0], dibujo[1], _reloj))
	if textura:
		_pintar_apoyado(textura, pies, direccion)
	return textura != null


func _pies(celda: Vector2i) -> Vector2:
	return Vector2((celda.x + 0.5) * TILE, (celda.y + 1) * TILE)


# --- Paleta ---

func _leer_paleta() -> PackedStringArray:
	_paleta.clear()
	for linea in FileAccess.get_file_as_string(RUTA_PALETA).split("\n", false):
		_paleta.append(Color(linea.strip_edges()))
	if _paleta.size() != Tono.TOTAL:
		return PackedStringArray(["%s tiene %d colores y hacen falta %d" % [RUTA_PALETA, _paleta.size(), Tono.TOTAL]])
	return PackedStringArray()


func color(tono: Tono) -> Color:
	return _color(tono)


## Sin paleta, blanco: al menos el error se puede leer.
func _color(tono: Tono) -> Color:
	return _paleta[tono] if tono < _paleta.size() else Color.WHITE


# --- La sala de la cebolla, con cajas ---

## Las puertas son pared mientras estén cerradas; se marcan para distinguirlas del resto.
## Cuánto lleva moviéndose cada puerta, que es solo dibujo.
func _seguir_puertas() -> void:
	_sala_cerrandose = _sala_cerrandose + 1 if partida.sala_cerrada else -1
	_salida_abriendose = _salida_abriendose + 1 if partida.salida_abierta else -1


## [sprite, animación, fotograma] de una puerta: quieta, moviéndose una vez y quieta.
func _dibujo_de_puerta(sprite: String, pasos: int, antes: String, moviendose: String, despues: String) -> Array:
	if pasos < 0:
		return [sprite, antes, 0]
	if pasos < _duracion({"sprite": sprite, "animacion": moviendose}):
		return [sprite, moviendose, sprites.fotograma(sprite, moviendose, pasos)]
	return [sprite, despues, 0]


func dibujo_de_puerta_sala() -> Array:
	return _dibujo_de_puerta("puerta_sala", _sala_cerrandose, "abierta", "cerrar", "cerrada")


func dibujo_de_puerta_salida() -> Array:
	return _dibujo_de_puerta("puerta_salida", _salida_abriendose, "cerrada", "abrir", "abierta")


## Encajada en sus celdas y 1 px hundida en el suelo, como los pies.
func esquina_de_puerta(celdas: Array) -> Vector2:
	var arriba: Vector2i = celdas[0]
	for c: Vector2i in celdas:
		if c.y < arriba.y:
			arriba = c
	return Vector2(arriba * TILE) + Vector2(0, 1)


func _dibujar_puertas() -> void:
	var m := partida.mapa
	var puertas := [[m.puerta_sala, dibujo_de_puerta_sala(), partida.sala_cerrada, Tono.BIZCOCHO],
		[m.puerta_salida, dibujo_de_puerta_salida(), not partida.salida_abierta, Tono.CARAMELO]]
	for p in puertas:
		if p[0].is_empty():
			continue
		var textura := sprites.textura(p[1][0], p[1][1], p[1][2])
		if textura:
			_c.draw_texture(textura, esquina_de_puerta(p[0]))
		elif p[2]:
			for c: Vector2i in p[0]:
				_caja(Rect2(c * TILE, Vector2.ONE * TILE), p[3])


## Qué dibujo le toca ahora: [sprite, animación, fotograma].
func dibujo_de_cebolla() -> Array:
	var c := partida.cebolla
	var sprite := "cebolla%d" % mini(c.capa + 1, c.capas_totales())
	var animacion := "quieto"
	match c.estado:
		Cebolla.Estado.PRESENTA:
			if _charla and _escribiendo():
				animacion = "hablar"
		Cebolla.Estado.AVISO:
			animacion = "aviso_" + c.ataque
		Cebolla.Estado.ATAQUE:
			animacion = "ataque_" + c.ataque
		Cebolla.Estado.BOSTEZO:
			return [sprite, "bostezo", 1 if c.cierra_la_boca() else 0]
		Cebolla.Estado.HERIDA:
			animacion = "herida"
		Cebolla.Estado.RINDE, Cebolla.Estado.RENDIDA:
			if partida.salida_abierta and partida.pos.x > c.sala.end.x:   # se han ido: por fin duerme
				return ["cebolla_dormida", "dormir", sprites.fotograma("cebolla_dormida", "dormir", _reloj)]
			var habla := _charla and _escribiendo()
			return ["cebolla_rinde", "hablar", sprites.fotograma("cebolla_rinde", "hablar", _reloj) if habla else 0]
	return [sprite, animacion, sprites.fotograma(sprite, animacion, _reloj)]


func esquina_de_cebolla() -> Vector2:
	return partida.cebolla.pies.round() - cebolla_ancla


## Sus dibujos miran a la izquierda, hacia la puerta, y no se voltean nunca.
func cebolla_volteada() -> bool:
	return false


## Lo que lanza, con su dibujo centrado en su caja y apoyado en su borde de abajo.
func dibujos_de_peligros() -> Array:
	var lista := []
	var c := partida.cebolla
	if c == null or not PELIGROS.has(c.ataque):
		return lista
	var sprite: String = PELIGROS[c.ataque]
	var textura := sprites.textura(sprite, Sprites.SOLO, sprites.fotograma(sprite, Sprites.SOLO, _reloj))
	if textura == null:
		return lista
	var medida := textura.get_size()
	for peligro in c.peligros:
		var x := peligro.position.x if medida.x > peligro.size.x else peligro.get_center().x - medida.x / 2
		lista.append({"sprite": sprite, "textura": textura, "esquina": Vector2(roundf(x), peligro.end.y - medida.y)})
	return lista


## La postura de cada aviso se lee sin dibujos: onda, con el cuerpo en el aire; rama, con la rama atrás;
## aros, con los mofletes hinchados. El bostezo es una boca abierta que se cierra al final.
func _dibujar_cebolla() -> void:
	var c := partida.cebolla
	if c == null:
		return
	var d := dibujo_de_cebolla()
	var textura := sprites.textura(d[0], d[1], d[2])
	if textura:
		_c.draw_texture(textura, esquina_de_cebolla())
		return
	var r := c.caja()
	var tono: Tono = CAPAS[mini(c.capa, CAPAS.size() - 1)]
	var dormida := c.estado == Cebolla.Estado.RINDE or c.estado == Cebolla.Estado.RENDIDA
	if dormida:                              # sentada
		r = Rect2(r.position.x, r.position.y + r.size.y * 0.3, r.size.x, r.size.y * 0.7)
	elif c.estado == Cebolla.Estado.HERIDA and (_reloj / parpadeo_pasos) % 2 == 0:
		tono = Tono.BORDE
	if c.estado == Cebolla.Estado.AVISO:
		match c.ataque:
			&"onda":
				r.position.y -= 6
				for x in [8.0, r.size.x - 16.0]:
					_caja(Rect2(r.position.x + x, r.end.y, 8, 5), Tono.CONTORNO)
			&"rama":
				_caja(Rect2(r.end.x - 10, r.position.y - 14, 6, 26), Tono.HOJA)
			&"aros":
				r = r.grow(4)
	_caja(r, tono)
	var ojos_y := r.position.y + 10
	for x in [8.0, 22.0]:
		if dormida:
			_c.draw_rect(Rect2(Vector2(r.position.x + x, ojos_y + 2).round(), Vector2(6, 1)), _color(Tono.CONTORNO))
		else:
			_c.draw_rect(Rect2(Vector2(r.position.x + x, ojos_y).round(), Vector2(5, 5)), _color(Tono.BORDE))
			_c.draw_rect(Rect2(Vector2(r.position.x + x, ojos_y + 1).round(), Vector2(2, 3)), _color(Tono.CONTORNO))
	if c.estado == Cebolla.Estado.BOSTEZO:
		var boca := 4.0 if c.cierra_la_boca() else 12.0
		_c.draw_rect(Rect2(Vector2(r.position.x + 12, r.position.y + 22).round(), Vector2(14, boca)), _color(Tono.CONTORNO))


func _dibujar_peligros() -> void:
	if partida.cebolla == null:
		return
	var dibujos := dibujos_de_peligros()
	for d in dibujos:
		_c.draw_texture(d.textura, d.esquina)
	if dibujos.is_empty():
		for peligro in partida.cebolla.peligros:
			_caja(peligro, Tono.CORAZON)
