extends GutTest
## Un número imposible se avisa por su nombre, y el .tres enseña todo lo que se puede tocar.

const RUTA := "res://mundo/parametros.tres"


func _campos() -> Array[String]:
	var nombres: Array[String] = []
	for propiedad in Parametros.new().get_property_list():
		if propiedad.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and propiedad.usage & PROPERTY_USAGE_STORAGE:
			nombres.append(propiedad.name)
	return nombres


func test_los_valores_de_partida_valen() -> void:
	assert_eq(Parametros.new().errores().size(), 0, str(Parametros.new().errores()))


func test_un_numero_a_cero_se_avisa_por_su_nombre() -> void:
	for campo in ["tiempo_subida", "duracion_carga", "velocidad", "corazones"]:
		_comprueba_que_avisa(campo, 0)


func test_ningun_numero_puede_ser_negativo() -> void:
	for campo in _campos():
		if campo != "rebote_devuelve_segundo_salto":
			_comprueba_que_avisa(campo, -1)


func test_nada_puede_avanzar_un_tile_entero_en_un_paso() -> void:
	for campo in ["velocidad", "caida_maxima", "velocidad_croissant", "recorrido_carga", "altura_salto", "altura_rebote",
			"velocidad_tarta", "recorrido_empuje"]:
		_comprueba_que_avisa(campo, 1000)


func test_el_tres_no_tiene_errores() -> void:
	var p := load(RUTA) as Parametros
	assert_not_null(p)
	if p:
		assert_eq(p.errores().size(), 0, str(p.errores()))


## Godot omite al guardar los valores iguales al de por defecto, y el claudesigner no los vería.
func test_el_tres_lleva_escritos_todos_los_campos() -> void:
	var texto := FileAccess.get_file_as_string(RUTA)
	assert_gt(_campos().size(), 0)
	for campo in _campos():
		assert_string_contains(texto, "\n%s = " % campo)


func _comprueba_que_avisa(campo: String, valor: float) -> void:
	var p := Parametros.new()
	p.set(campo, valor)
	var errores := p.errores()
	assert_eq(errores.size(), 1, campo)
	assert_string_contains("".join(errores), campo)
