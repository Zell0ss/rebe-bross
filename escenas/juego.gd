extends Node2D
## La escena principal: la portada y el nivel en curso. Al acabar un nivel se guarda y B lleva al siguiente;
## después del último se vuelve a la portada. Con "-- --auto" no hay portada ni se guarda.

const NIVELES: Array[String] = ["res://escenas/nivel1.tscn", "res://escenas/nivel2.tscn", "res://escenas/nivel3.tscn"]

@export var ruta_guardado := "user://partida.cfg"

var automatico := "--auto" in OS.get_cmdline_user_args()
var numero := 1                             # el nivel que hay cargado, desde 1
var guardado: Guardado

@onready var nivel: Node2D = $Nivel
@onready var portada: Node2D = $Portada


func _ready() -> void:
	guardado = Guardado.leer(ruta_guardado)
	_escuchar()
	portada.preparar(nivel)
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


func poner_nivel(cual: int) -> void:
	if cual == numero:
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
	_escuchar()
	portada.usar(nivel)


func _escuchar() -> void:
	nivel.llegado.connect(_apuntar)
	nivel.terminado.connect(_al_terminar)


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
	if not portada.visible:
		return
	if nivel.quiere_salir():
		get_tree().quit()
		return
	match portada.paso():
		&"empezar":
			poner_nivel(1)
			empezar()
		&"seguir":
			poner_nivel(mini(guardado.acabado + 1, NIVELES.size()))
			empezar()
		&"de_cero":
			Guardado.borrar(ruta_guardado)
			guardado = Guardado.new()
			poner_nivel(1)
			empezar()
