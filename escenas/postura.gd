class_name Postura
extends RefCounted
## Qué animación toca al héroe. Se le da la partida después de cada paso. No cambia ninguna regla.

const PASOS_GOLPE := 18
const PASOS_PREPARAR_CARGA := 2
const PASOS_CHOQUE := 6
const PASOS_SEGUNDO_SALTO := 12

var animacion: StringName = &"quieto"
var pasos := 0                  # los que lleva en esta animación

var _heroe := -1
var _golpe := 0                 # pasos que quedan de cada cosa
var _choque := 0
var _segundo_salto := 0
var _cargando := 0              # pasos que lleva cargando


func reiniciar() -> void:
	animacion = &"quieto"
	pasos = 0
	_heroe = -1
	_olvidar()


func paso(s: Partida) -> void:
	_golpe = maxi(_golpe - 1, 0)
	_choque = maxi(_choque - 1, 0)
	_segundo_salto = maxi(_segundo_salto - 1, 0)
	if s.heroe != _heroe:       # lo que hacía el otro no se hereda
		_heroe = s.heroe
		_choque = 0
		_segundo_salto = 0
	if s.en_suelo:
		_segundo_salto = 0
	if &"golpe" in s.eventos:
		_golpe = PASOS_GOLPE
	if &"choque" in s.eventos:
		_choque = PASOS_CHOQUE
	if &"salto_doble" in s.eventos:
		_segundo_salto = PASOS_SEGUNDO_SALTO
	if &"reinicio" in s.eventos:
		_olvidar()
	_cargando = _cargando + 1 if s.cargando else 0

	var nueva := _que_toca(s)
	pasos = pasos + 1 if nueva == animacion else 0
	animacion = nueva


func _que_toca(s: Partida) -> StringName:
	if s.quemandose > 0 or _golpe > 0:
		return &"golpe"
	if s.cargando:
		return &"carga_prep" if _cargando <= PASOS_PREPARAR_CARGA else &"carga"
	if _choque > 0:
		return &"choque"
	if not s.en_suelo:
		if _segundo_salto > 0:
			return &"segundo_salto"
		return &"salto" if s.vel.y < 0 else &"caida"
	return &"correr" if s.vel.x != 0 else &"quieto"


func _olvidar() -> void:
	_golpe = 0
	_choque = 0
	_segundo_salto = 0
	_cargando = 0
