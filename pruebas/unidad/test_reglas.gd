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


## Rebeca corre hasta quemarse. Deja de pulsar en cuanto se hunde.
func _se_quema(p: Parametros, parpadeo := 0) -> Partida:
	var s := _partida(Partida.Heroe.REBECA, {13: "######~~~~", 14: "######~~~~"})
	s._p = p
	s.invulnerable = parpadeo
	var ha_caido := false
	for i in 120:
		var antes := s.pos.y
		s.paso(Entrada.de(1))
		ha_caido = antes > SUELO
		if s.quemandose > 0 or (ha_caido and s.pos.y == SUELO):
			return s
	fail_test("no se quema")
	return s


func test_parpadeando_el_caramelo_retiene_igual_sin_quitar_corazon() -> void:
	var p := Parametros.new()
	var s := _se_quema(p, 1000)
	assert_eq(s.eventos.size(), 0)
	assert_eq(s.quemandose, roundi(p.pausa_caramelo * 60))
	var parpadeo := s.invulnerable
	for i in roundi(p.pausa_caramelo * 60):
		assert_gt(s.pos.y, SUELO)
		s.paso(Entrada.new())
	assert_eq(s.pos.y, SUELO)
	assert_eq(s.corazones, 3)
	assert_eq(s.invulnerable, parpadeo, "el parpadeo no descuenta hundido")


func test_sin_pausa_el_caramelo_devuelve_al_instante() -> void:
	var p := Parametros.new()
	p.pausa_caramelo = 0
	var s := _se_quema(p)
	assert_true(&"golpe" in s.eventos)
	assert_eq(s.quemandose, 0)
	assert_eq(s.pos.y, SUELO)
	assert_eq(s.corazones, 2)


func test_hundido_los_croissants_siguen_y_reiniciar_lo_saca() -> void:
	var s := _partida(Partida.Heroe.REBECA, {12: "..R..............C", 13: "######~~~~", 14: "######~~~~"})
	for i in 120:
		s.paso(Entrada.de(1))
		if s.quemandose > 0:
			break
	var antes := s.croissants[0].pos
	s.paso(Entrada.new())
	assert_ne(s.croissants[0].pos, antes)
	s.reiniciar()
	assert_eq(s.quemandose, 0)
	assert_eq(s.pos, Vector2(2.5 * 16, SUELO))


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


## Josem sale de debajo de la tarta y salta al caramelo; la tarta cae justo donde pisó por última vez.
func test_el_caramelo_no_devuelve_dentro_de_una_pieza() -> void:
	var s := _partida(Partida.Heroe.JOSEM, {9: "......TTT", 10: "......TTT", 13: "#########~~~", 14: "#########~~~"})
	s._suelo_firme = Vector2(8 * 16, SUELO)
	s.pos = Vector2(10 * 16, SUELO - 20)
	s.en_suelo = false
	for i in 200:
		s.paso(Entrada.new())
	assert_eq(s.piezas[0].caja.end.y, SUELO, "la tarta ha caido")
	assert_eq(s.quemandose, 0)
	assert_false(s.piezas[0].caja.grow(-0.01).intersects(s.caja()))


## Si a Partida le sale un campo nuevo y copia() lo olvida, esto falla.
func test_la_copia_lleva_todo_el_estado() -> void:
	var s := _partida(Partida.Heroe.JOSEM, {10: "......TTT", 11: "......%%%....GG", 12: "..R...%%%..C.GG", 13: "#######################~~~"})
	for i in 400:
		s.paso(Entrada.de(1, i % 37 < 9, i % 41 == 40, i % 97 == 96))
		var c := s.copia()
		for propiedad in s.get_property_list():
			if propiedad.usage & PROPERTY_USAGE_SCRIPT_VARIABLE:
				var mio: Variant = s.get(propiedad.name)
				var suyo: Variant = c.get(propiedad.name)
				if propiedad.name in ["croissants", "piezas"]:
					mio = mio.map(inst_to_dict)
					suyo = suyo.map(inst_to_dict)
				if mio != suyo:
					fail_test("paso %d: %s no se copia" % [i, propiedad.name])
					return
	pass_test("todo se copia")
