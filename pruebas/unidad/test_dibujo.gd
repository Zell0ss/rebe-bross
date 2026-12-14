extends GutTest
## Cómo se montan el terreno y el fondo, según las fichas, y que la escena use los dibujos.

const Nivel := preload("res://escenas/nivel.gd")

var escena: Node2D


func after_each() -> void:
	Input.action_release("derecha")


## Un mapa de juguete con la regla de fuera del mapa que usa montar(): se repite la celda del borde.
func _mapa(filas: Array) -> Callable:
	return func(x: int, y: int) -> String:
		return filas[clampi(y, 0, filas.size() - 1)][clampi(x, 0, filas[0].length() - 1)]


func _nombres(piezas: Array) -> Array:
	return piezas.map(func(p): return p[1])


func test_el_suelo_lleva_bordes_solo_hacia_lo_que_no_es_suelo() -> void:
	var m := _mapa([".....", ".###.", ".###.", "....."])
	assert_eq(_nombres(Terreno.solido(m, 2, 2)), ["interior", "abajo"])
	assert_eq(_nombres(Terreno.solido(m, 2, 1)), ["interior", "arriba"])
	assert_eq(_nombres(Terreno.solido(m, 1, 1)), ["interior", "arriba", "izquierda", "arriba_fin_izquierda"])
	assert_eq(_nombres(Terreno.solido(m, 3, 1)), ["interior", "arriba", "derecha", "arriba_fin_derecha"])
	assert_eq(Terreno.solido(m, 0, 0), [], "el aire no se pinta")


func test_bajo_el_caramelo_no_hay_nata() -> void:
	var m := _mapa(["~~~", "###", "###"])
	assert_eq(_nombres(Terreno.solido(m, 1, 1)), ["interior"])


func test_el_bizcocho_se_separa_del_suelo_y_alterna_su_interior() -> void:
	var m := _mapa(["....", "%%##", "####"])
	assert_eq(_nombres(Terreno.solido(m, 1, 1)), ["interior", "arriba", "derecha", "abajo"])
	assert_eq(Terreno.solido(m, 1, 1)[0][0], "bizcocho")
	assert_eq(_nombres(Terreno.solido(m, 2, 1)), ["interior", "arriba", "izquierda", "arriba_fin_izquierda"])
	assert_ne(Terreno.solido(m, 0, 1)[0][2], Terreno.solido(m, 1, 1)[0][2], "en damero")


func test_las_variantes_salen_de_la_celda_y_la_almendra_no_va_arriba() -> void:
	var m := _mapa([".".repeat(200), "#".repeat(200), "#".repeat(200), "#".repeat(200)])
	var arriba := {}
	var dentro := {}
	for x in range(1, 199):
		assert_eq(Terreno.solido(m, x, 1)[0][2], 0, "columna %d" % x)
		arriba[Terreno.solido(m, x, 1)[1][2]] = true
		dentro[Terreno.solido(m, x, 2)[0][2]] = true
		assert_eq(Terreno.solido(m, x, 2), Terreno.solido(m, x, 2))
	assert_eq(arriba.size(), 2)
	assert_eq(dentro.size(), 2)


func test_el_caramelo_ondula_arriba_y_va_tranquilo_dentro() -> void:
	var s := Sprites.desde_archivo("res://mundo/animaciones.cfg")
	var m := _mapa(["...", "~~~", "~~~"])
	assert_eq(Terreno.caramelo(m, 1, 1, 0, s), ["caramelo", "superficie", 0])
	assert_eq(Terreno.caramelo(m, 1, 1, 10, s), ["caramelo", "superficie", 1], "6 por segundo")
	assert_eq(Terreno.caramelo(m, 1, 2, 20, s), ["caramelo", "interior", 1], "3 por segundo")
	assert_eq(Terreno.caramelo(m, 1, 0, 0, s), [])


func test_las_burbujas_salen_en_dos_de_cada_siete_y_a_destiempo() -> void:
	var s := Sprites.desde_archivo("res://mundo/animaciones.cfg")
	var m := _mapa(["..............", "~~~~~~~~~~~~~~"])
	var columnas := {}
	var fotogramas := {}
	for paso in 120:
		for x in 14:
			var b := Terreno.burbuja(m, x, 1, paso, s)
			if b >= 0:
				columnas[x] = true
				fotogramas[b] = true
	var vistas := columnas.keys()
	vistas.sort()
	assert_eq(vistas, [1, 4, 8, 11])
	assert_eq(fotogramas.size(), 4)
	assert_eq(Terreno.burbuja(m, 1, 0, 0, s), -1, "solo en la superficie")
	assert_eq(Terreno.burbuja(m, 1, 1, 0, s), -1, "descansa")
	assert_eq(Terreno.burbuja(m, 1, 1, 70, s), 0, "(7 + 5) % 12: asoma")


func test_el_fondo_se_mueve_menos_cuanto_mas_lejos() -> void:
	var quieto := Fondo.sitios(Vector2.ZERO)
	assert_eq(quieto.piruli, Vector2(872, 41))
	assert_eq(quieto.lejos, [Vector2(0, 97)])
	assert_eq(quieto.cerca, [Vector2(0, 130)])
	var lejos := Fondo.sitios(Vector2(1000, 144))
	assert_eq(lejos.piruli, Vector2(672, 27))
	assert_eq(lejos.lejos, [Vector2(-200, 83)])
	assert_eq(lejos.cerca, [Vector2(-450, 101), Vector2(190, 101)])


func test_las_capas_cubren_la_pantalla_sin_medios_pixeles() -> void:
	for cx in range(0, 6500, 7):
		var s := Fondo.sitios(Vector2(cx, 33))
		for capa in [s.lejos, s.cerca]:
			assert_true(capa[0].x <= 0 and capa[0].x > -640 and capa[-1].x + 640 >= 320, "cx=%d" % cx)
			assert_eq(capa[0], capa[0].round())


func test_lo_que_se_apoya_va_centrado_y_un_pixel_por_debajo() -> void:
	assert_eq(Nivel.esquina_apoyada(Vector2(38, 36), Vector2(100, 64)), Vector2(81, 29))
	assert_eq(Nivel.esquina_apoyada(Vector2(24, 24), Vector2(100.4, 64)), Vector2(88, 41))


func _abre(ruta: String) -> void:
	escena = load(ruta).instantiate()
	add_child_autofree(escena)


func _pasos(n: int) -> void:
	for i in n:
		escena._physics_process(1.0 / 60)


func test_la_escena_carga_los_dibujos_y_sigue_la_postura() -> void:
	_abre("res://escenas/gimnasio.tscn")
	escena.set_physics_process(false)
	assert_eq(escena.sprites.errores.size(), 0, str(escena.sprites.errores))
	Input.action_press("derecha")
	_pasos(10)
	assert_eq(escena.postura.animacion, &"correr")
	escena.partida.reiniciar()
	escena._empezar_de_nuevo()
	assert_eq(escena.postura.animacion, &"quieto")


func test_al_romper_salen_los_trozos_en_cada_celda_y_se_van() -> void:
	_abre("res://escenas/nivel1.tscn")
	escena.set_physics_process(false)
	escena.partida.rotos_ahora.append_array([Vector2i(3, 4), Vector2i(3, 5)])
	escena._lanzar_efectos()
	assert_eq(escena.efectos.size(), 2)
	assert_eq(escena.efectos[0].pos, Vector2(40, 56), "32x32 centrado en el bloque")
	for i in 16:
		escena._mover_efectos()
		escena.partida.rotos_ahora.clear()
	assert_eq(escena.efectos.size(), 0, "4 fotogramas a 15 por segundo")


func test_al_caer_al_caramelo_salpica_sobre_la_superficie() -> void:
	_abre("res://escenas/gimnasio.tscn")
	escena.set_physics_process(false)
	var orilla: int = escena.partida.mapa.filas[13].find("~")
	escena.partida.pos = Vector2((orilla - 1) * 16 + 8, 13 * 16)
	Input.action_press("derecha")
	for i in 60:
		_pasos(1)
		if escena.partida.quemandose > 0:
			break
	assert_gt(escena.partida.quemandose, 0, "el gimnasio tiene caramelo corriendo a la derecha")
	var salpicadura: Dictionary = escena.efectos[-1]
	assert_eq(salpicadura.animacion, "salpicadura")
	var fila := int(salpicadura.pos.y + 28) / 16
	assert_eq(escena.partida.celda(int(escena.partida.pos.x) / 16, fila), "~")
	assert_ne(escena.partida.celda(int(escena.partida.pos.x) / 16, fila - 1), "~", "en la superficie")


## Sin dibujos salen las cajas: nada se rompe al pintar.
func test_sin_dibujos_se_sigue_pintando_y_jugando() -> void:
	for ruta in ["res://escenas/nivel1.tscn", "res://escenas/gimnasio.tscn"]:
		_abre(ruta)
		escena.set_physics_process(false)
		escena.sprites = Sprites.new()
		escena.partida.rotos_ahora.append(Vector2i(3, 4))
		escena._lanzar_efectos()
		Input.action_press("derecha")
		for i in 90:
			_pasos(1)
			await wait_process_frames(1)
		assert_gt(escena.partida.pos.x, 0.0)
		assert_eq(escena.efectos.size(), 0)
