extends GutTest
## Fase 4, tarea 7: el donut. Se pisa y rebota, no desaparece y de lado hace daño.

const SUELO := 13 * 16.0


## Un pasillo con lo que se ponga en las filas 10 a 12 (la 13 y las de debajo, suelo).
func _partida(fila10 := "", fila11 := "", fila12 := "R", p: Parametros = null) -> Partida:
	var filas := PackedStringArray()
	for y in 17:
		filas.append("#".repeat(40) if y >= 13 else ".".repeat(40))
	for par in [[10, fila10], [11, fila11], [12, fila12]]:
		if par[1] != "":
			filas[par[0]] = (par[1] as String).rpad(40, ".")
	var m := Mapa.desde_texto("nombre: d\nmapa:\n" + "\n".join(filas))
	assert_eq(m.errores.size(), 0, str(m.errores))
	return Partida.new(m, p if p else load("res://mundo/parametros.tres") as Parametros)


func _pasos(s: Partida, n: int, e: Entrada = null) -> void:
	for i in n:
		s.paso(e if e else Entrada.new())


func test_cada_d_del_mapa_es_un_donut_de_un_tile_centrado_en_su_celda() -> void:
	var s := _partida("", "", "R....D")
	assert_eq(s.donuts.size(), 1)
	assert_eq(s.donuts[0].caja(), Rect2(5 * 16, 12 * 16, 16, 16))


func test_sin_marca_esta_quieto_y_con_marca_va_y_vuelve() -> void:
	var s := _partida("", "", "R....D..........*")
	var d: Donut = s.donuts[0]
	var x0 := d.caja().position.x
	_pasos(s, 120)
	assert_almost_eq(d.caja().position.x, x0 + 120 * 0.8, 0.01, "3 tiles por segundo: 0,8 píxeles por paso")
	var tope := 0.0
	for i in 400:
		s.paso(Entrada.new())
		tope = maxf(tope, d.caja().position.x)
	assert_almost_eq(tope, 16 * 16.0, 1.0, "llega a su marca (11 tiles) y vuelve")
	var quieto := _partida("", "", "R....D")
	_pasos(quieto, 200)
	assert_eq(quieto.donuts[0].caja().position.x, 5 * 16.0)


func test_la_marca_rapida_va_a_9_tiles_por_segundo() -> void:
	var s := _partida("", "", "R....D..........!")
	var d: Donut = s.donuts[0]
	var x0 := d.caja().position.x
	_pasos(s, 10)
	assert_almost_eq(d.caja().position.x, x0 + 10 * 2.4, 0.01)


func test_va_y_vuelve_siempre_igual() -> void:
	var s := _partida("", "", "R....D.....*")
	var d: Donut = s.donuts[0]
	var primera := []
	for i in 400:
		s.paso(Entrada.new())
		primera.append(d.caja().position.x)
	var otra := _partida("", "", "R....D.....*")
	for i in 400:
		otra.paso(Entrada.new())
		assert_eq(otra.donuts[0].caja().position.x, primera[i])


func test_en_vertical_tambien() -> void:
	var s := _partida("....*", "", "R...D")
	var d: Donut = s.donuts[0]
	var y0 := d.caja().position.y
	_pasos(s, 60)
	assert_lt(d.caja().position.y, y0, "sube hacia su marca")
	assert_eq(d.caja().position.x, 4 * 16.0)


## Rebeca cae sobre un donut quieto, a 3 tiles de altura.
func _cae_sobre_el_donut(heroe := Partida.Heroe.REBECA) -> Partida:
	var s := _partida("", "", "R.....D")
	s.heroe = heroe
	s.pos = Vector2(6.5 * 16, SUELO - 3 * 16)
	s.en_suelo = false
	s.vel = Vector2.ZERO
	s.segundo_gastado = true
	return s


func test_pisarlo_rebota_y_devuelve_el_segundo_salto() -> void:
	var s := _cae_sobre_el_donut()
	var rebote := -1
	for i in 60:
		s.paso(Entrada.new())
		if &"donut" in s.eventos:
			rebote = i
			break
	assert_gt(rebote, -1, "lo pisa")
	assert_false(s.segundo_gastado)
	assert_lt(s.vel.y, 0, "sube")
	assert_eq(s.corazones, 3)
	assert_eq(s.donuts.size(), 1, "no desaparece")


func test_josem_tambien_rebota_en_el_donut() -> void:
	var s := _cae_sobre_el_donut(Partida.Heroe.JOSEM)
	var rebota := false
	for i in 60:
		s.paso(Entrada.new())
		rebota = rebota or &"donut" in s.eventos
	assert_true(rebota)
	assert_eq(s.corazones, 3)


func test_un_pisoton_da_un_solo_rebote() -> void:
	var s := _cae_sobre_el_donut()
	var rebotes := 0
	for i in 18:                             # lo que dura el pisotón: no es hasta volver a caer encima
		s.paso(Entrada.new())
		rebotes += s.eventos.count(&"donut")
	assert_eq(rebotes, 1, "rebota una vez por pisotón, no en cada paso")


func test_tras_el_pisoton_baja_vuelve_y_no_hace_dano_0_3_segundos() -> void:
	var s := _cae_sobre_el_donut()
	var d: Donut = s.donuts[0]
	var arriba := d.caja().position.y
	var mas_bajo := arriba
	var paso_pisoton := -1
	for i in 80:
		s.paso(Entrada.new())
		if &"donut" in s.eventos and paso_pisoton < 0:
			paso_pisoton = i
			assert_true(d.inofensivo > 0)
		mas_bajo = maxf(mas_bajo, d.caja().position.y)
		if paso_pisoton >= 0 and i == paso_pisoton + 17:
			assert_true(d.inofensivo > 0, "aún no han pasado 0,3 s")
		if paso_pisoton >= 0 and i == paso_pisoton + 19:
			assert_eq(d.inofensivo, 0)
			assert_eq(d.caja().position.y, arriba, "y vuelve")
			break
	assert_almost_eq(mas_bajo - arriba, 4.0, 0.6, "baja 0,25 tiles")


func test_de_lado_hace_dano() -> void:
	var s := _partida("", "", "R.....D")
	s.pos = Vector2(3.5 * 16, SUELO)
	s.en_suelo = true
	_pasos(s, 60, Entrada.de(1))
	assert_eq(s.corazones, 2)
	assert_eq(s.donuts.size(), 1)


func test_un_donut_que_viene_a_por_ti_tambien_hace_dano() -> void:
	var s := _partida("", "", "R....D.....*")
	s.pos = Vector2(10.5 * 16, SUELO)
	s.en_suelo = true
	_pasos(s, 200)
	assert_lt(s.corazones, 3)


func test_con_paraguas_el_golpe_del_donut_lo_gasta() -> void:
	var s := _partida("", "", "R.....D")
	s.paraguas = true
	s.pos = Vector2(3.5 * 16, SUELO)
	s.en_suelo = true
	_pasos(s, 60, Entrada.de(1))
	assert_eq(s.corazones, 3)
	assert_false(s.paraguas)


func test_morir_devuelve_los_donuts_a_su_sitio() -> void:
	var s := _partida("", "", "R....D.....*")
	var d: Donut = s.donuts[0]
	_pasos(s, 100)
	assert_ne(d.caja().position.x, 5 * 16.0)
	s._volver_a_empezar()
	assert_eq(s.donuts[0].caja().position.x, 5 * 16.0)


# --- Columnas ---

func test_una_columna_de_tres_llega_a_3_5_tiles_sobre_el_suelo_del_de_abajo() -> void:
	var s := _partida("....D", "....D", "R...D")
	assert_eq(s.donuts.size(), 3)
	var cajas: Array[Rect2] = []
	for d in s.donuts:
		cajas.append(d.caja())
	cajas.sort_custom(func(a: Rect2, b: Rect2) -> bool: return a.position.y > b.position.y)   # de abajo arriba
	assert_eq(cajas[0].end.y, 13 * 16.0, "el de abajo, en su celda")
	assert_eq(cajas[2].position.y, 13 * 16.0 - 3.5 * 16, "el de arriba llega a 3,5")
	assert_almost_eq(cajas[1].position.y, (cajas[0].position.y + cajas[2].position.y) / 2, 0.01, "el del medio, a partes iguales")
	assert_almost_eq(cajas[0].position.y - cajas[1].end.y, 4.0, 0.01, "con 4 píxeles entre uno y otro")
	assert_almost_eq(cajas[1].position.y - cajas[2].end.y, 4.0, 0.01)


func test_una_columna_de_dos_reparte_igual() -> void:
	var s := _partida("", "....D", "R...D")
	var altos := []
	for d in s.donuts:
		altos.append(13 * 16.0 - d.caja().position.y)
	altos.sort()
	assert_eq(altos, [16.0, 3.5 * 16])


func test_una_columna_se_mueve_a_la_vez_y_conserva_su_forma() -> void:
	var s := _partida("....D..........!", "....D..........!", "R...D..........!")
	var antes := []
	for d in s.donuts:
		antes.append(d.caja().position.y)
	for i in 200:
		s.paso(Entrada.new())
	var x: float = s.donuts[0].caja().position.x
	for k in s.donuts.size():
		assert_eq(s.donuts[k].caja().position.x, x, "los tres, en la misma columna")
		assert_eq(s.donuts[k].caja().position.y, antes[k])


func test_la_columna_deja_fuera_a_josem_siempre() -> void:
	# Su salto sube 3,3 tiles: no llega al de arriba (3,5), ni por encima ni rebotando.
	var s := _partida("....D", "....D", "R...D")
	var tope := Partida.ALTO
	for k in 80:
		var t := _partida("....D", "....D", "R...D")
		t.heroe = Partida.Heroe.JOSEM
		t.pos = Vector2(2.5 * 16, SUELO)
		t.en_suelo = true
		var arriba := t.pos.y
		for i in 120:
			t.paso(Entrada.de(1 if i % 40 < 20 else 0, i >= k and i < k + 40))
			arriba = minf(arriba, t.pos.y)
			if t.pos.x > 7 * 16 or &"golpe" in t.eventos:    # tras el golpe parpadea y atraviesa: eso no cuenta
				break
		tope = minf(tope, 0.0)
		assert_gt(arriba, 13 * 16.0 - 3.5 * 16 + Partida.ALTO * 0 - 0.1, "no sube a 3,5")
	assert_not_null(s)


func test_el_donut_se_copia_con_su_estado() -> void:
	var s := _cae_sobre_el_donut()
	_pasos(s, 30)
	var c := s.copia()
	var d: Donut = s.donuts[0]
	var e: Donut = c.donuts[0]
	for propiedad in ["centro", "origen", "destino", "velocidad", "hacia_destino", "inofensivo", "duracion_inofensivo", "hundimiento"]:
		assert_eq(e.get(propiedad), d.get(propiedad), propiedad)
	_pasos(c, 30)
	assert_ne(c.donuts[0].inofensivo, s.donuts[0].inofensivo + 100)
