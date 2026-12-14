extends SceneTree
## Busca una partida completa de un nivel siguiendo un guion y la guarda como botones. Ver docs/fase2/PLAN.md, tarea 4.
##   godot --headless --path . -s herramientas/recorrer.gd -- niveles/N1.txt pruebas/recorridos/N1.guion pruebas/recorridos/N1.txt
##
## Guion, una orden por linea (columna y fila de los pies, contando como un editor: columna desde 1, fila desde 0):
##   ir <columna> <fila>    de pie ahi, sin perder corazones; busca el camino
##   rebeca | josem         cambia de heroe si hace falta
##   cargar i|d             mira a ese lado, carga y espera a que acabe
##   esperar <pasos>

const PASOS_POR_ACCION := 4
const MAXIMO := 40000                      # estados por orden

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
		"esperar":
			for i in int(o[1]):
				_dar("")
			return true
	return false


func _dar(letras: String) -> void:
	_partida.paso(_entrada(letras))
	_botones.append(letras)


static func _entrada(l: String) -> Entrada:
	return Entrada.de(int("d" in l) - int("i" in l), "s" in l, "c" in l, "r" in l)


## Busqueda que prueba antes lo que deja mas cerca.
func _ir(columna: int, fila: int) -> bool:
	var meta := Vector2((columna - 0.5) * 16, fila * 16)
	var nodos := [[_partida, -1, ""]]
	var cubos := {0: [0]}                   # distancia en medios tiles -> indices por mirar
	var vistos := {}
	var corazones := _partida.corazones
	while not cubos.is_empty() and nodos.size() < MAXIMO:
		var d: int = cubos.keys().min()
		var i: int = cubos[d].pop_back()
		if cubos[d].is_empty():
			cubos.erase(d)
		for letras in ["d", "ds", "i", "is", "", "s"]:
			var s: Partida = nodos[i][0].copia()
			for k in PASOS_POR_ACCION:
				s.paso(_entrada(letras))
				if s.quemandose > 0 or s.corazones < corazones or s.fin:
					break
			if s.fin or (s.en_suelo and s.pos.y == meta.y and absf(s.pos.x - meta.x) < 10):
				nodos.append([s, i, letras])
				_aplicar(nodos)
				return true
			if s.quemandose > 0 or s.corazones < corazones:
				continue
			var clave := [roundi(s.pos.x / 4), roundi(s.pos.y / 4), roundi(s.vel.x / 40), roundi(s.vel.y / 40),
				s.en_suelo, s.segundo_gastado, s._saltar_antes, s._salto_cortable]
			if vistos.has(clave):
				continue
			vistos[clave] = true
			nodos.append([s, i, letras])
			var lejos := roundi((absf(s.pos.x - meta.x) + absf(s.pos.y - meta.y) * 0.5) / 8)
			if not cubos.has(lejos):
				cubos[lejos] = []
			cubos[lejos].append(nodos.size() - 1)
	return false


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
