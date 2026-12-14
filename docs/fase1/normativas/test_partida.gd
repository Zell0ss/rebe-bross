extends GutTest
## NORMATIVA (fase 1). Reglas de mecanicas.md §1-§4. No se cambia sin el claudquitecto.

const R := Partida.Heroe.REBECA
const J := Partida.Heroe.JOSEM
const SUELO := 13 * 16.0

var p: Parametros


func before_each() -> void:
	p = Parametros.new()


## Sala de 40x15 con suelo en la fila 13. `cambios` sustituye filas enteras.
func _partida(heroe := R, cambios := {}) -> Partida:
	var filas: Array[String] = []
	for y in 15:
		filas.append(".".repeat(40) if y < 13 else "#".repeat(40))
	filas[12] = "..R" + ".".repeat(37)
	for y in cambios:
		filas[y] = (cambios[y] as String).rpad(40, "#" if y >= 13 else ".")
	var m := Mapa.desde_texto("nombre: t\nmapa:\n" + "\n".join(filas))
	assert_eq(m.errores.size(), 0, str(m.errores))
	var s := Partida.new(m, p)
	s.heroe = heroe
	return s


## Avanza n ticks con la misma entrada y devuelve todos los eventos.
func _n(s: Partida, n: int, e: Entrada) -> Array[StringName]:
	var todos: Array[StringName] = []
	for i in n:
		s.paso(e)
		todos.append_array(s.eventos)
	return todos


## Avanza hasta que se cumpla la condicion. Con tope, para que un fallo no cuelgue la prueba.
func _hasta(s: Partida, e: Entrada, condicion: Callable) -> void:
	for i in 600:
		if condicion.call():
			return
		s.paso(e)
	fail_test("la condicion no se cumple en 10 segundos")


func _altura_max(s: Partida, n: int, e: Entrada) -> float:
	var alto := 0.0
	for i in n:
		s.paso(e)
		alto = maxf(alto, SUELO - s.pos.y)
	return alto


func test_en_reposo_no_se_mueve() -> void:
	var s := _partida()
	var antes := s.pos
	assert_eq(_n(s, 120, Entrada.new()).size(), 0)
	assert_eq(s.pos, antes)
	assert_true(s.en_suelo)


func test_los_dos_corren_igual() -> void:
	var a := _partida(R)
	var b := _partida(J)
	_n(a, 60, Entrada.de(1))
	_n(b, 60, Entrada.de(1))
	assert_eq(a.pos, b.pos)
	assert_almost_eq(a.vel.x, p.velocidad * 16.0, 0.01)


func test_altura_del_salto_segun_se_mantiene() -> void:
	for heroe in [R, J]:
		assert_almost_eq(_altura_max(_partida(heroe), 60, Entrada.de(0, true)), p.altura_salto * 16.0, 1.0)
	var s := _partida()
	s.paso(Entrada.de(0, true))
	assert_lt(_altura_max(s, 60, Entrada.new()), p.altura_salto * 16.0 * 0.5, "un toque salta menos de la mitad")


func test_mantener_el_boton_no_encadena_saltos() -> void:
	assert_eq(_n(_partida(), 180, Entrada.de(0, true)), [&"salto"] as Array[StringName])


func test_solo_rebeca_tiene_segundo_salto_y_solo_uno() -> void:
	for heroe in [R, J]:
		var s := _partida(heroe)
		var ev := _n(s, 15, Entrada.de(0, true))
		for i in 3:
			ev.append_array(_n(s, 2, Entrada.new()))
			ev.append_array(_n(s, 4, Entrada.de(0, true)))
		assert_eq(ev.count(&"salto_doble"), 1 if heroe == R else 0)


func test_relevo_en_el_aire_no_devuelve_el_segundo_salto() -> void:
	var s := _partida(J)
	_n(s, 15, Entrada.de(0, true))
	s.paso(Entrada.de(0, false, false, true))
	assert_eq(s.heroe, R, "tambien se cambia en el aire")
	assert_true(&"salto_doble" in _n(s, 2, Entrada.de(0, true)), "Rebeca aun lo tiene")
	_n(s, 1, Entrada.de(0, true, false, true))
	_n(s, 1, Entrada.de(0, false, false, false))
	_n(s, 1, Entrada.de(0, false, false, true))
	assert_eq(s.heroe, R)
	assert_false(&"salto_doble" in _n(s, 3, Entrada.de(0, true)))


func test_coyote_y_buffer() -> void:
	var s := _partida(J, {13: "######~~~~", 14: "######~~~~"})
	_hasta(s, Entrada.de(1), func(): return not s.en_suelo)
	s.paso(Entrada.de(1))
	assert_true(&"salto" in _n(s, 1, Entrada.de(1, true)), "salta justo despues del borde")
	s = _partida(J)
	_n(s, 2, Entrada.de(0, true))
	s.paso(Entrada.new())
	_hasta(s, Entrada.new(), func(): return s.vel.y > 0 and SUELO - s.pos.y < 12.0)
	assert_true(&"salto" in _n(s, 6, Entrada.de(0, true)), "pulsar justo antes de caer tambien vale")


func test_la_carga_recorre_lo_suyo_y_solo_la_tiene_josem() -> void:
	var s := _partida(J)
	var x := s.pos.x
	s.paso(Entrada.de(0, false, true))
	_hasta(s, Entrada.new(), func(): return not s.cargando)
	assert_almost_eq(s.pos.x - x, p.recorrido_carga * 16.0, 1.0)
	assert_false(&"carga" in _n(_partida(R), 5, Entrada.de(0, false, true)))


func test_la_carga_no_sale_en_el_aire_ni_lo_cruza() -> void:
	var s := _partida(J)
	_n(s, 10, Entrada.de(0, true))
	assert_false(&"carga" in _n(s, 5, Entrada.de(0, true, true)))
	s = _partida(J, {13: "####~~~", 14: "####~~~"})
	assert_true(&"golpe" in _n(s, 60, Entrada.de(0, false, true)), "un hueco de 3 no se cruza cargando")


func test_el_cambio_espera_a_que_acabe_la_carga() -> void:
	var s := _partida(J)
	s.paso(Entrada.de(0, false, true))
	s.paso(Entrada.de(0, false, false, true))
	assert_true(s.cargando)
	assert_eq(s.heroe, J)
	_hasta(s, Entrada.new(), func(): return not s.cargando)
	s.paso(Entrada.new())
	assert_eq(s.heroe, R)


func test_el_bizcocho_se_rompe_entero_y_solo_cargando() -> void:
	var muro := {10: ".....%", 11: ".....%", 12: "..R..%", 9: ".....#"}
	var s := _partida(J, muro)
	_n(s, 60, Entrada.de(1))
	assert_eq(s.pos.x, 5 * 16.0 - Partida.ANCHO / 2, "andando es una pared")
	s = _partida(J, muro)
	assert_eq(_n(s, 30, Entrada.de(0, false, true)).count(&"bizcocho"), 1)
	for y in [10, 11, 12]:
		assert_eq(s.celda(5, y), ".", "cae el grupo entero")
	assert_eq(s.celda(5, 9), "#")
	assert_gt(s.pos.x, 5 * 16.0, "la carga sigue despues de romper")


func test_el_croissant_da_la_vuelta_en_bordes_y_paredes() -> void:
	var s := _partida(R, {12: "..R.....#...C.......", 13: "################~~~~"})
	var lo := INF
	var hi := -INF
	for i in 900:
		s.paso(Entrada.new())
		lo = minf(lo, s.croissants[0].caja().position.x)
		hi = maxf(hi, s.croissants[0].caja().end.x)
	assert_between(lo, 9 * 16.0, 9 * 16.0 + 2)
	assert_between(hi, 16 * 16.0 - 2, 16 * 16.0)


func test_pisar_al_croissant_lo_vence_y_rebota() -> void:
	for heroe in [R, J]:
		var s := _partida(heroe, {12: "..R.C"})
		s.pos = Vector2(s.croissants[0].pos.x, SUELO - 60)
		s.en_suelo = false
		var ev := _n(s, 25, Entrada.new())
		assert_true(&"croissant" in ev)
		assert_false(&"golpe" in ev)
		assert_false(s.croissants[0].vivo)
		assert_eq(s.corazones, p.corazones)


func test_la_carga_tumba_al_croissant_y_tocarlo_duele() -> void:
	var s := _partida(J, {12: "..R..C"})
	var ev := _n(s, 14, Entrada.de(0, false, true))
	assert_true(&"croissant" in ev)
	assert_eq(s.corazones, p.corazones)
	s = _partida(J, {12: "..R..C"})
	ev = _n(s, 60, Entrada.new())
	assert_eq(ev.count(&"golpe"), 1, "parpadea: un solo golpe aunque siga encima")
	assert_eq(s.corazones, p.corazones - 1)


func test_el_caramelo_quita_uno_y_devuelve_al_borde() -> void:
	var s := _partida(R, {13: "######~~~~", 14: "######~~~~"})
	_hasta(s, Entrada.de(1), func(): return &"golpe" in s.eventos)
	assert_eq(s.corazones, p.corazones - 1)
	assert_gt(s.pos.y, SUELO, "sigue hundido: no vuelve en el mismo paso")
	_hasta(s, Entrada.new(), func(): return s.quemandose == 0)
	assert_eq(s.pos.y, SUELO)
	assert_between(s.pos.x, 4 * 16.0, 6 * 16.0 - Partida.ANCHO / 2)
	assert_eq(_n(s, 30, Entrada.new()).size(), 0, "el punto de vuelta es seguro")


func test_el_caramelo_retiene_antes_de_devolver() -> void:
	var s := _partida(R, {13: "######~~~~", 14: "######~~~~"})
	_hasta(s, Entrada.de(1), func(): return &"golpe" in s.eventos)
	var pausa := roundi(p.pausa_caramelo * Partida.PASOS_POR_SEGUNDO)
	assert_eq(s.quemandose, pausa)
	var hundido := s.pos
	var ev := _n(s, pausa - 1, Entrada.de(1, true, true, true))
	assert_eq(s.pos, hundido, "con todo pulsado no se mueve")
	assert_eq(ev.size(), 0, "ni salta, ni carga, ni cambia")
	s.paso(Entrada.de(0, true, true, true))
	assert_eq(s.quemandose, 0)
	assert_eq(s.pos.y, SUELO)
	assert_eq(s.invulnerable, roundi(p.invulnerable * Partida.PASOS_POR_SEGUNDO), "el parpadeo empieza a contar al volver")
	assert_eq(_n(s, 10, Entrada.de(0, true, true, true)).size(), 0, "lo que se mantiene pulsado no cuenta al volver")


func test_el_ultimo_corazon_tambien_espera() -> void:
	var s := _partida(R, {13: "######~~~~", 14: "######~~~~"})
	s.corazones = 1
	_hasta(s, Entrada.de(1), func(): return &"golpe" in s.eventos)
	assert_eq(s.corazones, 0)
	assert_false(&"reinicio" in s.eventos)
	_hasta(s, Entrada.new(), func(): return &"reinicio" in s.eventos)
	assert_eq(s.quemandose, 0)
	assert_eq(s.corazones, p.corazones)
	assert_eq(s.pos, Vector2(2.5 * 16, SUELO))


func test_sin_corazones_todo_vuelve_a_su_sitio() -> void:
	var s := _partida(J, {12: "..R..%.............C", 13: "##########~~~~####################"})
	_n(s, 30, Entrada.de(0, false, true))
	assert_eq(s.celda(5, 12), ".")
	var ev: Array[StringName] = []
	for i in 2000:
		s.paso(Entrada.de(1))
		ev.append_array(s.eventos)
		if &"reinicio" in s.eventos:
			break
	assert_eq(ev.count(&"golpe"), p.corazones)
	assert_true(&"reinicio" in ev)
	assert_eq(s.corazones, p.corazones)
	assert_eq(s.celda(5, 12), "%")
	assert_eq(s.pos, Vector2(2.5 * 16, SUELO))


func test_la_misma_entrada_da_siempre_lo_mismo() -> void:
	var finales: Array[Vector2] = []
	for vez in 2:
		var rng := RandomNumberGenerator.new()
		rng.seed = 20261214
		var s := _partida(R, {12: "..R..%......C", 13: "##################~~~"})
		for i in 3000:
			s.paso(Entrada.de(rng.randi_range(-1, 1), rng.randi() % 3 == 0, rng.randi() % 20 == 0, rng.randi() % 30 == 0))
		finales.append(s.pos)
	assert_eq(finales[0], finales[1])


func test_jugando_al_azar_nunca_acaba_dentro_de_una_pared() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var s := _partida(R, {9: "......####", 10: "......#..#", 11: "...........%%", 12: "..R.......%%%....C", 13: "####################~~~####"})
	var mal := 0
	for i in 6000:
		s.paso(Entrada.de(rng.randi_range(-1, 1), rng.randi() % 3 != 0, rng.randi() % 15 == 0, rng.randi() % 30 == 0))
		var c := s.caja().grow(-0.01)
		for y in range(floori(c.position.y / 16), floori(c.end.y / 16) + 1):
			for x in range(floori(c.position.x / 16), floori(c.end.x / 16) + 1):
				if s.celda(x, y) in ["#", "%"]:
					mal += 1
	assert_eq(mal, 0)
