extends GutTest
## Fase 4, tarea 4: lo que dice la cebolla (Textos.de_la_cebolla).


func test_las_frases_de_la_cebolla() -> void:
	var t := Textos.desde_texto("cebolla_entra: Uno\ncebolla_entra: Dos\ncebolla_vuelve: Digo... ¡fuera!\ncebolla_rinde: Vale.\nfinal: FIN")
	assert_eq(t.errores.size(), 0, str(t.errores))
	assert_eq(t.de_la_cebolla("cebolla_entra"), PackedStringArray(["Uno", "Dos"]))
	assert_eq(t.de_la_cebolla("cebolla_vuelve"), PackedStringArray(["Digo... ¡fuera!"]))
	assert_eq(t.de_la_cebolla("cebolla_rinde"), PackedStringArray(["Vale."]))
	assert_eq(t.frases(0).size(), 0, "no se mezclan con las de Brote")
	assert_eq(t.finales, PackedStringArray(["FIN"]))
	assert_eq(Textos.desde_texto("final: FIN").de_la_cebolla("cebolla_entra").size(), 0)


func test_las_frases_de_la_cebolla_tambien_miden_30_letras_como_mucho() -> void:
	var t := Textos.desde_texto("cebolla_rinde: " + "a".repeat(31))
	assert_string_contains(str(t.errores), "31 letras")
	assert_eq(Textos.desde_texto("cebolla_rayo: a").errores.size(), 1)


func test_los_textos_de_la_sala_de_la_cebolla() -> void:
	var t := Textos.desde_archivo("res://niveles/cebolla-textos.txt")
	assert_eq(t.errores.size(), 0, str(t.errores))
	assert_eq(t.de_la_cebolla("cebolla_entra").size(), 3)
	assert_eq(t.de_la_cebolla("cebolla_vuelve"), PackedStringArray(["Digo... ¡fuera!"]), "al volver, solo esa")
	assert_eq(t.de_la_cebolla("cebolla_rinde").size(), 3)
	assert_eq(t.finales, PackedStringArray(["FIN", "...¡nos vemos en Arias Bros!"]))
