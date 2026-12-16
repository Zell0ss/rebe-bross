extends SceneTree
## Busca una partida completa de un nivel siguiendo un guion y la guarda como botones. Ver docs/fase2/PLAN.md, tarea 4.
##   godot --headless --path . -s herramientas/recorrer.gd -- niveles/N1.txt pruebas/recorridos/N1.guion pruebas/recorridos/N1.txt
##
## Guion, una orden por linea (columna y fila de los pies, contando como un editor: columna desde 1, fila desde 0):
##   ir <columna> <fila>    de pie ahi, sin perder corazones; busca el camino
##   rebeca | josem         cambia de heroe si hace falta
##   cargar i|d             mira a ese lado, carga y espera a que acabe
##   cargar_ya i|d          lo mismo sin las esperas: para embestir apenas se llega (R13 sobre el hojaldre)
##   centrar <columna>      a pasitos hasta quedar en el centro de esa columna (para caer por un hueco de un tile)
##   esperar <pasos>
##   entrar                 anda hacia la derecha hasta que se cierre la puerta de la sala
##   pelear                 la pelea con la cebolla, de la puerta cerrada a que se rinde (ver _decidir)
##
## Letras de la grabacion: i d s c r son los botones; k es «se acabaron las frases» (Partida.callar()).

const PASOS_POR_ACCION := 4
const MAXIMO := 60000                      # estados por orden
const X_BASE := 108.0                      # donde espera la pelea, desde la puerta: lejos de la cebolla y de la pared
const X_AROS := Vector2(24, 248)            # entre que puntos de la sala se busca donde esperar a los aros
const DISTANCIA_ONDA := 40.0               # px que le faltan a la onda para que salte
const DISTANCIA_RAMA := 74.0               # lo mismo para el primer salto de la rama; el segundo, SEGUNDO_SALTO pasos despues
const SEGUNDO_SALTO := 20
const DISTANCIA_DONUT := 120.0             # px: los donuts de mas lejos no cuentan para repetir un estado
const MAXIMO_PELEA := 40000                # pasos

var _partida: Partida
var _botones: PackedStringArray = []        # una entrada por paso: letras de i d s c r


func _init() -> void:
	var a := OS.get_cmdline_user_args()
	var mapa := Mapa.desde_archivo("res://" + a[0])
	if not mapa.errores.is_empty():
		printerr("\n".join(mapa.errores))
		quit(1)
		return
	_partida = Partida.new(mapa, load("res://mundo/parametros.tres") as Parametros)
	var n := 0
	for linea in FileAccess.get_file_as_string("res://" + a[1]).split("\n"):
		n += 1
		var orden := linea.get_slice(";", 0).strip_edges()
		if orden.is_empty():
			continue
		if not _cumplir(orden.split(" ", false)):
			printerr("RECORRIDO linea %d: no se puede «%s» desde %s, %s" % [n, orden, _partida.pos / 16 + Vector2(1, 0), _partida.corazones])
			for z in _partida.piezas: printerr("  pieza ", z.caja.position / 16 + Vector2(1, 0), " ", z.caja.size / 16)
			quit(1)
			return
	print("RECORRIDO fin=%s cosas=%d segundos=%.1f" % [_partida.fin, _partida.cogidas.count(true), _botones.size() / 60.0])
	_guardar("res://" + a[2])
	quit(0 if _partida.fin else 1)


func _cumplir(o: PackedStringArray) -> bool:
	match o[0]:
		"ir":
			return _ir(int(o[1]), int(o[2]))
		"rebeca", "josem":
			if _partida.heroe != (Partida.Heroe.JOSEM if o[0] == "josem" else Partida.Heroe.REBECA):
				_dar("r")
				_dar("")
			return true
		"cargar":
			for i in 30:                    # la espera entre cargas
				_dar("")
			_dar(o[1])
			_dar("c")
			if not _partida.cargando and not &"empuje" in _partida.eventos:
				return false
			for i in 30:
				_dar("")
			return true
		"cargar_ya":
			_dar(o[1])
			_dar(o[1] + "c")
			if not _partida.cargando and not &"empuje" in _partida.eventos:
				return false
			for i in 30:
				_dar("")
			return true
		"centrar":
			return _centrar(int(o[1]))
		"esperar":
			for i in int(o[1]):
				_dar("")
			return true
		"entrar":
			for i in 240:
				if _partida.sala_cerrada:
					return true
				_dar("d")
			return false
		"pelear":
			return _pelear()
	return false


func _dar(letras: String) -> void:
	if "k" in letras:
		_partida.callar()
	_partida.paso(_entrada(letras))
	_botones.append(letras)


static func _entrada(l: String) -> Entrada:
	return Entrada.de(int("d" in l) - int("i" in l), "s" in l, "c" in l, "r" in l)


## Un paso a la vez hasta quedar a menos de 1 px del centro de la columna, y casi parado.
func _centrar(columna: int) -> bool:
	var meta := (columna - 0.5) * 16
	for i in 400:
		var falta := meta - _partida.pos.x
		if absf(falta) < 1.0 and absf(_partida.vel.x) < 5.0:
			return true
		_dar("d" if falta > 1.0 else ("i" if falta < -1.0 else ""))
		if _partida.corazones < 3 or _partida.quemandose > 0:
			return false
	return false


## La pelea con la cebolla, sin perder un corazon ni gastar el paraguas. Sigue una regla por estado, no una busqueda:
## la pelea es siempre igual, asi que lo que se grabe vale. Si deja de ganar, es que las reglas o los numeros han cambiado.
func _pelear() -> bool:
	var s := _partida
	if s.cebolla == null:
		return false
	var jugada: Array[String] = []              # botones ya decididos para los proximos pasos
	var x_aros := {}                            # capa -> donde esperar a los aros
	var pasos := 0
	while s.cebolla.estado != Cebolla.Estado.RENDIDA and pasos < MAXIMO_PELEA:
		pasos += 1
		_dar(_decidir(jugada, x_aros))
		if &"golpe" in s.eventos or &"paraguas_roto" in s.eventos or &"reinicio" in s.eventos:
			printerr("PELEA: toca a los %d pasos de la pelea, en %s, capa %d, %s" % [pasos, s.cebolla.ataque, s.cebolla.capa, s.pos / 16])
			return false
	return s.cebolla.estado == Cebolla.Estado.RENDIDA


func _decidir(jugada: Array[String], x_aros: Dictionary) -> String:
	var s := _partida
	var c := s.cebolla
	match c.estado:
		Cebolla.Estado.PRESENTA, Cebolla.Estado.RINDE:
			return "k"
		Cebolla.Estado.BOSTEZO:
			if s.heroe != Partida.Heroe.JOSEM:
				return "r"
			return "dc" if c.pasos % 2 == 0 else "d"       # la carga necesita soltar y volver a pulsar
		Cebolla.Estado.AVISO, Cebolla.Estado.ATAQUE:
			if c.ataque == &"rama" and s.heroe != Partida.Heroe.REBECA:
				return "r"                                   # el doble salto es de Rebeca
			if not jugada.is_empty():
				return jugada.pop_front()
			var disparo := _disparo(c)
			if not disparo.is_empty():
				jugada.append_array(disparo.slice(1))
				return disparo[0]
			if c.ataque == &"aros":
				if not x_aros.has(c.capa):
					x_aros[c.capa] = _sitio_seguro_de_los_aros()
				return _hacia(x_aros[c.capa])
			return _hacia(s.mapa.sala().position.x + X_BASE)
	return ""


## Los botones con que se salta lo que viene, o nada si aun no toca.
func _disparo(c: Cebolla) -> Array[String]:
	var vacio: Array[String] = []
	if c.estado != Cebolla.Estado.ATAQUE or c.peligros.is_empty() or not _partida.en_suelo:
		return vacio
	var delante := c.peligros[0].position.x - _partida.caja().end.x
	var salto: Array[String] = []
	if c.ataque == &"onda" and delante > 0 and delante <= DISTANCIA_ONDA:
		for i in 31:
			salto.append("s")
	elif c.ataque == &"rama" and delante > 0 and delante <= DISTANCIA_RAMA:
		for i in SEGUNDO_SALTO - 1:
			salto.append("s")
		salto.append("")
		for i in 40:
			salto.append("s")
	return salto


func _hacia(x: float) -> String:
	var falta := x - _partida.pos.x
	if absf(falta) <= 3.0:
		return ""
	return "d" if falta > 0 else "i"


## Donde se puede esperar quieto a que pasen los dos aros: de los sitios seguros, el mas cercano a donde se esta.
func _sitio_seguro_de_los_aros() -> float:
	var seguros: Array[float] = []
	var sala := _partida.mapa.sala().position.x
	var x := sala + X_AROS.x
	while x < sala + X_AROS.y:
		var t := _partida.copia()
		t.pos = Vector2(x, _partida.pos.y)
		t.vel = Vector2.ZERO
		t.en_suelo = true
		t.cebolla.lanzar(&"aros")
		var toca := false
		while t.cebolla.estado == Cebolla.Estado.ATAQUE and not toca:
			t.paso(Entrada.new())
			t.corazones = 3
			for peligro in t.cebolla.peligros:
				toca = toca or peligro.grow(-Partida.ROCE).intersects(t.caja())
		if not toca:
			seguros.append(x)
		x += 2.0
	var mejor := sala + X_BASE
	var cerca := INF
	for sitio in seguros:
		# solo vale si tiene margen a los dos lados
		if not ((sitio - 8.0) in seguros and (sitio + 8.0) in seguros):
			continue
		if absf(sitio - _partida.pos.x) < cerca:
			cerca = absf(sitio - _partida.pos.x)
			mejor = sitio
	return mejor


## Busqueda que prueba antes lo que deja mas cerca.
func _ir(columna: int, fila: int) -> bool:
	var meta := Vector2((columna - 0.5) * 16, fila * 16)
	var nodos := [[_partida, -1, ""]]
	var cubos := {0: [0]}                   # distancia en medios tiles -> indices por mirar
	var vistos := {}
	var corazones := _partida.corazones
	var paraguas := _partida.paraguas
	while not cubos.is_empty() and nodos.size() < MAXIMO:
		var d: int = cubos.keys().min()
		var i: int = cubos[d].pop_back()
		if cubos[d].is_empty():
			cubos.erase(d)
		for letras in ["d", "ds", "i", "is", "", "s"]:
			var s: Partida = nodos[i][0].copia()
			for k in PASOS_POR_ACCION:
				s.paso(_entrada(letras))
				if s.quemandose > 0 or s.corazones < corazones or (paraguas and not s.paraguas) or s.fin:
					break
			if s.fin or (s.en_suelo and s.pos.y == meta.y and absf(s.pos.x - meta.x) < 10):
				nodos.append([s, i, letras])
				_aplicar(nodos)
				return true
			if s.quemandose > 0 or s.corazones < corazones or (paraguas and not s.paraguas):
				continue
			var clave := [roundi(s.pos.x / 4), roundi(s.pos.y / 4), roundi(s.vel.x / 40), roundi(s.vel.y / 40),
				s.en_suelo, s.segundo_gastado, s._saltar_antes, s._salto_cortable, _del_nivel(s)]
			if vistos.has(clave):
				continue
			vistos[clave] = true
			nodos.append([s, i, letras])
			var lejos := roundi((absf(s.pos.x - meta.x) + absf(s.pos.y - meta.y) * 0.5) / 8)
			if not cubos.has(lejos):
				cubos[lejos] = []
			cubos[lejos].append(nodos.size() - 1)
	return false


## Lo que se mueve solo y cuenta para repetir un estado: donuts y hojaldres, a grandes rasgos.
static func _del_nivel(s: Partida) -> String:
	var texto := ""
	for d in s.donuts:
		if d.destino != d.origen and absf(d.centro.x - s.pos.x) < DISTANCIA_DONUT and absf(d.centro.y - s.pos.y) < DISTANCIA_DONUT:
			texto += "%d,%d,%s;" % [roundi(d.centro.x / 4), roundi(d.centro.y / 4), d.hacia_destino]
	for h in s._h_cuenta:
		texto += "c%d,%d,%d;" % [h.x, h.y, s._h_cuenta[h] / 6]
	for h in s._h_ausente:
		texto += "a%d,%d,%d;" % [h.x, h.y, s._h_ausente[h] / 12]
	return texto


func _aplicar(nodos: Array) -> void:
	var camino := []
	var i := nodos.size() - 1
	while nodos[i][1] >= 0:
		camino.push_front(nodos[i][2])
		i = nodos[i][1]
	for letras in camino:
		for k in PASOS_POR_ACCION:
			if not _partida.fin:
				_dar(letras)


## Una linea por tramo con los mismos botones: «pasos letras».
func _guardar(ruta: String) -> void:
	var lineas := PackedStringArray()
	var i := 0
	while i < _botones.size():
		var j := i
		while j < _botones.size() and _botones[j] == _botones[i]:
			j += 1
		lineas.append(("%d %s" % [j - i, _botones[i]]).strip_edges())
		i = j
	var f := FileAccess.open(ruta, FileAccess.WRITE)
	f.store_string("\n".join(lineas) + "\n")
	f.close()
