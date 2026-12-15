class_name Partida extends RefCounted
## Todo el estado que cambia y las reglas (D15). Sin nodos, ni Input, ni tiempo real, ni azar.

enum Heroe { REBECA, JOSEM }

const ANCHO := 12.0                         # misma caja para los dos: cambiar nunca encaja a nadie en una pared
const ALTO := 28.0
const PASOS_POR_SEGUNDO := 60
const DT := 1.0 / PASOS_POR_SEGUNDO
const ROCE := 0.01                          # píxeles: solaparse menos es solo tocarse
const RUTA_CEBOLLA := "res://mundo/cebolla.tres"
const MARGEN_PISAR_DONUT := 2.0             # menos que el del croissant: con 3,3 tiles de salto, Josem no pisa la columna de 3,5
const MARGEN_PISAR := 6.0                   # píxeles por debajo de lo alto del croissant que aún cuentan como pisar

var mapa: Mapa
var heroe: int
var pos: Vector2                            # centro de los pies, en píxeles
var vel: Vector2                            # píxeles por segundo
var mirando: int
var en_suelo: bool
var cargando: bool
var segundo_gastado: bool
var corazones: int
var invulnerable: int                       # pasos que quedan
var quemandose: int                         # pasos que quedan hundido en el caramelo; 0 si no lo está
var croissants: Array[Croissant]
var piezas: Array[Pieza]                    # tartas y galletas
var cogidas: Array[bool]                    # cosas perdidas ya recogidas, en el orden de mapa.cosas
var banco: Vector2i                         # el último que se tocó, o Mapa.NINGUNA
var llegando: bool                          # en la columna de Brote: ya no obedece y cae recto
var fin: bool                               # ha llegado a Brote y pisa suelo
var eventos: Array[StringName]              # lo ocurrido en el último paso
var rotos_ahora: Array[Vector2i]            # bizcochos rotos en el último paso
var paraguas: bool                          # lo lleva: el próximo golpe lo gasta a él
var paraguas_suelo: bool                    # sigue en su celda
var cebolla: Cebolla                        # null si el mapa no tiene K
var sala_cerrada: bool
var salida_abierta: bool
var donuts: Array[Donut]
var veces_en_sala: int                      # las que se ha cerrado la puerta desde que se empezó el nivel

var _p: Parametros
var _c: ParametrosCebolla                   # null si el mapa no tiene K
var _rebote: int                            # pasos que le quedan retrocediendo tras arrancar una capa
var _rebote_sentido: int
var _h_cuenta := {}                         # celda de hojaldre pisada -> pasos que le quedan
var _h_ausente := {}                        # celda de hojaldre caída -> pasos hasta que pueda volver
var _rotos := {}                            # celdas de bizcocho ya rotas
var _suelo_firme: Vector2
var _salto_cortable: bool
var _cambio_pendiente: bool
var _carga_restante: float                  # píxeles
var _coyote: int                            # pasos que quedan de cada cosa
var _buffer: int
var _espera_carga: int
var _saltar_antes: bool
var _carga_antes: bool
var _cambiar_antes: bool


func _init(m: Mapa, parametros: Parametros, cebolla_parametros: ParametrosCebolla = null) -> void:
	mapa = m
	_p = parametros
	_c = cebolla_parametros
	if _c == null and mapa.cebolla != Mapa.NINGUNA:
		_c = load(RUTA_CEBOLLA) as ParametrosCebolla
	reiniciar()


## Todo como al empezar. Los botones siguen como estaban: mantener B no salta al volver.
func reiniciar() -> void:
	banco = Mapa.NINGUNA
	fin = false
	veces_en_sala = 0
	cogidas.resize(mapa.cosas.size())
	cogidas.fill(false)
	_empezar_en(mapa.inicio)


## Héroes, bizcochos, piezas y croissants a su sitio. El banco y lo recogido no se tocan.
func _empezar_en(c: Vector2i) -> void:
	heroe = Heroe.REBECA
	corazones = _p.corazones
	invulnerable = 0
	mirando = 1
	_rotos.clear()
	_h_cuenta.clear()
	_h_ausente.clear()
	_espera_carga = 0
	_cambio_pendiente = false
	_rebote = 0
	paraguas = false
	paraguas_suelo = true
	sala_cerrada = false
	salida_abierta = false
	cebolla = null
	if _c != null and mapa.cebolla != Mapa.NINGUNA:
		cebolla = Cebolla.new(_c, _pies_en(mapa.cebolla), mapa.sala())
	croissants.clear()
	for celda_croissant in mapa.croissants:
		var nuevo := Croissant.new()
		nuevo.pos = _pies_en(celda_croissant)
		croissants.append(nuevo)
	_poner_donuts()
	piezas.clear()
	for r in mapa.tartas:
		piezas.append(Pieza.nueva(Pieza.Tipo.TARTA, r))
	for r in mapa.galletas:
		piezas.append(Pieza.nueva(Pieza.Tipo.GALLETA, r))
	_suelo_firme = _pies_en(c)
	_colocar_en_suelo_firme()


## Otra partida en el mismo punto. Solo comparten el mapa y los parámetros, que no cambian.
func copia() -> Partida:
	var s := Partida.new(mapa, _p, _c)
	s.heroe = heroe
	s.pos = pos
	s.vel = vel
	s.mirando = mirando
	s.en_suelo = en_suelo
	s.cargando = cargando
	s.segundo_gastado = segundo_gastado
	s.corazones = corazones
	s.invulnerable = invulnerable
	s.quemandose = quemandose
	s.croissants.clear()
	for c in croissants:
		s.croissants.append(c.copia())
	s.piezas.clear()
	for z in piezas:
		s.piezas.append(z.copia())
	s.cogidas = cogidas.duplicate()
	s.banco = banco
	s.llegando = llegando
	s.fin = fin
	s.eventos = eventos.duplicate()
	s.rotos_ahora = rotos_ahora.duplicate()
	s.paraguas = paraguas
	s.paraguas_suelo = paraguas_suelo
	s.cebolla = cebolla.copia() if cebolla else null
	s.sala_cerrada = sala_cerrada
	s.salida_abierta = salida_abierta
	s.veces_en_sala = veces_en_sala
	s._rebote = _rebote
	s._rebote_sentido = _rebote_sentido
	s._rotos = _rotos.duplicate()
	s._h_cuenta = _h_cuenta.duplicate()
	s._h_ausente = _h_ausente.duplicate()
	s.donuts.clear()
	for d in donuts:
		s.donuts.append(d.copia())
	s._suelo_firme = _suelo_firme
	s._salto_cortable = _salto_cortable
	s._cambio_pendiente = _cambio_pendiente
	s._carga_restante = _carga_restante
	s._coyote = _coyote
	s._buffer = _buffer
	s._espera_carga = _espera_carga
	s._saltar_antes = _saltar_antes
	s._carga_antes = _carga_antes
	s._cambiar_antes = _cambiar_antes
	return s


## Como Mapa.celda, pero "." donde el bizcocho ya se rompió.
func celda(x: int, y: int) -> String:
	var c := Vector2i(x, y)
	if _rotos.has(c) or _h_ausente.has(c):
		return Mapa.AIRE
	if sala_cerrada and c in mapa.puerta_sala:
		return Mapa.SUELO
	if not salida_abierta and c in mapa.puerta_salida:
		return Mapa.SUELO
	return mapa.celda(x, y)


func caja() -> Rect2:
	return Rect2(pos.x - ANCHO / 2, pos.y - ALTO, ANCHO, ALTO)


func paso(e: Entrada) -> void:              # 1/60 s
	eventos.clear()
	rotos_ahora.clear()
	if llegando:
		e = Entrada.new()
	var pulsa_saltar := e.saltar and not _saltar_antes
	var pulsa_carga := e.carga and not _carga_antes
	var pulsa_cambiar := e.cambiar and not _cambiar_antes
	_saltar_antes = e.saltar
	_carga_antes = e.carga
	_cambiar_antes = e.cambiar
	if _habla_la_cebolla() or _rebote > 0:      # los botones siguen contando: pulsar para callarla no salta
		e = Entrada.new()
		pulsa_saltar = false
		pulsa_carga = false
		pulsa_cambiar = false
	if fin:
		return
	if quemandose > 0:
		_seguir_hundido()
		return
	invulnerable = maxi(invulnerable - 1, 0)
	_espera_carga = maxi(_espera_carga - 1, 0)
	_mover_hojaldres(true)

	_cambiar_heroe(pulsa_cambiar)
	if e.direccion != 0 and not cargando:
		mirando = e.direccion
	if pulsa_carga:
		_empezar_carga()
	_saltar(pulsa_saltar, e.saltar)

	var pies_antes := pos.y
	var embiste := cargando
	_mover_x(e.direccion)
	_mover_y()
	_mover_piezas()
	_mover_croissants()
	_tocar_croissants(embiste, pies_antes)
	_mover_donuts()
	_tocar_donuts(embiste, pies_antes)
	_tocar_celdas()
	_mover_cebolla(embiste)
	if _en_caramelo():
		_quemarse()
	elif en_suelo and _pisa_solo_suelo():
		_suelo_firme = pos


# --- Botones ---

func _cambiar_heroe(pulsado: bool) -> void:
	_cambio_pendiente = _cambio_pendiente or pulsado
	if not _cambio_pendiente or cargando:
		return
	_cambio_pendiente = false
	heroe = Heroe.JOSEM if heroe == Heroe.REBECA else Heroe.REBECA
	eventos.append(&"cambio_josem" if heroe == Heroe.JOSEM else &"cambio_rebeca")


func _empezar_carga() -> void:
	if heroe != Heroe.JOSEM or not en_suelo or cargando or _espera_carga > 0:
		return
	cargando = true
	_carga_restante = _p.recorrido_carga * Mapa.TILE
	eventos.append(&"carga")


func _acabar_carga() -> void:
	if not cargando:
		return
	cargando = false
	_espera_carga = _pasos(_p.espera_carga)
	vel.x = mirando * _p.velocidad * Mapa.TILE


func _saltar(pulsado: bool, mantenido: bool) -> void:
	_buffer = _pasos(_p.buffer_salto) if pulsado else maxi(_buffer - 1, 0)
	if _buffer > 0 and (en_suelo or _coyote > 0):
		_acabar_carga()
		_despegar(_p.altura_salto, true)
		eventos.append(&"salto")
	elif pulsado and not en_suelo and heroe == Heroe.REBECA and not segundo_gastado:
		_despegar(_p.altura_segundo_salto, true)
		segundo_gastado = true
		eventos.append(&"salto_doble")
	if _salto_cortable and not mantenido and vel.y < 0:
		vel.y *= _p.corte_salto
		_salto_cortable = false


func _despegar(altura: float, cortable: bool) -> void:
	vel.y = -sqrt(2 * _gravedad_subida() * altura * Mapa.TILE)
	en_suelo = false
	_salto_cortable = cortable
	_coyote = 0
	_buffer = 0


# --- Movimiento ---

func _mover_x(direccion: int) -> void:
	var avance: float
	if _rebote > 0:
		_rebote -= 1
		vel.x = 0
		avance = _rebote_sentido * _c.rebote_capa * Mapa.TILE / _pasos(_c.rebote_duracion)
	elif cargando:
		vel.x = mirando * _p.recorrido_carga * Mapa.TILE / _p.duracion_carga
		avance = mirando * minf(absf(vel.x) * DT, _carga_restante)
		_carga_restante -= absf(avance)
	else:
		var tope := _p.velocidad * Mapa.TILE
		var acelera := direccion != 0 and vel.x * direccion >= 0
		var tiempo := _p.tiempo_arranque if acelera else _p.tiempo_frenada
		vel.x = move_toward(vel.x, direccion * tope, tope / tiempo * DT)
		avance = vel.x * DT
	pos.x += avance
	if avance != 0 and _choca_de_lado(1 if avance > 0 else -1):
		if cargando:
			eventos.append(&"choque")
		_acabar_carga()
		vel.x = 0
	elif cargando and _carga_restante <= 0:
		_acabar_carga()


## Si el borde delantero ha entrado en algo sólido, lo saca. La carga rompe antes el bizcocho que toque.
func _choca_de_lado(sentido: int) -> bool:
	var c := caja()
	var columna := _ultima(c.end.x) if sentido > 0 else _primera(c.position.x)
	var choca := false
	for y in range(_primera(c.position.y), _ultima(c.end.y) + 1):
		if cargando and celda(columna, y) == Mapa.BIZCOCHO:
			_romper(Vector2i(columna, y))
		choca = choca or _solida(columna, y)
	if choca:
		pos.x = columna * Mapa.TILE - ANCHO / 2 if sentido > 0 else (columna + 1) * Mapa.TILE + ANCHO / 2
	for z in piezas:
		if _toca_al_heroe(z):
			choca = true
			pos.x = z.caja.position.x - ANCHO / 2 if sentido > 0 else z.caja.end.x + ANCHO / 2
			if cargando:
				_empujar(z)
	return choca


## Rompe el grupo entero de bizcochos que se tocan por los lados o en vertical.
func _romper(origen: Vector2i) -> void:
	var pendientes: Array[Vector2i] = [origen]
	while not pendientes.is_empty():
		var c: Vector2i = pendientes.pop_back()
		if celda(c.x, c.y) != Mapa.BIZCOCHO:
			continue
		_rotos[c] = true
		rotos_ahora.append(c)
		for v in Mapa.VECINAS:
			pendientes.append(c + v)
	eventos.append(&"bizcocho")


## El desplazamiento usa la media de las velocidades de antes y después: así el salto mide lo que dice su número.
func _mover_y() -> void:
	var antes := vel.y
	var gravedad := _gravedad_subida() * (1.0 if vel.y < 0 else _p.multiplicador_caida)
	vel.y = minf(vel.y + gravedad * DT, _p.caida_maxima * Mapa.TILE)
	var avance := (antes + vel.y) / 2 * DT
	pos.y += avance
	var estaba_en_suelo := en_suelo
	en_suelo = false
	if avance < 0:
		var techo := _primera(caja().position.y)
		if _solida_en_fila(techo):
			pos.y = (techo + 1) * Mapa.TILE + ALTO
			vel.y = 0
		for z in piezas:
			if _toca_al_heroe(z):
				pos.y = z.caja.end.y + ALTO
				vel.y = 0
	else:
		var suelo := _primera(pos.y)
		if _solida_en_fila(suelo):
			pos.y = suelo * Mapa.TILE
			en_suelo = true
		en_suelo = _subir_a_la_pieza() or en_suelo
	if en_suelo:
		vel.y = 0
		segundo_gastado = false
		_salto_cortable = false
		_coyote = _pasos(_p.coyote)
	else:
		if not estaba_en_suelo:
			_coyote = maxi(_coyote - 1, 0)
		_acabar_carga()


# --- Piezas ---

func _toca_al_heroe(z: Pieza) -> bool:
	return z.caja.grow(-ROCE).intersects(caja())


## Si el héroe está metido en una pieza, lo deja de pie encima.
func _subir_a_la_pieza() -> bool:
	var sube := false
	for z in piezas:
		if _toca_al_heroe(z):
			pos.y = z.caja.position.y
			sube = true
	return sube


func _mover_piezas() -> void:
	for z in piezas:
		if z.tipo == Pieza.Tipo.TARTA:
			_mover_tarta(z)
		elif z.estado == Pieza.Estado.DESLIZA:
			_deslizar(z)


func _mover_tarta(z: Pieza) -> void:
	if z.estado != Pieza.Estado.CAE and _ocupado(_franja_debajo(z), z):
		z.estado = Pieza.Estado.QUIETA
		return
	if z.estado == Pieza.Estado.QUIETA:
		z.estado = Pieza.Estado.TIEMBLA
		z.pasos = _pasos(_p.temblor_tarta)
		eventos.append(&"tarta_tiembla")
		return
	z.pasos = maxi(z.pasos - 1, 0)
	if z.pasos > 0 or _heroe_debajo(z):
		return
	z.estado = Pieza.Estado.CAE
	_bajar_tarta(z)


## Baja hasta lo primero sólido que haya en sus columnas. Quien esté encima baja con ella.
func _bajar_tarta(z: Pieza) -> void:
	var lleva_al_heroe := en_suelo and absf(pos.y - z.caja.position.y) <= ROCE and _comparten_columna(z.caja, caja())
	var abajo := z.caja.end.y
	var llega := abajo + _p.velocidad_tarta * Mapa.TILE * DT
	var apoyada := false
	var fila := _ultima(abajo) + 1          # la primera que aún no ocupa
	if fila * Mapa.TILE <= llega and _ocupado_por_tiles(Rect2(z.caja.position.x, fila * Mapa.TILE, z.caja.size.x, 1)):
		llega = fila * Mapa.TILE
		apoyada = true
	for otra in piezas:
		var techo := otra.caja.position.y
		if otra != z and _comparten_columna(otra.caja, z.caja) and techo >= abajo - ROCE and techo <= llega:
			llega = techo
			apoyada = otra.estado != Pieza.Estado.CAE
	z.caja.position.y = llega - z.caja.size.y
	if apoyada:
		z.estado = Pieza.Estado.QUIETA
		eventos.append(&"tarta_cae")
	if lleva_al_heroe:
		var antes := pos.y
		pos.y = z.caja.position.y
		if _ocupado(caja(), z):             # también pisaba otra cosa, que lo sujeta
			pos.y = antes


## Comparte alguna columna, está más abajo y en esa columna no hay nada sólido entre los dos.
func _heroe_debajo(z: Pieza) -> bool:
	var c := caja()
	if not _comparten_columna(z.caja, c) or c.position.y < z.caja.end.y - ROCE:
		return false
	var hueco := c.position.y - z.caja.end.y
	if hueco <= ROCE:
		return true
	var izquierda := maxf(c.position.x, z.caja.position.x)
	var derecha := minf(c.end.x, z.caja.end.x)
	for x in range(_primera(izquierda), _ultima(derecha) + 1):
		var desde := maxf(izquierda, x * Mapa.TILE)
		var hasta := minf(derecha, (x + 1) * Mapa.TILE)
		if not _ocupado(Rect2(desde, z.caja.end.y, hasta - desde, hueco), z):
			return true
	return false


## La carga desliza la galleta que esté quieta. Acaba en un tile entero aunque la última vez la parase el héroe.
func _empujar(z: Pieza) -> void:
	if z.tipo != Pieza.Tipo.GALLETA or z.estado != Pieza.Estado.QUIETA:
		return
	z.estado = Pieza.Estado.DESLIZA
	z.destino = roundf(z.caja.position.x / Mapa.TILE + mirando * _p.recorrido_empuje) * Mapa.TILE
	eventos.append(&"empuje")


## Avanza hasta su destino. Se para antes ante algo sólido, donde se acaba el suelo o al tocar al héroe.
func _deslizar(z: Pieza) -> void:
	var antes := z.caja.position.x
	var sentido := signf(z.destino - antes)
	var llega := move_toward(antes, z.destino, _p.recorrido_empuje * Mapa.TILE / _p.duracion_empuje * DT)
	var para := llega == z.destino
	var ancho := z.caja.size.x
	# La columna en la que entra el borde delantero
	var columna := _ultima(llega + ancho) if sentido > 0 else _primera(llega)
	var entra := Rect2(columna * Mapa.TILE, z.caja.position.y, Mapa.TILE, z.caja.size.y)
	var pisa := Rect2(entra.position.x, z.caja.end.y, Mapa.TILE, 1)
	if _ocupado_por_tiles(entra) or not _ocupado(pisa, z):
		llega = entra.position.x - ancho if sentido > 0 else entra.end.x
		para = true
	var obstaculos: Array[Rect2] = [caja()]
	for otra in piezas:
		if otra != z:
			obstaculos.append(otra.caja)
	for o in obstaculos:
		if o.grow(-ROCE).intersects(Rect2(llega, z.caja.position.y, ancho, z.caja.size.y)):
			llega = o.position.x - ancho if sentido > 0 else o.end.x
			para = true
	z.caja.position.x = llega
	if para:
		z.estado = Pieza.Estado.QUIETA


func _franja_debajo(z: Pieza) -> Rect2:
	return Rect2(z.caja.position.x, z.caja.end.y, z.caja.size.x, 1)


func _comparten_columna(a: Rect2, b: Rect2) -> bool:
	return a.position.x < b.end.x - ROCE and b.position.x < a.end.x - ROCE


## ¿Hay algo sólido, tile o pieza, dentro de `r`? `salvo` no cuenta.
func _ocupado(r: Rect2, salvo: Pieza) -> bool:
	for z in piezas:
		if z != salvo and z.caja.grow(-ROCE).intersects(r):
			return true
	return _ocupado_por_tiles(r)


func _ocupado_por_tiles(r: Rect2) -> bool:
	for y in range(_primera(r.position.y + ROCE), _ultima(r.end.y - ROCE) + 1):
		for x in range(_primera(r.position.x + ROCE), _ultima(r.end.x - ROCE) + 1):
			if _solida(x, y):
				return true
	return false


# --- Cosas, banco y Brote ---

func _tocar_celdas() -> void:
	var c := caja()
	for i in mapa.cosas.size():
		if not cogidas[i] and c.intersects(_rect_celda(mapa.cosas[i])):
			cogidas[i] = true
			eventos.append(&"cosa")
	for b in mapa.bancos:
		if b != banco and c.intersects(_rect_celda(b)):
			banco = b
			eventos.append(&"banco")
	if paraguas_suelo and mapa.paraguas != Mapa.NINGUNA and c.intersects(_rect_celda(mapa.paraguas)):
		paraguas_suelo = false
		paraguas = true
		eventos.append(&"paraguas")
	_cerrar_la_puerta(c)
	# Brote vale a cualquier altura, para que nadie se lo salte por encima
	if not llegando and mapa.brote != Mapa.NINGUNA:
		var columna := _rect_celda(mapa.brote)
		if _comparten_columna(c, columna.grow_individual(_p.distancia_brote * Mapa.TILE, 0, _p.distancia_brote * Mapa.TILE, 0)):
			_perder_el_control()
	if not llegando and mapa.sobrinos != Mapa.NINGUNA:
		if _comparten_columna(c, _rect_celda(mapa.sobrinos).grow_individual(_p.distancia_brote * Mapa.TILE, 0, _p.distancia_brote * Mapa.TILE, 0)):
			_perder_el_control()
	if llegando and en_suelo:
		fin = true
		eventos.append(&"brote")


## Se queda sin botones y sin velocidad de lado. Lo que iba subiendo, baja.
func _perder_el_control() -> void:
	llegando = true
	_acabar_carga()
	vel.x = 0
	_cambio_pendiente = false
	_buffer = 0
	_coyote = 0


func _rect_celda(c: Vector2i) -> Rect2:
	return Rect2(c * Mapa.TILE, Vector2.ONE * Mapa.TILE)


# --- La sala de la cebolla ---

## Se cierra con el héroe entero dentro, a la derecha de la puerta.
func _cerrar_la_puerta(c: Rect2) -> void:
	if cebolla == null or sala_cerrada or mapa.puerta_sala.is_empty():
		return
	if c.position.x >= (mapa.puerta_sala[0].x + 1) * Mapa.TILE:
		sala_cerrada = true
		veces_en_sala += 1
		cebolla.presentar()
		eventos.append(&"sala")


## Las frases ya han salido en pantalla: la escena avisa de que han acabado.
func callar() -> void:
	if cebolla == null:
		return
	cebolla.eventos.clear()
	var rendida := cebolla.callar()
	eventos.append_array(cebolla.eventos)       # el primer aviso: la escena los suena tras llamar
	if rendida:
		salida_abierta = true
		eventos.append(&"rendida")


func _habla_la_cebolla() -> bool:
	return cebolla != null and (cebolla.estado == Cebolla.Estado.PRESENTA or cebolla.estado == Cebolla.Estado.RINDE)


func _mover_cebolla(embiste: bool) -> void:
	if cebolla == null:
		return
	if cebolla.estado == Cebolla.Estado.BOSTEZO and embiste and heroe == Heroe.JOSEM and _toca_a_la_cebolla():
		cebolla.arrancar_capa()
		_acabar_carga()
		_rebote = _pasos(_c.rebote_duracion)
		_rebote_sentido = -1 if pos.x <= cebolla.pies.x else 1
	else:
		var bostezaba := cebolla.estado == Cebolla.Estado.BOSTEZO
		cebolla.paso()
		if bostezaba and cebolla.estado != Cebolla.Estado.BOSTEZO and _toca_a_la_cebolla():
			pos.x = cebolla.caja().position.x - ANCHO / 2      # lo aparta, sin daño
	eventos.append_array(cebolla.eventos)
	if cebolla.pica() and _toca_a_la_cebolla():
		_perder_corazon()
	for peligro in cebolla.peligros:
		if peligro.grow(-ROCE).intersects(caja()):
			_perder_corazon()
	if corazones <= 0:
		_volver_a_empezar()


func _toca_a_la_cebolla() -> bool:
	return cebolla.caja().grow(-ROCE).intersects(caja())


# --- Hojaldres ---

## Pisado, aguanta `hojaldre_aviso` y cae; `hojaldre_vuelve` después de caer vuelve, si no hay nadie dentro.
func _mover_hojaldres(pisa: bool) -> void:
	if pisa and en_suelo:
		var fila := _primera(pos.y)
		var c := caja()
		for x in range(_primera(c.position.x), _ultima(c.end.x) + 1):
			var h := Vector2i(x, fila)
			if celda(x, fila) == Mapa.HOJALDRE and not _h_cuenta.has(h):
				_h_cuenta[h] = _pasos(_p.hojaldre_aviso)
				eventos.append(&"hojaldre_tiembla")
	for h in _h_ausente.keys():
		_h_ausente[h] = maxi(_h_ausente[h] - 1, 0)
		if _h_ausente[h] == 0 and not _rect_celda(h).intersects(caja()):
			_h_ausente.erase(h)
			eventos.append(&"hojaldre_vuelve")
	for h in _h_cuenta.keys():
		_h_cuenta[h] -= 1
		if _h_cuenta[h] <= 0:
			_h_cuenta.erase(h)
			_h_ausente[h] = _pasos(_p.hojaldre_vuelve)
			eventos.append(&"hojaldre_cae")


## Para el dibujo: ¿ya la han pisado y va a caer?
func hojaldre_tiembla(h: Vector2i) -> bool:
	return _h_cuenta.has(h)


# --- Donuts ---

## Una columna de n sube desde el suelo del de abajo hasta `alto_columna_donut`, repartida por igual.
func _poner_donuts() -> void:
	donuts.clear()
	for columna in mapa.columnas:
		var n: int = columna.size()
		var abajo: Vector2i = columna[0]
		var paso_y := (_p.alto_columna_donut - 1.0) * Mapa.TILE / (n - 1) if n > 1 else 0.0
		for i in n:
			var c: Vector2i = columna[i]
			var d := Donut.new()
			d.origen = Vector2((c.x + 0.5) * Mapa.TILE, (abajo.y + 0.5) * Mapa.TILE - i * paso_y)
			d.centro = d.origen
			d.destino = d.origen
			var meta := mapa.destino_de(c)
			if meta != Mapa.NINGUNA:
				d.destino = d.origen + Vector2(meta - c) * Mapa.TILE
				var tiles := _p.velocidad_donut_rapida if mapa.es_rapido(c) else _p.velocidad_donut
				d.velocidad = tiles * Mapa.TILE * DT
			d.duracion_inofensivo = _pasos(_p.inofensivo_donut)
			d.hundimiento = _p.hundimiento_donut * Mapa.TILE
			donuts.append(d)


func _mover_donuts() -> void:
	for d in donuts:
		d.mover()


## Se pisa como un croissant y no desaparece: rebota. De lado o desde abajo hace daño.
func _tocar_donuts(embiste: bool, pies_antes: float) -> void:
	var cae := not en_suelo and vel.y > 0
	for d in donuts:
		if d.inofensivo > 0 or not d.caja().intersects(caja()):
			continue
		if cae and not embiste and pies_antes <= d.caja().position.y + MARGEN_PISAR_DONUT:
			d.pisar()
			eventos.append(&"donut")
			_despegar(_p.altura_rebote, false)
			if _p.rebote_devuelve_segundo_salto:
				segundo_gastado = false
		else:
			_perder_corazon()
			if corazones <= 0:
				_volver_a_empezar()
				return


# --- Croissants y daño ---

func _mover_croissants() -> void:
	for c in croissants:
		if not c.vivo:
			continue
		var x := c.pos.x + c.direccion * _p.velocidad_croissant * Mapa.TILE * DT
		var frente := x + c.direccion * Croissant.ANCHO / 2
		var columna := _ultima(frente) if c.direccion > 0 else _primera(frente)
		var pies := _primera(c.pos.y)
		var sigue := celda(columna, pies) == Mapa.SUELO
		for y in range(_primera(c.pos.y - Croissant.ALTO), pies):
			sigue = sigue and not _solida(columna, y)
		if sigue:
			c.pos.x = x
		else:
			c.direccion = -c.direccion


func _tocar_croissants(embiste: bool, pies_antes: float) -> void:
	var cae := not en_suelo and vel.y > 0
	for c in croissants:
		if not c.vivo or not c.caja().intersects(caja()):
			continue
		var pisa := cae and pies_antes <= c.caja().position.y + MARGEN_PISAR
		if embiste or pisa:
			c.vivo = false
			eventos.append(&"croissant")
			if pisa and not embiste:
				_despegar(_p.altura_rebote, false)
				if _p.rebote_devuelve_segundo_salto:
					segundo_gastado = false
		else:
			_perder_corazon()
			if corazones <= 0:
				_volver_a_empezar()
				return


func _en_caramelo() -> bool:
	var c := caja()
	var y := _primera(pos.y - _p.hundimiento_caramelo * Mapa.TILE)
	return celda(_primera(c.position.x), y) == Mapa.CARAMELO or celda(_ultima(c.end.x), y) == Mapa.CARAMELO


## Se queda hundido un rato antes de volver: volviendo al instante, con la cruceta aún pulsada, se cae otra vez.
func _quemarse() -> void:
	eventos.append(&"caramelo")
	_perder_corazon()
	vel = Vector2.ZERO
	cargando = false
	quemandose = _pasos(_p.pausa_caramelo)
	if quemandose == 0:
		_salir_del_caramelo()


## El héroe no, pero lo demás sigue moviéndose. El parpadeo no descuenta: empieza a contar al volver.
func _seguir_hundido() -> void:
	_mover_piezas()
	_mover_croissants()
	_mover_donuts()
	_mover_hojaldres(false)
	quemandose -= 1
	if quemandose == 0:
		_salir_del_caramelo()


func _salir_del_caramelo() -> void:
	if corazones <= 0:
		_volver_a_empezar()
	else:
		_colocar_en_suelo_firme()


func _volver_a_empezar() -> void:
	_empezar_en(mapa.inicio if banco == Mapa.NINGUNA else banco)
	eventos.append(&"reinicio")


## Nada si está parpadeando.
func _perder_corazon() -> void:
	if invulnerable > 0:
		return
	if paraguas:
		paraguas = false
		invulnerable = _pasos(_p.invulnerable)
		eventos.append(&"paraguas_roto")
		return
	corazones -= 1
	invulnerable = _pasos(_p.invulnerable)
	eventos.append(&"golpe")


func _colocar_en_suelo_firme() -> void:
	pos = _suelo_firme
	_subir_a_la_pieza()                     # ha podido caer una tarta justo ahí
	vel = Vector2.ZERO
	en_suelo = true
	cargando = false
	llegando = false
	quemandose = 0
	segundo_gastado = false
	_salto_cortable = false
	_buffer = 0
	_coyote = _pasos(_p.coyote)
	_h_cuenta.clear()
	_h_ausente.clear()


func _pisa_solo_suelo() -> bool:
	var c := caja()
	var y := _primera(pos.y)
	return celda(_primera(c.position.x), y) == Mapa.SUELO and celda(_ultima(c.end.x), y) == Mapa.SUELO


# --- Cuentas ---

func _gravedad_subida() -> float:
	return 2 * _p.altura_salto * Mapa.TILE / (_p.tiempo_subida * _p.tiempo_subida)


func _pasos(segundos: float) -> int:
	return roundi(segundos * PASOS_POR_SEGUNDO)


func _pies_en(c: Vector2i) -> Vector2:
	return Vector2((c.x + 0.5) * Mapa.TILE, (c.y + 1) * Mapa.TILE)


## Celda donde empieza algo cuyo borde izquierdo (o de arriba) está en `borde`.
func _primera(borde: float) -> int:
	return floori(borde / Mapa.TILE)


## Celda donde acaba algo cuyo borde derecho (o de abajo) está en `borde`: rozar la siguiente no cuenta.
func _ultima(borde: float) -> int:
	return ceili(borde / Mapa.TILE) - 1


func _solida(x: int, y: int) -> bool:
	return celda(x, y) in [Mapa.SUELO, Mapa.BIZCOCHO, Mapa.HOJALDRE]


func _solida_en_fila(y: int) -> bool:
	var c := caja()
	return _solida(_primera(c.position.x), y) or _solida(_ultima(c.end.x), y)
