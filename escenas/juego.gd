extends Node2D
## La escena principal: la portada y el nivel, cargados a la vez para que no haya tirón entre ellos.
## B empieza y después de la pantalla final se vuelve. Con "-- --auto" no hay portada.

var automatico := "--auto" in OS.get_cmdline_user_args() or "--medir" in OS.get_cmdline_user_args()   # sin portada

var _b_antes: bool

@onready var nivel: Node2D = $Nivel
@onready var portada: Node2D = $Portada


func _ready() -> void:
	portada.preparar(nivel)
	nivel.terminado.connect(abrir_portada)
	if automatico or nivel.partida == null:     # con errores, el nivel los enseña
		portada.cerrar()
	else:
		abrir_portada()


func abrir_portada() -> void:
	nivel.callar()
	nivel.visible = false
	nivel.process_mode = Node.PROCESS_MODE_DISABLED
	_b_antes = Input.is_action_pressed("saltar")    # hay que soltarlo antes
	portada.abrir()


func empezar() -> void:
	portada.cerrar()
	nivel.process_mode = Node.PROCESS_MODE_INHERIT
	nivel.visible = true
	nivel.empezar()


func _physics_process(_delta: float) -> void:
	if not portada.visible:
		return
	if nivel.quiere_salir():
		get_tree().quit()
		return
	portada.paso()
	var b := Input.is_action_pressed("saltar")
	var pulsa := b and not _b_antes
	_b_antes = b
	if pulsa:
		empezar()
