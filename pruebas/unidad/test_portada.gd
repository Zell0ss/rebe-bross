extends GutTest
## La portada, el paso al nivel y la música.

const RUTA := "user://prueba_portada.cfg"       # nunca la partida de verdad

var juego: Node2D


func before_each() -> void:
	Guardado.borrar(RUTA)
	juego = load("res://escenas/juego.tscn").instantiate()
	juego.ruta_guardado = RUTA


func after_each() -> void:
	Guardado.borrar(RUTA)
	for accion in ["saltar", "pausa", "carga", "izquierda", "derecha"]:
		Input.action_release(accion)


func _abre(automatico := false) -> void:
	juego.automatico = automatico
	add_child_autofree(juego)
	juego.set_physics_process(false)
	juego.nivel.set_physics_process(false)


## Como el motor: primero la escena principal y luego el nivel, si no está parado.
func _pasos(n: int) -> void:
	for i in n:
		juego._physics_process(1.0 / 60)
		if juego.nivel.process_mode != Node.PROCESS_MODE_DISABLED:
			juego.nivel._physics_process(1.0 / 60)


func _pulsa_b() -> void:
	Input.action_press("saltar")
	_pasos(1)
	Input.action_release("saltar")
	_pasos(1)
	_salta_la_intro()


## La intro tiene sus pruebas en test_intro.gd; aquí se pasa de largo.
func _salta_la_intro() -> void:
	if not juego.intro.visible:
		return
	Input.action_press("pausa")
	_pasos(1)
	Input.action_release("pausa")
	_pasos(1)


## B completa cada frase y pasa a la siguiente.
func _pasa_las_frases() -> void:
	for i in juego.nivel._frases.size() * 2:
		if juego.nivel._cierre == 1:        # Cierre.FRASES
			_pulsa_b()


func test_se_abre_en_la_portada_con_su_musica() -> void:
	_abre()
	assert_true(juego.portada.visible)
	assert_false(juego.nivel.visible)
	assert_eq(juego.nivel.process_mode, Node.PROCESS_MODE_DISABLED)
	assert_true(juego.portada.musica.playing)
	assert_false(juego.nivel.musica.playing)
	assert_eq(juego.portada.musica.stream.resource_path, "res://musica/overworld-theme.ogg")
	assert_eq(juego.nivel.musica.stream.resource_path, "res://musica/flowerbed-fields.ogg")
	assert_true(juego.portada.musica.stream.loop)
	assert_true(juego.nivel.musica.stream.loop)


func test_b_empieza_y_no_salta_mientras_siga_pulsado() -> void:
	_abre()
	_pasos(5)
	Input.action_press("saltar")
	_pasos(2)
	_salta_la_intro()
	_pasos(8)
	assert_false(juego.portada.visible)
	assert_true(juego.nivel.visible)
	assert_true(juego.nivel.musica.playing)
	assert_false(juego.portada.musica.playing)
	assert_true(juego.nivel.partida.en_suelo, "el B de la portada no es un salto")


func test_un_b_que_ya_venia_pulsado_no_empieza() -> void:
	Input.action_press("saltar")
	_abre()
	_pasos(5)
	assert_true(juego.portada.visible)


func test_la_musica_baja_en_pausa_y_se_calla_en_la_pantalla_final() -> void:
	_abre()
	_pulsa_b()
	var normal: float = juego.nivel.musica.volume_db
	Input.action_press("pausa")
	_pasos(2)
	Input.action_release("pausa")
	assert_lt(juego.nivel.musica.volume_db, normal)
	assert_true(juego.nivel.musica.playing, "baja, no se calla")
	_pasos(1)
	Input.action_press("pausa")
	_pasos(2)
	Input.action_release("pausa")
	assert_eq(juego.nivel.musica.volume_db, normal)
	juego.nivel.partida.fin = true
	juego.nivel._empezar_cierre()
	_pasos(1)
	assert_true(juego.nivel.musica.playing, "mientras habla Brote sigue")
	_pasa_las_frases()
	assert_false(juego.nivel.musica.playing)


func _pulsa(accion: String) -> void:
	Input.action_press(accion)
	_pasos(1)
	Input.action_release(accion)
	_pasos(1)


func _guardado_con(acabado: int) -> void:
	var g := Guardado.new()
	for nivel in range(1, acabado + 1):
		var cosas: Array[bool] = [true, false, false]
		g.apuntar(nivel, cosas)
	g.escribir(RUTA)


## Acaba el nivel en curso por las bravas y deja la pantalla final completa.
func _acaba_el_nivel() -> void:
	juego.nivel.set_physics_process(false)
	juego.nivel.partida.fin = true
	juego.nivel._empezar_cierre()
	_pasa_las_frases()
	for i in 1200:                          # con los sobrinos, antes de «FIN» se sientan y sale la consola
		if juego.nivel._cierre <= 2:
			break
		_pasos(1)
	_pasos(90)


func _b_en_la_pantalla_final() -> void:
	_pulsa_b()
	juego.nivel.set_physics_process(false)


func _mapa() -> String:
	return juego.nivel.partida.mapa.nombre


# --- De un nivel al siguiente (fase 4, tarea 10) ---

func test_al_acabar_un_nivel_se_guarda() -> void:
	_abre()
	_pulsa_b()
	juego.nivel.partida.cogidas[1] = true
	juego.nivel.partida.fin = true
	juego.nivel._empezar_cierre()
	var g := Guardado.leer(RUTA)
	assert_eq(g.acabado, 1, "ya al llegar a Brote: apagar mientras habla no lo pierde")
	assert_eq(g.cogidas[1], [false, true, false] as Array[bool])


func test_tras_el_nivel_1_b_lleva_al_2() -> void:
	_abre()
	_pulsa_b()
	_acaba_el_nivel()
	_b_en_la_pantalla_final()
	assert_eq(_mapa(), "La puerta de la cebolla")
	assert_false(juego.portada.visible)
	assert_true(juego.nivel.visible)
	assert_false(juego.nivel.partida.fin)


func test_tras_el_nivel_2_b_lleva_al_3() -> void:
	_guardado_con(1)
	_abre()
	_pulsa("carga")
	_acaba_el_nivel()
	_b_en_la_pantalla_final()
	assert_eq(_mapa(), "La siesta de la cebolla")


func test_tras_el_nivel_3_se_vuelve_a_la_portada() -> void:
	_guardado_con(2)
	_abre()
	_pulsa("carga")
	_acaba_el_nivel()
	Input.action_press("saltar")
	_pasos(10)
	assert_true(juego.portada.visible, "y ese B no vuelve a empezar")
	assert_true(juego.portada.musica.playing)
	assert_eq(Guardado.leer(RUTA).acabado, 3)


func test_el_b_que_pasa_de_nivel_no_es_un_salto() -> void:
	_abre()
	_pulsa_b()
	_acaba_el_nivel()
	Input.action_press("saltar")
	_pasos(12)
	assert_eq(_mapa(), "La puerta de la cebolla")
	assert_true(juego.nivel.partida.en_suelo)


# --- La portada con partida guardada (D26) ---

func test_sin_guardado_no_hay_menu() -> void:
	_abre()
	assert_false(juego.portada.con_menu)
	assert_eq(juego.portada.texto(), "Pulsa B")


func test_con_guardado_salen_seguir_y_empezar_de_cero() -> void:
	_guardado_con(1)
	_abre()
	assert_true(juego.portada.con_menu)
	assert_string_contains(juego.portada.texto(), "Seguir")
	assert_string_contains(juego.portada.texto(), "Empezar de cero")


func test_con_guardado_b_no_empieza() -> void:
	_guardado_con(1)
	_abre()
	_pulsa_b()
	assert_true(juego.portada.visible)


func test_seguir_abre_el_nivel_que_toca() -> void:
	_guardado_con(1)
	_abre()
	_pulsa("carga")
	assert_false(juego.portada.visible)
	assert_eq(_mapa(), "La puerta de la cebolla")


func test_seguir_con_el_juego_acabado_abre_el_3() -> void:
	_guardado_con(3)
	_abre()
	_pulsa("carga")
	assert_eq(_mapa(), "La siesta de la cebolla")


func test_empezar_de_cero_pregunta_antes() -> void:
	_guardado_con(2)
	_abre()
	_pulsa("derecha")
	_pulsa("carga")
	assert_true(juego.portada.visible)
	assert_string_contains(juego.portada.texto(), "¿Seguro? Se borra lo guardado")
	assert_eq(Guardado.leer(RUTA).acabado, 2, "todavía no ha borrado nada")


func test_empezar_de_cero_y_b_no_borra() -> void:
	_guardado_con(2)
	_abre()
	_pulsa("derecha")
	_pulsa("carga")
	_pulsa_b()
	assert_true(juego.portada.visible)
	assert_string_contains(juego.portada.texto(), "Seguir")
	assert_eq(Guardado.leer(RUTA).acabado, 2)


func test_empezar_de_cero_y_a_borra_y_abre_el_1() -> void:
	_guardado_con(2)
	_abre()
	_pulsa("derecha")
	_pulsa("carga")
	_pulsa("carga")
	_salta_la_intro()
	assert_false(juego.portada.visible)
	assert_eq(_mapa(), "La merienda perdida")
	var g := Guardado.leer(RUTA)               # el fichero se queda, con la partida a cero (D30)
	assert_eq(g.acabado, 0)
	assert_eq(g.cogidas, {})


func test_empezar_de_cero_no_vuelve_a_poner_la_musica() -> void:
	_guardado_con(2)
	var g := Guardado.leer(RUTA)
	g.musica = false
	g.escribir(RUTA)
	_abre()
	_pulsa("derecha")
	_pulsa("carga")
	_pulsa("carga")
	_salta_la_intro()
	assert_false(Guardado.leer(RUTA).musica)
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index("Musica")))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Musica"), false)


func test_mantener_a_no_confirma_el_borrado() -> void:
	_guardado_con(2)
	_abre()
	_pulsa("derecha")
	Input.action_press("carga")
	_pasos(40)
	assert_true(FileAccess.file_exists(RUTA))


func test_al_volver_a_la_portada_esta_marcado_seguir() -> void:
	_guardado_con(2)
	_abre()
	_pulsa("derecha")
	_pulsa("izquierda")
	_pulsa("carga")
	assert_eq(_mapa(), "La siesta de la cebolla")


func test_en_automatico_no_hay_portada() -> void:
	_abre(true)
	assert_false(juego.portada.visible)
	assert_true(juego.nivel.visible)
	assert_false(juego.portada.musica.playing)


func test_el_nombre_del_juego() -> void:
	_abre()
	assert_eq(ProjectSettings.get_setting("application/config/name"), "Rebe Bross")
	assert_eq(juego.portada.get_node("Titulo").text, "Rebe Bross")


## D23: el nombre del lanzador es el que sale en el menu de la consola.
func test_el_lanzador_se_llama_como_el_juego() -> void:
	juego.free()
	var texto := FileAccess.get_file_as_string("res://port/Rebe Bross.sh")
	assert_true("--main-pack \"$GAMEDIR/rebebros.pck\"" in texto)
	assert_false("\r" in texto, "la consola no lee finales de Windows")
	assert_false(FileAccess.file_exists("res://port/RebeBros.sh"))


func test_el_titulo_dibujado_sustituye_a_la_letra() -> void:
	_abre()
	var portada: Node2D = juego.portada
	assert_not_null(portada.titulo, "falta sprites/portada/titulo_portada.png")
	if portada.titulo == null:
		return
	assert_false(portada.get_node("Titulo").visible)
	assert_eq(portada.titulo.get_size(), Vector2(224, 64))
	assert_eq(portada.titulo_en, Vector2(48, 27))


func test_sin_el_dibujo_del_titulo_sale_la_letra() -> void:
	_abre()
	juego.nivel.sprites = Sprites.new()
	juego.portada._poner_titulo()
	assert_null(juego.portada.titulo)
	assert_true(juego.portada.get_node("Titulo").visible)
