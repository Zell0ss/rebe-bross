extends GutTest
## Fase 4, tarea 12, lote 2: donut, hojaldre, paraguas y las cosas del nivel 2 con sus dibujos.

var n: Node2D


func before_each() -> void:
	n = (load("res://escenas/nivel2.tscn") as PackedScene).instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)
	n.automatico = false


func _donut(inofensivo: int, origen: Vector2, destino: Vector2, hacia_destino := true) -> Donut:
	var d := Donut.new()
	d.centro = origen
	d.origen = origen
	d.destino = destino
	d.hacia_destino = hacia_destino
	d.inofensivo = inofensivo
	d.duracion_inofensivo = 30
	return d


func test_todos_los_dibujos_tienen_sus_ficheros() -> void:
	var s: Sprites = n.sprites
	assert_eq(s.errores, [] as Array[String])
	assert_eq(s.fotogramas("donut", "volar"), 4)
	assert_eq(s.fotogramas("donut", "pisado"), 1)
	assert_eq(s.fotogramas("hojaldre", "quieto"), 1)
	assert_eq(s.fotogramas("hojaldre", "cruje"), 3)
	assert_eq(s.fotogramas("hojaldre", "cae"), 4)
	assert_eq(s.fotogramas("hojaldre", "vuelve"), 2)
	assert_eq(s.fotogramas("paraguas", "suelo"), 2)
	assert_eq(s.fotogramas("paraguas", "espalda"), 1)
	assert_eq(s.fotogramas("paraguas", "roto"), 4)
	assert_eq(s.fotogramas("paraguas", "marcador"), 1)


func test_el_donut_vuela_y_pisado_se_aplasta() -> void:
	assert_eq(n.dibujo_de_donut(_donut(0, Vector2.ZERO, Vector2.ZERO))[1], "volar")
	assert_eq(n.dibujo_de_donut(_donut(10, Vector2.ZERO, Vector2.ZERO))[1], "pisado")


func test_el_donut_va_centrado_en_su_caja() -> void:
	var d := _donut(0, Vector2(100, 60), Vector2(100, 60))
	assert_eq(n.rect_de_donut(d), Rect2(88, 48, 24, 24))


func test_el_donut_mira_hacia_donde_va() -> void:
	var a := Vector2(100, 60)
	var b := Vector2(160, 60)
	assert_gt(n.rect_de_donut(_donut(0, a, b)).size.x, 0.0)
	assert_lt(n.rect_de_donut(_donut(0, a, b, false)).size.x, 0.0)
	assert_gt(n.rect_de_donut(_donut(0, a, Vector2(100, 120))).size.x, 0.0, "en vertical, a la derecha")


func test_el_hojaldre_quieto_cruje_y_acaba_en_la_ultima_grieta() -> void:
	var h: Vector2i = n.partida.mapa.hojaldres[0]
	assert_eq(n.dibujo_de_hojaldre(h), ["hojaldre", "quieto", 0])
	n.partida._h_cuenta[h] = 999
	n._seguir_hojaldres()
	assert_eq(n.dibujo_de_hojaldre(h), ["hojaldre", "cruje", 0])
	for i in 100:
		n._seguir_hojaldres()
	assert_eq(n.dibujo_de_hojaldre(h), ["hojaldre", "cruje", 2], "no vuelve a empezar")


func test_al_caer_se_rompe_en_laminas_en_su_sitio() -> void:
	var h: Vector2i = n.partida.mapa.hojaldres[0]
	n._seguir_hojaldres()
	n.partida._h_ausente[h] = 120
	n._seguir_hojaldres()
	assert_eq(n.dibujo_de_hojaldre(h), [], "ya no está")
	var caen: Array = n.efectos.filter(func(e: Dictionary) -> bool: return e.animacion == "cae")
	assert_eq(caen.size(), 1)
	assert_eq(caen[0].pos, Vector2(h * 16))


func test_al_volver_se_hincha_y_luego_queda_quieto() -> void:
	var h: Vector2i = n.partida.mapa.hojaldres[0]
	n._seguir_hojaldres()
	n.partida._h_ausente[h] = 120
	n._seguir_hojaldres()
	n.partida._h_ausente.erase(h)
	n._seguir_hojaldres()
	assert_eq(n.dibujo_de_hojaldre(h), ["hojaldre", "vuelve", 0])
	for i in 6:
		n._seguir_hojaldres()
	assert_eq(n.dibujo_de_hojaldre(h), ["hojaldre", "vuelve", 1])
	for i in 6:
		n._seguir_hojaldres()
	assert_eq(n.dibujo_de_hojaldre(h), ["hojaldre", "quieto", 0])


func test_el_paraguas_va_a_la_espalda_mire_a_donde_mire() -> void:
	var medida: Vector2 = n.sprites.textura("rebe", "quieto", 0).get_size()
	n.partida.pos = Vector2(200, 160)
	n.partida.mirando = 1
	var arriba: float = 161 - medida.y + 2
	assert_eq(n.rect_de_espalda().position, Vector2(186, arriba))
	n.partida.mirando = -1
	assert_eq(n.rect_de_espalda().position, Vector2(198, arriba))
	assert_lt(n.rect_de_espalda().size.x, 0.0, "se voltea con el héroe")


func test_al_romperse_sale_volando_hacia_arriba_y_atras() -> void:
	n.partida.mirando = 1
	n.partida.eventos = [&"paraguas_roto"] as Array[StringName]
	n._lanzar_efectos()
	var roto: Array = n.efectos.filter(func(e: Dictionary) -> bool: return e.animacion == "roto")
	assert_eq(roto.size(), 1)
	assert_lt(roto[0].vuelo.x, 0.0)
	assert_lt(roto[0].vuelo.y, 0.0)
	assert_gt(n._duracion(roto[0]), 40, "dura hasta salirse, no una vuelta")


func test_el_paraguas_del_marcador_tiene_su_icono() -> void:
	n.partida.paraguas = true
	var piezas: Array = n.piezas_del_marcador().filter(func(p: Array) -> bool: return p[0] == "paraguas")
	assert_eq(piezas.size(), 1)
	assert_true(n.sprites.tiene(piezas[0][0], piezas[0][1]))


func test_las_cosas_del_nivel_2_son_las_suyas_tambien_en_el_marcador() -> void:
	assert_eq(n.nombres_cosas, ["zapatilla", "medalla", "botella"] as Array[String])
	for i in 3:
		n.partida.cogidas[i] = true
	var piezas: Array = n.piezas_del_marcador().filter(func(p: Array) -> bool: return p[0] == "cosa")
	assert_eq(piezas.map(func(p: Array) -> String: return p[1]), ["zapatilla", "medalla", "botella"])
	for p in piezas:
		assert_true(n.sprites.tiene("cosa", p[1]), p[1])
