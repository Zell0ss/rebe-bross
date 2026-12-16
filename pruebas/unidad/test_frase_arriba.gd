extends GutTest
## Anexo de H4, lote 1: la frase sale arriba y no tapa a quien habla ni a quien escucha.

const ESCENAS := ["gimnasio", "nivel1", "nivel2", "nivel3", "sala_cebolla"]


func _escena(nombre: String) -> Node2D:
	var n: Node2D = (load("res://escenas/%s.tscn" % nombre) as PackedScene).instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)
	n.automatico = false
	return n


func _pasos(n: Node2D, veces: int) -> void:
	for i in veces:
		n._physics_process(1.0 / 60)


## Dónde cae en pantalla un dibujo apoyado en esos pies.
func _apoyado(n: Node2D, sprite: String, pies: Vector2) -> Rect2:
	var textura: Texture2D = n.sprites.textura(sprite, "quieto", 0)
	assert_not_null(textura, sprite)
	var medida := textura.get_size()
	return Rect2(n.esquina_apoyada(medida, pies) - n._vista, medida)


func _frase(n: Node2D) -> Rect2:
	return (n.get_node("Frase") as Label).get_rect()


func test_en_las_cinco_escenas_va_justo_debajo_del_marcador() -> void:
	for nombre in ESCENAS:
		var n := _escena(nombre)
		var marcador: Label = n.get_node("Marcador")
		assert_between(_frase(n).position.y, marcador.get_rect().end.y, marcador.get_rect().end.y + 8, nombre)


func test_mientras_habla_la_cebolla_no_tapa_ni_al_heroe_ni_a_ella() -> void:
	var n := _escena("sala_cebolla")
	n.partida.pos = Vector2(12 * 16 + 16 + 20, 14 * 16)
	_pasos(n, 2)
	assert_true(n._charla)
	_pasos(n, 120)                          # la cámara ya está en la sala
	var dibujo: Array = n.dibujo_de_cebolla()
	assert_false(dibujo.is_empty())
	var textura: Texture2D = n.sprites.textura(dibujo[0], dibujo[1], 0)
	assert_not_null(textura)
	var cebolla := Rect2(n.esquina_de_cebolla() - n._vista, textura.get_size())
	assert_false(_frase(n).intersects(cebolla), "cebolla %s, frase %s" % [cebolla, _frase(n)])
	var heroe := _apoyado(n, "rebe", n.partida.pos)
	assert_false(_frase(n).intersects(heroe), "Rebeca %s, frase %s" % [heroe, _frase(n)])


func test_en_el_cierre_de_brote_no_tapa_ni_al_heroe_ni_a_brote() -> void:
	var n := _escena("nivel1")
	var m: Mapa = n.partida.mapa
	n.partida.pos = Vector2((m.brote.x + 0.5) * 16, (m.brote.y + 1) * 16)
	_pasos(n, 180)
	assert_eq(n._cierre, 1)                 # Cierre.FRASES
	var brote := _apoyado(n, "brote", n._pies(m.brote))
	assert_false(_frase(n).intersects(brote), "Brote %s, frase %s" % [brote, _frase(n)])
	var heroe := _apoyado(n, "rebe", n.partida.pos)
	assert_false(_frase(n).intersects(heroe), "Rebeca %s, frase %s" % [heroe, _frase(n)])


func test_con_el_paraguas_el_nombre_se_aparta_y_sin_el_vuelve() -> void:
	var n := _escena("nivel1")
	var marcador: Label = n.get_node("Marcador")
	var sin := marcador.position.x
	n.partida.paraguas = true
	n._escribir()
	var icono: Array = n.piezas_del_marcador().filter(func(p: Array) -> bool: return p[0] == "paraguas")[0]
	assert_gt(marcador.position.x, icono[2].x + 12, "el icono mide 12")
	n.partida.paraguas = false
	n._escribir()
	assert_eq(marcador.position.x, sin)
