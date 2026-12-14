extends GutTest
## NORMATIVA (fase 2). La tarta que cae y la galleta que se empuja.

const J := Partida.Heroe.JOSEM
const R := Partida.Heroe.REBECA
const SUELO := 13 * 16.0

var p: Parametros


func before_each() -> void:
	p = Parametros.new()


## Sala de 30x15 con suelo en la fila 13. `cambios` sustituye el principio de cada fila.
func _partida(heroe: int, cambios: Dictionary) -> Partida:
	var filas := PackedStringArray()
	for y in 15:
		var fila := ("#" if y >= 13 else ".").repeat(30)
		if cambios.has(y):
			fila = cambios[y] + fila.substr(cambios[y].length())
		filas.append(fila)
	var m := Mapa.desde_texto("nombre: prueba\nmapa:\n" + "\n".join(filas))
	assert_eq(m.errores.size(), 0, str(m.errores))
	var s := Partida.new(m, p)
	s.heroe = heroe
	return s


func _n(s: Partida, pasos: int, e: Entrada) -> Array[StringName]:
	var ev: Array[StringName] = []
	for i in pasos:
		s.paso(e)
		ev.append_array(s.eventos)
	return ev


func _solapa(s: Partida) -> bool:
	for pieza in s.piezas:
		if pieza.caja.grow(-0.01).intersects(s.caja()):
			return true
	return false


const PILAR := {9: "......TTT", 10: "......TTT", 11: "......%%%", 12: "..R...%%%"}


func test_la_tarta_sobre_el_bizcocho_es_solida_y_no_se_mueve() -> void:
	var s := _partida(R, PILAR)
	assert_eq(s.piezas.size(), 1)
	assert_eq(s.piezas[0].tipo, Pieza.Tipo.TARTA)
	assert_eq(s.piezas[0].caja, Rect2(6 * 16, 9 * 16, 48, 32))
	assert_eq(_n(s, 120, Entrada.new()).size(), 0)
	assert_eq(s.piezas[0].caja.position.y, 9 * 16.0)


func test_la_tarta_tiembla_espera_a_que_se_aparten_y_cae() -> void:
	var s := _partida(J, PILAR)
	var ev := _n(s, 20, Entrada.de(0, false, true))
	assert_true(&"bizcocho" in ev)
	assert_eq(ev.count(&"tarta_tiembla"), 1)
	assert_gt(s.caja().end.x, 6 * 16.0, "la carga lo deja debajo")
	ev = _n(s, 120, Entrada.new())
	assert_eq(s.piezas[0].caja.position.y, 9 * 16.0, "no cae con alguien debajo")
	assert_false(&"tarta_cae" in ev)
	assert_eq(s.corazones, p.corazones)
	ev = _n(s, 60, Entrada.de(-1))
	assert_eq(ev.count(&"tarta_cae"), 1)
	assert_eq(s.piezas[0].caja, Rect2(6 * 16, 11 * 16, 48, 32), "acaba justo en el suelo")
	assert_eq(_n(s, 60, Entrada.new()).size(), 0, "y ahi se queda")


func test_la_tarta_tiembla_al_menos_lo_que_dice_el_parametro() -> void:
	p.temblor_tarta = 1.0
	var s := _partida(J, {9: "......TTT", 10: "......TTT", 11: "......%%%", 12: "..R...%%%"})
	var pasos := 0
	for i in 20:
		s.paso(Entrada.de(0, false, true))
		if &"tarta_tiembla" in s.eventos:
			break
	while s.piezas[0].caja.position.y == 9 * 16.0 and pasos < 300:
		s.paso(Entrada.de(-1))
		pasos += 1
	assert_between(pasos, 60, 62)


func test_si_alguien_se_mete_mientras_cae_se_frena_en_el_aire() -> void:
	p.velocidad_tarta = 1.0                 # despacio, para que de tiempo
	var s := _partida(J, {5: "......TTT", 6: "......TTT", 7: "......%%%", 8: "......%%%", 9: "......%%%", 10: "......%%%", 11: "......%%%", 12: "..R...%%%"})
	_n(s, 20, Entrada.de(0, false, true))
	_n(s, 80, Entrada.de(-1))
	var y := s.piezas[0].caja.position.y
	assert_gt(y, 5 * 16.0, "ya esta cayendo")
	while s.caja().end.x < 7 * 16.0:
		s.paso(Entrada.de(1))
	y = s.piezas[0].caja.position.y
	_n(s, 60, Entrada.new())
	assert_eq(s.piezas[0].caja.position.y, y, "parada en el aire")
	_n(s, 60, Entrada.de(-1))
	assert_gt(s.piezas[0].caja.position.y, y, "sigue al quedar libre")


func test_quien_esta_encima_de_la_tarta_baja_con_ella() -> void:
	var s := _partida(R, {9: "......TTT", 10: "......%%%", 11: "......%%%", 12: "..R...%%%"})
	s.pos = Vector2(7.5 * 16, 9 * 16)
	_n(s, 5, Entrada.new())
	assert_true(s.en_suelo)
	for c in [Vector2i(6, 10), Vector2i(7, 10), Vector2i(8, 10), Vector2i(6, 11), Vector2i(7, 11), Vector2i(8, 11), Vector2i(6, 12), Vector2i(7, 12), Vector2i(8, 12)]:
		s._rotos[c] = true
	for i in 90:
		s.paso(Entrada.new())
		assert_almost_eq(s.pos.y, s.piezas[0].caja.position.y, 0.01)
	assert_eq(s.pos.y, 12 * 16.0)


func test_se_sube_a_la_tarta_caida_y_vale_para_saltar() -> void:
	var s := _partida(J, {11: "......TTT", 12: "..R...TTT"})
	for i in 40:
		s.paso(Entrada.de(1, true))
		if s.en_suelo and s.pos.y == 11 * 16.0:
			break
	assert_eq(s.pos.y, 11 * 16.0)
	_n(s, 2, Entrada.new())
	s.paso(Entrada.de(0, true))
	assert_true(&"salto" in s.eventos)


func test_la_galleta_es_una_pared_y_la_carga_la_desliza() -> void:
	var filas := {11: "......GG", 12: "..R...GG"}
	var s := _partida(J, filas)
	_n(s, 60, Entrada.de(1))
	assert_eq(s.pos.x, 6 * 16 - Partida.ANCHO / 2, "andando no se mueve")
	assert_eq(s.piezas[0].caja.position.x, 6 * 16.0)
	s = _partida(J, filas)
	var ev := _n(s, 60, Entrada.de(0, false, true))
	assert_eq(ev.count(&"empuje"), 1)
	assert_false(s.cargando)
	assert_eq(s.piezas[0].caja, Rect2((6 + p.recorrido_empuje) * 16, 11 * 16, 32, 32), "acaba en un tile entero")
	assert_lt(s.pos.x, 6 * 16.0, "quien empuja se queda en el sitio")


func test_la_galleta_tambien_va_hacia_atras() -> void:
	var s := _partida(J, {11: "..........GG", 12: "..........GG..R"})
	s.paso(Entrada.de(-1))
	var ev := _n(s, 60, Entrada.de(-1, false, true))
	assert_eq(ev.count(&"empuje"), 1)
	assert_eq(s.piezas[0].caja.position.x, (10 - p.recorrido_empuje) * 16)


func test_la_galleta_se_para_en_la_pared_y_en_el_borde() -> void:
	var s := _partida(J, {11: "......GG", 12: "..R...GG..#"})
	_n(s, 60, Entrada.de(0, false, true))
	assert_eq(s.piezas[0].caja.position.x, 8 * 16.0, "contra la pared")
	s = _partida(J, {11: "......GG", 12: "..R...GG", 13: "#########..####"})
	_n(s, 60, Entrada.de(0, false, true))
	assert_eq(s.piezas[0].caja.position.x, 7 * 16.0, "no se sale del suelo")


func test_se_empuja_desde_fuera_del_carril() -> void:
	var s := _partida(J, {11: "......GG", 12: "..R...GG", 13: "######GG......##"})
	_n(s, 60, Entrada.de(0, false, true))
	assert_eq(s.piezas[0].caja.position.x, 10 * 16.0)
	assert_eq(s.piezas[0].caja.end.y, 14 * 16.0)


func test_volver_a_empezar_coloca_las_piezas() -> void:
	var s := _partida(J, {11: "......GG", 12: "..R...GG"})
	_n(s, 60, Entrada.de(0, false, true))
	s.reiniciar()
	assert_eq(s.piezas[0].caja.position.x, 6 * 16.0)
	assert_eq(s.piezas[0].estado, Pieza.Estado.QUIETA)


func test_al_azar_nadie_acaba_dentro_de_una_pieza() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	var s := _partida(J, {8: "..........TTT", 9: "..........TTT", 10: "..........%%%.......GGG", 11: "..........%%%.......GGG", 12: "..R.......%%%.......GGG"})
	var mal := 0
	var e := Entrada.new()
	for i in 20000:
		if i % 1000 == 0:
			s.reiniciar()
		if i % 8 == 0:
			e = Entrada.de(rng.randi_range(-1, 1), rng.randi() % 2 == 0, rng.randi() % 3 == 0, rng.randi() % 12 == 0)
		s.paso(e)
		mal += int(_solapa(s))
	assert_eq(mal, 0)


func test_una_copia_sigue_igual_y_no_toca_al_original() -> void:
	var s := _partida(J, {10: "......TTT", 11: "......%%%", 12: "..R...%%%....GG....O"})
	_n(s, 12, Entrada.de(0, false, true))
	var c := s.copia()
	_n(s, 100, Entrada.de(1, true))
	var lejos := s.pos
	var tarta := s.piezas[0].caja
	_n(c, 100, Entrada.de(1, true))
	assert_eq(c.pos, lejos, "mismos botones, mismo sitio")
	assert_eq(c.piezas[0].caja, tarta)
	_n(c, 50, Entrada.de(-1))
	assert_eq(s.pos, lejos)
	assert_eq(s.piezas[0].caja, tarta)
