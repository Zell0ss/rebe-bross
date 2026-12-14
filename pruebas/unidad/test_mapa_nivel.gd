extends GutTest
## NORMATIVA (fase 2). Letras nuevas del mapa y el nivel 1.


func _mapa(fila12: String, fila11 := "", fila13 := "") -> Mapa:
	var filas := PackedStringArray()
	for y in 15:
		var base := ("#" if y >= 13 else ".").repeat(20)
		var cambio: String = {11: fila11, 12: fila12, 13: fila13}.get(y, "")
		filas.append(cambio + base.substr(cambio.length()))
	return Mapa.desde_texto("nombre: prueba\nmapa:\n" + "\n".join(filas))


func test_lee_las_letras_nuevas_y_las_quita_del_terreno() -> void:
	var m := _mapa("R.0.3.O.B.GG.TT...F", "..........GG.TT")
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.carteles, {Vector2i(2, 12): 0, Vector2i(4, 12): 3})
	assert_eq(m.cosas, [Vector2i(6, 12)] as Array[Vector2i])
	assert_eq(m.bancos, [Vector2i(8, 12)] as Array[Vector2i])
	assert_eq(m.galletas, [Rect2i(10, 11, 2, 2)] as Array[Rect2i])
	assert_eq(m.tartas, [Rect2i(13, 11, 2, 2)] as Array[Rect2i])
	assert_eq(m.brote, Vector2i(18, 12))
	for x in m.ancho:
		assert_eq(m.celda(x, 12), ".")


func test_sin_letras_nuevas_no_hay_nada() -> void:
	var m := _mapa("R")
	assert_eq(m.brote, Mapa.NINGUNA)
	assert_eq(m.carteles.size() + m.cosas.size() + m.bancos.size() + m.tartas.size() + m.galletas.size(), 0)


func test_las_cosas_van_de_izquierda_a_derecha() -> void:
	assert_eq(_mapa("R..O", "........O").cosas, [Vector2i(3, 12), Vector2i(8, 11)] as Array[Vector2i])
	assert_eq(_mapa("R.......O", "...O").cosas, [Vector2i(3, 11), Vector2i(8, 12)] as Array[Vector2i])


func test_errores_con_linea_y_columna() -> void:
	# la fila 12 es la linea 15 del texto
	assert_string_contains(str(_mapa("R..F.F").errores), "linea 15, columna 6")
	assert_string_contains(str(_mapa("R..GG", "...G").errores), "rectangulo")
	assert_string_contains(str(_mapa("R...", "....B").errores), "linea 14, columna 5")
	assert_string_contains(str(_mapa("R..GG", "", "####.####").errores), "columna 5")
	assert_string_contains(str(_mapa("R..4").errores), "simbolo desconocido")


func test_el_nivel_1_tiene_lo_que_dice_su_documento() -> void:
	var m := Mapa.desde_archivo("res://niveles/N1.txt")
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.nombre, "La merienda perdida")
	assert_eq(m.cosas.size(), 3)
	assert_eq(m.bancos.size(), 1)
	assert_eq(m.carteles.size(), 4)
	assert_eq(m.tartas.size(), 2)
	assert_eq(m.galletas.size(), 2)
	assert_ne(m.brote, Mapa.NINGUNA)


## Los botones de una partida entera, grabados por herramientas/recorrer.gd.
func test_el_nivel_1_se_puede_acabar_con_las_tres_cosas() -> void:
	var s := Partida.new(Mapa.desde_archivo("res://niveles/N1.txt"), load("res://mundo/parametros.tres") as Parametros)
	var reinicios := 0
	for linea in FileAccess.get_file_as_string("res://pruebas/recorridos/N1.txt").split("\n", false):
		var l := linea.get_slice(" ", 1) if " " in linea else ""
		for i in int(linea.get_slice(" ", 0)):
			s.paso(Entrada.de(int("d" in l) - int("i" in l), "s" in l, "c" in l, "r" in l))
			reinicios += s.eventos.count(&"reinicio")
	assert_true(s.fin, "llega a Brote")
	assert_eq(s.cogidas.count(true), 3)
	assert_eq(reinicios, 0)
