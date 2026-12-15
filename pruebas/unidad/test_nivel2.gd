extends GutTest
## Fase 4, tarea 8: el nivel 2 jugable con cajas, y el bot que lo gana.

var n: Node2D


func before_each() -> void:
	n = (load("res://escenas/nivel2.tscn") as PackedScene).instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)
	n.automatico = false


func _partida() -> Partida:
	var m := Mapa.desde_archivo("res://niveles/N2.txt")
	return Partida.new(m, load("res://mundo/parametros.tres") as Parametros)


func test_la_escena_abre_sin_errores_y_con_sus_textos() -> void:
	assert_eq(n.errores.size(), 0, str(n.errores))
	assert_eq(n.partida.mapa.nombre, "La puerta de la cebolla")
	assert_eq(n.partida.donuts.size(), 12)
	assert_not_null(n.textos)
	assert_eq(n.textos.errores.size(), 0, str(n.textos.errores))
	assert_eq(n.textos.frases(0).size(), 6, "cinco frases y la de cosas")


func test_los_textos_del_nivel_2_son_los_aprobados() -> void:
	var t := Textos.desde_archivo("res://niveles/N2-textos.txt")
	assert_eq(t.errores.size(), 0, str(t.errores))
	assert_eq(t.frases(3)[0], "¿Ya? ¡Qué rápidos sois!")
	assert_eq(t.frases(3)[4], "Yo no os he dicho nada.")
	assert_eq(t.frases(0)[5], "Se dejaron más cosas, ¿eh?")
	assert_eq(t.frases(1)[5], "Os falta alguna cosa, ¿eh?")
	assert_eq(t.frases(2)[5], "Os falta alguna cosa, ¿eh?")
	assert_eq(t.frases(3)[5], "¡Cómo corren esos dos!")


func test_dibuja_hojaldres_y_donuts_sin_romperse() -> void:
	n.notification(CanvasItem.NOTIFICATION_DRAW)
	n.partida.pos = Vector2(18.5 * 16, 16 * 16)
	for i in 40:
		n._physics_process(1.0 / 60)
	n.notification(CanvasItem.NOTIFICATION_DRAW)
	assert_true(n.partida.hojaldre_tiembla(Vector2i(16, 15)) or n.partida.celda(16, 15) == Mapa.AIRE)


## La grabación de herramientas/recorrer.gd (pruebas/recorridos/N2.guion): el nivel entero, sin un golpe y con las tres cosas.
## Hay que repetirla si cambian el mapa, las reglas o los números del nivel 2.
func test_el_bot_llega_a_brote_con_las_tres_cosas_y_sin_un_golpe() -> void:
	var s := _partida()
	var golpes := 0
	var eventos := {}
	for linea in FileAccess.get_file_as_string("res://pruebas/recorridos/N2.txt").split("\n", false):
		var l := linea.get_slice(" ", 1) if " " in linea else ""
		for i in int(linea.get_slice(" ", 0)):
			s.paso(Entrada.de(int("d" in l) - int("i" in l), "s" in l, "c" in l, "r" in l))
			golpes += s.eventos.count(&"golpe") + s.eventos.count(&"reinicio") + s.eventos.count(&"paraguas_roto")
			for e in s.eventos:
				eventos[e] = eventos.get(e, 0) + 1
	assert_true(s.fin, "llega a Brote")
	assert_eq(golpes, 0, "sin un solo golpe")
	assert_eq(s.corazones, 3)
	assert_eq(s.cogidas.count(true), 3, "las tres cosas")
	assert_true(eventos.get(&"hojaldre_cae", 0) > 10, "pisa hojaldres de verdad")
	assert_true(eventos.get(&"donut", 0) >= 1, "rebota en algún donut")
	assert_true(&"paraguas" in eventos, "coge el paraguas")
	gut.p("N2: %s" % str(eventos))
