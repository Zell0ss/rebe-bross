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
