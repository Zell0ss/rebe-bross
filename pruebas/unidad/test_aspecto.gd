extends GutTest
## D29 (H5): dos aspectos para los héroes, clásico y nuevo. Se elige en la portada y se guarda aparte de la partida.

const RUTA := "user://prueba_aspecto.cfg"
const CFG := "res://mundo/animaciones.cfg"
const CFG_COJA := "user://prueba_animaciones_cojas.cfg"
const ACCIONES := ["saltar", "carga", "pausa", "izquierda", "derecha", "arriba", "abajo"]

var juego: Node2D


func before_each() -> void:
	Guardado.borrar(RUTA)
	juego = load("res://escenas/juego.tscn").instantiate()
	juego.ruta_guardado = RUTA


func after_each() -> void:
	Guardado.borrar(RUTA)
	Guardado.borrar(CFG_COJA)
	for accion in ACCIONES:
		Input.action_release(accion)


func _abre() -> void:
	juego.automatico = false
	add_child_autofree(juego)
	juego.set_physics_process(false)
	juego.nivel.set_physics_process(false)


func _pulsa(accion: String) -> void:
	for pulsado in [true, false]:
		if pulsado:
			Input.action_press(accion)
		else:
			Input.action_release(accion)
		juego._physics_process(1.0 / 60)


func _guardado_con(acabado: int, aspecto := "clasico") -> void:
	var g := Guardado.new()
	for nivel in range(1, acabado + 1):
		var cosas: Array[bool] = [true, false, false]
		g.apuntar(nivel, cosas)
	g.aspecto = aspecto
	g.escribir(RUTA)


func _de(sprites: Sprites, quien: String) -> String:
	return sprites.textura(quien, "quieto").resource_path


# --- Los dibujos ---

func test_con_nuevo_los_heroes_salen_de_nuevo_y_con_clasico_como_siempre() -> void:
	var clasico := Sprites.desde_archivo(CFG)
	var nuevo := Sprites.desde_archivo(CFG, "nuevo")
	assert_eq(_de(clasico, "rebe"), "res://sprites/personajes/rebe/rebe_quieto_1.png")
	assert_eq(_de(nuevo, "rebe"), "res://sprites/personajes/nuevo/rebe/rebe_quieto_1.png")
	assert_eq(_de(nuevo, "josem"), "res://sprites/personajes/nuevo/josem/josem_quieto_1.png")
	assert_eq(nuevo.errores, [] as Array[String])
	assert_eq(_de(nuevo, "brote"), _de(clasico, "brote"), "los demás, igual")


func test_el_aspecto_nuevo_esta_completo() -> void:
	assert_eq(Sprites.faltan_del_aspecto_nuevo(CFG), [] as Array[String])


func test_si_al_nuevo_le_falta_un_fichero_se_dice_cual() -> void:
	_cfg_coja()
	var faltan := Sprites.faltan_del_aspecto_nuevo(CFG_COJA)
	assert_eq(faltan.size(), 1)
	assert_string_contains(faltan[0], "nuevo/rebe/rebe_salto_2.png")


func _cfg_coja() -> void:
	var c := ConfigFile.new()
	assert_eq(c.load(CFG), OK)
	c.set_value("rebe", "salto", [2, 0])          # el segundo fotograma no existe
	c.save(CFG_COJA)


# --- Lo que se guarda ---

func test_un_guardado_del_25_sigue_valiendo() -> void:
	var f := FileAccess.open(RUTA, FileAccess.WRITE)
	f.store_string("[partida]\nacabado=2\n\n[preferencias]\nmusica=false\n\n[cosas]\nnivel1=Array[bool]([true, false, false])\n")
	f.close()
	var g := Guardado.leer(RUTA)
	assert_eq(g.errores, PackedStringArray())
	assert_eq(g.acabado, 2)
	assert_false(g.musica)
	assert_eq(g.cogidas[1], [true, false, false] as Array[bool])
	assert_eq(g.aspecto, "clasico")


func test_un_aspecto_raro_es_clasico() -> void:
	for raro: Variant in ["azul", 3, true]:
		var c := ConfigFile.new()
		c.set_value("partida", "acabado", 1)
		c.set_value("preferencias", "aspecto", raro)
		c.save(RUTA)
		var g := Guardado.leer(RUTA)
		assert_eq(g.aspecto, "clasico", str(raro))
		assert_eq(g.errores, PackedStringArray())


func test_el_aspecto_sobrevive_a_cerrar_y_a_empezar_de_cero() -> void:
	_guardado_con(2, "nuevo")
	var g := Guardado.leer(RUTA)
	assert_eq(g.aspecto, "nuevo")
	g.empezar_de_cero()
	g.escribir(RUTA)
	assert_eq(Guardado.leer(RUTA).aspecto, "nuevo")


# --- La portada ---

func test_arriba_y_abajo_cambian_de_fila_y_los_lados_solo_la_suya() -> void:
	_guardado_con(1)
	_abre()
	var p: Node2D = juego.portada
	assert_eq(p.texto(), "> Seguir <     Empezar de cero  ")
	assert_eq(p.texto_aspecto(), "Aspecto:   Clásico  ")
	_pulsa("abajo")
	assert_eq(p.texto_aspecto(), "Aspecto: < Clásico >")
	_pulsa("derecha")
	assert_eq(p.texto_aspecto(), "Aspecto: < Nuevo >")
	assert_eq(p.opcion, 0, "la fila de arriba no se toca")
	assert_eq(Guardado.leer(RUTA).aspecto, "nuevo", "se guarda al cambiar")
	assert_string_contains(_de(juego.nivel.sprites, "rebe"), "/nuevo/")
	_pulsa("izquierda")
	assert_eq(Guardado.leer(RUTA).aspecto, "clasico")
	assert_false("/nuevo/" in _de(juego.nivel.sprites, "rebe"))
	_pulsa("arriba")
	_pulsa("derecha")
	assert_eq(p.opcion, 1)
	assert_eq(p.texto_aspecto(), "Aspecto:   Clásico  ")


func test_en_la_fila_del_aspecto_a_no_elige() -> void:
	_guardado_con(1)
	_abre()
	_pulsa("abajo")
	_pulsa("carga")
	assert_true(juego.portada.visible)


func test_sin_partida_tambien_sale_la_fila_y_b_empieza() -> void:
	_abre()
	assert_eq(juego.portada.texto(), "Pulsa B")
	_pulsa("abajo")
	_pulsa("derecha")
	assert_eq(Guardado.leer(RUTA).aspecto, "nuevo")
	_pulsa("saltar")
	assert_false(juego.portada.visible)


func test_el_aspecto_guardado_llega_al_nivel_y_a_los_siguientes() -> void:
	_guardado_con(1, "nuevo")
	_abre()
	assert_string_contains(_de(juego.nivel.sprites, "rebe"), "/nuevo/")
	_pulsa("carga")
	assert_eq(juego.numero, 2)
	assert_string_contains(_de(juego.nivel.sprites, "josem"), "/nuevo/")


func test_sin_el_nuevo_completo_no_hay_fila() -> void:
	_cfg_coja()
	_guardado_con(1, "nuevo")
	juego.get_node("Portada").ruta_aspecto = CFG_COJA
	_abre()
	assert_eq(juego.portada.texto_aspecto(), "")
	_pulsa("abajo")
	_pulsa("derecha")
	assert_eq(juego.portada.opcion, 1, "no hay segunda fila")
	assert_false("/nuevo/" in _de(juego.nivel.sprites, "rebe"), "se juega con el clásico")


func test_el_paquete_no_lleva_el_retoque_y_si_el_aspecto_nuevo() -> void:
	var preset := ConfigFile.new()
	assert_eq(preset.load("res://export_presets.cfg"), OK)
	var fuera := str(preset.get_value("preset.0", "exclude_filter")).split(",", false)
	var excluida := func(ruta: String) -> bool:
		for patron in fuera:
			if ruta.match(patron.strip_edges()):
				return true
		return false
	assert_true(excluida.call("sprites/personajes/nuevo/retoque/capa_rebe_salto_1.png"))
	assert_false(excluida.call("sprites/personajes/nuevo/rebe/rebe_salto_1.png"))
	assert_false(excluida.call("sprites/personajes/nuevo/josem/josem_quieto_1.png"))
