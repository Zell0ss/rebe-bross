extends Node2D
## Prueba desechable de la fase 1: ¿corre Godot a 60 fps en la consola y responden los botones?
## Cruceta: mover. A/B: saltar. R1: +50 sprites. L1: quitar sprites. Start+Select: salir.
## Con "-- --auto" juega sola, comprueba el salto y sale con código 0 (bien) o 1 (mal).

const SUELO := 208.0
const LADO := 16.0
const VELOCIDAD := 110.0
const IMPULSO := -260.0
const GRAVEDAD := 800.0
const LOTE := 50
const SEMILLA := 20261213
const DURACION_AUTO := 3.0

var pos := Vector2(40, SUELO - LADO)
var vel := Vector2.ZERO
var ultimo := "ninguno"
var sprites: Array[Sprite2D] = []
var velocidades: Array[float] = []
var rng := RandomNumberGenerator.new()
var tiempos: Array[float] = []
var previo_us := 0
var texto: Label
var automatico := false
var altura_max := 0.0
var reloj := 0.0


func _ready() -> void:
	rng.seed = SEMILLA
	automatico = "--auto" in OS.get_cmdline_user_args()
	texto = Label.new()
	texto.position = Vector2(4, 2)
	texto.z_index = 10
	texto.add_theme_font_size_override("font_size", 10)
	texto.add_theme_color_override("font_color", Color("2B1408"))
	add_child(texto)
	print("SMOKE godot=", Engine.get_version_info().string, " cpu=", OS.get_processor_name(),
		" gpu=", RenderingServer.get_video_adapter_name(), " pantalla=", DisplayServer.window_get_size())
	for id in Input.get_connected_joypads():
		print("SMOKE mando ", id, " '", Input.get_joy_name(id), "' reconocido=", Input.is_joy_known(id))


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		ultimo = "boton %d" % event.button_index
		print("SMOKE ", ultimo)
		if event.button_index == JOY_BUTTON_RIGHT_SHOULDER:
			_anadir()
		elif event.button_index == JOY_BUTTON_LEFT_SHOULDER:
			_vaciar()
	elif event is InputEventKey and event.pressed and not event.echo:
		ultimo = "tecla " + event.as_text()
		print("SMOKE ", ultimo)
		if event.keycode == KEY_PAGEUP:
			_anadir()
	if Input.is_joy_button_pressed(0, JOY_BUTTON_START) and Input.is_joy_button_pressed(0, JOY_BUTTON_BACK):
		get_tree().quit()


func _anadir() -> void:
	for i in LOTE:
		var s := Sprite2D.new()
		s.texture = preload("res://croissant.png")
		s.hframes = 4
		s.position = Vector2(rng.randf_range(0, 320), rng.randf_range(60, SUELO - 12))
		add_child(s)
		sprites.append(s)
		velocidades.append(rng.randf_range(20, 80))


func _vaciar() -> void:
	for s in sprites:
		s.queue_free()
	sprites.clear()
	velocidades.clear()


func _physics_process(delta: float) -> void:
	reloj += delta
	var dir := Input.get_axis("ui_left", "ui_right")
	var salta := Input.is_joy_button_pressed(0, JOY_BUTTON_A) or Input.is_joy_button_pressed(0, JOY_BUTTON_B) \
		or Input.is_key_pressed(KEY_SPACE) or automatico
	if salta and is_equal_approx(pos.y, SUELO - LADO):
		vel.y = IMPULSO
	vel.y += GRAVEDAD * delta
	pos.x = clampf(pos.x + dir * VELOCIDAD * delta, 0, 320 - LADO)
	pos.y += vel.y * delta
	if pos.y >= SUELO - LADO:
		pos.y = SUELO - LADO
		vel.y = 0
	altura_max = maxf(altura_max, SUELO - LADO - pos.y)
	if automatico and reloj >= DURACION_AUTO:
		var bien := altura_max > LADO
		print("SMOKE auto salto=%.1f px %s" % [altura_max, "BIEN" if bien else "MAL"])
		get_tree().quit(0 if bien else 1)


func _process(delta: float) -> void:
	for i in sprites.size():
		sprites[i].position.x = wrapf(sprites[i].position.x + velocidades[i] * delta, -12, 332)
		sprites[i].frame = int(reloj * 8 + i) % 4
	var ahora := Time.get_ticks_usec()
	if previo_us > 0:
		tiempos.append((ahora - previo_us) / 1000.0)
	previo_us = ahora
	var total := 0.0
	for t in tiempos:
		total += t
	if total >= 1000.0:
		var peor: float = tiempos.max()
		var fps := tiempos.size() * 1000.0 / total
		texto.text = "%.0f fps  peor %.1f ms\nsprites %d  %s" % [fps, peor, sprites.size(), ultimo]
		print("SMOKE fps=%.1f peor_ms=%.1f sprites=%d mem_mb=%.0f" % [fps, peor, sprites.size(),
			OS.get_static_memory_usage() / 1048576.0])
		tiempos.clear()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0, 0, 320, 240), Color("F6B680"))
	draw_rect(Rect2(0, SUELO, 320, 4), Color("FFF4DC"))
	draw_rect(Rect2(0, SUELO + 4, 320, 28), Color("C97A28"))
	draw_rect(Rect2(pos.round(), Vector2(LADO, LADO)), Color("23585C"))
