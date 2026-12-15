extends GutTest
## Fase 4, tarea 1: las letras de la sala (P | K X S) y el paraguas.

const SALA := "res://niveles/cebolla.txt"


## La sala de pruebas, con las filas que se cambien.
func _sala(cambios := {}) -> Mapa:
	var filas := FileAccess.get_file_as_string(SALA).replace("\r\n", "\n").split("\n")
	var inicio := filas.find("mapa:") + 1
	for y in cambios:
		filas[inicio + y] = cambios[y]
	return Mapa.desde_texto("\n".join(filas))


## Un pasillo de 20x15 con lo que se ponga en la fila 12 (y la 13 si se da).
func _pasillo(fila12: String, fila13 := "####################", fila14 := "####################") -> Mapa:
	var filas := PackedStringArray()
	for y in 15:
		filas.append("....................")
	filas[12] = fila12.rpad(20, ".")
	filas[13] = fila13
	filas[14] = fila14
	return Mapa.desde_texto("nombre: pasillo\nmapa:\n" + "\n".join(filas))


func test_la_sala_de_pruebas_se_lee_entera() -> void:
	var m := _sala()
	assert_eq(m.errores.size(), 0, str(m.errores))
	assert_eq(m.nombre, "La sala de la cebolla")
	assert_eq(m.cebolla, Vector2i(29, 13))
	assert_eq(m.paraguas, Vector2i(9, 13))
	assert_eq(m.sobrinos, Vector2i(37, 13))
	assert_eq(m.puerta_sala, [Vector2i(12, 11), Vector2i(12, 12), Vector2i(12, 13)] as Array[Vector2i])
	assert_eq(m.puerta_salida, [Vector2i(31, 11), Vector2i(31, 12), Vector2i(31, 13)] as Array[Vector2i])
	assert_eq(m.sala(), Rect2(12 * 16, 0, 20 * 16, 15 * 16), "20 columnas, justo una pantalla")
	assert_eq(m.celda(12, 12), ".", "las puertas son aire hasta que se cierran")
	assert_eq(m.celda(29, 13), ".", "las letras no son terreno")


func test_sin_cebolla_no_hay_sala() -> void:
	var m := _pasillo("R")
	assert_eq(m.paraguas, Mapa.NINGUNA)
	assert_eq(m.cebolla, Mapa.NINGUNA)
	assert_eq(m.sobrinos, Mapa.NINGUNA)
	assert_eq(m.sala(), Rect2())


## Una fila de la sala con letras cambiadas: {columna: letra}.
func _fila(y: int, cambios: Dictionary) -> String:
	var filas := FileAccess.get_file_as_string(SALA).replace("\r\n", "\n").split("\n")
	var fila := filas[filas.find("mapa:") + 1 + y]
	for x in cambios:
		fila = fila.substr(0, x) + cambios[x] + fila.substr(x + 1)
	return fila


## Lo mismo para varias filas a la vez: {fila: {columna: letra}}.
func _sala_con(cambios: Dictionary) -> Mapa:
	var filas := {}
	for y in cambios:
		filas[y] = _fila(y, cambios[y])
	return _sala(filas)


func test_k_sin_puerta_de_entrada() -> void:
	var m := _sala_con({11: {12: "."}, 12: {12: "."}, 13: {12: "."}})
	assert_string_contains(str(m.errores), "linea 16, columna 30: la cebolla necesita la puerta de entrada (|)")


func test_k_sin_puerta_de_salida() -> void:
	var m := _sala_con({11: {31: "."}, 12: {31: "."}, 13: {31: "."}})
	assert_string_contains(str(m.errores), "linea 16, columna 30: la cebolla necesita la puerta de salida (X)")


func test_las_puertas_sin_cebolla() -> void:
	var m := _sala_con({13: {29: "."}})
	assert_string_contains(str(m.errores), "linea 14, columna 13: una puerta de la sala (| o X) necesita la cebolla (K)")
	assert_string_contains(str(m.errores), "linea 16, columna 32: una puerta de la sala")


func test_entre_las_puertas_tienen_que_caber_18_columnas() -> void:
	var m := _sala_con({11: {30: "X", 31: "."}, 12: {30: "X", 31: "."}, 13: {30: "X", 31: "."}})
	assert_string_contains(str(m.errores), "linea 14, columna 31: entre | y X tiene que haber 18 columnas y hay 17")


func test_las_celdas_de_una_puerta_van_seguidas_en_una_columna() -> void:
	var m := _sala_con({12: {12: "."}})
	assert_string_contains(str(m.errores), "linea 16, columna 13: las celdas de una puerta tienen que ir seguidas")


func test_f_y_s_en_el_mismo_mapa() -> void:
	var m := _sala_con({13: {34: "F"}})
	assert_string_contains(str(m.errores), "linea 16, columna 38: un mapa acaba en Brote (F) o en los sobrinos (S)")
	assert_eq(_sala_con({13: {37: "F"}}).errores.size(), 0, "con F y sin S, vale")


func test_solo_una_cebolla_un_paraguas_y_unos_sobrinos() -> void:
	var m := _sala_con({13: {26: "K", 35: "S", 3: "P"}})
	assert_string_contains(str(m.errores), "linea 16, columna 30: hay mas de una K")
	assert_string_contains(str(m.errores), "hay mas de una S")
	assert_string_contains(str(m.errores), "hay mas de una P")


func test_paraguas_cebolla_y_sobrinos_se_apoyan_en_suelo() -> void:
	assert_string_contains(str(_pasillo("R.P", "##.#################").errores), "linea 15, columna 3: debajo tiene que haber suelo")
	var fila_14 := "#".repeat(42)
	for columna in [9, 29, 37]:
		var m := _sala({14: fila_14.substr(0, columna) + "." + fila_14.substr(columna + 1)})
		assert_string_contains(str(m.errores), "linea 16, columna %d: debajo tiene que haber suelo" % (columna + 1))


# --- El paraguas ---

func _con_paraguas(fila12: String, fila13 := "####################") -> Partida:
	var m := _pasillo(fila12, fila13)
	assert_eq(m.errores.size(), 0, str(m.errores))
	return Partida.new(m, load("res://mundo/parametros.tres") as Parametros)


## Rebeca camina a la derecha hasta que pase `hasta` o se acaben los pasos.
func _anda(s: Partida, hasta: Callable, pasos := 200) -> void:
	for i in pasos:
		s.paso(Entrada.de(1))
		if hasta.call():
			return
	fail_test("no pasa lo esperado")


func test_tocar_el_paraguas_lo_coge() -> void:
	var s := _con_paraguas(".RP")
	assert_false(s.paraguas)
	assert_true(s.paraguas_suelo)
	_anda(s, func() -> bool: return s.paraguas)
	assert_false(s.paraguas_suelo)
	assert_true(&"paraguas" in s.eventos)
	s.paso(Entrada.new())
	assert_true(s.paraguas, "una vez cogido, no se coge otra vez")


func test_el_paraguas_gasta_el_primer_golpe_y_el_segundo_quita_corazon() -> void:
	var s := _con_paraguas(".RP...C......C")
	_anda(s, func() -> bool: return &"paraguas_roto" in s.eventos)
	assert_false(s.paraguas)
	assert_eq(s.corazones, 3)
	assert_gt(s.invulnerable, 0, "parpadea igual que con un corazón")
	assert_false(&"golpe" in s.eventos)
	s.invulnerable = 0
	_anda(s, func() -> bool: return &"golpe" in s.eventos)
	assert_eq(s.corazones, 2)
	assert_false(s.paraguas_suelo, "gastado, no vuelve solo")


func test_el_paraguas_tambien_vale_en_el_caramelo() -> void:
	var p := Parametros.new()
	var m := _pasillo(".RP...", "######~~~~~~~~~~~~~~", "######~~~~~~~~~~~~~~")
	var s := Partida.new(m, p)
	var quemado := false
	for i in 200:
		s.paso(Entrada.de(1))
		quemado = quemado or &"caramelo" in s.eventos
		if quemado and s.quemandose == 0:
			break
	assert_true(quemado)
	assert_eq(s.corazones, 3, "el paraguas se lleva el golpe")
	assert_false(s.paraguas)
	assert_lt(s.pos.x, 6 * 16, "lo devuelve al borde igual")
	assert_true(s.en_suelo)


func test_sin_paraguas_el_caramelo_quita_corazon() -> void:
	var s := Partida.new(_pasillo(".R....", "######~~~~~~~~~~~~~~", "######~~~~~~~~~~~~~~"), Parametros.new())
	for i in 200:
		s.paso(Entrada.de(1))
		if s.quemandose > 0:
			break
	assert_eq(s.corazones, 2)


func test_el_paraguas_vuelve_a_su_celda_al_volver_al_banco() -> void:
	var s := _con_paraguas(".RB.P.......")
	_anda(s, func() -> bool: return s.paraguas)
	assert_ne(s.banco, Mapa.NINGUNA, "pasó por el banco")
	s._volver_a_empezar()
	assert_true(s.paraguas_suelo, "otra vez en el suelo")
	assert_false(s.paraguas, "el héroe ya no lo tiene")
	assert_eq(s.corazones, 3)


func test_el_paraguas_que_se_lleva_tambien_vuelve_al_suelo_si_se_pierde() -> void:
	var s := _con_paraguas(".RP.")
	_anda(s, func() -> bool: return s.paraguas)
	s._volver_a_empezar()
	assert_false(s.paraguas)
	assert_true(s.paraguas_suelo)
	s.reiniciar()
	assert_true(s.paraguas_suelo)
