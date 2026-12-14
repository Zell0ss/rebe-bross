extends GutTest
## NORMATIVA (fase 1). Contrato del formato de mapa. No se cambia sin el claudquitecto.


func _texto(cambios := {}) -> String:
	var filas: Array[String] = []
	for y in 15:
		filas.append("....................")
	filas[12] = "..R......C..........."
	filas[12] = filas[12].substr(0, 20)
	filas[13] = "############~~######"
	filas[14] = "####################"
	for y in cambios:
		filas[y] = cambios[y]
	return "nombre: Prueba\n; comentario\nmapa:\n" + "\n".join(filas) + "\n"


func test_lee_un_mapa_correcto() -> void:
	var m := Mapa.desde_texto(_texto())
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.nombre, "Prueba")
	assert_eq(Vector2i(m.ancho, m.alto), Vector2i(20, 15))
	assert_eq(m.inicio, Vector2i(2, 12))
	assert_eq(m.croissants, [Vector2i(9, 12)] as Array[Vector2i])
	assert_eq(m.celda(12, 13), "~")
	assert_eq(m.celda(2, 12), ".", "R y C son posiciones, la celda queda vacia")


func test_finales_de_linea_de_windows() -> void:
	var m := Mapa.desde_texto(_texto().replace("\n", "\r\n"))
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.ancho, 20)


func test_fuera_del_mapa() -> void:
	var m := Mapa.desde_texto(_texto())
	assert_eq(m.celda(-1, 5), "#", "los lados son pared")
	assert_eq(m.celda(20, 5), "#")
	assert_eq(m.celda(5, -1), ".", "por arriba es aire")
	assert_eq(m.celda(5, 15), "~", "por abajo es caramelo: nadie cae para siempre")


func test_simbolo_desconocido_dice_donde() -> void:
	var m := Mapa.desde_texto(_texto({5: "...?................"}))
	assert_eq(m.errores.size(), 1)
	assert_string_contains(m.errores[0], "linea 9")
	assert_string_contains(m.errores[0], "columna 4")


func test_mapas_mal_hechos_dan_error() -> void:
	var casos := {
		"fila corta": _texto({5: "..."}),
		"sin R": _texto({12: "...................."}),
		"dos R": _texto({12: "..R..R.............."}),
		"R en el aire": _texto({5: "..R.................", 12: "...................."}),
		"C en el aire": _texto({5: "..C................."}),
		"C sobre bizcocho": _texto({13: "#########%##########"}),
		"sin mapa": "nombre: X\n",
		"cabecera rara": "color: rojo\n" + _texto(),
		"vacio": "",
		"pequeno": "nombre: X\nmapa:\nR.\n##\n",
	}
	for caso in casos:
		assert_gt(Mapa.desde_texto(casos[caso]).errores.size(), 0, caso)


func test_archivo_que_no_existe() -> void:
	assert_gt(Mapa.desde_archivo("res://niveles/no_existe.txt").errores.size(), 0)
