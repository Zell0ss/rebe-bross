class_name Mapa extends RefCounted
## Lee y valida un mapa de texto (D16). No cambia después de leerse: lo que se rompe lo apunta Partida.

const TILE := 16
const ANCHO_MINIMO := 20
const ALTO_MINIMO := 15

const AIRE := "."
const SUELO := "#"
const CARAMELO := "~"
const BIZCOCHO := "%"
const INICIO := "R"
const CROISSANT := "C"
const TERRENO := AIRE + SUELO + CARAMELO + BIZCOCHO

var nombre: String
var ancho: int
var alto: int
var inicio: Vector2i                # celda de la R
var croissants: Array[Vector2i]     # celdas de las C
var filas: PackedStringArray        # sin R ni C: ahí queda "."
var errores: PackedStringArray      # vacío = mapa válido


static func desde_archivo(ruta: String) -> Mapa:
	var archivo := FileAccess.open(ruta, FileAccess.READ)
	if archivo == null:
		var m := Mapa.new()
		m.errores.append("no se puede abrir %s: %s" % [ruta, error_string(FileAccess.get_open_error())])
		return m
	return desde_texto(archivo.get_as_text())


static func desde_texto(texto: String) -> Mapa:
	var m := Mapa.new()
	var lineas := texto.replace("\r\n", "\n").split("\n")
	while not lineas.is_empty() and lineas[-1].strip_edges().is_empty():
		lineas.remove_at(lineas.size() - 1)
	var primera := m._leer_cabecera(lineas)
	if primera < 0:
		m.errores.append("falta la linea «mapa:»")
		return m
	m._leer_filas(lineas, primera)
	return m


func celda(x: int, y: int) -> String:
	if x < 0 or x >= ancho:
		return SUELO
	if y < 0:
		return AIRE
	if y >= alto:
		return CARAMELO
	return filas[y][x]


## Devuelve el índice de la primera fila del mapa, o -1 si no hay «mapa:».
func _leer_cabecera(lineas: PackedStringArray) -> int:
	for i in lineas.size():
		var linea := lineas[i].strip_edges()
		if linea.is_empty() or linea.begins_with(";"):
			continue
		if linea == "mapa:":
			return i + 1
		var clave := linea.get_slice(":", 0).strip_edges()
		if clave == "nombre" and ":" in linea:
			nombre = linea.substr(linea.find(":") + 1).strip_edges()
		else:
			errores.append("linea %d, columna 1: no se entiende «%s»" % [i + 1, linea])
	return -1


func _leer_filas(lineas: PackedStringArray, primera: int) -> void:
	alto = lineas.size() - primera
	ancho = lineas[primera].length() if alto > 0 else 0
	if ancho < ANCHO_MINIMO or alto < ALTO_MINIMO:
		errores.append("el mapa mide %dx%d y el minimo es %dx%d" % [ancho, alto, ANCHO_MINIMO, ALTO_MINIMO])
	var inicios: Array[Vector2i] = []
	for y in alto:
		var linea := lineas[primera + y]
		if linea.length() != ancho:
			errores.append("linea %d, columna %d: la fila mide %d y la primera, %d" % [
				primera + y + 1, mini(linea.length(), ancho) + 1, linea.length(), ancho])
		var fila := ""
		for x in ancho:
			var letra := linea[x] if x < linea.length() else AIRE
			if letra == INICIO:
				inicios.append(Vector2i(x, y))
			elif letra == CROISSANT:
				croissants.append(Vector2i(x, y))
			elif not letra in TERRENO:
				errores.append("linea %d, columna %d: simbolo desconocido «%s»" % [primera + y + 1, x + 1, letra])
			fila += letra if letra in TERRENO else AIRE
		filas.append(fila)
	if inicios.is_empty():
		errores.append("falta la R de inicio")
	else:
		inicio = inicios[0]
	for sobra in inicios.slice(1):
		errores.append("linea %d, columna %d: hay mas de una R" % [primera + sobra.y + 1, sobra.x + 1])
	for c in inicios + croissants:
		if celda(c.x, c.y + 1) != SUELO:
			errores.append("linea %d, columna %d: debajo tiene que haber suelo (#)" % [primera + c.y + 1, c.x + 1])
