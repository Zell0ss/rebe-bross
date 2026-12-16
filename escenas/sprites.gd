class_name Sprites
extends RefCounted
## Los dibujos del juego, como los describe mundo/animaciones.cfg (D22).
## Se cargan todos al abrir. Lo que falte se apunta en errores y la escena pinta su caja.

const CARPETA := "res://sprites/"
const PASOS_POR_SEGUNDO := 60.0
const SOLO := "solo"   # la animación de quien no tiene más que una: sus ficheros son <sprite>_<n>.png

var errores: Array[String] = []

var _texturas := {}    # "sprite/animacion" -> Array de Texture2D
var _velocidad := {}   # "sprite/animacion" -> fotogramas por segundo


static func desde_archivo(ruta: String) -> Sprites:
	var s := Sprites.new()
	var c := ConfigFile.new()
	if c.load(ruta) != OK:
		s.errores.append("no se puede leer %s" % ruta)
		return s
	for sprite in c.get_sections():
		var carpeta := CARPETA.path_join(str(c.get_value(sprite, "carpeta", "")))
		for animacion in c.get_section_keys(sprite):
			if animacion != "carpeta":
				s._cargar(carpeta, sprite, animacion, c.get_value(sprite, animacion))
	return s


func tiene(sprite: String, animacion: String) -> bool:
	return _texturas.has(sprite + "/" + animacion)


func fotogramas(sprite: String, animacion: String) -> int:
	return _texturas.get(sprite + "/" + animacion, []).size()


## El fotograma (desde 0) que toca a los «pasos» de juego de haber empezado.
func fotograma(sprite: String, animacion: String, pasos: int) -> int:
	var total := fotogramas(sprite, animacion)
	if total == 0:
		return 0
	var velocidad: float = _velocidad[sprite + "/" + animacion]
	return int(pasos * velocidad / PASOS_POR_SEGUNDO) % total


## Fotogramas por segundo; 0 si no se anima sola o no está.
func velocidad(sprite: String, animacion: String) -> float:
	return _velocidad.get(sprite + "/" + animacion, 0.0)


func textura(sprite: String, animacion: String, n := 0) -> Texture2D:
	var lista: Array = _texturas.get(sprite + "/" + animacion, [])
	return lista[n] if n >= 0 and n < lista.size() else null


## Una animacion entra entera o no entra: con un hueco saldria parpadeando.
func _cargar(carpeta: String, sprite: String, animacion: String, valor: Variant) -> void:
	var nombre := "%s/%s" % [sprite, animacion]
	if not (valor is Array and valor.size() == 2 and int(valor[0]) >= 1):
		errores.append("%s: se esperaba [fotogramas, por segundo]" % nombre)
		return
	var total := int(valor[0])
	var lista: Array[Texture2D] = []
	var base := sprite if animacion == SOLO else "%s_%s" % [sprite, animacion]
	for n in total:
		var ruta := carpeta.path_join("%s_%d.png" % [base, n + 1])
		if total == 1 and not ResourceLoader.exists(ruta):
			ruta = carpeta.path_join(base + ".png")
		if not ResourceLoader.exists(ruta):
			errores.append("%s: falta %s" % [nombre, ruta])
			return
		lista.append(load(ruta))
	_texturas[nombre] = lista
	_velocidad[nombre] = float(valor[1])
