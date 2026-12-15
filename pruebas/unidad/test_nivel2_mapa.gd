extends GutTest
## Fase 4, tarea 5: las letras H D * ! del nivel 2 y las columnas de donuts.

const N2 := "res://niveles/N2.txt"


## Un pasillo de 20x15 con lo que se ponga en las filas 10 a 12 (la 13 y la 14 son suelo).
func _pasillo(fila10 := "", fila11 := "", fila12 := "") -> Mapa:
	var filas := PackedStringArray()
	for y in 15:
		filas.append("#".repeat(20) if y >= 13 else ".".repeat(20))
	for par in [[10, fila10], [11, fila11], [12, fila12]]:
		if par[1] != "":
			filas[par[0]] = (par[1] as String).rpad(20, ".")
	return Mapa.desde_texto("nombre: p\nmapa:\n" + "\n".join(filas))


func test_el_hojaldre_es_terreno_y_se_apunta() -> void:
	var m := _pasillo("", "", "R.HHH")
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.celda(2, 12), Mapa.HOJALDRE)
	assert_eq(m.celda(4, 12), Mapa.HOJALDRE)
	assert_eq(m.celda(5, 12), Mapa.AIRE)
	assert_eq(m.hojaldres.size(), 3)


func test_un_donut_sin_marca_esta_quieto() -> void:
	var m := _pasillo("", "", "R..D")
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.donuts, [Vector2i(3, 12)] as Array[Vector2i])
	assert_eq(m.destino_de(Vector2i(3, 12)), Mapa.NINGUNA)
	assert_eq(m.celda(3, 12), Mapa.AIRE, "la D no es terreno")


func test_la_marca_manda_al_donut_a_su_izquierda_y_da_la_velocidad() -> void:
	var m := _pasillo("", "", "R..D.....*")
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.destino_de(Vector2i(3, 12)), Vector2i(9, 12))
	assert_false(m.es_rapido(Vector2i(3, 12)))
	m = _pasillo("", "", "R..D.....!")
	assert_eq(m.destino_de(Vector2i(3, 12)), Vector2i(9, 12))
	assert_true(m.es_rapido(Vector2i(3, 12)))
	assert_eq(m.celda(9, 12), Mapa.AIRE, "ni * ni ! son terreno")


func test_una_marca_es_del_donut_mas_cercano_a_su_izquierda() -> void:
	var m := _pasillo("", "", "R.D..D....*..D")
	assert_eq(m.destino_de(Vector2i(2, 12)), Mapa.NINGUNA, "el de más atrás se queda quieto")
	assert_eq(m.destino_de(Vector2i(5, 12)), Vector2i(10, 12))
	assert_eq(m.destino_de(Vector2i(13, 12)), Mapa.NINGUNA, "uno a la derecha de la marca no cuenta")


func test_una_marca_en_columna_es_del_donut_de_debajo() -> void:
	var m := _pasillo("..*", "", "R.D")
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.destino_de(Vector2i(2, 12)), Vector2i(2, 10))


func test_la_marca_de_la_izquierda_gana_a_la_de_debajo() -> void:
	var m := _pasillo("..*", "", "R.D..*")
	# la * de la fila 10 no tiene donut a su izquierda: se queda con el de debajo; la de la fila 12 es de su izquierda
	assert_eq(m.destino_de(Vector2i(2, 12)), Vector2i(5, 12))
	assert_gt(m.errores.size(), 0, "y la de arriba se queda sin dueño: un donut con dos marcas")


func test_una_marca_sin_donut_es_un_error_con_su_linea_y_columna() -> void:
	var m := _pasillo("", "", "R.....*")
	assert_string_contains(str(m.errores), "linea 15, columna 7: un * o ! sin donut")
	m = _pasillo("", "", "R..!")
	assert_string_contains(str(m.errores), "linea 15, columna 4: un * o ! sin donut")
	m = _pasillo("", "", "R.*..D")
	assert_string_contains(str(m.errores), "linea 15, columna 3", "un donut a su derecha no vale")


func test_dos_marcas_para_el_mismo_donut_es_un_error() -> void:
	var m := _pasillo("", "", "R.D..*..!")
	assert_string_contains(str(m.errores), "linea 15, columna 9")
	assert_string_contains(str(m.errores), "dos marcas")


func test_las_d_seguidas_en_vertical_son_una_columna() -> void:
	var m := _pasillo("..D", "..D", "R.D")
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.columnas.size(), 1)
	assert_eq(m.columnas[0], [Vector2i(2, 12), Vector2i(2, 11), Vector2i(2, 10)] as Array[Vector2i], "de abajo arriba")
	assert_eq(m.columna_de(Vector2i(2, 11)), m.columnas[0])


func test_un_donut_suelto_es_una_columna_de_uno() -> void:
	var m := _pasillo("", "", "R.D.D")
	assert_eq(m.columnas.size(), 2)
	assert_eq(m.columna_de(Vector2i(4, 12)), [Vector2i(4, 12)] as Array[Vector2i])


func test_el_nivel_2_se_lee_entero() -> void:
	var m := Mapa.desde_archivo(N2)
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.nombre, "La puerta de la cebolla")
	assert_eq(Vector2i(m.ancho, m.alto), Vector2i(330, 24))
	assert_eq(m.hojaldres.size(), 31)
	assert_eq(m.donuts.size(), 12)
	assert_eq(m.cosas.size(), 3)
	assert_eq(m.croissants.size(), 2)
	assert_eq(m.bancos.size(), 1)
	assert_ne(m.paraguas, Mapa.NINGUNA)
	assert_ne(m.brote, Mapa.NINGUNA)


func test_las_rutas_del_nivel_2_son_las_que_dice_su_documento() -> void:
	var m := Mapa.desde_archivo(N2)
	var moviles := 0
	for d in m.donuts:
		if m.destino_de(d) != Mapa.NINGUNA:
			moviles += 1
	assert_eq(moviles, 8, "R11, el bajo de R14 y las dos columnas de tres; los otros cuatro, quietos")
	# R11: sube y baja en su columna
	assert_eq(m.destino_de(Vector2i(99, 17)), Vector2i(99, 11))
	assert_false(m.es_rapido(Vector2i(99, 17)))
	# R14, el bajo: lento, de la columna 220 a la 233
	assert_eq(m.destino_de(Vector2i(219, 15)), Vector2i(232, 15))
	assert_false(m.es_rapido(Vector2i(219, 15)))
	# R14, la columna: tres donuts, rápidos, y el bajo no les roba la marca
	for fila in [14, 15, 16]:
		assert_eq(m.destino_de(Vector2i(239, fila)), Vector2i(252, fila))
		assert_true(m.es_rapido(Vector2i(239, fila)))
	for fila in [14, 15, 16]:
		assert_eq(m.destino_de(Vector2i(284, fila)), Vector2i(295, fila))
		assert_true(m.es_rapido(Vector2i(284, fila)))
	# R12 y el ensayo de R15, quietos
	for celda in [Vector2i(117, 14), Vector2i(136, 14), Vector2i(140, 14), Vector2i(268, 14)]:
		assert_eq(m.destino_de(celda), Mapa.NINGUNA, str(celda))
	var columnas_de_tres := m.columnas.filter(func(c: Array) -> bool: return c.size() == 3)
	assert_eq(columnas_de_tres.size(), 2)
