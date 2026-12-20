extends Node2D
## La escena principal: la portada y el nivel en curso. Al acabar un nivel se guarda y B lleva al siguiente;
## después del último se vuelve a la portada. Con "-- --auto" no hay portada ni se guarda.

const NIVELES: Array[String] = ["res://escenas/nivel1.tscn", "res://escenas/nivel2.tscn", "res://escenas/nivel3.tscn"]

const Nivel := preload("res://escenas/nivel.gd")

@export var ruta_guardado := "user://partida.cfg"

var automatico := "--auto" in OS.get_cmdline_user_args() or "--medir" in OS.get_cmdline_user_args()   # sin portada ni guardado
var numero := 1                             # el nivel que hay cargado, desde 1
var guardado: Guardado

@onready var nivel: Node2D = $Nivel
@onready var portada: Node2D = $Portada
@onready var intro: Node2D = $Intro


func _ready() -> void:
	guardado = Guardado.leer(ruta_guardado)
	Nivel.poner_la_musica(guardado.musica)
	_escuchar()
	portada.preparar(nivel)
	portada.aspecto = guardado.aspecto if portada.hay_nuevo else "clasico"
	nivel.poner_aspecto(portada.aspecto)
	if automatico or nivel.partida == null:     # con errores, el nivel los enseña
		portada.cerrar()
	else:
		abrir_portada()


func abrir_portada() -> void:
	nivel.callar()
	nivel.visible = false
	nivel.process_mode = Node.PROCESS_MODE_DISABLED
	portada.abrir(guardado.acabado > 0)


func empezar() -> void:
	portada.cerrar()
	nivel.process_mode = Node.PROCESS_MODE_INHERIT
	nivel.visible = true
	nivel.empezar()


## Antes del nivel 1, la intro. El nivel espera parado.
func _contar_la_intro() -> void:
	poner_nivel(1)
	portada.cerrar()
	intro.abrir(nivel)


func poner_nivel(cual: int) -> void:
	if cual == numero:
		nivel.ensenar_mazmorra(guardado)
		return
	numero = cual
	var viejo := nivel
	viejo.callar()
	remove_child(viejo)
	viejo.queue_free()
	nivel = (load(NIVELES[cual - 1]) as PackedScene).instantiate()
	nivel.name = "Nivel"
	add_child(nivel)
	move_child(nivel, 0)
	nivel.poner_aspecto(portada.aspecto)
	nivel.ensenar_mazmorra(guardado)
	_escuchar()
	portada.usar(nivel)


func _escuchar() -> void:
	nivel.llegado.connect(_apuntar)
	nivel.terminado.connect(_al_terminar)
	nivel.musica_cambiada.connect(_guardar_la_musica)


func _guardar_la_musica(suena: bool) -> void:
	guardado.musica = suena
	if not automatico:
		guardado.escribir(ruta_guardado)


func _apuntar() -> void:
	if automatico:
		return
	guardado.apuntar(numero, nivel.partida.cogidas)
	var error := guardado.escribir(ruta_guardado)
	if error != OK:
		printerr("GUARDADO no se puede escribir %s: %s" % [ruta_guardado, error_string(error)])


func _al_terminar() -> void:
	if numero < NIVELES.size():
		poner_nivel(numero + 1)
		empezar()
	else:
		abrir_portada()


func _physics_process(_delta: float) -> void:
	if not (portada.visible or intro.visible):
		return
	if nivel.quiere_salir():
		get_tree().quit()
		return
	if intro.visible:
		if intro.paso():
			empezar()
		return
	match portada.paso():
		&"aspecto":
			guardado.aspecto = portada.aspecto
			nivel.poner_aspecto(portada.aspecto)
			guardado.escribir(ruta_guardado)
		&"empezar":
			_contar_la_intro()
		&"seguir":
			poner_nivel(mini(guardado.acabado + 1, NIVELES.size()))
			empezar()
		&"de_cero":
			guardado.empezar_de_cero()
			guardado.escribir(ruta_guardado)
			_contar_la_intro()
