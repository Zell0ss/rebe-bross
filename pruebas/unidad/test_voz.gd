extends GutTest
## Encargo H2: Brote escribe la frase letra a letra y habla a la vez.

var n: Node2D


func before_each() -> void:
	n = load("res://escenas/nivel1.tscn").instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)
	n.partida.fin = true
	n._empezar_cierre()


func after_each() -> void:
	Input.action_release("saltar")
	Input.action_release("pausa")


func _pasos(veces: int) -> void:
	for i in veces:
		n._physics_process(1.0 / 60)


func _b() -> void:
	Input.action_press("saltar")
	_pasos(1)
	Input.action_release("saltar")
	_pasos(1)


func _letrero() -> Label:
	return n.get_node("Frase")


func _a_la_vista() -> int:
	return _letrero().visible_characters


func _largo() -> int:
	return n._frases[n._frase].length()


func test_la_frase_sale_letra_a_letra_a_30_por_segundo_sin_moverse() -> void:
	_pasos(1)
	assert_eq(_letrero().text, n._frases[0], "el texto entero desde el principio")
	assert_eq(_letrero().visible_characters_behavior, TextServer.VC_CHARS_AFTER_SHAPING)
	_pasos(19)
	assert_eq(_a_la_vista(), 10)
	_pasos(200)
	assert_eq(_a_la_vista(), _largo())


func test_suena_una_silaba_cada_dos_letras_y_los_signos_callan() -> void:
	n._frases = PackedStringArray(["¡ab, cd... ef!", "¡... ...!"])
	_pasos(60)
	assert_eq(n.silabas, 3, "seis letras")
	_b()
	_pasos(60)
	assert_eq(n.silabas, 3, "sin letras no hay voz")


func test_habla_en_todas_las_frases_cambiando_de_tono() -> void:
	var tonos := {}
	for i in 200:
		_pasos(1)
		if n.voces[&"brote"].playing:
			tonos[n.voces[&"brote"].pitch_scale] = true
	var en_la_primera: int = n.silabas
	assert_gt(en_la_primera, 3)
	assert_gt(tonos.size(), 3)
	for tono in tonos:
		assert_between(float(tono) * n.voz_base_hz, n.voz_hz.x - 0.01, n.voz_hz.y + 0.01)
	_b()
	_pasos(60)
	assert_gt(n.silabas, en_la_primera, "tambien en la segunda")


func test_b_completa_la_frase_y_calla_antes_de_pasar() -> void:
	_pasos(10)
	_b()
	assert_eq(n._frase, 0)
	assert_eq(_a_la_vista(), _largo())
	assert_false(n.voces[&"brote"].playing)
	var dichas: int = n.silabas
	_pasos(30)
	assert_eq(n.silabas, dichas)
	Input.action_press("saltar")
	_pasos(30)
	assert_eq(n._frase, 1, "mantenerlo no pasa dos")
	assert_lt(_a_la_vista(), _largo())


func test_en_pausa_ni_letras_ni_voz() -> void:
	_pasos(10)
	Input.action_press("pausa")
	_pasos(1)
	Input.action_release("pausa")
	var letras := _a_la_vista()
	var dichas: int = n.silabas
	_pasos(60)
	assert_eq(_a_la_vista(), letras)
	assert_eq(n.silabas, dichas)


func test_brote_habla_mientras_escribe_y_luego_se_queda_quieto() -> void:
	_pasos(5)
	assert_eq(n.dibujo_de_brote(), ["brote", "hablar"])
	_pasos(300)
	assert_eq(n.dibujo_de_brote(), ["brote", "quieto"])


## El evento de llegada ya no lanza la voz aparte: suena al escribir.
func test_llegar_no_suena_por_su_cuenta() -> void:
	n.voces[&"brote"].stop()
	n.sonar([&"brote"] as Array[StringName])
	assert_false(n.voces[&"brote"].playing)


func test_el_sonido_es_una_sola_silaba() -> void:
	assert_between(n.voces[&"brote"].stream.get_length(), 0.04, 0.09)
