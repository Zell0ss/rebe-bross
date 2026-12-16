extends GutTest
## Fase 4, tarea 12, lote 3: las puertas, la mazmorra, los sobrinos y el final con sus dibujos.

const C_FRASES := 1
const C_PANTALLA := 2
const C_SENTADOS := 3
const C_CONSOLA := 4

var n: Node2D


func before_each() -> void:
	n = _escena("nivel3")


func after_each() -> void:
	Input.action_release("saltar")


func _escena(nombre: String) -> Node2D:
	var e: Node2D = (load("res://escenas/%s.tscn" % nombre) as PackedScene).instantiate()
	add_child_autofree(e)
	e.set_physics_process(false)
	e.automatico = false
	return e


func _pasos(veces: int) -> void:
	for i in veces:
		n._physics_process(1.0 / 60)


func _b() -> void:
	Input.action_press("saltar")
	_pasos(1)
	Input.action_release("saltar")
	_pasos(1)


func _llega() -> void:
	var s: Vector2i = n.partida.mapa.sobrinos
	n.partida.sala_cerrada = true
	n.partida.salida_abierta = true
	n.partida.cebolla.estado = Cebolla.Estado.RENDIDA
	n.partida.pos = Vector2(s.x * 16.0, (s.y + 1) * 16.0)
	for i in 180:
		_pasos(1)
		if n.partida.fin:
			break
	assert_true(n.partida.fin)


func _pasa_las_frases() -> void:
	for i in 8:
		if n._cierre == C_FRASES:
			_b()


func test_todos_los_dibujos_tienen_sus_ficheros() -> void:
	var s: Sprites = n.sprites
	assert_eq(s.errores, [] as Array[String])
	for nino in ["sobrinoa", "sobrinob"]:
		for par in [["quieto", 2], ["andar", 4], ["correr", 6], ["jugar", 2], ["hablar", 2]]:
			assert_eq(s.fotogramas(nino, par[0]), par[1], "%s/%s" % [nino, par[0]])
	for heroe in ["rebe", "josem"]:
		assert_eq(s.fotogramas(heroe, "sentado"), 2, heroe)
	for par in [["abierta", 1], ["cerrar", 3], ["cerrada", 1]]:
		assert_eq(s.fotogramas("puerta_sala", par[0]), par[1], par[0])
	for par in [["cerrada", 1], ["abrir", 3], ["abierta", 1]]:
		assert_eq(s.fotogramas("puerta_salida", par[0]), par[1], par[0])
	assert_eq(s.fotogramas("mazmorra", "interior"), 1)
	assert_eq(s.fotogramas("mazmorra", "cojin"), 3)
	assert_eq(s.fotogramas("mazmorra", "merienda"), 3)
	assert_eq(s.fotogramas("consola", "jugar"), 2)


func test_la_reja_esta_abierta_baja_de_golpe_y_se_queda_cerrada() -> void:
	n._seguir_puertas()
	assert_eq(n.dibujo_de_puerta_sala(), ["puerta_sala", "abierta", 0])
	n.partida.sala_cerrada = true
	n._seguir_puertas()
	assert_eq(n.dibujo_de_puerta_sala(), ["puerta_sala", "cerrar", 0])
	for i in 8:
		n._seguir_puertas()
	assert_eq(n.dibujo_de_puerta_sala(), ["puerta_sala", "cerrar", 2])
	for i in 8:
		n._seguir_puertas()
	assert_eq(n.dibujo_de_puerta_sala(), ["puerta_sala", "cerrada", 0])
	n.partida.sala_cerrada = false
	n._seguir_puertas()
	assert_eq(n.dibujo_de_puerta_sala(), ["puerta_sala", "abierta", 0], "al volver al banco")


func test_la_salida_esta_cerrada_sube_y_se_queda_abierta() -> void:
	n._seguir_puertas()
	assert_eq(n.dibujo_de_puerta_salida(), ["puerta_salida", "cerrada", 0])
	n.partida.salida_abierta = true
	n._seguir_puertas()
	assert_eq(n.dibujo_de_puerta_salida(), ["puerta_salida", "abrir", 0])
	for i in 13:
		n._seguir_puertas()
	assert_eq(n.dibujo_de_puerta_salida(), ["puerta_salida", "abrir", 2])
	for i in 12:
		n._seguir_puertas()
	assert_eq(n.dibujo_de_puerta_salida(), ["puerta_salida", "abierta", 0])


func test_cada_puerta_va_en_su_columna_1_px_hundida() -> void:
	assert_eq(n.esquina_de_puerta(n.partida.mapa.puerta_sala), Vector2(80 * 16, 13 * 16 + 1))
	assert_eq(n.esquina_de_puerta(n.partida.mapa.puerta_salida), Vector2(99 * 16, 13 * 16 + 1))


func test_el_fondo_de_interior_empieza_en_la_reja() -> void:
	assert_false(n.rect_de_interior(Vector2(0, 64)).has_area(), "en el camino, fuera")
	assert_eq(n.rect_de_interior(Vector2(80 * 16 - 100, 64)), Rect2(100, 0, 220, 240))
	assert_eq(n.rect_de_interior(Vector2(1600, 64)), Rect2(0, 0, 320, 240))
	n = _escena("nivel2")
	assert_false(n.rect_de_interior(Vector2(1600, 64)).has_area(), "el nivel 2 no tiene casa")


func test_en_la_mazmorra_salen_las_cosas_que_se_cogieron_y_no_otras() -> void:
	var g := Guardado.new()
	g.apuntar(1, [false, true, false] as Array[bool])
	g.apuntar(2, [true, false, true] as Array[bool])
	n.ensenar_mazmorra(g)
	assert_eq(n.nombres_de_la_mazmorra(), ["baloncesto", "zapatilla", "botella"] as Array[String])


func test_los_cojines_y_la_merienda_solo_donde_estan_los_sobrinos() -> void:
	assert_eq(n.atrezo_de_la_mazmorra().size(), 6)
	n = _escena("nivel2")
	assert_eq(n.atrezo_de_la_mazmorra().size(), 0)


func test_los_sobrinos_juegan_hasta_que_llegan_y_entonces_hablan() -> void:
	for i in 2:
		assert_eq(n.dibujo_de_sobrino(i).slice(0, 2), [["sobrinoa", "sobrinob"][i], "jugar"])
	_llega()
	for i in 2:
		assert_eq(n.dibujo_de_sobrino(i)[1], "hablar")


func test_dicen_sus_dos_frases() -> void:
	assert_eq(n.textos.frases(0), PackedStringArray(["¿Ya? ¡Una partida más!", "¿Jugáis con nosotros?"]))


func test_despues_de_hablar_se_sientan_los_cuatro() -> void:
	_llega()
	_pasa_las_frases()
	assert_eq(n._cierre, C_SENTADOS)
	var heroes: Array = n.heroes_sentados()
	assert_eq(heroes.map(func(h: Array) -> String: return h[0]), ["rebe", "josem"])
	var sobrino_a: Rect2 = n.cajas_de_sobrinos()[0]
	for h in heroes:
		assert_lt(h[1].x, sobrino_a.get_center().x, "los héroes, a la izquierda")
		assert_eq(h[1].y, sobrino_a.end.y, "en el mismo suelo")
	for i in 2:
		assert_eq(n.dibujo_de_sobrino(i)[1], "jugar", "siguen jugando")


func test_luego_la_consola_en_primer_plano_y_luego_fin() -> void:
	_llega()
	_pasa_las_frases()
	_pasos(roundi(n.sentados_s * 60) + 2)
	assert_eq(n._cierre, C_CONSOLA)
	assert_false(n.get_node("Marcador").visible)
	assert_false(n.get_node("Aviso").visible, "FIN todavía no")
	_pasos(roundi(n.consola_s * 60) + 2)
	assert_eq(n._cierre, C_PANTALLA)
	assert_true(n.get_node("Aviso").visible)


func test_b_adelanta_pero_no_nada_mas_llegar() -> void:
	_llega()
	_pasa_las_frases()
	_b()
	assert_eq(n._cierre, C_SENTADOS, "un B de más al pasar la frase no se salta la escena")
	_pasos(roundi(n.minimo_escena_s * 60))
	_b()
	assert_eq(n._cierre, C_CONSOLA)


func test_con_brote_no_hay_ni_sentados_ni_consola() -> void:
	n = _escena("nivel1")
	var m: Mapa = n.partida.mapa
	n.partida.pos = Vector2((m.brote.x + 0.5) * 16, (m.brote.y + 1) * 16)
	_pasos(180)
	for i in n.textos.frases(0).size() * 2:
		if n._cierre == C_FRASES:
			_b()
	assert_eq(n._cierre, C_PANTALLA)


func test_el_atajo_del_final_deja_en_la_mazmorra_con_las_seis_cosas() -> void:
	n.ir_al_final()
	assert_eq(n.nombres_de_la_mazmorra().size(), 6)
	_pasos(30)
	assert_false(n.partida.fin, "todavía hay que andar hasta ellos")
	assert_false(n._charla, "la cebolla no se presenta")
	assert_eq(n.musica_que_toca(), "res://musica/apple-cider.wav")
	Input.action_press("derecha")
	for i in 600:
		_pasos(1)
		if n.partida.fin:
			break
	Input.action_release("derecha")
	assert_true(n.partida.fin)
