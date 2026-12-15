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
const COSA := "O"
const BANCO := "B"
const BROTE := "F"
const TARTA := "T"
const GALLETA := "G"
const PARAGUAS := "P"
const PUERTA_SALA := "|"
const CEBOLLA := "K"
const PUERTA_SALIDA := "X"
const SOBRINOS := "S"
const HOJALDRE := "H"                       # terreno: aguanta 0,6 s y cae
const DONUT := "D"
const MARCA := "*"                          # fin de la ruta lenta del donut a su izquierda
const MARCA_RAPIDA := "!"                   # fin de la ruta rápida
const COLUMNAS_SALA := 20                   # de la columna de | a la de X, ambas incluidas
const CARTELES := "0123"
const OBJETOS := INICIO + CROISSANT + COSA + BANCO + BROTE + TARTA + GALLETA + CARTELES \
		+ PARAGUAS + PUERTA_SALA + CEBOLLA + PUERTA_SALIDA + SOBRINOS + DONUT + MARCA + MARCA_RAPIDA
const VECINAS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const NINGUNA := Vector2i(-1, -1)
const TERRENO := AIRE + SUELO + CARAMELO + BIZCOCHO + HOJALDRE

var nombre: String
var ancho: int
var alto: int
var inicio: Vector2i                # celda de la R
var croissants: Array[Vector2i]     # celdas de las C
var carteles: Dictionary            # celda -> número, de 0 a 3
var cosas: Array[Vector2i]          # cosas perdidas, de izquierda a derecha
var bancos: Array[Vector2i]
var tartas: Array[Rect2i]           # un rectángulo de celdas por pieza
var galletas: Array[Rect2i]
var brote := NINGUNA
var sobrinos := NINGUNA             # S: acaban el nivel como Brote
var paraguas := NINGUNA             # P
var cebolla := NINGUNA              # K: la celda de sus pies
var puerta_sala: Array[Vector2i]    # |: aire hasta que se cierra
var puerta_salida: Array[Vector2i]  # X: sólida hasta que la cebolla se rinde
var hojaldres: Array[Vector2i]      # H, por filas
var donuts: Array[Vector2i]         # D, por filas
var columnas: Array                 # de Array[Vector2i]: D apiladas, de abajo arriba (las sueltas, de una)
var filas: PackedStringArray        # solo terreno: donde había otra letra queda "."
var errores: PackedStringArray      # vacío = mapa válido

var _destinos := {}                 # celda del donut -> celda de su marca
var _rapidos := {}                  # celda del donut -> true si su marca es !
var _primera_linea: int             # línea del archivo donde está la fila 0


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
	_primera_linea = primera + 1
	alto = lineas.size() - primera
	ancho = lineas[primera].length() if alto > 0 else 0
	if ancho < ANCHO_MINIMO or alto < ALTO_MINIMO:
		errores.append("el mapa mide %dx%d y el minimo es %dx%d" % [ancho, alto, ANCHO_MINIMO, ALTO_MINIMO])
	var objetos := {}                       # letra -> celdas, por filas
	for letra in OBJETOS:
		objetos[letra] = [] as Array[Vector2i]
	for y in alto:
		var linea := lineas[primera + y]
		if linea.length() != ancho:
			_error(Vector2i(mini(linea.length(), ancho), y), "la fila mide %d y la primera, %d" % [linea.length(), ancho])
		var fila := ""
		for x in ancho:
			var letra := linea[x] if x < linea.length() else AIRE
			if letra == HOJALDRE:
				hojaldres.append(Vector2i(x, y))
			if letra in OBJETOS:
				objetos[letra].append(Vector2i(x, y))
			elif not letra in TERRENO:
				_error(Vector2i(x, y), "simbolo desconocido «%s»" % letra)
			fila += letra if letra in TERRENO else AIRE
		filas.append(fila)
	_colocar_objetos(objetos)


func _colocar_objetos(objetos: Dictionary) -> void:
	if objetos[INICIO].is_empty():
		errores.append("falta la R de inicio")
	inicio = _unica(objetos[INICIO], INICIO, Vector2i.ZERO)
	brote = _unica(objetos[BROTE], BROTE, NINGUNA)
	sobrinos = _unica(objetos[SOBRINOS], SOBRINOS, NINGUNA)
	paraguas = _unica(objetos[PARAGUAS], PARAGUAS, NINGUNA)
	cebolla = _unica(objetos[CEBOLLA], CEBOLLA, NINGUNA)
	puerta_sala = objetos[PUERTA_SALA]
	puerta_salida = objetos[PUERTA_SALIDA]
	_comprobar_sala()
	donuts = objetos[DONUT]
	_colocar_rutas(objetos[MARCA], objetos[MARCA_RAPIDA])
	_apilar_donuts()
	if brote != NINGUNA and sobrinos != NINGUNA:
		_error(sobrinos, "un mapa acaba en Brote (F) o en los sobrinos (S), no en los dos")
	croissants = objetos[CROISSANT]
	bancos = objetos[BANCO]
	cosas = objetos[COSA]
	cosas.sort()                            # Vector2i se ordena por x y luego por y
	tartas = _rectangulos(objetos[TARTA])
	galletas = _rectangulos(objetos[GALLETA])
	var apoyados: Array[Vector2i] = objetos[INICIO] + objetos[BROTE] + objetos[SOBRINOS] + objetos[PARAGUAS] + objetos[CEBOLLA] + croissants + bancos
	for numero in CARTELES:
		for c in objetos[numero]:
			carteles[c] = int(numero)
			apoyados.append(c)
	for r in galletas:
		for x in range(r.position.x, r.end.x):
			apoyados.append(Vector2i(x, r.end.y - 1))
	for c in apoyados:
		if celda(c.x, c.y + 1) != SUELO:
			_error(c, "debajo tiene que haber suelo (#)")


## La K va con sus dos puertas, cada una en una columna, y entre ellas cabe una pantalla.
func _comprobar_sala() -> void:
	if cebolla == NINGUNA:
		for c in puerta_sala + puerta_salida:
			_error(c, "una puerta de la sala (| o X) necesita la cebolla (K)")
		return
	if puerta_sala.is_empty():
		_error(cebolla, "la cebolla necesita la puerta de entrada (|)")
	if puerta_salida.is_empty():
		_error(cebolla, "la cebolla necesita la puerta de salida (X)")
	for puerta in [puerta_sala, puerta_salida]:
		var primera: Vector2i = puerta[0] if not puerta.is_empty() else NINGUNA
		for i in puerta.size():
			if puerta[i] != primera + Vector2i(0, i):
				_error(puerta[i], "las celdas de una puerta tienen que ir seguidas en una columna")
				break
	if puerta_sala.is_empty() or puerta_salida.is_empty():
		return
	var entre := puerta_salida[0].x - puerta_sala[0].x - 1
	if entre != COLUMNAS_SALA - 2:
		_error(puerta_salida[0], "entre | y X tiene que haber %d columnas y hay %d" % [COLUMNAS_SALA - 2, entre])


## Cada * o ! es del donut más cercano a su izquierda en su fila; si no hay, del de más cerca debajo en su columna.
## Las de la izquierda se reparten primero, para que una marca de arriba no le quite el donut a la de su fila.
func _colocar_rutas(lentas: Array[Vector2i], rapidas: Array[Vector2i]) -> void:
	var marcas: Array[Vector2i] = lentas + rapidas
	marcas.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y < b.y or (a.y == b.y and a.x < b.x))
	var por_debajo: Array[Vector2i] = []
	for m in marcas:
		var dueno := NINGUNA
		for d in donuts:
			if d.y == m.y and d.x < m.x and (dueno == NINGUNA or d.x > dueno.x):
				dueno = d
		if dueno == NINGUNA:
			por_debajo.append(m)
		else:
			_dar_marca(dueno, m, m in rapidas)
	for m in por_debajo:
		var dueno := NINGUNA
		for d in donuts:
			if d.x == m.x and d.y > m.y and (dueno == NINGUNA or d.y < dueno.y):
				dueno = d
		if dueno == NINGUNA:
			_error(m, "un * o ! sin donut a su izquierda ni debajo")
		else:
			_dar_marca(dueno, m, m in rapidas)


func _dar_marca(donut: Vector2i, marca: Vector2i, rapida: bool) -> void:
	if _destinos.has(donut):
		_error(marca, "dos marcas para el mismo donut")
		return
	_destinos[donut] = marca
	_rapidos[donut] = rapida


func _apilar_donuts() -> void:
	for d in donuts:
		if d + Vector2i.DOWN in donuts:
			continue                        # no es el de abajo
		var columna: Array[Vector2i] = []
		var c := d
		while c in donuts:
			columna.append(c)
			c += Vector2i.UP
		columnas.append(columna)


## Adónde va y vuelve el donut de esa celda, o NINGUNA si está quieto.
func destino_de(donut: Vector2i) -> Vector2i:
	return _destinos.get(donut, NINGUNA)


func es_rapido(donut: Vector2i) -> bool:
	return _rapidos.get(donut, false)


func columna_de(donut: Vector2i) -> Array[Vector2i]:
	for columna in columnas:
		if donut in columna:
			return columna
	return [] as Array[Vector2i]


## Lo que ocupa la pelea, en píxeles: de la columna de | a la de X, de arriba abajo.
func sala() -> Rect2:
	if puerta_sala.is_empty() or puerta_salida.is_empty():
		return Rect2()
	var izquierda: int = puerta_sala[0].x
	return Rect2(izquierda * TILE, 0, (puerta_salida[0].x - izquierda + 1) * TILE, alto * TILE)


## La primera celda, o `si_no_hay`. Las que sobran son errores.
func _unica(celdas: Array[Vector2i], letra: String, si_no_hay: Vector2i) -> Vector2i:
	for sobra in celdas.slice(1):
		_error(sobra, "hay mas de una %s" % letra)
	return si_no_hay if celdas.is_empty() else celdas[0]


## Un rectángulo por cada grupo de celdas que se tocan por los lados o en vertical.
func _rectangulos(celdas: Array[Vector2i]) -> Array[Rect2i]:
	var rectangulos: Array[Rect2i] = []
	var libres := {}
	for c in celdas:
		libres[c] = true
	for primera in celdas:
		if not libres.has(primera):
			continue
		var r := Rect2i(primera, Vector2i.ONE)
		var total := 0
		var pendientes: Array[Vector2i] = [primera]
		while not pendientes.is_empty():
			var c: Vector2i = pendientes.pop_back()
			if not libres.erase(c):
				continue
			total += 1
			r = r.merge(Rect2i(c, Vector2i.ONE))
			for v in VECINAS:
				pendientes.append(c + v)
		if total != r.get_area():
			_error(primera, "las letras que se tocan tienen que formar un rectangulo")
		rectangulos.append(r)
	return rectangulos


func _error(c: Vector2i, texto: String) -> void:
	errores.append("linea %d, columna %d: %s" % [_primera_linea + c.y, c.x + 1, texto])
