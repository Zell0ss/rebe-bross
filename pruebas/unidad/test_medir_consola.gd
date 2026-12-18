extends GutTest
## D31: «-- --medir» rejuega la grabación del N1 en la consola y escribe los fps; sin ella no hay «antes» que repetir.


func _nivel() -> Node2D:
	var n: Node2D = (load("res://escenas/nivel1.tscn") as PackedScene).instantiate()
	add_child_autofree(n)
	n.set_physics_process(false)
	n.automatico = false
	return n


func test_la_medida_da_los_botones_de_la_grabacion_paso_a_paso() -> void:
	var n := _nivel()
	n.poner_medida("2 d\n1 ds\n1 i")
	assert_false(n.medida_acabada())
	var a: Entrada = n.leer_entrada()
	assert_eq(a.direccion, 1)
	assert_false(a.saltar)
	n.leer_entrada()
	var c: Entrada = n.leer_entrada()
	assert_eq(c.direccion, 1)
	assert_true(c.saltar)
	assert_false(n.medida_acabada())
	assert_eq(n.leer_entrada().direccion, -1)
	assert_true(n.medida_acabada())


func test_sin_medida_no_hay_medida_acabada() -> void:
	assert_false(_nivel().medida_acabada())


func test_la_grabacion_del_n1_viaja_en_el_paquete() -> void:
	var preset := ConfigFile.new()
	assert_eq(preset.load("res://export_presets.cfg"), OK)
	assert_true("pruebas/recorridos/N1.txt" in str(preset.get_value("preset.0", "include_filter")))


func test_el_paquete_lleva_solo_la_grabacion_del_n1_y_ninguna_prueba() -> void:
	var preset := ConfigFile.new()
	assert_eq(preset.load("res://export_presets.cfg"), OK)
	var fuera := str(preset.get_value("preset.0", "exclude_filter")).split(",", false)
	var excluida := func(ruta: String) -> bool:
		for patron in fuera:
			if ruta.match(patron.strip_edges()):
				return true
		return false
	assert_false(excluida.call("pruebas/recorridos/N1.txt"))
	for ruta in ["pruebas/unidad/test_reglas.gd", "pruebas/smoke/README.md", "pruebas/recorridos/N1.guion", "pruebas/recorridos/N2.txt", "pruebas/recorridos/N3.txt", "pruebas/recorridos/cebolla.txt"]:
		assert_true(excluida.call(ruta), ruta)
