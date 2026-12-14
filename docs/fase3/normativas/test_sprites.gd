extends GutTest
## NORMATIVA (fase 3). El contrato entre el arte y el juego: ficheros, tamanos y velocidades.

const RUTA := "res://mundo/animaciones.cfg"

var s: Sprites


func before_all() -> void:
	s = Sprites.desde_archivo(RUTA)


func test_no_falta_ningun_fichero_de_los_declarados() -> void:
	assert_eq(s.errores.size(), 0, str(s.errores))


func test_numero_de_fotogramas() -> void:
	assert_eq(s.fotogramas("rebe", "correr"), 6)
	assert_eq(s.fotogramas("suelo", "abajo"), 1, "sin el _1 tambien vale")
	assert_eq(s.fotogramas("rebe", "volar"), 0)


func test_lo_que_no_hay_se_sabe_y_no_rompe() -> void:
	assert_true(s.tiene("josem", "carga"))
	assert_false(s.tiene("rebe", "carga"))
	assert_false(s.tiene("dragon", "andar"))
	assert_null(s.textura("dragon", "andar"))
	assert_gt(Sprites.desde_archivo("res://mundo/no_existe.cfg").errores.size(), 0)


func test_el_fotograma_sale_de_los_pasos() -> void:
	assert_eq(s.fotograma("rebe", "correr", 0), 0)
	assert_eq(s.fotograma("rebe", "correr", 4), 0)
	assert_eq(s.fotograma("rebe", "correr", 5), 1, "12 por segundo son 5 pasos")
	assert_eq(s.fotograma("rebe", "correr", 30), 0, "da la vuelta")
	assert_eq(s.fotograma("rebe", "salto", 1000), 0)


func test_los_heroes_comparten_lienzo() -> void:
	for heroe in ["rebe", "josem"]:
		for a in ["quieto", "correr", "salto", "caida", "golpe", "segundo_salto", "carga_prep", "carga", "choque"]:
			for n in s.fotogramas(heroe, a):
				assert_eq(s.textura(heroe, a, n).get_size(), Vector2(38, 36), "%s %s %d" % [heroe, a, n])


func test_ningun_color_de_fuera_de_la_paleta() -> void:
	var paleta := {}
	for linea in FileAccess.get_file_as_string("res://mundo/paleta.hex").split("\n", false):
		paleta[Color(linea.strip_edges()).to_rgba32()] = true
	var c := ConfigFile.new()
	c.load(RUTA)
	for sprite in c.get_sections():
		for a in c.get_section_keys(sprite):
			for n in s.fotogramas(sprite, a):
				var imagen := s.textura(sprite, a, n).get_image()
				var fuera := 0
				for y in imagen.get_height():
					for x in imagen.get_width():
						var color := imagen.get_pixel(x, y)
						if color.a > 0 and not paleta.has(color.to_rgba32()):
							fuera += 1
				assert_eq(fuera, 0, "%s %s %d" % [sprite, a, n + 1])
