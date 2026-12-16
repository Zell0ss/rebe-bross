extends GutTest
## Fase 4, tarea 4: la sala de la cebolla jugable, sin ventana.

const ACCIONES := ["izquierda", "derecha", "saltar", "carga", "cambiar", "pausa", "reiniciar"]
const PUERTA := 12 * 16.0

var n: Node2D


func before_each() -> void:
	n = (load("res://escenas/sala_cebolla.tscn") as PackedScene).instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)
	n.automatico = false


func after_each() -> void:
	for accion in ACCIONES:
		Input.action_release(accion)


func _pasos(veces: int) -> void:
	for i in veces:
		n._physics_process(1.0 / 60)


func _b() -> void:
	Input.action_press("saltar")
	_pasos(1)
	Input.action_release("saltar")
	_pasos(1)


## Rebeca, justo dentro de la sala: se cierra la puerta.
func _entra() -> void:
	n.partida.pos = Vector2(PUERTA + 16 + 20, 14 * 16)
	_pasos(1)


func _letrero() -> Label:
	return n.get_node("Frase")


func test_la_sala_se_abre_sin_errores_y_con_sus_textos() -> void:
	assert_eq(n.errores.size(), 0, str(n.errores))
	assert_not_null(n.partida.cebolla)
	assert_not_null(n.textos)
	assert_eq(n.partida.mapa.nombre, "La sala de la cebolla")
	for evento in [&"aviso", &"ataque", &"capa", &"paraguas", &"paraguas_roto"]:
		assert_true(n.voces.has(evento), "falta sonidos/%s.wav" % evento)


func test_al_cerrarse_la_puerta_habla_la_cebolla_y_b_la_calla() -> void:
	_entra()
	assert_true(n.partida.sala_cerrada)
	_pasos(1)
	assert_true(n._charla)
	assert_eq(n._frases.size(), 3)
	assert_eq(_letrero().text, "¡De aquí no pasa nadie!")
	assert_true(_letrero().visible)
	var x: float = n.partida.pos.x
	Input.action_press("derecha")
	_pasos(30)
	assert_eq(n.partida.pos.x, x, "no obedece mientras habla")
	Input.action_release("derecha")
	for i in 3:                            # completar la frase y pasar a la siguiente, tres veces
		_b()
		_b()
	assert_false(n._charla)
	assert_false(_letrero().visible)
	assert_eq(n.partida.cebolla.estado, Cebolla.Estado.AVISO)
	assert_gt(n.silabas, 0, "habla con sílabas")


func test_la_cebolla_habla_mas_grave_que_brote() -> void:
	assert_lt(n.voz_cebolla_hz.y, n.voz_hz.x + 1)
	_entra()
	_pasos(30)
	assert_gt(n.voces[&"brote"].pitch_scale, 0.0)
	assert_lt(n.voces[&"brote"].pitch_scale, n.voz_hz.x / n.voz_base_hz, "más grave que el tono más bajo de Brote")


func test_el_b_que_calla_a_la_cebolla_no_hace_saltar_a_nadie() -> void:
	_entra()
	_pasos(2)
	for i in 5:                            # tres frases: completar y pasar, menos el último B
		_b()
	assert_true(n._charla)
	Input.action_press("saltar")           # el último B, que se queda pulsado
	_pasos(1)
	assert_false(n._charla)
	_pasos(3)
	assert_true(n.partida.en_suelo, "sigue en el suelo con B pulsado")
	Input.action_release("saltar")


func test_al_volver_a_entrar_solo_dice_digo_fuera() -> void:
	_entra()
	_pasos(1)
	assert_eq(n._frases.size(), 3)
	n.partida.callar()
	n._charla = false
	n.partida.corazones = 1
	n.partida.pos = Vector2(29 * 16 + 8, 14 * 16)
	_pasos(1)
	assert_false(n.partida.sala_cerrada, "murió: puerta abierta")
	_entra()
	_pasos(1)
	assert_true(n._charla)
	assert_eq(n._frases, PackedStringArray(["Digo... ¡fuera!"]))


func test_la_camara_se_queda_quieta_en_la_sala() -> void:
	assert_ne(n.camara().x, 192.0)
	_entra()
	assert_eq(n.camara(), Vector2(192, 0))
	_pasos(60)
	assert_eq(n._vista, Vector2(192, 0), "ya ha llegado, con un movimiento suave")
	n.partida.pos.x += 30
	_pasos(5)
	assert_eq(n.camara(), Vector2(192, 0), "ni siguiendo al héroe")


func test_al_rendirse_dice_sus_frases_y_se_abre_la_salida() -> void:
	_entra()
	n.partida.callar()
	n._charla = false
	n.partida.cebolla.estado = Cebolla.Estado.RINDE
	_pasos(1)
	assert_true(n._charla)
	assert_eq(n._frases[0], "Vale. Me rindo. Pasad.")
	assert_false(n.partida.salida_abierta)
	for i in 3:
		_b()
		_b()
	assert_false(n._charla)
	assert_true(n.partida.salida_abierta)
	assert_eq(n.partida.cebolla.estado, Cebolla.Estado.RENDIDA)


func test_la_pausa_para_a_la_cebolla() -> void:
	_entra()
	_pasos(1)
	n.partida.callar()
	n._charla = false
	_pasos(5)
	var pasos: int = n.partida.cebolla.pasos
	Input.action_press("pausa")
	_pasos(1)
	Input.action_release("pausa")
	_pasos(30)
	assert_eq(n.partida.cebolla.pasos, pasos, "en pausa no corre su reloj")


func test_los_sobrinos_acaban_con_fin() -> void:
	n.partida.pos = Vector2(36.2 * 16, 14 * 16)
	n.partida.salida_abierta = true
	Input.action_press("derecha")
	_pasos(120)
	Input.action_release("derecha")
	assert_true(n.partida.fin)
	for i in 1500:                         # hablan, se sientan, sale la consola
		if n._cierre == n.Cierre.PANTALLA:
			break
		_b()
	assert_eq(n._cierre, n.Cierre.PANTALLA)
	assert_string_contains(n.get_node("Aviso").text, "FIN")


func test_el_dibujo_con_cajas_no_da_errores() -> void:
	_entra()
	_pasos(1)
	n.partida.callar()
	n._charla = false
	for ataque in [&"onda", &"rama", &"aros"]:
		n.partida.cebolla.ataque = ataque
		n.partida.cebolla.estado = Cebolla.Estado.AVISO
		n.notification(CanvasItem.NOTIFICATION_DRAW)
		n.partida.cebolla.lanzar(ataque)
		n.notification(CanvasItem.NOTIFICATION_DRAW)
	for estado in [Cebolla.Estado.BOSTEZO, Cebolla.Estado.HERIDA, Cebolla.Estado.RINDE, Cebolla.Estado.RENDIDA]:
		n.partida.cebolla.estado = estado
		n.notification(CanvasItem.NOTIFICATION_DRAW)
	n.partida.paraguas = true
	assert_eq(n.piezas_del_marcador().filter(func(p: Array) -> bool: return p[0] == "paraguas").size(), 1)
	assert_true(true)
