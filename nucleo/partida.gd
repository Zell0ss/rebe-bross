class_name Partida extends RefCounted
## Todo el estado que cambia y las reglas (D15). Sin nodos, ni Input, ni tiempo real, ni azar.

enum Heroe { REBECA, JOSEM }

const ANCHO := 12.0                         # misma caja para los dos: cambiar nunca encaja a nadie en una pared
const ALTO := 28.0
const PASOS_POR_SEGUNDO := 60
const DT := 1.0 / PASOS_POR_SEGUNDO
const MARGEN_PISAR := 6.0                   # píxeles por debajo de lo alto del croissant que aún cuentan como pisar
const VECINAS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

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
var eventos: Array[StringName]              # lo ocurrido en el último paso

var _p: Parametros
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


func _init(m: Mapa, parametros: Parametros) -> void:
	mapa = m
	_p = parametros
	reiniciar()


## Todo como al empezar. Los botones siguen como estaban: mantener B no salta al volver.
func reiniciar() -> void:
	heroe = Heroe.REBECA
	corazones = _p.corazones
	invulnerable = 0
	mirando = 1
	_rotos.clear()
	_espera_carga = 0
	_cambio_pendiente = false
	_suelo_firme = _pies_en(mapa.inicio)
	_colocar_en_suelo_firme()
	croissants.clear()
	for c in mapa.croissants:
		var nuevo := Croissant.new()
		nuevo.pos = _pies_en(c)
		croissants.append(nuevo)


## Como Mapa.celda, pero "." donde el bizcocho ya se rompió.
func celda(x: int, y: int) -> String:
	return Mapa.AIRE if _rotos.has(Vector2i(x, y)) else mapa.celda(x, y)


func caja() -> Rect2:
	return Rect2(pos.x - ANCHO / 2, pos.y - ALTO, ANCHO, ALTO)


func paso(e: Entrada) -> void:              # 1/60 s
	eventos.clear()
	var pulsa_saltar := e.saltar and not _saltar_antes
	var pulsa_carga := e.carga and not _carga_antes
	var pulsa_cambiar := e.cambiar and not _cambiar_antes
	_saltar_antes = e.saltar
	_carga_antes = e.carga
	_cambiar_antes = e.cambiar
	if quemandose > 0:
		_seguir_hundido()
		return
	invulnerable = maxi(invulnerable - 1, 0)
	_espera_carga = maxi(_espera_carga - 1, 0)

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
	_mover_croissants()
	_tocar_croissants(embiste, pies_antes)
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
	if cargando:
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
	return choca


## Rompe el grupo entero de bizcochos que se tocan por los lados o en vertical.
func _romper(origen: Vector2i) -> void:
	var pendientes: Array[Vector2i] = [origen]
	while not pendientes.is_empty():
		var c: Vector2i = pendientes.pop_back()
		if celda(c.x, c.y) != Mapa.BIZCOCHO:
			continue
		_rotos[c] = true
		for v in VECINAS:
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
	else:
		var suelo := _primera(pos.y)
		if _solida_en_fila(suelo):
			pos.y = suelo * Mapa.TILE
			vel.y = 0
			en_suelo = true
			segundo_gastado = false
			_salto_cortable = false
	if en_suelo:
		_coyote = _pasos(_p.coyote)
	else:
		if not estaba_en_suelo:
			_coyote = maxi(_coyote - 1, 0)
		_acabar_carga()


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
	_perder_corazon()
	vel = Vector2.ZERO
	cargando = false
	quemandose = _pasos(_p.pausa_caramelo)
	if quemandose == 0:
		_salir_del_caramelo()


## Solo se mueven los croissants. El parpadeo no descuenta: empieza a contar al volver.
func _seguir_hundido() -> void:
	_mover_croissants()
	quemandose -= 1
	if quemandose == 0:
		_salir_del_caramelo()


func _salir_del_caramelo() -> void:
	if corazones <= 0:
		_volver_a_empezar()
	else:
		_colocar_en_suelo_firme()


func _volver_a_empezar() -> void:
	reiniciar()
	eventos.append(&"reinicio")


## Nada si está parpadeando.
func _perder_corazon() -> void:
	if invulnerable > 0:
		return
	corazones -= 1
	invulnerable = _pasos(_p.invulnerable)
	eventos.append(&"golpe")


func _colocar_en_suelo_firme() -> void:
	pos = _suelo_firme
	vel = Vector2.ZERO
	en_suelo = true
	cargando = false
	quemandose = 0
	segundo_gastado = false
	_salto_cortable = false
	_buffer = 0
	_coyote = _pasos(_p.coyote)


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
	return celda(x, y) in [Mapa.SUELO, Mapa.BIZCOCHO]


func _solida_en_fila(y: int) -> bool:
	var c := caja()
	return _solida(_primera(c.position.x), y) or _solida(_ultima(c.end.x), y)
