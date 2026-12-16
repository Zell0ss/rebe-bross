extends GutTest
## Fase 4, tarea 10b: la intro. Una escena con guion, sin física.

const RUTA := "user://prueba_intro.cfg"
const QUIENES := ["rebeca", "josem", "sobrino1", "sobrino2"]

var juego: Node2D


func before_each() -> void:
	Guardado.borrar(RUTA)
	juego = load("res://escenas/juego.tscn").instantiate()
	juego.ruta_guardado = RUTA


func after_each() -> void:
	Guardado.borrar(RUTA)
	for accion in ["saltar", "pausa", "carga", "izquierda", "derecha"]:
		Input.action_release(accion)


func _abre(acabado := 0) -> void:
	if acabado > 0:
		var g := Guardado.new()
		var ninguna: Array[bool] = []
		g.apuntar(acabado, ninguna)
		g.escribir(RUTA)
	juego.automatico = false
	add_child_autofree(juego)
	juego.set_physics_process(false)
	juego.nivel.set_physics_process(false)


func _pasos(n: int) -> void:
	for i in n:
		juego._physics_process(1.0 / 60)


func _pulsa(accion: String) -> void:
	Input.action_press(accion)
	_pasos(1)
	Input.action_release(accion)
	_pasos(1)


func test_el_guion_se_lee_sin_errores_y_dura_como_mucho_12_s() -> void:
	_abre()
	assert_eq(juego.intro.errores.size(), 0, str(juego.intro.errores))
	assert_between(juego.intro.duracion, 1.0, 12.0)


func test_en_el_segundo_0_y_en_el_ultimo_cada_uno_esta_donde_dice_el_guion() -> void:
	_abre()
	var guion := ConfigFile.new()
	assert_eq(guion.load("res://mundo/intro.cfg"), OK)
	for quien in QUIENES:
		var pasos: Array = guion.get_value(quien, "pasos")
		for p in [pasos[0], pasos[-1]]:
			var e: Dictionary = juego.intro.estado_de(quien, p[0])
			assert_almost_eq(e.x, float(p[1]), 0.01, "%s en %s" % [quien, p[0]])
			assert_eq(e.animacion, p[2], quien)
			assert_eq(e.mira, p[3], quien)


func test_entre_dos_pasos_va_en_linea_recta_y_por_el_suelo() -> void:
	_abre()
	juego.intro.guion = {"rebeca": [[0.0, 100, "andar", 1], [2.0, 200, "quieto", 1]]}
	var e: Dictionary = juego.intro.estado_de("rebeca", 0.5)
	assert_almost_eq(e.x, 125.0, 0.01)
	assert_eq(e.y, juego.intro.suelo)


func test_un_paso_con_alto_es_un_salto_en_parabola() -> void:
	_abre()
	juego.intro.guion = {"rebeca": [[0.0, 100, "salto", 1, 2], [1.0, 100, "quieto", 1]]}
	assert_almost_eq(juego.intro.estado_de("rebeca", 0.5).y, juego.intro.suelo - 32.0, 0.01)
	assert_almost_eq(juego.intro.estado_de("rebeca", 0.25).y, juego.intro.suelo - 24.0, 0.01)
	assert_almost_eq(juego.intro.estado_de("rebeca", 1.0).y, juego.intro.suelo, 0.01)


func test_un_guion_mal_escrito_da_error() -> void:
	_abre()
	juego.intro.leer("res://no/existe.cfg")
	assert_eq(juego.intro.errores.size(), 1)


func test_empezar_ensena_la_intro_antes_del_nivel() -> void:
	_abre()
	_pulsa("saltar")
	assert_true(juego.intro.visible)
	assert_false(juego.portada.visible)
	assert_false(juego.nivel.visible)
	assert_eq(juego.nivel.process_mode, Node.PROCESS_MODE_DISABLED)


func test_al_acabar_empieza_el_nivel_1() -> void:
	_abre()
	_pulsa("saltar")
	_pasos(roundi(juego.intro.duracion * 60) + 2)
	assert_false(juego.intro.visible)
	assert_true(juego.nivel.visible)
	assert_eq(juego.numero, 1)


func test_una_a_nueva_la_salta() -> void:
	_abre()
	_pulsa("saltar")
	_pasos(10)
	_pulsa("carga")
	assert_false(juego.intro.visible)
	assert_true(juego.nivel.visible)


func test_start_tambien_la_salta_y_no_deja_el_nivel_en_pausa() -> void:
	_abre()
	_pulsa("saltar")
	_pasos(10)
	Input.action_press("pausa")
	_pasos(1)
	assert_true(juego.nivel.visible)
	juego.nivel._physics_process(1.0 / 60)
	assert_false(juego.nivel._pausado)


func test_la_a_de_seguro_no_la_salta() -> void:
	_abre(2)
	_pulsa("derecha")
	_pulsa("carga")
	Input.action_press("carga")
	_pasos(30)
	assert_true(juego.intro.visible, "la A sigue pulsada desde antes de la intro")
	Input.action_release("carga")
	_pasos(2)
	assert_true(juego.intro.visible, "soltarla tampoco la salta")
	_pulsa("carga")
	assert_false(juego.intro.visible, "una pulsación nueva, sí")


func test_seguir_no_la_ensena() -> void:
	_abre(1)
	_pulsa("carga")
	assert_false(juego.intro.visible)
	assert_true(juego.nivel.visible)


func test_los_cuatro_salen_con_su_dibujo() -> void:
	_abre()
	_pulsa("saltar")
	var esperado := {"rebeca": "rebe", "josem": "josem", "sobrino1": "sobrinoa", "sobrino2": "sobrinob"}
	for quien in QUIENES:
		for paso in juego.intro.guion[quien]:
			var dibujo: Array = juego.intro.dibujo_de(quien, paso[2])
			assert_eq(dibujo.slice(0, 2), [esperado[quien], paso[2]], "%s %s" % [quien, paso[2]])
			assert_not_null(juego.nivel.sprites.textura(dibujo[0], dibujo[1], dibujo[2]))
