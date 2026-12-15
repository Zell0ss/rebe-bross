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
	assert_eq(s.eventos, [&"caramelo"] as Array[StringName])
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
	var dentro := 0
	for i in 200:
		s.paso(Entrada.new())
		dentro += int(s.piezas[0].caja.grow(-0.01).intersects(s.caja()))
	assert_eq(s.piezas[0].caja.end.y, SUELO, "la tarta ha caido")
	assert_eq(s.quemandose, 0)
	assert_eq(dentro, 0, "ni un solo paso")


## Pone cada campo en un valor distinto del de partida: así, si a Partida le sale uno y copia() lo olvida, falla.
func test_la_copia_lleva_todo_el_estado() -> void:
	var s := _partida(Partida.Heroe.JOSEM, {11: "..........TTT.GG", 12: "..R...C...TTT.GG.O.B....F"})
	var campos: Array[String] = []     # la cebolla y los donuts se prueban en test_cebolla.gd y test_donut.gd
	for propiedad in s.get_property_list():
		if propiedad.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and not propiedad.name in ["mapa", "_p", "_c", "cebolla", "donuts"]:
			campos.append(propiedad.name)
	for campo in campos:
		var valor: Variant = s.get(campo)
		match typeof(valor):
			TYPE_BOOL: s.set(campo, not valor)
			TYPE_INT: s.set(campo, valor + 7)
			TYPE_FLOAT: s.set(campo, valor + 7.5)
			TYPE_VECTOR2: s.set(campo, valor + Vector2(7, 7))
			TYPE_VECTOR2I: s.set(campo, valor + Vector2i(7, 7))
			TYPE_DICTIONARY: valor[Vector2i(7, 7)] = true
			TYPE_ARRAY:
				if campo == "croissants":
					valor[0].pos.x += 7
				elif campo == "piezas":
					valor[0].caja.position.x += 7
				elif campo == "rotos_ahora":
					valor.append(Vector2i(7, 7))
				elif campo == "cogidas":
					valor[0] = true
				else:
					valor.append(&"algo")
			_: fail_test("no se probar el campo %s" % campo)
	var c := s.copia()
	for campo in campos:
		var mio: Variant = s.get(campo)
		var suyo: Variant = c.get(campo)
		if campo in ["croissants", "piezas"]:
			mio = mio.map(inst_to_dict)
			suyo = suyo.map(inst_to_dict)
		assert_eq(suyo, mio, campo)


func test_al_llegar_por_el_aire_cae_recto_y_no_obedece() -> void:
	var s := _partida(Partida.Heroe.REBECA, {12: "..R.......F"})
	var eventos: Array[StringName] = []
	var x := -1.0
	for i in 200:
		s.paso(Entrada.de(1, i > 40))
		eventos.append_array(s.eventos)
		if s.llegando and x < 0:
			x = s.pos.x
			assert_false(s.en_suelo, "la prueba tiene que llegar en el aire")
			assert_false(s.fin)
		if s.llegando:
			assert_eq(s.pos.x, x, "cae recto aunque se pulse")
	assert_true(s.fin)
	assert_eq(eventos.count(&"brote"), 1)
	assert_eq(eventos.count(&"salto_doble"), 0, "ya no obedece")


func test_llegar_cargando_acaba_la_carga() -> void:
	var s := _partida(Partida.Heroe.JOSEM, {12: "..R...F"})
	s.paso(Entrada.de(1, false, true))
	for i in 60:
		s.paso(Entrada.new())
	assert_true(s.fin)
	assert_false(s.cargando)
	assert_eq(s.vel, Vector2.ZERO)


## Si volviera a empezar mientras llega, tiene que recuperar el control.
func test_perder_el_ultimo_corazon_llegando_devuelve_el_control() -> void:
	var s := _partida(Partida.Heroe.REBECA, {12: "..R.......F"})
	s.pos = Vector2(10.5 * 16, SUELO - 40)
	s.en_suelo = false
	s.paso(Entrada.new())
	assert_true(s.llegando)
	s.corazones = 1
	s.croissants.append(Croissant.new())
	s.croissants[0].pos = s.pos
	s.paso(Entrada.new())
	assert_true(&"reinicio" in s.eventos)
	assert_false(s.llegando)
	s.paso(Entrada.de(1))
	assert_gt(s.vel.x, 0.0)


## Encargo H2: los dibujos son mas anchos que las cajas, asi que el heroe se para antes de Brote.
func test_se_para_antes_de_brote_por_los_dos_lados() -> void:
	for distancia in [0.0, 0.5]:
		for direccion in [1, -1]:
			var s := _partida(Partida.Heroe.REBECA, {12: "..R.......F"})
			var p := Parametros.new()
			p.distancia_brote = distancia
			s = Partida.new(s.mapa, p)
			if direccion < 0:
				s.pos.x = 17.5 * 16
				s._suelo_firme = s.pos
			for i in 120:
				s.paso(Entrada.de(direccion))
				if s.llegando:
					break
			assert_true(s.llegando)
			var borde: float = 10 * 16.0 if direccion > 0 else 11 * 16.0
			var frente: float = s.pos.x + direccion * Partida.ANCHO / 2
			var hueco: float = (borde - frente) * direccion
			assert_between(hueco, distancia * 16 - 2.5, distancia * 16, "distancia %s sentido %d" % [distancia, direccion])
