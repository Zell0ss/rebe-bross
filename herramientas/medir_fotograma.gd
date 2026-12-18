extends SceneTree
## Cuánto tarda cada parte de un fotograma, rejugando una grabación del bot en una ventana de verdad.
## No toca el juego: hace una copia de escenas/nivel.gd con cronómetros (escenas/_medido.gd, que borra al acabar).
##
##   godot --path . -s herramientas/medir_fotograma.gd -- niveles/N1.txt pruebas/recorridos/N1.txt escenas/nivel1.tscn [pasos]
##
## Sin --headless: el dibujo del terreno, el de los sprites y las llamadas de dibujo solo se miden con renderizador.
## Cifras en microsegundos por fotograma. La H700 de la consola es unas diez veces más lenta que un PC.

const COPIA := "res://escenas/_medido.gd"
const COPIA_ESCENA := "res://escenas/_medido.tscn"
const ORDENES := {"d": "derecha", "i": "izquierda", "s": "saltar", "c": "carga", "r": "cambiar"}
## Lo que se cronometra dentro de _physics_process (solo las llamadas sueltas, a un nivel de sangría).
const DEL_PASO := ["postura.paso(partida)", "_mover_efectos()", "_lanzar_efectos()", "_seguir_hojaldres()", "_seguir_puertas()", "_escribir()"]

var _nivel: Node2D
var _pasos: Array[String] = []              # una línea de órdenes por paso de física
var _i := 0
var _hasta := 0
var _muestras: Array[Dictionary] = []
var _ultimo_us := 0
var _fps_reloj: Array[float] = []


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() < 3:
		printerr("uso: -- <mapa> <grabacion> <escena> [pasos]")
		quit(1)
		return
	for linea in FileAccess.get_file_as_string(a[1]).split("\n", false):
		var l := linea.get_slice(" ", 1) if " " in linea else ""
		for k in int(linea.get_slice(" ", 0)):
			_pasos.append(l)
	_hasta = _pasos.size() if a.size() < 4 else mini(int(a[3]), _pasos.size())
	_preparar_copia(a[2])
	AudioServer.set_bus_mute(0, true)       # 90 s de efectos no hacen falta
	var escena := load(COPIA_ESCENA) as PackedScene
	_nivel = escena.instantiate()
	_nivel.automatico = false
	root.add_child(_nivel)
	Engine.set_meta("medidas", {})
	RenderingServer.frame_post_draw.connect(_fotograma_dibujado)
	print("MEDIR %d pasos de %s en %s, %s" % [_hasta, a[1], a[2], RenderingServer.get_video_adapter_name()])


func _physics_process(_delta: float) -> bool:
	if _i >= _hasta:
		_acabar()
		return true
	var l := _pasos[_i]
	for letra in ORDENES:
		if letra in l:
			Input.action_press(ORDENES[letra])
		else:
			Input.action_release(ORDENES[letra])
	_i += 1
	return false


func _fotograma_dibujado() -> void:
	var ahora := Time.get_ticks_usec()
	var m: Dictionary = Engine.get_meta("medidas")
	if _ultimo_us > 0 and _i > 30 and m.has("DRAW_total"):
		var f := m.duplicate()
		f["llamadas_de_dibujo"] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		f["objetos_dibujados"] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
		f["entre_fotogramas"] = ahora - _ultimo_us
		_muestras.append(f)
	_ultimo_us = ahora
	m.clear()


func _acabar() -> void:
	for accion in ORDENES.values():
		Input.action_release(accion)
	var claves := {}
	for m in _muestras:
		for k in m:
			claves[k] = true
	var filas := []
	for k in claves:
		var v: Array[float] = []
		for m in _muestras:
			v.append(float(m.get(k, 0)))
		v.sort()
		var suma := 0.0
		for x in v:
			suma += x
		filas.append([k, suma / v.size(), v[v.size() / 2], v[int(v.size() * 0.95)], v[-1]])
	filas.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1])
	var p = _nivel.partida
	print("MEDIR al acabar: pos=%s fin=%s corazones=%d" % [p.pos, p.fin, p.corazones])
	print("MEDIR %d fotogramas medidos" % _muestras.size())
	print("MEDIR %-22s %10s %10s %10s %10s" % ["parte", "media", "mediana", "p95", "peor"])
	for f in filas:
		print("MEDIR %-22s %10.1f %10.1f %10.1f %10.1f" % f)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(COPIA))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(COPIA_ESCENA))
	quit()


## La copia: _draw y _physics_process envueltas, y cada llamada de dibujo con su cronómetro.
func _preparar_copia(ruta_escena: String) -> void:
	var texto := FileAccess.get_file_as_string("res://escenas/nivel.gd")
	var salida := PackedStringArray()
	var en := ""
	for linea in texto.split("\n"):
		if linea.begins_with("func "):
			en = linea.get_slice("(", 0).trim_prefix("func ")
		if linea == "func _draw() -> void:":
			linea = "func _draw_original() -> void:"
		elif linea == "func _physics_process(_delta: float) -> void:":
			linea = "func _physics_original(_delta: float) -> void:"
		var u := linea.get_slice("#", 0).strip_edges()      # sin el comentario del final
		var sangria := linea.length() - linea.lstrip("\t").length()
		var llamada := u.begins_with("_dibujar_") or u.begins_with("Fondo.pintar(")
		if en == "_draw" and sangria in [1, 2, 3] and llamada and u.ends_with(")") and not u.begins_with("func"):
			var nombre := u.get_slice("(", 0).trim_prefix("_dibujar_").trim_prefix("Fondo.")
			salida.append("%s_t = Time.get_ticks_usec()" % "\t".repeat(sangria))
			salida.append(linea.get_slice("#", 0).rstrip(" \t"))
			salida.append("%s_m(\"d_%s\", _t)" % ["\t".repeat(sangria), nombre])
			continue
		if en == "_physics_process" and sangria in [1, 2] and (u in DEL_PASO or u == "partida.paso(leer_entrada())"):
			var nombre := u.get_slice("(", 0).replace(".", "_")
			salida.append("%s_t = Time.get_ticks_usec()" % "\t".repeat(sangria))
			salida.append(linea)
			salida.append("%s_m(\"p_%s\", _t)" % ["\t".repeat(sangria), nombre])
			continue
		salida.append(linea)
	salida.append("")
	salida.append("var _t := 0")
	salida.append("")
	salida.append("")
	salida.append("func _m(nombre: String, desde: int) -> void:")
	salida.append("\tvar m: Dictionary = Engine.get_meta(\"medidas\")")
	salida.append("\tm[nombre] = m.get(nombre, 0) + Time.get_ticks_usec() - desde")
	salida.append("")
	salida.append("")
	salida.append("func _draw() -> void:")
	salida.append("\tvar t0 := Time.get_ticks_usec()")
	salida.append("\t_draw_original()")
	salida.append("\t_m(\"DRAW_total\", t0)")
	salida.append("")
	salida.append("")
	salida.append("func _physics_process(delta: float) -> void:")
	salida.append("\tvar t0 := Time.get_ticks_usec()")
	salida.append("\t_physics_original(delta)")
	salida.append("\t_m(\"PASO_total\", t0)")
	var f := FileAccess.open(COPIA, FileAccess.WRITE)
	f.store_string("\n".join(salida))
	f.close()
	var escena := FileAccess.get_file_as_string(ruta_escena)
	escena = escena.replace("res://escenas/nivel.gd", COPIA)
	var limpio := PackedStringArray()
	for linea in escena.split("\n"):
		if not linea.begins_with("ruta_musica"):  # sin música: no hace falta y no molesta
			limpio.append(linea)
	var g := FileAccess.open(COPIA_ESCENA, FileAccess.WRITE)
	g.store_string("\n".join(limpio))
	g.close()
