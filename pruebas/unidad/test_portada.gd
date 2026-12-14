extends GutTest
## La portada, el paso al nivel y la música.

var juego: Node2D


func before_each() -> void:
	juego = load("res://escenas/juego.tscn").instantiate()


func after_each() -> void:
	Input.action_release("saltar")
	Input.action_release("pausa")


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
	_pasos(10)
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


func test_despues_del_final_se_vuelve_a_la_portada() -> void:
	_abre()
	_pulsa_b()
	juego.nivel.partida.fin = true
	juego.nivel._empezar_cierre()
	_pasa_las_frases()
	_pasos(90)
	Input.action_press("saltar")
	_pasos(10)
	assert_true(juego.portada.visible, "y ese B no vuelve a empezar")
	assert_true(juego.portada.musica.playing)
	assert_false(juego.nivel.musica.playing)
	Input.action_release("saltar")
	_pasos(1)
	_pulsa_b()
	assert_true(juego.nivel.visible)
	assert_false(juego.nivel.partida.fin)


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
