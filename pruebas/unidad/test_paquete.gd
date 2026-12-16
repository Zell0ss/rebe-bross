extends GutTest
## Revisión de H4: el filtro de exportación no puede dejar fuera ningún dibujo que use el juego.


func _excluido(ruta: String) -> bool:
	var preset := ConfigFile.new()
	assert_eq(preset.load("res://export_presets.cfg"), OK)
	for patron: String in str(preset.get_value("preset.0", "exclude_filter")).split(",", false):
		if ruta.match(patron.strip_edges()):
			return true
	return false


func test_ningun_dibujo_de_animaciones_cfg_queda_fuera() -> void:
	var c := ConfigFile.new()
	assert_eq(c.load("res://mundo/animaciones.cfg"), OK)
	var mirados := 0
	for sprite in c.get_sections():
		var carpeta := "sprites/" + str(c.get_value(sprite, "carpeta"))
		for animacion in c.get_section_keys(sprite):
			if animacion == "carpeta":
				continue
			var base: String = sprite if animacion == Sprites.SOLO else "%s_%s" % [sprite, animacion]
			var total := int(c.get_value(sprite, animacion)[0])
			for n in total:
				var ruta := carpeta.path_join("%s_%d.png" % [base, n + 1])
				if total == 1 and not ResourceLoader.exists("res://" + ruta):
					ruta = carpeta.path_join(base + ".png")
				mirados += 1
				assert_false(_excluido(ruta), ruta)
	assert_gt(mirados, 150)


func test_las_hojas_de_revision_siguen_fuera() -> void:
	for ruta in ["sprites/terreno/hojaldre/hoja_hojaldre.png", "sprites/terreno/hojaldre/hoja.py", "sprites/personajes/hoja_sentados.png", "sprites/objetos/cosa/hoja_n2.py"]:
		assert_true(_excluido(ruta), ruta)
