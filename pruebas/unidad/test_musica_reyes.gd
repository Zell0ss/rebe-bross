extends GutTest
## Fase 4, tarea 13: qué música suena en cada momento de Reyes, y los sonidos nuevos.

const CAMINO := "res://musica/childrens-march.ogg"
const PELEA := "res://musica/omg-the-big-bad.ogg"
const FINAL := "res://musica/apple-cider.wav"

var n: Node2D


func _escena(nombre: String) -> void:
	n = (load("res://escenas/%s.tscn" % nombre) as PackedScene).instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)
	n.automatico = false


func _suena() -> String:
	n._escribir()
	return n.musica.stream.resource_path if n.musica.playing else ""


func test_el_nivel_1_sigue_con_la_suya() -> void:
	_escena("nivel1")
	assert_eq(_suena(), "res://musica/flowerbed-fields.ogg")


func test_el_nivel_2_con_la_marcha() -> void:
	_escena("nivel2")
	assert_eq(_suena(), CAMINO)


func test_el_nivel_3_cambia_en_la_sala_y_en_la_mazmorra() -> void:
	_escena("nivel3")
	assert_eq(_suena(), CAMINO)
	n.partida.sala_cerrada = true
	assert_eq(_suena(), PELEA)
	n.partida.salida_abierta = true
	assert_eq(_suena(), FINAL)


func test_al_volver_al_banco_vuelve_la_del_camino() -> void:
	_escena("nivel3")
	n.partida.sala_cerrada = true
	assert_eq(_suena(), PELEA)
	n.partida.sala_cerrada = false
	assert_eq(_suena(), CAMINO)


func test_no_vuelve_a_empezar_en_cada_paso() -> void:
	_escena("nivel3")
	n.partida.sala_cerrada = true
	_suena()
	var cancion: AudioStream = n.musica.stream
	_suena()
	assert_same(n.musica.stream, cancion)


func test_la_del_final_sigue_sonando_en_fin() -> void:
	_escena("nivel3")
	n.partida.sala_cerrada = true
	n.partida.salida_abierta = true
	n._cierre = n.Cierre.PANTALLA
	assert_eq(_suena(), FINAL)


func test_la_del_nivel_2_se_calla_en_su_pantalla_final() -> void:
	_escena("nivel2")
	_suena()
	n._cierre = n.Cierre.PANTALLA
	assert_eq(_suena(), "")


func test_la_del_final_va_en_bucle() -> void:
	var cancion := load(FINAL) as AudioStreamWAV
	assert_eq(cancion.loop_mode, AudioStreamWAV.LOOP_FORWARD)


func test_las_de_ogg_van_en_bucle() -> void:
	for ruta in [CAMINO, PELEA]:
		_escena("nivel3")
		assert_true((n.voz_en_bucle(ruta, 0).stream as AudioStreamOggVorbis).loop, ruta)


func test_el_donut_y_el_hojaldre_tienen_su_propio_sonido() -> void:
	_escena("nivel2")
	for evento in [&"donut", &"hojaldre_tiembla", &"hojaldre_cae"]:
		assert_true(n.voces.has(evento), str(evento))
