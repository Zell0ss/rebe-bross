class_name Cebolla extends RefCounted
## La cebolla de la sala (docs/diseno/cebolla.md): una máquina de estados sin nodos, igual que Croissant.
## Partida la mueve un paso por vez y decide quién se hace daño.

enum Estado { ESPERA, PRESENTA, AVISO, ATAQUE, BOSTEZO, HERIDA, RINDE, RENDIDA }

const PASOS_POR_SEGUNDO := 60               # los mismos que Partida
const DT := 1.0 / PASOS_POR_SEGUNDO
const TILE := 16                            # los mismos que Mapa

var estado := Estado.ESPERA
var capa := 0                               # las que le han arrancado
var ataque: StringName = &""                # el que avisa o lanza
var pasos := 0                              # los que lleva en este estado
var peligros: Array[Rect2] = []             # lo que hace daño, ahora
var eventos: Array[StringName] = []         # lo ocurrido en el último paso
var pies: Vector2                           # centro de sus pies
var sala: Rect2                             # lo que ocupa la pelea: de la puerta de entrada a la de salida

var _p: ParametrosCebolla
var _n := 0                                 # qué ataque de la fase toca


func _init(parametros: ParametrosCebolla, donde_pisa: Vector2, la_sala: Rect2) -> void:
	_p = parametros
	pies = donde_pisa
	sala = la_sala


func copia() -> Cebolla:
	var c := Cebolla.new(_p, pies, sala)
	c.estado = estado
	c.capa = capa
	c.ataque = ataque
	c.pasos = pasos
	c.peligros = peligros.duplicate()
	c.eventos = eventos.duplicate()
	c._n = _n
	return c


func caja() -> Rect2:
	var alto := (_p.alto - _p.encoge * capa) * TILE
	var ancho := _p.ancho * TILE
	return Rect2(pies.x - ancho / 2, pies.y - alto, ancho, alto)


## ¿Hace daño tocarla? Solo cuando está en lo suyo.
func pica() -> bool:
	return estado == Estado.AVISO or estado == Estado.ATAQUE


## Las capas que hay que arrancarle para que se rinda.
func capas_totales() -> int:
	return _p.fases.size()


## En el último medio segundo del bostezo, cierra la boca: es el aviso.
func cierra_la_boca() -> bool:
	return estado == Estado.BOSTEZO and pasos >= _pasos(_p.bostezo - _p.aviso_fin_bostezo)


func presentar() -> void:
	if estado == Estado.ESPERA:
		_ir_a(Estado.PRESENTA)


## Se acabaron las frases. Devuelve verdadero si era la de rendirse.
func callar() -> bool:
	if estado == Estado.PRESENTA:
		_n = 0
		_avisar()
	elif estado == Estado.RINDE:
		_ir_a(Estado.RENDIDA)
		return true
	return false


## Le quitan una capa, mientras bosteza.
func arrancar_capa() -> void:
	eventos.clear()
	capa += 1
	peligros.clear()
	ataque = &""
	_ir_a(Estado.HERIDA)
	eventos.append(&"capa")


## Fuerza un ataque, sea cual sea el estado. Lo usan las pruebas.
func lanzar(nombre: StringName) -> void:
	ataque = nombre
	_ir_a(Estado.ATAQUE)
	eventos.append(&"ataque")
	_mover_peligros()


func paso() -> void:
	eventos.clear()
	match estado:
		Estado.AVISO:
			pasos += 1
			if pasos >= _pasos(_p.avisos[mini(capa, _p.avisos.size() - 1)]):
				lanzar(ataque)
		Estado.ATAQUE:
			pasos += 1
			_mover_peligros()
			if peligros.is_empty() and _han_salido_todos():
				_n += 1
				if _n >= _fase().size():
					ataque = &""
					_ir_a(Estado.BOSTEZO)
					eventos.append(&"bostezo")
				else:
					_avisar()
		Estado.BOSTEZO:
			pasos += 1
			if pasos >= _pasos(_p.bostezo):
				_n = 0
				_avisar()
		Estado.HERIDA:
			pasos += 1
			if pasos >= _pasos(_p.pausa_capa):
				if capa >= capas_totales():
					_ir_a(Estado.RINDE)
				else:
					_n = 0
					_avisar()


func _fase() -> Array:
	return _p.fases[mini(capa, _p.fases.size() - 1)]


func _avisar() -> void:
	ataque = StringName(_fase()[_n])
	_ir_a(Estado.AVISO)
	eventos.append(&"aviso")


func _ir_a(nuevo: Estado) -> void:
	estado = nuevo
	pasos = 0
	if nuevo != Estado.ATAQUE:
		peligros.clear()


# --- Ataques ---

## Lo que ocupa cada peligro en este paso, calculado desde cero: así no hay nada que copiar ni acumular.
func _mover_peligros() -> void:
	peligros.clear()
	var t := pasos * DT
	match ataque:
		&"onda":
			var lado := _p.onda_alto * TILE
			_poner(Rect2(0, pies.y - lado, lado, lado), t * _p.onda_velocidad)
		&"rama":
			var alto := _p.rama_alto * TILE
			_poner(Rect2(0, pies.y - alto, _p.rama_ancho * TILE, alto), t * _p.rama_velocidad)
		&"aros":
			var lado := _p.aros_lado * TILE
			for i in 2:
				var dt := t - i * _p.aros_separacion
				if dt < 0:
					continue
				var u := fposmod(dt / _p.aros_periodo, 1.0)
				var altura := 4.0 * _p.aros_bote * TILE * u * (1.0 - u)
				_poner(Rect2(0, pies.y - altura - lado, lado, lado), dt * _p.aros_velocidad)


## Sale por la izquierda de la cebolla y deja de contar al salir de la sala.
func _poner(r: Rect2, recorrido_tiles: float) -> void:
	r.position.x = caja().position.x - r.size.x - recorrido_tiles * TILE
	if r.end.x > sala.position.x:
		peligros.append(r)


func _han_salido_todos() -> bool:
	return ataque != &"aros" or pasos > _pasos(_p.aros_separacion)


func _pasos(segundos: float) -> int:
	return roundi(segundos * PASOS_POR_SEGUNDO)
