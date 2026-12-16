extends SceneTree
## D27: deja una canción en WAV mono, 22 050 Hz y 16 bits, leyéndola y guardándola con el propio Godot.
## Uso: godot --headless --path . -s herramientas/reducir_musica.gd -- musica/candidatas/F-apple-cider-loop.wav musica/apple-cider.wav

const HZ := 22050
const SIN_COMPRIMIR := 0


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() != 2:
		printerr("uso: -- <entrada.wav> <salida.wav>")
		quit(1)
		return
	var cancion := AudioStreamWAV.load_from_file(a[0], {
		"force/mono": true, "force/max_rate": true, "force/max_rate_hz": HZ, "compress/mode": SIN_COMPRIMIR})
	if cancion == null or cancion.data.is_empty():
		printerr("no se puede leer ", a[0])
		quit(1)
		return
	var error := cancion.save_to_wav(a[1])
	print("%s: %.1f s, %d Hz, estereo=%s, formato=%d, %s" % [a[1], cancion.get_length(), cancion.mix_rate, cancion.stereo, cancion.format, error_string(error)])
	quit(0 if error == OK else 1)
