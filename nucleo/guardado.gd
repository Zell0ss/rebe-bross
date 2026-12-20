class_name Guardado extends RefCounted
## Por dónde va la partida: el último nivel acabado y las cosas perdidas que se han recogido alguna vez.

const NIVELES := 3
const SECCION := "partida"
const CLAVE_ACABADO := "acabado"
const SECCION_COSAS := "cosas"
const CLAVE_NIVEL := "nivel%d"
const SECCION_PREFERENCIAS := "preferencias"   # lo que se elige, aparte de la partida (D30)
const CLAVE_MUSICA := "musica"
const CLAVE_ASPECTO := "aspecto"
const ASPECTOS := ["clasico", "nuevo"]

var acabado: int                            # de 0 (ninguno) a NIVELES
var cogidas: Dictionary                     # nivel -> Array[bool], en el orden de mapa.cosas
var musica := true                          # suena la música; una preferencia, no de la partida
var aspecto := "clasico"                     # de los héroes (D29): otra preferencia
var errores: PackedStringArray              # vacío si se leyó bien o no había fichero


## Sin fichero, vacío. Con uno que no se entiende, vacío también y con su error: el juego empieza de cero.
static func leer(ruta: String) -> Guardado:
	var g := Guardado.new()
	if not FileAccess.file_exists(ruta):
		return g
	var error := g._leer(ruta)
	if not error.is_empty():
		var eligio := g                         # la partida está mal, no lo que se eligió
		g = Guardado.new()
		g.musica = eligio.musica
		g.aspecto = eligio.aspecto
		g.errores.append("%s: %s" % [ruta, error])
		printerr("GUARDADO ", g.errores[0])
	return g


## Vacío si se ha leído entero.
func _leer(ruta: String) -> String:
	var archivo := ConfigFile.new()
	var error := archivo.load(ruta)
	if error != OK:
		return "no se puede leer: " + error_string(error)
	var quiere: Variant = archivo.get_value(SECCION_PREFERENCIAS, CLAVE_MUSICA, true)   # raro: sí
	musica = quiere if typeof(quiere) == TYPE_BOOL else true
	var cual: Variant = archivo.get_value(SECCION_PREFERENCIAS, CLAVE_ASPECTO, "clasico")
	aspecto = cual if typeof(cual) == TYPE_STRING and cual in ASPECTOS else "clasico"
	if not archivo.has_section_key(SECCION, CLAVE_ACABADO):
		return "falta " + CLAVE_ACABADO
	var valor: Variant = archivo.get_value(SECCION, CLAVE_ACABADO)
	if typeof(valor) != TYPE_INT or valor < 0 or valor > NIVELES:
		return "acabado tiene que ser un numero de 0 a %d" % NIVELES
	acabado = valor
	for nivel in range(1, NIVELES + 1):
		var clave := CLAVE_NIVEL % nivel
		if not archivo.has_section_key(SECCION_COSAS, clave):
			continue
		var lista: Variant = archivo.get_value(SECCION_COSAS, clave)
		if typeof(lista) != TYPE_ARRAY or not lista.all(func(x: Variant) -> bool: return typeof(x) == TYPE_BOOL):
			return "%s tiene que ser una lista de true y false" % clave
		var bools: Array[bool] = []
		bools.assign(lista)
		cogidas[nivel] = bools
	return ""


## Se ha acabado `nivel` con esas cosas recogidas. Lo recogido una vez se queda.
func apuntar(nivel: int, cogidas_del_nivel: Array[bool]) -> void:
	acabado = maxi(acabado, nivel)
	var suma: Array[bool] = cogidas_del_nivel.duplicate()
	var antes: Array = cogidas.get(nivel, [])
	for i in mini(antes.size(), suma.size()):
		suma[i] = suma[i] or antes[i]
	cogidas[nivel] = suma


func escribir(ruta: String) -> Error:
	var archivo := ConfigFile.new()
	archivo.set_value(SECCION, CLAVE_ACABADO, acabado)
	archivo.set_value(SECCION_PREFERENCIAS, CLAVE_MUSICA, musica)
	archivo.set_value(SECCION_PREFERENCIAS, CLAVE_ASPECTO, aspecto)
	for nivel in cogidas:
		archivo.set_value(SECCION_COSAS, CLAVE_NIVEL % nivel, cogidas[nivel])
	return archivo.save(ruta)


## «Empezar de cero»: la partida a cero y las preferencias, como estaban.
func empezar_de_cero() -> void:
	acabado = 0
	cogidas = {}


static func borrar(ruta: String) -> void:
	if FileAccess.file_exists(ruta):
		DirAccess.remove_absolute(ruta)
