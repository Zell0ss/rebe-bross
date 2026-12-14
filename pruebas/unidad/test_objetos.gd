extends GutTest
## Lo de H2 con su dibujo: cuál le toca a cada cosa del nivel y en qué momento.

var n: Node2D


func before_each() -> void:
	n = load("res://escenas/nivel1.tscn").instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)


func after_each() -> void:
	Input.action_release("saltar")


func _pasos(veces: int) -> void:
	for i in veces:
		n._physics_process(1.0 / 60)


func test_cada_pieza_tiene_un_dibujo_de_su_tamano_exacto() -> void:
	var vistos := {}
	for z in n.partida.piezas:
		var dibujo: Array = n.dibujo_de_pieza(z)
		var textura: Texture2D = n.sprites.textura(dibujo[0], dibujo[1])
		assert_not_null(textura, str(dibujo))
		if textura:
			assert_eq(textura.get_size(), z.caja.size, str(dibujo))
		vistos["%s %s" % dibujo] = true
	assert_eq(vistos.size(), 4, "tarta y galleta, grandes y pequeñas: %s" % str(vistos.keys()))


func test_cada_cosa_perdida_es_la_suya_de_izquierda_a_derecha() -> void:
	assert_eq(n.partida.mapa.cosas.size(), n.COSAS.size())
	assert_eq(n.COSAS, ["futbol", "baloncesto", "consola"])
	for nombre in n.COSAS:
		assert_true(n.sprites.tiene("cosa", nombre), nombre)


func test_brote_habla_solo_en_las_frases_y_mira_al_heroe() -> void:
	assert_eq(n.dibujo_de_brote(), ["brote", "quieto"])
	assert_eq(n.direccion_de_brote(), -1, "el héroe viene por la izquierda")
	n.partida.fin = true
	n._empezar_cierre()
	assert_eq(n.dibujo_de_brote(), ["brote", "hablar"])
	assert_eq(n.sprites.fotogramas("brote", "hablar"), 4)


func test_cada_numero_de_cartel_tiene_su_dibujo() -> void:
	assert_eq(n.CARTELES, ["salto", "cambio", "doble", "carga"])
	for numero in n.partida.mapa.carteles.values():
		assert_true(n.sprites.tiene("cartel", n.CARTELES[numero]), str(numero))


func test_un_croissant_vencido_se_ve_aplastado_un_cuarto_de_segundo() -> void:
	_pasos(1)
	assert_eq(n.efectos.size(), 0)
	var c: Croissant = n.partida.croissants[0]
	c.vivo = false
	n._lanzar_efectos()
	n._lanzar_efectos()
	assert_eq(n.efectos.size(), 1, "una sola vez")
	assert_eq(n.efectos[0].animacion, "pisado")
	assert_eq(n.efectos[0].pies, c.pos)
	assert_eq(n.efectos[0].direccion, c.direccion)
	for i in 14:
		n._mover_efectos()
	assert_eq(n.efectos.size(), 1)
	n._mover_efectos()
	assert_eq(n.efectos.size(), 0, "2 fotogramas a 8 por segundo")


func test_al_volver_a_empezar_no_salen_aplastados() -> void:
	n.partida.croissants[0].vivo = false
	n._lanzar_efectos()
	n.partida.reiniciar()
	n._empezar_de_nuevo()
	n._lanzar_efectos()
	assert_eq(n.efectos.size(), 0)


func test_el_banco_cambia_al_apuntarse() -> void:
	var celda: Vector2i = n.partida.mapa.bancos[0]
	assert_eq(n.dibujo_de_banco(celda), ["banco", "libre"])
	n.partida.banco = celda
	assert_eq(n.dibujo_de_banco(celda), ["banco", "apuntado"])


func test_el_marcador_ensena_los_corazones_perdidos_y_las_cosas() -> void:
	n.partida.corazones = 1
	n.partida.cogidas[1] = true
	var franja: Array = n.piezas_del_marcador()
	assert_eq(franja.map(func(p): return p[1]),
		["corazon", "corazon_vacio", "corazon_vacio", "cosa_vacia", "baloncesto", "cosa_vacia"])
	assert_eq(franja.map(func(p): return p[2]),
		[Vector2(4, 2), Vector2(18, 2), Vector2(32, 2), Vector2(266, 2), Vector2(282, 0), Vector2(302, 2)])
