extends SceneTree
## Imprime lo que sube, cruza y embiste cada héroe con los números de mundo/parametros.tres.
##   <godot> --headless --path . -s herramientas/medir.gd

const RUTA := "res://mundo/parametros.tres"
const ALTURA_TOPE := 20
const HUECOS := [2, 12]
const PASOS_MAXIMOS := 600                  # ninguna carga razonable dura 10 segundos


func _init() -> void:
	var p := load(RUTA) as Parametros
	var errores := p.errores() if p else PackedStringArray(["no se puede leer " + RUTA])
	if not errores.is_empty():
		printerr("\n".join(errores))
		quit(1)
		return
	var carga := _recorrido_carga(p)
	if carga < 0:
		printerr("la carga no acaba en %d pasos" % PASOS_MAXIMOS)
		quit(1)
		return
	print("%-22s %6s %6s" % ["", "Josem", "Rebeca"])
	_fila("altura maxima (tiles)", p, _altura_maxima)
	for tiles in range(HUECOS[0], HUECOS[1] + 1):
		_fila("ventana hueco de %d" % tiles, p, Medidor.ventana_hueco.bind(tiles))
	print("%-22s %6.2f %6s" % ["carga (tiles)", carga, "-"])
	quit()


func _fila(titulo: String, p: Parametros, medida: Callable) -> void:
	print("%-22s %6d %6d" % [titulo, medida.call(p, Partida.Heroe.JOSEM), medida.call(p, Partida.Heroe.REBECA)])


func _altura_maxima(p: Parametros, heroe: int) -> int:
	var tiles := 0
	while tiles < ALTURA_TOPE and Medidor.sube(p, heroe, tiles + 1):
		tiles += 1
	return tiles


## En tiles, o -1 si la carga no acaba.
func _recorrido_carga(p: Parametros) -> float:
	var largo := ceili(p.recorrido_carga) + Mapa.ANCHO_MINIMO
	var filas := PackedStringArray()
	for y in Mapa.ALTO_MINIMO:
		filas.append(("#" if y == Mapa.ALTO_MINIMO - 1 else ".").repeat(largo))
	filas[Mapa.ALTO_MINIMO - 2] = "R" + ".".repeat(largo - 1)
	var s := Partida.new(Mapa.desde_texto("mapa:\n" + "\n".join(filas)), p)
	s.heroe = Partida.Heroe.JOSEM
	var desde := s.pos.x
	s.paso(Entrada.de(1, false, true))
	for i in PASOS_MAXIMOS:
		if not s.cargando:
			return (s.pos.x - desde) / Mapa.TILE
		s.paso(Entrada.new())
	return -1.0
