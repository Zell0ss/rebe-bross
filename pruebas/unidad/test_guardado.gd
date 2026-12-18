extends GutTest
## Fase 4, tarea 9: el guardado. Siempre en una ruta temporal, nunca en la del juego.

const RUTA := "user://prueba_guardado.cfg"


func before_each() -> void:
	Guardado.borrar(RUTA)


func after_each() -> void:
	Guardado.borrar(RUTA)


func _bools(v: Array) -> Array[bool]:
	var r: Array[bool] = []
	r.assign(v)
	return r


func test_sin_fichero_esta_vacio_y_sin_errores() -> void:
	var g := Guardado.leer(RUTA)
	assert_eq(g.acabado, 0)
	assert_eq(g.cogidas, {})
	assert_eq(g.errores.size(), 0)


func test_escribir_y_leer_da_lo_mismo() -> void:
	var g := Guardado.new()
	g.apuntar(1, _bools([true, false, true]))
	g.apuntar(2, _bools([false, true, false]))
	assert_eq(g.escribir(RUTA), OK)
	var leido := Guardado.leer(RUTA)
	assert_eq(leido.errores.size(), 0, str(leido.errores))
	assert_eq(leido.acabado, 2)
	assert_eq(leido.cogidas, {1: _bools([true, false, true]), 2: _bools([false, true, false])})


func test_un_nivel_sin_cosas_tambien_se_apunta() -> void:
	var g := Guardado.new()
	g.apuntar(3, _bools([]))
	g.escribir(RUTA)
	assert_eq(Guardado.leer(RUTA).acabado, 3)


func test_apuntar_no_baja_acabado() -> void:
	var g := Guardado.new()
	g.apuntar(2, _bools([false, false, false]))
	g.apuntar(1, _bools([false, false, false]))
	assert_eq(g.acabado, 2)


func test_apuntar_no_pierde_lo_recogido_otra_vez() -> void:
	var g := Guardado.new()
	g.apuntar(1, _bools([true, false, false]))
	g.apuntar(1, _bools([false, false, true]))
	assert_eq(g.cogidas[1], _bools([true, false, true]))


func test_apuntar_no_se_queda_con_la_lista_que_le_dan() -> void:
	var g := Guardado.new()
	var lista := _bools([true, true, true])
	g.apuntar(1, lista)
	lista.fill(false)
	assert_eq(g.cogidas[1], _bools([true, true, true]))


func test_borrar_lo_deja_como_sin_fichero() -> void:
	var g := Guardado.new()
	g.apuntar(1, _bools([true]))
	g.escribir(RUTA)
	Guardado.borrar(RUTA)
	assert_false(FileAccess.file_exists(RUTA))


func _roto(contenido: String) -> void:
	var f := FileAccess.open(RUTA, FileAccess.WRITE)
	f.store_string(contenido)
	f.close()
	var g := Guardado.leer(RUTA)
	assert_eq(g.acabado, 0, contenido)
	assert_eq(g.cogidas, {}, contenido)
	assert_eq(g.errores.size(), 1, contenido)


func test_un_fichero_vacio_da_vacio_y_su_error() -> void:
	_roto("")


func test_un_acabado_que_no_es_un_numero_da_vacio_y_su_error() -> void:
	_roto("[partida]\nacabado=\"tres\"\n")


func test_un_acabado_fuera_de_rango_da_vacio_y_su_error() -> void:
	_roto("[partida]\nacabado=7\n")


func test_unas_cosas_que_no_son_una_lista_dan_vacio_y_su_error() -> void:
	_roto("[partida]\nacabado=1\n\n[cosas]\nnivel1=5\n")


func test_una_lista_con_algo_que_no_es_si_o_no_da_vacio_y_su_error() -> void:
	_roto("[partida]\nacabado=1\n\n[cosas]\nnivel1=[true, \"x\"]\n")


func test_un_fichero_a_medio_escribir_da_vacio_y_su_error() -> void:
	_roto("[partida]\nacabado=")
	assert_engine_error_count(1)


# --- Preferencias (D30): aparte de la partida ---

func test_la_musica_suena_por_defecto() -> void:
	assert_true(Guardado.new().musica)
	assert_true(Guardado.leer(RUTA).musica, "sin fichero")


func test_quitar_la_musica_sobrevive_a_cerrar_y_abrir() -> void:
	var g := Guardado.new()
	g.apuntar(1, _bools([true, false, false]))
	g.musica = false
	assert_eq(g.escribir(RUTA), OK)
	var leido := Guardado.leer(RUTA)
	assert_false(leido.musica)
	assert_eq(leido.acabado, 1)


func test_un_fichero_de_antes_sin_preferencias_da_musica_y_conserva_la_partida() -> void:
	var f := ConfigFile.new()
	f.set_value("partida", "acabado", 2)
	f.set_value("cosas", "nivel1", [true, true, false])
	f.save(RUTA)
	var g := Guardado.leer(RUTA)
	assert_eq(g.errores.size(), 0, str(g.errores))
	assert_true(g.musica)
	assert_eq(g.acabado, 2)
	assert_eq(g.cogidas[1], _bools([true, true, false]))


func test_un_valor_raro_de_la_musica_es_si_y_sin_error() -> void:
	var f := ConfigFile.new()
	f.set_value("partida", "acabado", 1)
	f.set_value("preferencias", "musica", "tal vez")
	f.save(RUTA)
	var g := Guardado.leer(RUTA)
	assert_true(g.musica)
	assert_eq(g.errores.size(), 0)
	assert_eq(g.acabado, 1)


func test_empezar_de_cero_borra_la_partida_y_deja_las_preferencias() -> void:
	var g := Guardado.new()
	g.apuntar(2, _bools([true, true, true]))
	g.musica = false
	g.empezar_de_cero()
	assert_eq(g.acabado, 0)
	assert_eq(g.cogidas, {})
	assert_false(g.musica)


func test_un_guardado_roto_no_cambia_lo_que_se_eligio_de_la_musica() -> void:
	var f := ConfigFile.new()
	f.set_value("preferencias", "musica", false)
	f.set_value("partida", "acabado", 9)
	f.save(RUTA)
	var g := Guardado.leer(RUTA)
	assert_eq(g.errores.size(), 1)
	assert_false(g.musica, "la partida está mal, la preferencia no")
