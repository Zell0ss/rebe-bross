extends GutTest
## NORMATIVA (fase 1). El gimnasio tiene lo que pide mecanicas.md §7.

const SUELO := 13

var m: Mapa


func before_each() -> void:
	m = Mapa.desde_archivo("res://niveles/gimnasio.txt")


func test_se_lee_sin_errores() -> void:
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.croissants.size(), 1)


func test_tiene_escalones_de_1_a_6_y_huecos_de_2_a_10() -> void:
	var alturas := {}
	var huecos := {}
	var ancho := 0
	for x in m.ancho:
		var h := 0
		while h < SUELO and m.celda(x, SUELO - 1 - h) == "#":
			h += 1
		alturas[h] = true
		if m.celda(x, SUELO) == "." and m.celda(x, SUELO + 1) == ".":
			ancho += 1
		else:
			huecos[ancho] = true
			ancho = 0
	for h in range(1, 7):
		assert_true(alturas.has(h), "escalon de %d" % h)
	for n in range(2, 11):
		assert_true(huecos.has(n), "hueco de %d" % n)


func test_tiene_bizcocho_y_caramelo() -> void:
	var vistos := {}
	for y in m.alto:
		for x in m.ancho:
			vistos[m.celda(x, y)] = true
	assert_true(vistos.has("%"))
	assert_true(vistos.has("~"))


func test_el_muro_de_bizcocho_solo_se_pasa_con_la_carga() -> void:
	for cargar in [false, true]:
		var s := Partida.new(m, Parametros.new())
		s.heroe = Partida.Heroe.JOSEM
		for i in 900:
			s.paso(Entrada.de(1, i % 50 < 25, cargar and i % 50 == 49))
			if &"golpe" in s.eventos:
				break
		var muro := m.filas[0].find("#") * 16.0
		if cargar:
			assert_gt(s.pos.x, muro, "cargando se pasa")
		else:
			assert_lt(s.pos.x, muro, "saltando no")
