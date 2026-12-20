extends GutTest
## Fase 4, tarea 11: el nivel 3, la mazmorra y el juego de principio a fin.

const RUTA := "user://prueba_nivel3.cfg"

var n: Node2D


func before_each() -> void:
	Guardado.borrar(RUTA)


func after_each() -> void:
	Guardado.borrar(RUTA)


func _escena() -> void:
	n = (load("res://escenas/nivel3.tscn") as PackedScene).instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)
	n.automatico = false


func _bools(v: Array) -> Array[bool]:
	var r: Array[bool] = []
	r.assign(v)
	return r


## Reproduce una grabación de herramientas/recorrer.gd. Devuelve los golpes recibidos.
func _rejugar(s: Partida, nombre: String) -> int:
	var golpes := 0
	for linea in FileAccess.get_file_as_string("res://pruebas/recorridos/%s.txt" % nombre).split("\n", false):
		var l := linea.get_slice(" ", 1) if " " in linea else ""
		for i in int(linea.get_slice(" ", 0)):
			if "k" in l:
				s.callar()
			s.paso(Entrada.de(int("d" in l) - int("i" in l), "s" in l, "c" in l, "r" in l))
			golpes += s.eventos.count(&"golpe") + s.eventos.count(&"reinicio") + s.eventos.count(&"paraguas_roto")
	return golpes


func test_la_escena_abre_sin_errores_y_con_sus_textos() -> void:
	_escena()
	assert_eq(n.errores.size(), 0, str(n.errores))
	assert_eq(n.partida.mapa.nombre, "La siesta de la cebolla")
	assert_eq(n.partida.mapa.cosas.size(), 0)
	assert_eq(n.textos.finales, PackedStringArray(["FIN", "...¡nos vemos en Arias Bros!"]))


func test_con_la_puerta_cerrada_la_camara_se_queda_en_la_sala() -> void:
	_escena()
	n.partida.sala_cerrada = true
	n.partida.pos = Vector2(95 * 16, 16 * 16)
	assert_eq(n.camara().x, n.partida.mapa.sala().position.x)


## H6: el N3 es más alto que la pantalla; con la sala cerrada, el suelo (fila 16) va en la última fila que se ve.
func test_con_la_puerta_cerrada_el_suelo_de_la_sala_se_ve_abajo() -> void:
	_escena()
	n.partida.sala_cerrada = true
	n.partida.pos = Vector2(95 * 16, 16 * 16)
	assert_eq(n.camara(), Vector2(n.partida.mapa.sala().position.x, 32))


## Anexo 1: junto a los sobrinos la cámara sigue al héroe y el suelo (fila 16) se ve.
func test_en_la_mazmorra_el_suelo_se_ve() -> void:
	_escena()
	n.partida.sala_cerrada = true
	n.partida.salida_abierta = true
	var s: Vector2i = n.partida.mapa.sobrinos
	n.partida.pos = Vector2((s.x - 1) * 16 + 8, (s.y + 1) * 16)
	var y: float = n.camara().y
	assert_lte(y, 16.0 * 16)
	assert_lte(17 * 16 - y, 240.0)


## Un mapa de prueba de 40x30 con la sala abajo: la puerta acaba en la fila 21 y el suelo es la 22.
func _mapa_alto(suelo: int) -> Mapa:
	var filas: Array[String] = []
	for y in suelo + 8:
		var fila := "#" if y >= suelo else "."
		fila = fila.repeat(40)
		if y >= suelo - 4 and y < suelo:
			fila[5] = "|"
			fila[30] = "X"
		filas.append(fila)
	return Mapa.desde_texto("nombre: alto\nmapa:\n" + "\n".join(filas))


func test_la_camara_de_la_sala_baja_con_ella_sin_salirse_del_mapa() -> void:
	_escena()
	n.partida.sala_cerrada = true
	n.partida.mapa = _mapa_alto(22)
	var camara: Vector2 = n.camara()
	assert_eq(camara, Vector2(5 * 16, 23 * 16 - 240), "la fila 22 es la última de la pantalla")
	n.partida.mapa = _mapa_alto(8)              # la sala arriba del todo: no se sale por arriba
	assert_eq(n.camara().y, 0.0)


func test_con_la_salida_abierta_la_camara_vuelve_a_seguir() -> void:
	_escena()
	n.partida.sala_cerrada = true
	n.partida.salida_abierta = true
	n.partida.pos = Vector2(110 * 16, 16 * 16)
	assert_eq(n.camara().x, 120 * 16.0 - 320, "hasta el fondo de la mazmorra")


func test_los_sobrinos_se_dibujan_de_pie_en_su_celda() -> void:
	_escena()
	var cajas: Array[Rect2] = n.cajas_de_sobrinos()
	assert_eq(cajas.size(), 2)
	for r in cajas:
		assert_eq(r.end.y, 16 * 16.0)
		assert_lt(absf(r.get_center().x - 110.5 * 16), 24.0)


func test_sin_guardado_la_mazmorra_esta_sin_cosas() -> void:
	_escena()
	assert_eq(n.cosas_de_la_mazmorra().size(), 0)


func test_la_mazmorra_ensena_las_cosas_recogidas_de_los_niveles_1_y_2() -> void:
	_escena()
	var g := Guardado.new()
	g.apuntar(1, _bools([true, false, true]))
	g.apuntar(2, _bools([false, true, false]))
	n.ensenar_mazmorra(g)
	assert_eq(n.cosas_de_la_mazmorra().size(), 3)


func test_las_seis_caben_dentro_de_la_mazmorra_sin_pisarse() -> void:
	_escena()
	var g := Guardado.new()
	g.apuntar(1, _bools([true, true, true]))
	g.apuntar(2, _bools([true, true, true]))
	n.ensenar_mazmorra(g)
	var cosas: Array[Rect2] = n.cosas_de_la_mazmorra()
	assert_eq(cosas.size(), 6)
	for i in cosas.size():
		var r := cosas[i]
		assert_true(r.position.x >= 100 * 16 and r.end.x <= 119 * 16, str(r))
		assert_eq(r.end.y, 16 * 16.0, "en el suelo")
		for otra in cosas.slice(i + 1):
			assert_false(r.intersects(otra))
		for sobrino in n.cajas_de_sobrinos():
			assert_false(r.intersects(sobrino))


func test_el_bot_llega_a_los_sobrinos_sin_un_golpe() -> void:
	var s := Partida.new(Mapa.desde_archivo("res://niveles/N3.txt"), load("res://mundo/parametros.tres") as Parametros)
	var golpes := _rejugar(s, "N3")
	assert_true(s.fin, "llega a los sobrinos")
	assert_eq(golpes, 0, "sin un solo golpe")
	assert_eq(s.cebolla.estado, Cebolla.Estado.RENDIDA)


## Los tres niveles seguidos, por la escena principal, con sus grabaciones.
func test_el_juego_de_principio_a_fin() -> void:
	var juego: Node2D = load("res://escenas/juego.tscn").instantiate()
	juego.ruta_guardado = RUTA
	juego.automatico = false
	add_child_autofree(juego)
	juego.set_physics_process(false)
	juego.poner_nivel(1)
	for numero in [1, 2, 3]:
		assert_eq(juego.numero, numero)
		juego.empezar()
		juego.nivel.set_physics_process(false)
		if numero == 3:
			assert_eq(juego.nivel.cosas_de_la_mazmorra().size(), 6, "en la mazmorra salen seis")
		_rejugar(juego.nivel.partida, "N%d" % numero)
		assert_true(juego.nivel.partida.fin, "se acaba el %d" % numero)
		juego.nivel._empezar_cierre()
		var g := Guardado.leer(RUTA)
		assert_eq(g.acabado, numero)
		var cosas := 0
		for nivel in g.cogidas:
			cosas += (g.cogidas[nivel] as Array).count(true)
		assert_eq(cosas, mini(numero, 2) * 3, "las cosas se suman")
		juego._al_terminar()
	assert_true(juego.portada.visible, "después de los sobrinos, la portada")


## Pendiente menor de la revisión de H1.
func test_unos_numeros_de_la_cebolla_mal_puestos_se_ven_en_la_escena() -> void:
	_escena()
	var p := (load("res://mundo/cebolla.tres") as ParametrosCebolla).duplicate() as ParametrosCebolla
	assert_eq(n.errores_de_la_cebolla(n.partida.mapa, p).size(), 0)
	p.bostezo = -1
	assert_gt(n.errores_de_la_cebolla(n.partida.mapa, p).size(), 0)
	assert_eq(n.errores_de_la_cebolla(Mapa.desde_archivo("res://niveles/N2.txt"), p).size(), 0, "sin cebolla no importan")
