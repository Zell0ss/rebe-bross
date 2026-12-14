class_name Textos extends RefCounted
## Lo que dice Brote: una línea «clave: frase». Las de «cosas n» dependen de las cosas perdidas que se lleven.

const LETRAS_MAXIMAS := 30
const CLAVE_FRASE := "frase"
const CLAVE_COSAS := "cosas"
const CLAVE_FINAL := "final"

var finales: PackedStringArray              # las líneas de la pantalla final
var errores: PackedStringArray

var _fijas: PackedStringArray
var _segun_cosas := {}                      # número de cosas -> frase


static func desde_archivo(ruta: String) -> Textos:
	var archivo := FileAccess.open(ruta, FileAccess.READ)
	if archivo == null:
		var t := Textos.new()
		t.errores.append("no se puede abrir %s: %s" % [ruta, error_string(FileAccess.get_open_error())])
		return t
	return desde_texto(archivo.get_as_text())


static func desde_texto(texto: String) -> Textos:
	var t := Textos.new()
	var lineas := texto.replace("\r\n", "\n").split("\n")
	for i in lineas.size():
		var linea := lineas[i].strip_edges()
		if not (linea.is_empty() or linea.begins_with(";")):
			t._leer(linea, i + 1)
	return t


## Las frases, en orden, para quien llega con `cosas` cosas recogidas.
func frases(cosas: int) -> PackedStringArray:
	var lista := _fijas.duplicate()
	if _segun_cosas.has(cosas):
		lista.append(_segun_cosas[cosas])
	return lista


func _leer(linea: String, numero: int) -> void:
	var corte := linea.find(":")
	var clave := linea.substr(0, maxi(corte, 0)).strip_edges()
	var frase := linea.substr(corte + 1).strip_edges()
	var partes := clave.split(" ", false)
	var es_cosas := partes.size() == 2 and partes[0] == CLAVE_COSAS and partes[1].is_valid_int()
	if not (clave == CLAVE_FRASE or clave == CLAVE_FINAL or es_cosas):
		errores.append("linea %d: clave desconocida «%s»" % [numero, clave])
	elif frase.length() > LETRAS_MAXIMAS:
		errores.append("linea %d: la frase tiene %d letras y caben %d" % [numero, frase.length(), LETRAS_MAXIMAS])
	elif clave == CLAVE_FRASE:
		_fijas.append(frase)
	elif clave == CLAVE_FINAL:
		finales.append(frase)
	else:
		_segun_cosas[int(partes[1])] = frase
