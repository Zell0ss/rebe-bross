extends GutTest
## NORMATIVA (fase 2). Cosas perdidas, banco y Brote.

const SUELO := 13 * 16.0

var p: Parametros


func before_each() -> void:
	p = Parametros.new()


func _partida(fila: String, suelo := "") -> Partida:
	var filas := PackedStringArray()
	for y in 15:
		var base := ("#" if y >= 13 else ".").repeat(40)
		var cambio: String = {12: fila, 13: suelo}.get(y, "")
		filas.append(cambio + base.substr(cambio.length()))
	var m := Mapa.desde_texto("nombre: prueba\nmapa:\n" + "\n".join(filas))
	assert_eq(m.errores.size(), 0, str(m.errores))
	return Partida.new(m, p)


func _n(s: Partida, pasos: int, e: Entrada) -> Array[StringName]:
	var ev: Array[StringName] = []
	for i in pasos:
		s.paso(e)
		ev.append_array(s.eventos)
	return ev


func test_las_cosas_se_cogen_una_vez() -> void:
	var s := _partida("..R..O....O")
	assert_eq(s.cogidas, [false, false] as Array[bool])
	assert_eq(_n(s, 40, Entrada.de(1)).count(&"cosa"), 1)
	assert_eq(s.cogidas, [true, false] as Array[bool])
	assert_eq(_n(s, 40, Entrada.de(-1)).count(&"cosa"), 0)


## Banco en la columna 6, bizcocho en la 12 y un charco detras.
func _hasta_perderlo_todo() -> Partida:
	var s := _partida("..R.O.B.....%..O", "####################~~~~")
	s.heroe = Partida.Heroe.JOSEM
	for i in 3000:
		s.paso(Entrada.de(1, false, i % 40 == 39))
		if &"reinicio" in s.eventos:
			return s
	fail_test("no pierde los corazones")
	return s


func test_sin_corazones_se_vuelve_al_banco_con_lo_recogido() -> void:
	var s := _hasta_perderlo_todo()
	assert_eq(s.banco, Vector2i(6, 12))
	assert_eq(s.pos, Vector2(6.5 * 16, SUELO))
	assert_eq(s.corazones, p.corazones)
	assert_eq(s.celda(12, 12), "%", "lo roto vuelve")
	assert_eq(s.cogidas, [true, true] as Array[bool], "lo recogido no se pierde")
	assert_eq(_n(s, 30, Entrada.new()).size(), 0, "el banco no suena otra vez")


func test_reiniciar_empieza_de_cero() -> void:
	var s := _hasta_perderlo_todo()
	s.reiniciar()
	assert_eq(s.banco, Mapa.NINGUNA)
	assert_eq(s.pos, Vector2(2.5 * 16, SUELO))
	assert_eq(s.cogidas, [false, false] as Array[bool])


func test_el_banco_avisa_una_vez() -> void:
	var s := _partida("..R...B")
	assert_eq(s.banco, Mapa.NINGUNA)
	assert_eq((_n(s, 60, Entrada.de(1)) + _n(s, 60, Entrada.de(-1))).count(&"banco"), 1)


func test_brote_acaba_el_nivel_aunque_se_llegue_por_el_aire() -> void:
	for salta in [false, true]:
		var s := _partida("..R.......F")
		var ev := _n(s, 20, Entrada.de(1)) + _n(s, 100, Entrada.de(1, salta))
		assert_eq(ev.count(&"brote"), 1)
		assert_true(s.fin)
		assert_true(s.en_suelo, "no se queda colgado en el aire")
		var quieto := s.pos
		assert_eq(_n(s, 30, Entrada.de(1, true, true, true)).size(), 0)
		assert_eq(s.pos, quieto, "acabado, ya no se mueve nada")
		s.reiniciar()
		assert_false(s.fin)


func test_el_caramelo_avisa_aunque_no_quite_corazon() -> void:
	var s := _partida("..R", "######~~~~~~")
	s.invulnerable = 1000
	var ev := _n(s, 60, Entrada.de(1))
	assert_eq(ev.count(&"caramelo"), 1)
	assert_eq(ev.count(&"golpe"), 0)
