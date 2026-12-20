extends GutTest
## D31: el suelo se dibuja por trozos que Godot guarda; solo se redibujan los que cambian. Y el juego se limita a 60 fps.


func _nivel(nombre := "nivel1") -> Node2D:
	var n: Node2D = (load("res://escenas/%s.tscn" % nombre) as PackedScene).instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)
	n.automatico = false
	return n


func _fotogramas(k: int) -> void:
	for i in k:
		await get_tree().process_frame


func _dibujos(n: Node2D) -> Array[int]:
	var r: Array[int] = []
	for t in n.trozos.lista:
		r.append(t.dibujos)
	return r


func _asentar(n: Node2D, x: float) -> void:
	n.partida.pos = Vector2(x, 200.0)
	n._vista = n.camara()
	await _fotogramas(30)               # el de delante y los de alrededor, de uno en uno


func test_el_juego_se_limita_a_60_fps() -> void:
	assert_eq(Engine.max_fps, 60)


func test_con_la_camara_moviendose_y_sin_roturas_el_suelo_no_se_redibuja() -> void:
	var n := _nivel()
	await _asentar(n, 800.0)
	var antes := _dibujos(n)
	for i in 20:
		n._vista += Vector2(2, 0)
		await _fotogramas(1)
	var despues := _dibujos(n)
	for i in antes.size():
		if antes[i] > 0:                  # los que ya estaban dibujados no se tocan; solo se estrenan los que llegan
			assert_eq(despues[i], antes[i], "trozo %d" % i)
		else:
			assert_lte(despues[i], 1, "trozo %d" % i)


func test_un_bizcocho_roto_redibuja_solo_su_trozo() -> void:
	var n := _nivel()
	var m: Mapa = n.partida.mapa
	var celda := Vector2i(-1, -1)
	for x in range(40, m.ancho):          # uno con sus vecinas dentro del mismo trozo
		var columna: int = (x + 1) % n.trozos.celdas_por_trozo
		if columna < 2 or columna > n.trozos.celdas_por_trozo - 3:
			continue
		for y in m.alto:
			if m.celda(x, y) == Mapa.BIZCOCHO:
				celda = Vector2i(x, y)
				break
		if celda.x >= 0:
			break
	assert_gt(celda.x, 0, "hay un bizcocho en medio de un trozo")
	await _asentar(n, celda.x * 16.0)
	var antes := _dibujos(n)
	var suyo: int = n.trozos.trozo_de(celda.x)
	n.partida._rotos[celda] = true
	n.partida.rotos_ahora.append(celda)
	await _fotogramas(1)
	n.partida.rotos_ahora.clear()
	await _fotogramas(3)
	var despues := _dibujos(n)
	for i in despues.size():
		assert_eq(despues[i] - antes[i], 1 if i == suyo else 0, "trozo %d" % i)


func test_un_bizcocho_en_el_borde_redibuja_tambien_al_vecino() -> void:
	var n := _nivel()
	var m: Mapa = n.partida.mapa
	var celda := Vector2i(-1, -1)
	for x in range(40, m.ancho):
		if (x + 1) % n.trozos.celdas_por_trozo != 0:
			continue
		for y in m.alto:
			if m.celda(x, y) == Mapa.BIZCOCHO:
				celda = Vector2i(x, y)
				break
		if celda.x >= 0:
			break
	assert_gt(celda.x, 0, "hay un bizcocho en la primera columna de un trozo")
	await _asentar(n, celda.x * 16.0)
	var antes := _dibujos(n)
	n.partida._rotos[celda] = true
	n.partida.rotos_ahora.append(celda)
	await _fotogramas(1)
	n.partida.rotos_ahora.clear()
	await _fotogramas(3)
	var despues := _dibujos(n)
	var cambiados := 0
	for i in despues.size():
		cambiados += int(despues[i] != antes[i])
	assert_eq(cambiados, 2)
	assert_eq(despues[n.trozos.trozo_de(celda.x)] - antes[n.trozos.trozo_de(celda.x)], 1)
	assert_eq(despues[n.trozos.trozo_de(celda.x - 1)] - antes[n.trozos.trozo_de(celda.x - 1)], 1)


func test_cerrar_la_sala_redibuja_el_trozo_de_su_puerta() -> void:
	var n := _nivel("sala_cebolla")
	var puerta: Vector2i = n.partida.mapa.puerta_sala[0]
	await _asentar(n, puerta.x * 16.0)
	var antes := _dibujos(n)
	n.partida.sala_cerrada = true
	await _fotogramas(3)
	var despues := _dibujos(n)
	var suyo: int = n.trozos.trozo_de(puerta.x)
	assert_gt(despues[suyo], antes[suyo])


func test_el_caramelo_solo_mira_las_columnas_de_la_vista() -> void:
	var n := _nivel()
	var vista := Rect2i(100, 0, 21, 16)
	var a: Array[Vector2i] = n.caramelos_en(vista)
	var b: Array[Vector2i] = []
	for y in range(vista.position.y, vista.end.y + 1):
		for x in range(vista.position.x, vista.end.x):
			if not Terreno.caramelo(n._celda_dibujo, x, y, 0, n.sprites).is_empty():
				b.append(Vector2i(x, y))
	a.sort()
	b.sort()
	assert_eq(a, b)
	assert_gt(n.caramelos_en(Rect2i(-1, 0, 500, 16)).size(), 0)


## H7: al morir sin corazones las reglas reconstruyen el muro roto; el nivel tiene que volver a dibujarlo.
func test_el_muro_roto_se_vuelve_a_dibujar_al_volver_a_empezar() -> void:
	var filas: Array[String] = []
	for y in 11:
		filas.append("........................")
	filas.append("..R...C...%.............")
	filas.append("###############~~~######")
	for y in 2:
		filas.append("########################")
	var ruta := "user://h7_muro.txt"
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	f.store_string("nombre: h7\nmapa:\n" + "\n".join(filas) + "\n")
	f.close()
	var n := _nivel()
	n.cargar(ruta, load(n.RUTA_PARAMETROS) as Parametros)
	DirAccess.remove_absolute(ruta)
	assert_eq(n.errores, PackedStringArray())
	var celda := Vector2i(10, 11)
	await _asentar(n, celda.x * 16.0)
	n.partida._rotos[celda] = true
	n.partida.rotos_ahora.append(celda)
	await _fotogramas(1)
	n.partida.rotos_ahora.clear()
	await _fotogramas(10)
	var suyo: int = n.trozos.trozo_de(celda.x)
	assert_false(n.trozos.lista[suyo].sucio, "roto y ya dibujado")
	var antes := _dibujos(n)
	n.partida.corazones = 1
	n.partida.invulnerable = 0
	n.partida.croissants[0].pos = n.partida.pos
	n._physics_process(1.0 / 60.0)
	assert_true(&"reinicio" in n.partida.eventos, "ha vuelto a empezar")
	assert_eq(n.partida.celda(celda.x, celda.y), Mapa.BIZCOCHO)
	await _fotogramas(10)
	assert_gt(_dibujos(n)[suyo], antes[suyo], "el muro se vuelve a dibujar")
