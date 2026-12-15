extends GutTest
## Fase 4, tarea 6: el hojaldre, terreno con reloj.

const SUELO := 13 * 16.0                   # los pies, sobre la fila 13 del pasillo


## Un pasillo con la fila 13 que se diga (H = hojaldre) y debajo caramelo o suelo.
func _partida(fila13: String, debajo := "~") -> Partida:
	var filas := PackedStringArray()
	for y in 17:
		filas.append(".".repeat(40))
	filas[12] = ".R" + ".".repeat(38)
	filas[13] = fila13.rpad(40, "#")
	filas[14] = debajo.repeat(40)
	filas[15] = "#".repeat(40)
	filas[16] = "#".repeat(40)
	var m := Mapa.desde_texto("nombre: h\nmapa:\n" + "\n".join(filas))
	assert_eq(m.errores.size(), 0, str(m.errores))
	return Partida.new(m, load("res://mundo/parametros.tres") as Parametros)


func _pasos(s: Partida, n: int, e: Entrada = null) -> void:
	for i in n:
		s.paso(e if e else Entrada.new())


func test_pisado_cae_a_los_0_6_segundos() -> void:
	var s := _partida("###HHH#")
	s.pos = Vector2(4.5 * 16, SUELO)
	s.en_suelo = true
	_pasos(s, 1)
	assert_true(&"hojaldre_tiembla" in s.eventos)
	assert_eq(s.celda(4, 13), Mapa.HOJALDRE, "de momento, firme")
	_pasos(s, 34)
	assert_eq(s.celda(4, 13), Mapa.HOJALDRE, "quedan 0,6 s: 36 pasos desde que lo pisa")
	_pasos(s, 1)
	assert_eq(s.celda(4, 13), Mapa.AIRE)
	assert_true(&"hojaldre_cae" in s.eventos)
	assert_false(s.en_suelo)


func test_sin_pisarlo_no_cae() -> void:
	var s := _partida("###HHH#")
	_pasos(s, 300)
	for x in [3, 4, 5]:
		assert_eq(s.celda(x, 13), Mapa.HOJALDRE)


func test_reaparece_a_los_2_segundos_de_caer() -> void:
	var s := _partida("###HHH#", "#")          # debajo, suelo
	s.pos = Vector2(4.5 * 16, SUELO)
	s.en_suelo = true
	_pasos(s, 36)
	assert_eq(s.celda(4, 13), Mapa.AIRE)
	s.pos = Vector2(8.5 * 16, SUELO)         # se aparta: dentro del hueco no vuelve
	s.vel = Vector2.ZERO
	var vuelve := -1
	for i in 200:
		s.paso(Entrada.new())
		if s.celda(4, 13) == Mapa.HOJALDRE:
			vuelve = i
			break
	assert_eq(vuelve, 119, "120 pasos = 2 s, contados desde el paso en que cae")
	assert_true(&"hojaldre_vuelve" in s.eventos)


func test_solo_cuentan_las_celdas_que_se_pisan() -> void:
	var s := _partida("###HHHHHH#")
	s.pos = Vector2(3.5 * 16, SUELO)
	s.en_suelo = true
	_pasos(s, 36)
	assert_eq(s.celda(3, 13), Mapa.AIRE)
	assert_eq(s.celda(5, 13), Mapa.HOJALDRE)
	assert_eq(s.celda(8, 13), Mapa.HOJALDRE)


func test_con_la_caja_sobre_dos_celdas_cuentan_las_dos() -> void:
	var s := _partida("###HHHH#")
	s.pos = Vector2(5.0 * 16, SUELO)         # justo en la juntura entre la 4 y la 5
	s.en_suelo = true
	_pasos(s, 36)
	assert_eq(s.celda(4, 13), Mapa.AIRE)
	assert_eq(s.celda(5, 13), Mapa.AIRE)
	assert_eq(s.celda(6, 13), Mapa.HOJALDRE)


func test_se_cruza_una_fila_entera_sin_pararse_con_cualquiera() -> void:
	for heroe in [Partida.Heroe.REBECA, Partida.Heroe.JOSEM]:
		var s := _partida("###HHHHHHHHHHHH###")
		s.heroe = heroe
		s.pos = Vector2(2.5 * 16, SUELO)
		s.en_suelo = true
		for i in 240:
			s.paso(Entrada.de(1))
			if s.pos.x > 16.5 * 16:
				break
		assert_gt(s.pos.x, 16 * 16, "llega al otro lado: heroe %d" % heroe)
		assert_eq(s.corazones, 3, "sin mojarse")


func test_quedarse_quieto_en_un_hojaldre_sobre_caramelo_quema() -> void:
	var s := _partida("###HHHH#")
	s.pos = Vector2(4.5 * 16, SUELO)
	s.en_suelo = true
	_pasos(s, 150)
	assert_eq(s.corazones, 2)


func test_si_alguien_esta_dentro_al_volver_el_hojaldre_espera() -> void:
	var s := _partida("###HHH#")
	s._h_ausente[Vector2i(4, 13)] = 1
	s.pos = Vector2(4.5 * 16, SUELO + 6)     # dentro de la celda
	s.en_suelo = false
	s.vel = Vector2.ZERO
	s.paso(Entrada.new())
	assert_eq(s.celda(4, 13), Mapa.AIRE, "con alguien dentro, no vuelve")
	assert_false(&"hojaldre_vuelve" in s.eventos)
	s.pos = Vector2(4.5 * 16, SUELO - 40)    # sale por arriba
	s.vel = Vector2.ZERO
	s.paso(Entrada.new())
	assert_eq(s.celda(4, 13), Mapa.HOJALDRE, "en cuanto queda libre, vuelve")
	assert_true(&"hojaldre_vuelve" in s.eventos)


func test_al_volver_al_borde_tras_el_caramelo_los_hojaldres_estan_en_su_sitio() -> void:
	var s := _partida("##HHHHH#")
	s.pos = Vector2(4.5 * 16, SUELO)
	s.en_suelo = true
	var volvio := false
	for i in 300:
		s.paso(Entrada.new())
		volvio = volvio or &"caramelo" in s.eventos
		if volvio and s.quemandose == 0 and s.en_suelo:
			break
	assert_true(volvio)
	assert_eq(s.corazones, 2)
	for x in range(2, 7):
		assert_eq(s.celda(x, 13), Mapa.HOJALDRE, "columna %d" % x)
	assert_eq(s.pos.x, 1.5 * 16, "en el inicio, que es el único suelo firme")


func test_morir_deja_los_hojaldres_otra_vez_en_su_sitio() -> void:
	var s := _partida("###HHHH#")
	s.pos = Vector2(4.5 * 16, SUELO)
	s.en_suelo = true
	_pasos(s, 36)
	assert_eq(s.celda(4, 13), Mapa.AIRE)
	s._volver_a_empezar()
	assert_eq(s.celda(4, 13), Mapa.HOJALDRE)


func test_la_carga_de_josem_sobre_hojaldres_pisa_cada_celda_un_instante() -> void:
	var s := _partida("###HHHHHHHH###")
	s.heroe = Partida.Heroe.JOSEM
	s.pos = Vector2(3.5 * 16, SUELO)
	s.en_suelo = true
	_pasos(s, 1, Entrada.de(1, false, true))
	_pasos(s, 120, Entrada.de(1))
	assert_gt(s.pos.x, 12 * 16, "llega al otro lado")


func test_la_copia_lleva_los_hojaldres() -> void:
	var s := _partida("###HHHH#")
	s.pos = Vector2(4.5 * 16, SUELO)
	s.en_suelo = true
	_pasos(s, 10)
	var c := s.copia()
	_pasos(c, 40)
	assert_eq(c.celda(4, 13), Mapa.AIRE)
	assert_eq(s.celda(4, 13), Mapa.HOJALDRE, "la original sigue contando")
	_pasos(s, 26)
	assert_eq(s.celda(4, 13), Mapa.AIRE, "y cae a su hora")
