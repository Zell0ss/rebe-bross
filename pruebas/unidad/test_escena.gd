extends GutTest
## La escena del gimnasio, sin ventana: carga, errores a la vista, botones, pausa y medidas.

const ESCENA := "res://escenas/gimnasio.tscn"
const MAPA := "res://niveles/gimnasio.txt"
const MAPA_MALO := "user://mapa_con_errata.txt"
const ACCIONES := ["izquierda", "derecha", "saltar", "carga", "cambiar", "pausa", "reiniciar"]

var escena: Node2D


func before_each() -> void:
	escena = (load(ESCENA) as PackedScene).instantiate()
	add_child_autofree(escena)
	escena.set_physics_process(false)       # los pasos los da la prueba


func after_each() -> void:
	for accion in ACCIONES:
		Input.action_release(accion)
	if FileAccess.file_exists(MAPA_MALO):
		DirAccess.remove_absolute(MAPA_MALO)


func _pasos(n: int) -> void:
	for i in n:
		escena._physics_process(1.0 / 60)


## Pulsa y suelta, con un paso en cada estado.
func _pulsa(accion: String) -> void:
	Input.action_press(accion)
	_pasos(1)
	Input.action_release(accion)
	_pasos(1)


## Textos de todos los Label que se ven.
func _textos() -> String:
	var lista := PackedStringArray()
	for nodo in escena.find_children("*", "Label", true, false):
		if nodo.is_visible_in_tree():
			lista.append(nodo.text)
	return "\n".join(lista)


func test_es_la_escena_principal_y_abre_el_gimnasio() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), ESCENA)
	assert_eq(escena.errores.size(), 0, str(escena.errores))
	assert_not_null(escena.partida)
	if escena.partida:
		assert_eq(escena.partida.mapa.nombre, "Gimnasio")


func test_un_mapa_con_errata_ensena_el_error() -> void:
	var archivo := FileAccess.open(MAPA_MALO, FileAccess.WRITE)
	archivo.store_string(FileAccess.get_file_as_string(MAPA).replace("R", "?"))
	archivo.close()
	escena.cargar(MAPA_MALO, Parametros.new())
	assert_null(escena.partida)
	assert_string_contains(_textos(), "linea 16")
	_pasos(2)                               # sin partida no se rompe


func test_unos_parametros_imposibles_ensenan_el_error() -> void:
	var p := Parametros.new()
	p.tiempo_subida = 0
	escena.cargar(MAPA, p)
	assert_null(escena.partida)
	assert_string_contains(_textos(), "tiempo_subida")
	escena.cargar(MAPA, null)
	assert_null(escena.partida)
	assert_gt(escena.errores.size(), 0, "sin parametros tambien se avisa")


func test_tras_arreglar_el_error_se_juega() -> void:
	escena.cargar("res://niveles/no_existe.txt", Parametros.new())
	escena.cargar(MAPA, Parametros.new())
	assert_not_null(escena.partida)
	assert_eq(escena.errores.size(), 0)
	assert_false("no_existe" in _textos())


func test_cada_boton_llega_a_la_entrada() -> void:
	for caso in [["izquierda", "direccion", -1], ["derecha", "direccion", 1], ["saltar", "saltar", true],
			["carga", "carga", true], ["cambiar", "cambiar", true]]:
		Input.action_press(caso[0])
		assert_eq(escena.leer_entrada().get(caso[1]), caso[2], caso[0])
		Input.action_release(caso[0])


func test_izquierda_y_derecha_a_la_vez_es_quieto() -> void:
	Input.action_press("izquierda")
	Input.action_press("derecha")
	assert_eq(escena.leer_entrada().direccion, 0)


func test_cada_accion_tiene_su_tecla_y_su_boton() -> void:
	var botones := {"izquierda": 13, "derecha": 14, "saltar": 0, "carga": 1, "cambiar": 10, "pausa": 6, "reiniciar": 4}
	for accion in botones:
		var eventos := InputMap.action_get_events(accion)
		assert_true(eventos.any(func(e): return e is InputEventJoypadButton and e.button_index == botones[accion]), accion)
		assert_true(eventos.any(func(e): return e is InputEventKey), accion)


func test_en_pausa_no_se_mueve_nada() -> void:
	_pulsa("pausa")
	var antes: Vector2 = escena.partida.pos
	Input.action_press("derecha")
	_pasos(30)
	assert_eq(escena.partida.pos, antes)
	assert_string_contains(_textos(), "PAUSA")
	_pulsa("pausa")
	_pasos(30)
	assert_gt(escena.partida.pos.x, antes.x)
	assert_false("PAUSA" in _textos())


func test_reiniciar_vuelve_al_principio() -> void:
	var antes: Vector2 = escena.partida.pos
	Input.action_press("derecha")
	_pasos(60)
	Input.action_release("derecha")
	_pulsa("reiniciar")
	assert_eq(escena.partida.pos, antes)


func test_el_marcador_mide_el_ultimo_salto() -> void:
	escena.cargar(MAPA, Parametros.new())
	Input.action_press("saltar")
	_pasos(60)
	assert_string_contains(_textos(), "alto 3.3")
	assert_string_contains(_textos(), "largo 0.0")
	Input.action_release("saltar")
	Input.action_press("derecha")
	_pasos(20)
	assert_string_contains(_textos(), "largo 0.0", "andar no cuenta")


func test_la_camara_no_se_sale_del_mapa_y_va_en_pixeles_enteros() -> void:
	var m: Mapa = escena.partida.mapa
	for donde in [Vector2(10, 40), Vector2(1000.4, 207.7), Vector2(m.ancho * 16 - 10, m.alto * 16)]:
		escena.partida.pos = donde
		var c: Vector2 = escena.camara()
		assert_eq(c, c.round())
		assert_between(c.x, 0.0, m.ancho * 16.0 - 320)
		assert_between(c.y, 0.0, m.alto * 16.0 - 240)


func _suenan() -> Array:
	return escena.voces.keys().filter(func(v): return escena.voces[v].playing)


func test_cada_evento_de_sonido_tiene_su_voz() -> void:
	for evento in [&"salto", &"salto_doble", &"carga", &"bizcocho", &"cambio_rebeca", &"cambio_josem", &"golpe", &"croissant"]:
		assert_true(escena.voces.has(evento), evento)


func test_lo_que_pasa_en_la_partida_suena() -> void:
	assert_eq(_suenan(), [])
	Input.action_press("saltar")
	_pasos(1)
	assert_eq(_suenan(), [&"salto"])


func test_un_evento_sin_fichero_es_silencio() -> void:
	escena.sonar([&"reinicio", &"esto_no_existe"] as Array[StringName])
	assert_eq(_suenan(), [])


func test_reiniciar_no_repite_los_sonidos_del_paso_anterior() -> void:
	Input.action_press("saltar")
	_pasos(1)
	for voz in escena.voces.values():
		voz.stop()
	Input.action_press("reiniciar")
	_pasos(1)
	assert_eq(_suenan(), [])


func test_start_y_select_a_la_vez_es_salir() -> void:
	assert_false(escena.quiere_salir())
	Input.action_press("pausa")
	assert_false(escena.quiere_salir())
	Input.action_press("reiniciar")
	assert_true(escena.quiere_salir())


func test_en_automatico_corre_solo_y_dice_cuanto_avanza() -> void:
	escena.automatico = true
	_pasos(60)
	assert_gt(escena.avance_auto(), 100.0)
	escena.cargar("res://niveles/no_existe.txt", Parametros.new())
	assert_eq(escena.avance_auto(), 0.0, "sin partida no avanza, y --auto sale con 1")


func test_al_quemarse_se_hunde_del_todo_con_la_camara_quieta() -> void:
	assert_eq(escena.hundido(), 0.0)
	escena.partida.pos = Vector2(113.5 * 16, 13 * 16 - 1)      # encima del caramelo
	escena.partida.croissants.clear()
	for i in 60:
		_pasos(1)
		if escena.partida.quemandose > 0:
			break
	assert_gt(escena.partida.quemandose, 0)
	var camara: Vector2 = escena.camara()
	var antes := 0.0
	while escena.partida.quemandose > 1:
		_pasos(1)
		assert_gt(escena.hundido(), antes)
		assert_eq(escena.camara(), camara)
		antes = escena.hundido()
	assert_gt(antes, Partida.ALTO - 8, "la cabeza queda por debajo de la superficie")
	_pasos(1)
	assert_eq(escena.hundido(), 0.0)
