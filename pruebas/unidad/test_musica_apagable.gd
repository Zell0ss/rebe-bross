extends GutTest
## D30: la música se quita desde la pausa. Sale toda por el bus «Musica» y los efectos, no.

const RUTA := "user://prueba_musica.cfg"
const ACCIONES := ["izquierda", "derecha", "pausa"]

var bus: int


func before_each() -> void:
	Guardado.borrar(RUTA)
	bus = AudioServer.get_bus_index("Musica")
	if bus >= 0:
		AudioServer.set_bus_mute(bus, false)


func after_each() -> void:
	Guardado.borrar(RUTA)
	for accion in ACCIONES:
		Input.action_release(accion)
	if bus >= 0:
		AudioServer.set_bus_mute(bus, false)


func _nivel(nombre := "nivel2") -> Node2D:
	var n: Node2D = (load("res://escenas/%s.tscn" % nombre) as PackedScene).instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)
	n.automatico = false
	return n


func _juego() -> Node2D:
	var j: Node2D = load("res://escenas/juego.tscn").instantiate()
	j.ruta_guardado = RUTA
	j.automatico = false
	add_child_autofree(j)
	j.set_physics_process(false)
	j.nivel.set_physics_process(false)
	return j


func _pulsa(n: Node2D, accion: String) -> void:
	Input.action_press(accion)
	n._physics_process(1.0 / 60)
	Input.action_release(accion)
	n._physics_process(1.0 / 60)


func test_existe_el_bus_de_la_musica_y_sale_por_el_principal() -> void:
	assert_gt(bus, 0, "falta el bus Musica en default_bus_layout.tres")
	assert_eq(AudioServer.get_bus_send(bus), &"Master")


func test_toda_la_musica_sale_por_su_bus_y_los_efectos_no() -> void:
	var j := _juego()
	assert_eq(j.portada.musica.bus, &"Musica")
	assert_eq(j.nivel.musica.bus, &"Musica")
	for evento in j.nivel.voces:
		assert_ne(j.nivel.voces[evento].bus, &"Musica", str(evento))
	for ruta in ["nivel1", "nivel2", "nivel3", "sala_cebolla"]:
		assert_eq(_nivel(ruta).musica.bus, &"Musica", ruta)


func test_en_la_pausa_sale_la_fila_de_la_musica() -> void:
	var n := _nivel()
	_pulsa(n, "pausa")
	assert_string_contains(n.get_node("Aviso").text, "PAUSA")
	assert_string_contains(n.get_node("Aviso").text, "Música: < Sí >")


func test_con_las_flechas_en_la_pausa_se_quita_y_se_pone() -> void:
	var n := _nivel()
	_pulsa(n, "pausa")
	_pulsa(n, "derecha")
	assert_true(AudioServer.is_bus_mute(bus))
	assert_string_contains(n.get_node("Aviso").text, "Música: < No >")
	_pulsa(n, "izquierda")
	assert_false(AudioServer.is_bus_mute(bus))
	assert_string_contains(n.get_node("Aviso").text, "< Sí >")


func test_con_el_nivel_en_marcha_las_flechas_no_tocan_la_musica() -> void:
	var n := _nivel()
	_pulsa(n, "derecha")
	_pulsa(n, "izquierda")
	assert_false(AudioServer.is_bus_mute(bus))


func test_los_efectos_siguen_con_la_musica_quitada() -> void:
	var n := _nivel()
	_pulsa(n, "pausa")
	_pulsa(n, "derecha")
	assert_true(AudioServer.is_bus_mute(bus))
	assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")))


func test_se_guarda_al_cambiarla_y_al_abrir_el_juego_vuelve_como_estaba() -> void:
	var j := _juego()
	_pulsa(j.nivel, "pausa")
	_pulsa(j.nivel, "derecha")
	assert_false(Guardado.leer(RUTA).musica, "guardada en cuanto se cambia")
	AudioServer.set_bus_mute(bus, false)
	var otro := _juego()
	assert_true(AudioServer.is_bus_mute(bus), "el juego nuevo la lee")
	assert_false(otro.guardado.musica)


func test_empezar_de_cero_no_vuelve_a_poner_la_musica() -> void:
	var g := Guardado.new()
	g.apuntar(1, [true, true, true] as Array[bool])
	g.musica = false
	g.escribir(RUTA)
	var j := _juego()
	assert_true(AudioServer.is_bus_mute(bus))
	j.guardado.empezar_de_cero()
	j.guardado.escribir(RUTA)
	var leido := Guardado.leer(RUTA)
	assert_eq(leido.acabado, 0)
	assert_false(leido.musica)
