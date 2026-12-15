extends GutTest
## Fase 4, tareas 2 y 3: la puerta, la cebolla y sus ataques, con los números de mundo/cebolla.tres.

const SUELO := 14 * 16.0                   # los pies, sobre la fila 14 de la sala de pruebas
const PUERTA := 12 * 16.0
const PASOS_BOSTEZO := 180


func _parametros_cebolla() -> ParametrosCebolla:
	return load("res://mundo/cebolla.tres") as ParametrosCebolla


func _partida(cebolla_p: ParametrosCebolla = null) -> Partida:
	var m := Mapa.desde_archivo("res://niveles/cebolla.txt")
	assert_eq(m.errores.size(), 0, str(m.errores))
	return Partida.new(m, load("res://mundo/parametros.tres") as Parametros, cebolla_p if cebolla_p else _parametros_cebolla())


## Con la puerta cerrada y el héroe dentro, quieto en `x`.
func _en_sala(heroe: int, x: float, cebolla_p: ParametrosCebolla = null) -> Partida:
	var s := _partida(cebolla_p)
	s.heroe = heroe
	s.pos = Vector2(x, SUELO)
	s.en_suelo = true
	s.sala_cerrada = true
	s.veces_en_sala = 1
	return s


func _pasos(s: Partida, n: int, e: Entrada = null) -> void:
	for i in n:
		s.paso(e if e else Entrada.new())


func _salir_de_presentar(s: Partida) -> void:
	s.cebolla.presentar()
	s.callar()


## ¿Está el héroe tocando algún peligro? Tocar a la cebolla misma no cuenta: aquí se mide el ataque.
func _roza(s: Partida) -> bool:
	s.corazones = 3
	for peligro in s.cebolla.peligros:
		if peligro.grow(-Partida.ROCE).intersects(s.caja()):
			return true
	return false


## Josem carga contra la cebolla estando ya al lado, mientras bosteza.
func _arranca_una_capa(s: Partida) -> void:
	s.heroe = Partida.Heroe.JOSEM
	s.pos = Vector2(s.cebolla.caja().position.x - 20, SUELO)
	s.cebolla.estado = Cebolla.Estado.BOSTEZO
	s.cebolla.pasos = 0
	for i in 10:
		s.paso(Entrada.de(1, false, i % 2 == 0))
		if &"capa" in s.eventos:
			return
	fail_test("no le arranca la capa")


# --- Los números ---

func test_los_numeros_de_la_cebolla_son_validos() -> void:
	assert_eq(_parametros_cebolla().errores().size(), 0, str(_parametros_cebolla().errores()))
	assert_eq(ParametrosCebolla.new().errores().size(), 0)


func test_numeros_mal_puestos() -> void:
	var p := ParametrosCebolla.new()
	p.bostezo = 0.0
	p.fases = [["onda"], []]
	p.avisos = [0.6] as Array[float]
	var texto := str(p.errores())
	assert_string_contains(texto, "bostezo")
	assert_string_contains(texto, "la fase 2")
	assert_string_contains(texto, "un aviso por cada fase")
	p = ParametrosCebolla.new()
	p.fases = [["rayo"]]
	assert_string_contains(str(p.errores()), "«rayo»")


# --- La puerta ---

func test_la_puerta_no_se_cierra_con_el_heroe_a_medio_pasar() -> void:
	var s := _partida()
	s.pos = Vector2(PUERTA + 8, SUELO)           # la caja ocupa de 194 a 206: dentro de la puerta
	_pasos(s, 5)
	assert_false(s.sala_cerrada)
	s.pos = Vector2(PUERTA + 16 + 5.9, SUELO)    # le falta un pelo para estar entera a la derecha
	_pasos(s, 1)
	assert_false(s.sala_cerrada)
	assert_eq(s.veces_en_sala, 0)


func test_se_cierra_con_el_heroe_entero_dentro() -> void:
	var s := _partida()
	s.pos = Vector2(PUERTA + 16 + 6.0, SUELO)
	_pasos(s, 1)
	assert_true(s.sala_cerrada)
	assert_eq(s.veces_en_sala, 1)
	assert_true(&"sala" in s.eventos)
	assert_eq(s.cebolla.estado, Cebolla.Estado.PRESENTA)
	assert_eq(s.celda(12, 12), Mapa.SUELO, "la puerta es pared")
	_pasos(s, 5)
	assert_eq(s.veces_en_sala, 1, "solo se cuenta al cerrarse")


func test_cerrada_no_se_sale() -> void:
	var s := _partida()
	s.pos = Vector2(PUERTA + 16 + 8, SUELO)
	_pasos(s, 1)
	_salir_de_presentar(s)
	_pasos(s, 120, Entrada.de(-1))
	assert_almost_eq(s.pos.x, PUERTA + 16 + 6, 0.5)
	_pasos(s, 30, Entrada.de(-1, true))
	assert_gt(s.pos.x, PUERTA, "ni saltando")


func test_la_salida_esta_cerrada_hasta_que_se_rinde() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 31 * 16 - 8)
	_salir_de_presentar(s)
	_pasos(s, 60, Entrada.de(1))
	assert_lt(s.caja().end.x, 31 * 16 + 0.1)
	assert_false(s.salida_abierta)


# --- Presentación y frases ---

func test_presenta_no_deja_moverse_hasta_callar() -> void:
	var s := _partida()
	s.pos = Vector2(PUERTA + 16 + 20, SUELO)
	_pasos(s, 1)
	assert_eq(s.cebolla.estado, Cebolla.Estado.PRESENTA)
	var x := s.pos.x
	_pasos(s, 30, Entrada.de(1, true, true, true))
	assert_eq(s.pos.x, x)
	assert_true(s.en_suelo)
	assert_eq(s.heroe, Partida.Heroe.REBECA, "tampoco cambia de héroe")
	assert_false(s.cargando)
	s.callar()
	assert_eq(s.cebolla.estado, Cebolla.Estado.AVISO)
	_pasos(s, 10, Entrada.de(1))
	assert_gt(s.pos.x, x)


func test_el_b_que_calla_a_la_cebolla_no_es_un_salto() -> void:
	var s := _partida()
	s.pos = Vector2(PUERTA + 16 + 20, SUELO)
	_pasos(s, 1)
	var b := Entrada.de(0, true)
	_pasos(s, 5, b)
	s.callar()
	_pasos(s, 3, b)                      # B sigue pulsado
	assert_true(s.en_suelo)
	_pasos(s, 1)
	_pasos(s, 2, b)                      # y soltado y vuelto a pulsar, sí salta
	assert_false(s.en_suelo)


func test_callar_sin_nada_que_callar_no_hace_nada() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 300.0)
	s.callar()                                           # ESPERA
	assert_eq(s.cebolla.estado, Cebolla.Estado.ESPERA)
	s.cebolla.lanzar(&"onda")
	s.callar()
	assert_eq(s.cebolla.estado, Cebolla.Estado.ATAQUE)
	assert_false(s.salida_abierta)
	var sin_cebolla := Partida.new(Mapa.desde_texto("nombre: x\nmapa:\n" + "\n".join(_llano())), Parametros.new())
	sin_cebolla.callar()
	assert_null(sin_cebolla.cebolla)


func _llano() -> PackedStringArray:
	var filas := PackedStringArray()
	for y in 15:
		filas.append(("#" if y >= 13 else ".").repeat(20))
	filas[12] = "R" + ".".repeat(19)
	return filas


# --- Tocarla ---

func test_tocarla_quita_un_corazon_solo_cuando_pica() -> void:
	for estado in [Cebolla.Estado.AVISO, Cebolla.Estado.ATAQUE]:
		var s := _en_sala(Partida.Heroe.REBECA, 29 * 16 + 8)
		s.cebolla.estado = estado
		_pasos(s, 1)
		assert_eq(s.corazones, 2, "pica en %s" % estado)
	for estado in [Cebolla.Estado.BOSTEZO, Cebolla.Estado.HERIDA, Cebolla.Estado.ESPERA, Cebolla.Estado.PRESENTA, Cebolla.Estado.RINDE]:
		var s := _en_sala(Partida.Heroe.REBECA, 29 * 16 + 8)
		s.cebolla.estado = estado
		_pasos(s, 1)
		assert_eq(s.corazones, 3, "no pica en %s" % estado)


func test_con_paraguas_tocarla_lo_gasta() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 29 * 16 + 8)
	s.paraguas = true
	s.cebolla.estado = Cebolla.Estado.AVISO
	_pasos(s, 1)
	assert_eq(s.corazones, 3)
	assert_false(s.paraguas)
	assert_true(&"paraguas_roto" in s.eventos)


func test_el_final_del_bostezo_aparta_a_quien_siga_encima_sin_dano() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 29 * 16 + 8)
	s.cebolla.estado = Cebolla.Estado.BOSTEZO
	s.cebolla.pasos = PASOS_BOSTEZO - 2
	_pasos(s, 1)
	assert_eq(s.pos.x, 29 * 16 + 8, "aún le queda")
	_pasos(s, 1)
	assert_eq(s.cebolla.estado, Cebolla.Estado.AVISO)
	assert_almost_eq(s.pos.x, s.cebolla.caja().position.x - Partida.ANCHO / 2, 0.01, "a su izquierda")
	assert_eq(s.corazones, 3)
	_pasos(s, 1)
	assert_eq(s.corazones, 3, "y ya no la toca")


func test_la_boca_se_cierra_en_el_ultimo_medio_segundo() -> void:
	var c := _partida().cebolla
	c.estado = Cebolla.Estado.BOSTEZO
	c.pasos = 149
	assert_false(c.cierra_la_boca())
	c.pasos = 150
	assert_true(c.cierra_la_boca())


func test_morir_en_la_sala_lo_pone_todo_como_al_principio() -> void:
	var s := _partida()
	s.pos = Vector2(PUERTA + 16 + 20, SUELO)
	_pasos(s, 1)
	s.callar()
	s.cebolla.capa = 2
	s.paraguas_suelo = false
	s.paraguas = true
	s.salida_abierta = true
	s.corazones = 1
	s.pos = Vector2(29 * 16 + 8, SUELO)
	s.invulnerable = 0
	s.cebolla.estado = Cebolla.Estado.AVISO
	s.paraguas = false
	_pasos(s, 1)
	assert_true(&"reinicio" in s.eventos)
	assert_eq(s.corazones, 3)
	assert_false(s.sala_cerrada, "la puerta, abierta")
	assert_false(s.salida_abierta)
	assert_eq(s.cebolla.estado, Cebolla.Estado.ESPERA)
	assert_eq(s.cebolla.capa, 0, "entera otra vez")
	assert_eq(s.cebolla.peligros.size(), 0)
	assert_true(s.paraguas_suelo)
	assert_false(s.paraguas)
	assert_eq(s.pos.x, 1.5 * 16, "en el inicio, porque aún no hay banco")
	assert_eq(s.veces_en_sala, 1, "eso no se olvida")
	assert_eq(s.celda(12, 12), Mapa.AIRE)


func test_morir_en_la_sala_vuelve_al_banco() -> void:
	var s := _partida()
	s.pos = Vector2(5.5 * 16, SUELO)
	_pasos(s, 1)
	assert_ne(s.banco, Mapa.NINGUNA)
	s.pos = Vector2(PUERTA + 16 + 20, SUELO)
	_pasos(s, 1)
	assert_true(s.sala_cerrada)
	s.callar()
	s.corazones = 1
	s.pos = Vector2(29 * 16 + 8, SUELO)
	_pasos(s, 1)
	assert_eq(s.pos.x, 5.5 * 16)


func test_la_puerta_se_vuelve_a_cerrar_y_cuenta_la_segunda_vez() -> void:
	var s := _partida()
	s.pos = Vector2(PUERTA + 16 + 20, SUELO)
	_pasos(s, 1)
	s.callar()
	s.corazones = 1
	s.pos = Vector2(29 * 16 + 8, SUELO)
	_pasos(s, 1)
	assert_false(s.sala_cerrada)
	s.pos = Vector2(PUERTA + 16 + 20, SUELO)
	_pasos(s, 1)
	assert_true(s.sala_cerrada)
	assert_eq(s.veces_en_sala, 2)


# --- Las fases y los estados ---

func test_la_cebolla_recorre_su_fase_y_bosteza() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 214.0)
	_salir_de_presentar(s)
	var vistos: Array[StringName] = []
	for e in s.eventos:                      # callar() ya ha empezado el primer aviso
		vistos.append(e)
	for i in 1200:
		s.paso(Entrada.new())
		s.corazones = 3                      # quien está quieto se lleva las ondas; aquí no importa
		for e in s.eventos:
			if e in [&"aviso", &"ataque", &"bostezo"]:
				vistos.append(e)
		if s.cebolla.estado == Cebolla.Estado.BOSTEZO:
			break
	assert_eq(vistos, [&"aviso", &"ataque", &"aviso", &"ataque", &"bostezo"] as Array[StringName], "onda, onda, bosteza")


func test_cada_aviso_dura_lo_que_dice_su_fase() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 214.0)
	_salir_de_presentar(s)
	_pasos(s, 35)
	assert_eq(s.cebolla.estado, Cebolla.Estado.AVISO)
	_pasos(s, 1)
	assert_eq(s.cebolla.estado, Cebolla.Estado.ATAQUE, "0,6 s = 36 pasos")
	assert_eq(s.cebolla.ataque, &"onda")
	s.cebolla.capa = 1
	s.cebolla.estado = Cebolla.Estado.BOSTEZO
	s.cebolla.pasos = PASOS_BOSTEZO - 1
	_pasos(s, 1)
	assert_eq(s.cebolla.estado, Cebolla.Estado.AVISO)
	_pasos(s, 41)
	assert_eq(s.cebolla.estado, Cebolla.Estado.AVISO, "0,7 s = 42 pasos")
	_pasos(s, 1)
	assert_eq(s.cebolla.estado, Cebolla.Estado.ATAQUE)


func test_la_fase_de_cada_capa() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 214.0)
	_salir_de_presentar(s)
	var c := s.cebolla
	var esperadas := [[&"onda", &"onda"], [&"onda", &"rama", &"rama"], [&"aros", &"rama", &"aros", &"onda"]]
	for capa in 3:
		c.capa = capa
		c.estado = Cebolla.Estado.BOSTEZO
		c.pasos = PASOS_BOSTEZO - 1
		var lanzados := []
		for i in 3000:
			s.paso(Entrada.new())
			s.corazones = 3
			if &"ataque" in s.eventos:
				lanzados.append(c.ataque)
			if c.estado == Cebolla.Estado.BOSTEZO:
				break
		assert_eq(lanzados, esperadas[capa], "capa %d" % capa)


# --- Los ataques ---

## Lanza la rama contra quien esté quieto o corra, y mira si le toca. El primer salto sale en el paso `k`;
## si hay segundo, en el `j` (después de soltar B un paso).
func _toca_la_rama(heroe: int, x: float, direccion: int, k: int, j := -1, carga_en := -1) -> bool:
	var s := _en_sala(heroe, x)
	s.cebolla.lanzar(&"rama")
	for i in 220:
		var salta := i >= k and (j < 0 or i < j - 1 or i >= j)
		var carga := carga_en >= 0 and i == carga_en
		s.paso(Entrada.de(direccion, salta, carga))
		if _roza(s):
			return true
		if s.cebolla.peligros.is_empty():
			return false
	return false


func test_ningun_salto_de_josem_pasa_la_rama() -> void:
	for x in [260.0, 330.0]:
		for k in range(0, 100):
			assert_true(_toca_la_rama(Partida.Heroe.JOSEM, x, 0, k), "parado en %.0f, B en el paso %d" % [x, k])
			assert_true(_toca_la_rama(Partida.Heroe.JOSEM, x, 1, k), "corriendo a la rama desde %.0f, B en %d" % [x, k])
			assert_true(_toca_la_rama(Partida.Heroe.JOSEM, x, -1, k), "corriendo de espaldas desde %.0f, B en %d" % [x, k])


func test_josem_saliendo_de_la_carga_tampoco_pasa_la_rama() -> void:
	for k in range(0, 40):
		assert_true(_toca_la_rama(Partida.Heroe.JOSEM, 240.0, 1, k, -1, 0), "carga en 0, B en %d" % k)
		assert_true(_toca_la_rama(Partida.Heroe.JOSEM, 300.0, 1, k, -1, 6), "carga en 6, B en %d" % k)


## Cuántos pasos de margen hay para el primer salto, con el segundo bien dado.
func _margen_de_rebeca(x: float, direccion: int) -> int:
	var margen := 0
	for k in range(0, 110):
		for j in range(k + 6, k + 44, 2):
			if not _toca_la_rama(Partida.Heroe.REBECA, x, direccion, k, j):
				margen += 1
				break
	return margen


func test_rebeca_pasa_la_rama_con_margen_parada() -> void:
	var m := _margen_de_rebeca(300.0, 0)
	gut.p("margen parada: %d pasos = %.2f s" % [m, m / 60.0])
	assert_gte(m, 18, "al menos 0,3 s para el primer salto")


func test_rebeca_pasa_la_rama_con_margen_corriendo_hacia_ella() -> void:
	var m := _margen_de_rebeca(260.0, 1)
	gut.p("margen corriendo: %d pasos = %.2f s" % [m, m / 60.0])
	assert_gte(m, 12, "al menos 0,2 s")


func test_una_onda_se_salta_con_un_salto_normal() -> void:
	for heroe in [Partida.Heroe.REBECA, Partida.Heroe.JOSEM]:
		var margen := 0
		for k in range(0, 80):
			var s := _en_sala(heroe, 300.0)
			s.cebolla.lanzar(&"onda")
			var golpe := false
			for i in 200:
				s.paso(Entrada.de(0, i >= k and i < k + 40))
				golpe = golpe or _roza(s)
				if s.cebolla.peligros.is_empty():
					break
			margen += int(not golpe)
		assert_gte(margen, 18, "heroe %d: la onda deja saltar con margen" % heroe)


func test_la_onda_pega_a_quien_se_queda_quieto() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 300.0)
	s.cebolla.lanzar(&"onda")
	_pasos(s, 200)
	assert_eq(s.corazones, 2)


func _aros_a(x: float) -> bool:
	var s := _en_sala(Partida.Heroe.REBECA, x)
	s.cebolla.lanzar(&"aros")
	for i in 400:
		s.paso(Entrada.new())
		if _roza(s):
			return true
		if s.cebolla.estado != Cebolla.Estado.ATAQUE:
			return false
	return false


func test_hay_sitios_donde_los_dos_aros_pasan_sin_tocar_a_quien_esta_quieto() -> void:
	var seguros: Array[float] = []
	for x in range(214, 440, 2):
		if not _aros_a(float(x)):
			seguros.append(float(x))
	assert_gt(seguros.size(), 0, "hay sitio")
	var mejor := 0
	var racha := 0
	for i in seguros.size():
		racha = racha + 2 if i > 0 and seguros[i] - seguros[i - 1] == 2.0 else 2
		mejor = maxi(mejor, racha)
	gut.p("zona segura contigua: %d px = %.1f tiles, %d huecos" % [mejor, mejor / 16.0, seguros.size()])
	assert_gte(mejor, 40, "una zona segura de al menos 2,5 tiles")
	assert_lt(seguros.size() * 2, 226 - 40, "pero no todo el suelo")


func test_los_aros_salen_con_un_segundo_de_diferencia_y_siempre_iguales() -> void:
	var a := _en_sala(Partida.Heroe.REBECA, 214.0)
	a.cebolla.lanzar(&"aros")
	var b := a.cebolla.copia()
	assert_eq(a.cebolla.peligros.size(), 1, "al principio solo el primero")
	_pasos(a, 59)
	assert_eq(a.cebolla.peligros.size(), 1)
	_pasos(a, 1)
	assert_eq(a.cebolla.peligros.size(), 2, "el segundo sale a los aros_separacion")
	var primero: Rect2 = a.cebolla.peligros[0]
	var segundo: Rect2 = a.cebolla.peligros[1]
	assert_almost_eq(segundo.end.y, a.cebolla.pies.y, 0.01, "sale del suelo, a ras")
	assert_lt(primero.position.x, segundo.position.x)
	for i in 60:
		b.paso()
	assert_eq(b.peligros, a.cebolla.peligros, "mismo resultado de la copia")


func test_el_bote_de_los_aros_llega_a_3_5_tiles() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 214.0)
	s.cebolla.lanzar(&"aros")
	var alto := 0.0
	for i in 80:
		s.cebolla.paso()
		alto = maxf(alto, s.cebolla.pies.y - s.cebolla.peligros[0].end.y)
	assert_almost_eq(alto, 3.5 * 16, 1.0)


func test_ningun_peligro_sigue_fuera_de_la_sala() -> void:
	for ataque in [&"onda", &"rama", &"aros"]:
		var s := _en_sala(Partida.Heroe.REBECA, 214.0)
		s.cebolla.lanzar(ataque)
		for i in 600:
			s.cebolla.paso()
			if s.cebolla.estado != Cebolla.Estado.ATAQUE:
				break
		assert_eq(s.cebolla.peligros.size(), 0, str(ataque))
		assert_eq(s.cebolla.estado, Cebolla.Estado.AVISO, "tras el primero toca el siguiente de la fase: %s" % ataque)


func test_la_rama_deja_fuera_a_josem_siempre() -> void:
	var c := _partida().cebolla
	c.lanzar(&"rama")
	assert_almost_eq(c.peligros[0].size.y, 3.5 * 16, 0.01)
	assert_eq(c.peligros[0].end.y, c.pies.y, "desde el suelo")


# --- Bostezo y capas ---

func test_el_bostezo_empieza_cuando_el_ultimo_ataque_ha_salido_de_la_sala() -> void:
	var c := _partida().cebolla
	c._n = 1                                 # el último de [onda, onda]
	c.lanzar(&"onda")
	var n := 0
	while c.estado == Cebolla.Estado.ATAQUE and n < 2000:
		c.paso()
		n += 1
		if c.estado == Cebolla.Estado.ATAQUE:
			assert_gt(c.peligros[0].end.x, c.sala.position.x, "mientras siga en la sala, no bosteza")
	assert_eq(c.estado, Cebolla.Estado.BOSTEZO)
	assert_eq(c.peligros.size(), 0)
	assert_true(&"bostezo" in c.eventos)


func test_desde_la_pared_izquierda_josem_llega_a_embestir_antes_de_que_acabe_el_bostezo() -> void:
	for espera in [0, 30]:               # con la reacción instantánea y con medio segundo de despiste
		var s := _en_sala(Partida.Heroe.JOSEM, PUERTA + 16 + 6)
		s.cebolla.estado = Cebolla.Estado.BOSTEZO
		s.cebolla.pasos = 0
		var llega := -1
		for i in PASOS_BOSTEZO - 1:
			var e := Entrada.new() if i < espera else Entrada.de(1, false, i % 2 == 0)
			s.paso(e)
			if &"capa" in s.eventos:
				llega = i
				break
		assert_gt(llega, -1, "espera %d: arranca la capa" % espera)
		gut.p("espera %d: embiste a los %.2f s de 3" % [espera, llega / 60.0])


func test_arrancar_la_capa() -> void:
	var s := _en_sala(Partida.Heroe.JOSEM, 300.0)
	_arranca_una_capa(s)
	var c := s.cebolla
	assert_eq(c.capa, 1)
	assert_eq(c.estado, Cebolla.Estado.HERIDA)
	assert_false(s.cargando)
	assert_eq(s.corazones, 3, "sin daño")
	assert_true(&"capa" in s.eventos)
	var x := s.pos.x
	_pasos(s, 18, Entrada.de(1))               # intenta seguir y no le dejan
	assert_almost_eq(x - s.pos.x, 3.0 * 16, 0.5, "retrocede rebote_capa tiles")
	_pasos(s, 41, Entrada.de(0))
	assert_eq(c.estado, Cebolla.Estado.HERIDA, "aún no")
	_pasos(s, 1)
	assert_eq(c.estado, Cebolla.Estado.AVISO, "pausa_capa después")
	assert_eq(c.ataque, &"onda")
	assert_eq(s.corazones, 3)


func test_la_cebolla_encoge_con_cada_capa() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 214.0)
	var alto := s.cebolla.caja().size.y
	assert_eq(alto, 56.0)
	s.cebolla.capa = 1
	assert_eq(s.cebolla.caja().size.y, 52.0)
	assert_eq(s.cebolla.caja().end.y, s.cebolla.pies.y)
	assert_eq(s.cebolla.caja().size.x, 48.0)
	assert_eq(s.cebolla.caja().get_center().x, 29.5 * 16)


func test_solo_josem_cargando_y_bostezando_le_arranca_la_capa() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 29 * 16 + 8)
	s.cebolla.estado = Cebolla.Estado.BOSTEZO
	_pasos(s, 5, Entrada.de(0, false, true))
	assert_eq(s.cebolla.capa, 0, "Rebeca no")
	s = _en_sala(Partida.Heroe.JOSEM, 29 * 16 + 8)
	s.cebolla.estado = Cebolla.Estado.BOSTEZO
	_pasos(s, 5, Entrada.de(0))
	assert_eq(s.cebolla.capa, 0, "Josem sin cargar no")
	s = _en_sala(Partida.Heroe.JOSEM, 29 * 16 + 8)
	s.cebolla.estado = Cebolla.Estado.AVISO
	_pasos(s, 1, Entrada.de(1, false, true))
	assert_eq(s.cebolla.capa, 0, "fuera del bostezo, no; y pica")
	assert_eq(s.corazones, 2)


func _dos_capas() -> ParametrosCebolla:
	var p := _parametros_cebolla().duplicate() as ParametrosCebolla
	p.fases = [["onda", "onda"], ["onda", "rama", "rama"]]
	return p


func test_con_fases_de_dos_entradas_se_rinde_con_dos_capas() -> void:
	var s := _en_sala(Partida.Heroe.JOSEM, 300.0, _dos_capas())
	_arranca_una_capa(s)
	_pasos(s, 60)
	assert_eq(s.cebolla.estado, Cebolla.Estado.AVISO, "queda otra capa")
	s.corazones = 3
	_arranca_una_capa(s)
	assert_eq(s.cebolla.capa, 2)
	assert_eq(s.cebolla.estado, Cebolla.Estado.HERIDA)
	assert_false(s.salida_abierta)
	_pasos(s, 60)
	assert_eq(s.cebolla.estado, Cebolla.Estado.RINDE)
	assert_false(s.salida_abierta, "hasta que acabe de hablar")
	_pasos(s, 30, Entrada.de(1, true))
	assert_eq(s.cebolla.estado, Cebolla.Estado.RINDE, "RINDE no avanza solo")
	s.callar()
	assert_eq(s.cebolla.estado, Cebolla.Estado.RENDIDA)
	assert_true(s.salida_abierta)
	assert_true(&"rendida" in s.eventos)
	assert_eq(s.celda(31, 12), Mapa.AIRE, "se abre X")
	_pasos(s, 60)
	assert_eq(s.cebolla.estado, Cebolla.Estado.RENDIDA, "no vuelve a pelear")
	assert_eq(s.cebolla.peligros.size(), 0)


func test_con_tres_capas_sigue_otra_fase() -> void:
	var s := _en_sala(Partida.Heroe.JOSEM, 300.0)
	_arranca_una_capa(s)
	_pasos(s, 60)
	s.corazones = 3
	_arranca_una_capa(s)
	_pasos(s, 60)
	assert_eq(s.cebolla.estado, Cebolla.Estado.AVISO)
	assert_eq(s.cebolla.ataque, &"aros")


func test_se_puede_pasar_por_la_salida_cuando_se_abre() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 31 * 16 - 8)
	s.cebolla.estado = Cebolla.Estado.RINDE
	s.callar()
	_pasos(s, 40, Entrada.de(1))
	assert_gt(s.pos.x, 32 * 16, "sale")


func test_una_copia_no_comparte_la_cebolla() -> void:
	var s := _en_sala(Partida.Heroe.REBECA, 214.0)
	s.cebolla.lanzar(&"aros")
	var t := s.copia()
	_pasos(t, 70)
	assert_eq(s.cebolla.pasos, 0)
	assert_ne(t.cebolla.pasos, 0)
	assert_eq(t.sala_cerrada, s.sala_cerrada)
	assert_eq(t.veces_en_sala, s.veces_en_sala)
	t.paraguas = true
	assert_false(s.paraguas)


func test_la_sala_vacia_sin_cebolla_no_cambia_nada() -> void:
	var s := Partida.new(Mapa.desde_texto("nombre: x\nmapa:\n" + "\n".join(_llano())), Parametros.new())
	for i in 100:
		s.paso(Entrada.de(1))
	assert_null(s.cebolla)
	assert_false(s.sala_cerrada)


func test_los_sobrinos_acaban_el_nivel_como_brote() -> void:
	var s := _partida()
	s.pos = Vector2(36.2 * 16, SUELO)
	s.salida_abierta = true
	for i in 120:
		s.paso(Entrada.de(1))
		if s.fin:
			break
	assert_true(s.fin)


## Como la de Partida: cada campo en un valor distinto y la copia tiene que traerlo.
func test_la_copia_de_la_cebolla_lleva_todo_el_estado() -> void:
	var c := _partida().cebolla
	var campos: Array[String] = []
	for propiedad in c.get_property_list():
		if propiedad.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and propiedad.name != "_p":
			campos.append(propiedad.name)
	assert_gt(campos.size(), 8)
	for campo in campos:
		var valor: Variant = c.get(campo)
		match typeof(valor):
			TYPE_INT: c.set(campo, valor + 1 if campo != "estado" else Cebolla.Estado.BOSTEZO)
			TYPE_VECTOR2: c.set(campo, valor + Vector2(7, 7))
			TYPE_RECT2: c.set(campo, Rect2(valor.position + Vector2(7, 7), valor.size))
			TYPE_STRING_NAME: c.set(campo, &"rama")
			TYPE_ARRAY: valor.append(Rect2(1, 2, 3, 4) if campo == "peligros" else &"algo")
			_: fail_test("no sé probar el campo %s" % campo)
	var copia := c.copia()
	for campo in campos:
		assert_eq(copia.get(campo), c.get(campo), campo)
	copia.peligros.append(Rect2())
	assert_eq(c.peligros.size(), 1, "las listas no se comparten")


## La grabación de herramientas/recorrer.gd (pruebas/recorridos/cebolla.guion): la pelea se gana entera, sin un golpe.
## Hay que repetirla si cambian el mapa, las reglas o los números de la cebolla.
func test_el_bot_gana_la_pelea_y_llega_a_los_sobrinos() -> void:
	var s := _partida()
	var golpes := 0
	var estados := {}
	var eventos := {}
	for linea in FileAccess.get_file_as_string("res://pruebas/recorridos/cebolla.txt").split("\n", false):
		var l := linea.get_slice(" ", 1) if " " in linea else ""
		for i in int(linea.get_slice(" ", 0)):
			if "k" in l:
				s.callar()
			s.paso(Entrada.de(int("d" in l) - int("i" in l), "s" in l, "c" in l, "r" in l))
			golpes += s.eventos.count(&"golpe") + s.eventos.count(&"reinicio") + s.eventos.count(&"paraguas_roto")
			for e in s.eventos:
				eventos[e] = eventos.get(e, 0) + 1
			if s.cebolla:
				estados[s.cebolla.estado] = true
	assert_true(s.fin, "llega a los sobrinos")
	assert_eq(golpes, 0, "sin un solo golpe")
	assert_eq(s.corazones, 3)
	assert_true(s.paraguas, "con el paraguas, que no hizo falta")
	assert_eq(s.cebolla.estado, Cebolla.Estado.RENDIDA)
	assert_eq(s.cebolla.capa, 3)
	assert_eq(s.veces_en_sala, 1)
	assert_eq(eventos.get(&"capa", 0), 3, "tres capas, tres embestidas")
	assert_true(s.salida_abierta)
	assert_eq(eventos.get(&"ataque", 0), 9, "se esquivan los nueve ataques: 2 + 3 + 4")
	for e in [Cebolla.Estado.AVISO, Cebolla.Estado.ATAQUE, Cebolla.Estado.BOSTEZO, Cebolla.Estado.HERIDA, Cebolla.Estado.RINDE]:
		assert_true(estados.has(e), "pasa por %s" % e)
	gut.p("pelea: %s" % str(eventos))
