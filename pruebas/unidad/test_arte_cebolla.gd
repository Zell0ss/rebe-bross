extends GutTest
## Fase 4, tarea 12, lote 1: la cebolla con sus dibujos.

var n: Node2D
var c: Cebolla
const E := Cebolla.Estado


func before_each() -> void:
	n = (load("res://escenas/sala_cebolla.tscn") as PackedScene).instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)
	n.automatico = false
	c = n.partida.cebolla


func _con(estado: int, capa := 0, ataque := &"") -> Array:
	c.estado = estado
	c.capa = capa
	c.ataque = ataque
	c.pasos = 0
	return n.dibujo_de_cebolla()


func test_todas_sus_animaciones_tienen_sus_ficheros() -> void:
	var s: Sprites = n.sprites
	assert_eq(s.errores, [] as Array[String])
	for capa in [1, 2, 3]:
		var nombre := "cebolla%d" % capa
		for animacion in ["quieto", "bostezo", "herida", "aviso_onda", "ataque_onda"]:
			assert_true(s.tiene(nombre, animacion), "%s/%s" % [nombre, animacion])
		for ataque in (["rama"] if capa > 1 else []) + (["aros"] if capa > 2 else []):
			assert_true(s.tiene(nombre, "aviso_" + ataque), nombre + " aviso " + ataque)
			assert_true(s.tiene(nombre, "ataque_" + ataque), nombre + " ataque " + ataque)
	assert_true(s.tiene("cebolla1", "hablar"), "se presenta con todas sus capas: solo habla la 1")
	assert_true(s.tiene("cebolla_rinde", "hablar"))
	assert_true(s.tiene("cebolla_dormida", "dormir"))
	assert_eq(s.fotogramas("onda", "solo"), 2)
	assert_eq(s.fotogramas("rama", "solo"), 2)
	assert_eq(s.fotogramas("aro", "solo"), 4)
	for piel in ["capa", "capa2", "capa3"]:
		assert_true(s.tiene(piel, "solo"), piel)


func test_cada_fase_de_los_numeros_tiene_dibujo_para_sus_ataques() -> void:
	var p := load("res://mundo/cebolla.tres") as ParametrosCebolla
	for capa in p.fases.size():
		for ataque in p.fases[capa]:
			for momento in [[E.AVISO, "aviso_"], [E.ATAQUE, "ataque_"]]:
				var d := _con(momento[0], capa, StringName(ataque))
				assert_eq(d.slice(0, 2), ["cebolla%d" % (capa + 1), momento[1] + ataque])
				assert_not_null(n.sprites.textura(d[0], d[1], d[2]), str(d))


func test_cambia_de_dibujo_con_la_capa() -> void:
	assert_eq(_con(E.ESPERA, 0)[0], "cebolla1")
	assert_eq(_con(E.ESPERA, 1)[0], "cebolla2")
	assert_eq(_con(E.ESPERA, 2)[0], "cebolla3")


func test_cambia_de_dibujo_con_el_estado() -> void:
	assert_eq(_con(E.ESPERA)[1], "quieto")
	assert_eq(_con(E.BOSTEZO)[1], "bostezo")
	assert_eq(_con(E.HERIDA, 1).slice(0, 2), ["cebolla2", "herida"])
	assert_eq(_con(E.HERIDA, 3).slice(0, 2), ["cebolla3", "herida"], "sin la última piel no hay una cuarta")


func test_habla_mientras_salen_sus_frases() -> void:
	n._charla = true
	n._frases = PackedStringArray(["¡De aquí no pasa nadie!"])
	n._frase = 0
	n._a_la_vista = 3
	assert_eq(_con(E.PRESENTA)[1], "hablar")
	n._a_la_vista = n._frases[0].length()
	assert_eq(_con(E.PRESENTA)[1], "quieto")


func test_el_bostezo_cierra_la_boca_en_el_segundo_fotograma() -> void:
	assert_eq(_con(E.BOSTEZO)[2], 0)
	c.pasos = 100000
	assert_eq(n.dibujo_de_cebolla()[2], 1)


func test_la_rendida_usa_hablar_tambien_en_reposo() -> void:
	assert_eq(_con(E.RINDE, 3).slice(0, 2), ["cebolla_rinde", "hablar"])
	n._charla = false
	assert_eq(_con(E.RENDIDA, 3), ["cebolla_rinde", "hablar", 0])


func test_se_duerme_cuando_el_heroe_ha_salido_de_la_sala() -> void:
	n.partida.salida_abierta = true
	n.partida.pos.x = c.sala.end.x + 32
	assert_eq(_con(E.RENDIDA, 3).slice(0, 2), ["cebolla_dormida", "dormir"])


func test_sus_pies_caen_en_la_fila_70_del_lienzo() -> void:
	assert_eq(n.esquina_de_cebolla(), c.pies.round() - Vector2(32, 70))


func test_no_se_voltea_este_donde_este_el_heroe() -> void:
	_con(E.ESPERA)
	n.partida.pos.x = c.pies.x - 100
	var antes: Array = [n.dibujo_de_cebolla(), n.esquina_de_cebolla()]
	assert_false(n.cebolla_volteada())
	n.partida.pos.x = c.pies.x + 30
	n.partida.mirando = -1
	assert_eq([n.dibujo_de_cebolla(), n.esquina_de_cebolla()], antes)
	assert_false(n.cebolla_volteada())


func test_cada_peligro_sale_con_su_dibujo_apoyado_en_su_caja() -> void:
	var casos := {&"onda": ["onda", Vector2(32, 16)], &"rama": ["rama", Vector2(16, 56)], &"aros": ["aro", Vector2(16, 16)]}
	for ataque in casos:
		c.lanzar(ataque)
		for i in 20:
			c.pasos += 1
			c._mover_peligros()
		var dibujos: Array = n.dibujos_de_peligros()
		assert_eq(dibujos.size(), c.peligros.size(), str(ataque))
		assert_gt(dibujos.size(), 0, str(ataque))
		var d: Dictionary = dibujos[0]
		assert_eq(d.sprite, casos[ataque][0])
		assert_eq(d.esquina.y + casos[ataque][1].y, c.peligros[0].end.y, "apoyado: " + str(ataque))


func test_al_arrancarle_una_capa_sale_volando_la_piel_de_su_color() -> void:
	for caso in [[1, "capa"], [2, "capa2"], [3, "capa3"]]:
		n.efectos.clear()
		c.capa = caso[0]
		n.partida.eventos.assign([&"capa"])
		n._lanzar_efectos()
		var pieles: Array = n.efectos.filter(func(e: Dictionary) -> bool: return str(e.sprite).begins_with("capa"))
		assert_eq(pieles.size(), 1)
		assert_eq(pieles[0].sprite, caso[1])


func test_se_dibuja_sin_errores_en_todos_los_estados() -> void:
	for estado in E.values():
		_con(estado, 2, &"aros")
		n.notification(CanvasItem.NOTIFICATION_DRAW)
	pass_test("sin errores")
