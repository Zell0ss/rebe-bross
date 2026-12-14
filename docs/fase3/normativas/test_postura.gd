extends GutTest
## NORMATIVA (fase 3). Que animacion toca en cada momento.

const J := Partida.Heroe.JOSEM
const R := Partida.Heroe.REBECA

var postura: Postura


func before_each() -> void:
	postura = Postura.new()


func _partida(heroe: int, fila12 := "..R", fila13 := "") -> Partida:
	var filas := PackedStringArray()
	for y in 15:
		var base := ("#" if y >= 13 else ".").repeat(30)
		var cambio: String = {12: fila12, 13: fila13}.get(y, "")
		filas.append(cambio + base.substr(cambio.length()))
	var m := Mapa.desde_texto("nombre: prueba\nmapa:\n" + "\n".join(filas))
	assert_eq(m.errores.size(), 0, str(m.errores))
	var s := Partida.new(m, Parametros.new())
	s.heroe = heroe
	return s


## Da `pasos` y devuelve las animaciones que salen, sin repetir las seguidas.
func _n(s: Partida, pasos: int, e: Entrada) -> Array:
	var lista := []
	for i in pasos:
		s.paso(e)
		postura.paso(s)
		if lista.is_empty() or lista[-1] != String(postura.animacion):
			lista.append(String(postura.animacion))
	return lista


func test_quieto_y_correr() -> void:
	var s := _partida(R)
	assert_eq(_n(s, 10, Entrada.new()), ["quieto"])
	assert_eq(_n(s, 30, Entrada.de(1)), ["correr"])
	assert_eq(postura.pasos, 29, "cuenta desde que empieza la animacion")
	assert_eq(_n(s, 30, Entrada.new())[-1], "quieto")


func test_salto_y_caida() -> void:
	assert_eq(_n(_partida(J), 60, Entrada.de(0, true)), ["salto", "caida", "quieto"])


func test_segundo_salto_un_momento_y_luego_lo_normal() -> void:
	var s := _partida(R)
	_n(s, 10, Entrada.de(0, true))
	_n(s, 1, Entrada.new())
	assert_eq(_n(s, 90, Entrada.de(0, true)), ["segundo_salto", "salto", "caida", "quieto"])


func test_la_carga_se_prepara_embiste_y_sigue() -> void:
	var s := _partida(J)
	s.paso(Entrada.de(0, false, true))
	postura.paso(s)
	assert_eq(postura.animacion, &"carga_prep")
	assert_eq(_n(s, 40, Entrada.new()), ["carga_prep", "carga", "correr", "quieto"])


func test_si_la_carga_se_para_contra_algo_choca() -> void:
	for fila in ["..R..#", "..R..GG"]:
		postura.reiniciar()
		var s := _partida(J, fila)
		var ev := []
		var lista := []
		for i in 40:
			s.paso(Entrada.de(0, false, true))
			postura.paso(s)
			ev.append_array(s.eventos)
			lista.append(postura.animacion)
		assert_eq(ev.count(&"choque"), 1)
		assert_between(lista.count(&"choque"), 5, 7)
	var libre := _partida(J)
	var ev := []
	for i in 40:
		libre.paso(Entrada.de(0, false, true))
		ev.append_array(libre.eventos)
	assert_false(&"choque" in ev, "si acaba sola, no")


func test_romper_bizcocho_no_es_chocar() -> void:
	var s := _partida(J, "..R..%")
	assert_false("choque" in _n(s, 40, Entrada.de(0, false, true)))


func test_golpe_al_hacerse_dano_y_mientras_se_hunde() -> void:
	var s := _partida(R, "..R", "######~~~~")
	var lista := _n(s, 90, Entrada.de(1))
	assert_true("golpe" in lista)
	postura.reiniciar()
	s = _partida(R, "..R", "######~~~~")
	while s.quemandose == 0:
		_n(s, 1, Entrada.de(1))
	while s.quemandose > 0:
		assert_eq(postura.animacion, &"golpe")
		_n(s, 1, Entrada.new())


func test_al_cambiar_de_heroe_no_hereda_lo_suyo() -> void:
	var s := _partida(R)
	_n(s, 10, Entrada.de(0, true))
	_n(s, 1, Entrada.new())
	_n(s, 2, Entrada.de(0, true))
	assert_eq(postura.animacion, &"segundo_salto")
	_n(s, 1, Entrada.de(0, true, false, true))
	assert_eq(s.heroe, J)
	assert_eq(postura.animacion, &"salto", "Josem no tiene segundo salto")


## Cualquier cosa que pase tiene dibujo.
func test_jugando_al_azar_siempre_hay_una_animacion_que_existe() -> void:
	var sprites := Sprites.desde_archivo("res://mundo/animaciones.cfg")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var s := _partida(J, "..R...%....GG...C", "#####################~~~#####")
	var faltan := {}
	var vistas := {}
	var e := Entrada.new()
	for i in 12000:
		if i % 6 == 0:
			e = Entrada.de(rng.randi_range(-1, 1), rng.randi() % 2 == 0, rng.randi() % 3 == 0, rng.randi() % 10 == 0)
		s.paso(e)
		postura.paso(s)
		var nombre := "josem" if s.heroe == J else "rebe"
		vistas[postura.animacion] = true
		if not sprites.tiene(nombre, postura.animacion):
			faltan["%s %s" % [nombre, postura.animacion]] = true
	assert_eq(faltan.keys(), [])
	assert_eq(vistas.size(), 9, str(vistas.keys()))
