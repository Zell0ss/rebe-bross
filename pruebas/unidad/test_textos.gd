extends GutTest
## NORMATIVA (fase 2). Lo que dice Brote.


func test_los_del_nivel_1() -> void:
	var t := Textos.desde_archivo("res://niveles/N1-textos.txt")
	assert_eq(t.errores.size(), 0, str(t.errores))
	assert_eq(t.frases(0).size(), 7)
	assert_eq(t.frases(0)[0], "¡Rebeca! ¡Josem! ¿Ya aquí?")
	assert_eq(t.frases(0)[6], "Por cierto, perdieron cosas.")
	assert_eq(t.frases(1)[6], t.frases(2)[6])
	assert_eq(t.frases(3)[6], "¡Y lleváis todas sus cosas!")
	# Finales de Reyes, aprobados por Josem el 2026-12-16 (f978d4e). En fase3-graficos siguen los del 25.
	assert_eq(t.finales, PackedStringArray(["¡Bien hecho!", "Sigue: La puerta de la cebolla"]))
	assert_eq(Textos.desde_archivo("res://niveles/N2-textos.txt").finales[0], "¡Bien hecho!")


func test_errores_con_su_linea() -> void:
	assert_string_contains(str(Textos.desde_texto("frase: hola\nfrasse: hola").errores), "linea 2")
	assert_string_contains(str(Textos.desde_texto("; nota\nfrase: " + "a".repeat(31)).errores), "linea 2")
	assert_eq(Textos.desde_texto("frase: " + "ñ".repeat(30)).errores.size(), 0)
	assert_gt(Textos.desde_archivo("res://niveles/no_existe.txt").errores.size(), 0)
