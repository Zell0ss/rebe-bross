extends GutTest
## Reglas del plan (fase 1, tarea 2) que las normativas no comprueban.

const SUELO := 13 * 16.0


func _partida(heroe: int, cambios := {}) -> Partida:
	var filas: Array[String] = []
	for y in 15:
		filas.append((".".repeat(40) if y < 13 else "#".repeat(40)))
	filas[12] = "..R" + ".".repeat(37)
	for y in cambios:
		filas[y] = (cambios[y] as String).rpad(40, "#" if y >= 13 else ".")
	var m := Mapa.desde_texto("nombre: t\nmapa:\n" + "\n".join(filas))
	assert_eq(m.errores.size(), 0, str(m.errores))
	var s := Partida.new(m, Parametros.new())
	s.heroe = heroe
	return s


## Rebeca cae sobre el croissant con el segundo salto gastado.
func _rebota(p: Parametros) -> Partida:
	var s := _partida(Partida.Heroe.REBECA, {12: "..R.C"})
	s._p = p
	s.pos = Vector2(s.croissants[0].pos.x, SUELO - 60)
	s.en_suelo = false
	s.segundo_gastado = true
	for i in 60:
		s.paso(Entrada.new())
		if &"croissant" in s.eventos:
			return s
	fail_test("no lo pisa")
	return s


func test_el_rebote_devuelve_el_segundo_salto_si_lo_dice_el_parametro() -> void:
	var p := Parametros.new()
	assert_false(_rebota(p).segundo_gastado)
	p.rebote_devuelve_segundo_salto = false
	assert_true(_rebota(p).segundo_gastado)


func test_soltar_b_no_corta_el_rebote() -> void:
	var p := Parametros.new()
	var s := _rebota(p)
	var desde := s.pos.y
	var alto := 0.0
	for i in 20:
		s.paso(Entrada.new())
		alto = maxf(alto, desde - s.pos.y)
	assert_almost_eq(alto, p.altura_rebote * 16, 1.0)


func test_parpadeando_el_caramelo_devuelve_sin_quitar_corazon() -> void:
	var s := _partida(Partida.Heroe.REBECA, {13: "######~~~~", 14: "######~~~~"})
	s.invulnerable = 1000
	var ha_caido := false
	for i in 120:
		var antes := s.pos.y
		s.paso(Entrada.de(1))
		ha_caido = ha_caido or (antes > SUELO and s.pos.y == SUELO)
	assert_true(ha_caido)
	assert_eq(s.corazones, 3)


func test_saltar_corta_la_carga_y_no_se_lleva_su_velocidad() -> void:
	var s := _partida(Partida.Heroe.JOSEM)
	s.paso(Entrada.de(1, false, true))
	assert_true(s.cargando)
	s.paso(Entrada.de(1, true))
	assert_false(s.cargando)
	assert_true(&"salto" in s.eventos)
	assert_almost_eq(s.vel.x, 7.5 * 16, 0.01)


func test_la_carga_descansa_antes_de_repetirse() -> void:
	var s := _partida(Partida.Heroe.JOSEM)
	s.paso(Entrada.de(0, false, true))
	for i in 60:
		if not s.cargando:
			break
		s.paso(Entrada.new())
	assert_false(s.cargando, "la carga no acaba en un segundo")
	s.paso(Entrada.de(0, false, true))
	assert_false(s.cargando)
	for i in 18:
		s.paso(Entrada.new())
	s.paso(Entrada.de(0, false, true))
	assert_true(s.cargando)


func test_reiniciar_con_b_mantenido_no_salta() -> void:
	var s := _partida(Partida.Heroe.REBECA)
	s.paso(Entrada.de(0, true))
	s.reiniciar()
	s.paso(Entrada.de(0, true))
	assert_eq(s.eventos.size(), 0)
