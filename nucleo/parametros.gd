class_name Parametros extends Resource
## Los números del juego, en tiles y segundos. Los que se juegan están en mundo/parametros.tres;
## los de aquí son el punto de partida que usan las pruebas.

@export var velocidad := 7.5                # tiles/s
@export var tiempo_arranque := 0.08         # s, de parado a tope
@export var tiempo_frenada := 0.06          # s, de tope a parado
@export var altura_salto := 3.3             # tiles
@export var tiempo_subida := 0.36           # s hasta lo más alto
@export var altura_segundo_salto := 2.0     # tiles que suma
@export var multiplicador_caida := 1.3      # gravedad al caer, respecto a la de subir
@export var caida_maxima := 20.0            # tiles/s
@export var corte_salto := 0.45             # velocidad que queda al soltar B subiendo
@export var coyote := 0.08                  # s
@export var buffer_salto := 0.1             # s
@export var recorrido_carga := 4.0          # tiles
@export var duracion_carga := 0.22          # s
@export var espera_carga := 0.3             # s
@export var hundimiento_caramelo := 0.5     # tiles que hay que hundirse para que queme
@export var pausa_caramelo := 0.7           # s hundido, sin control, antes de volver
@export var corazones := 3
@export var invulnerable := 1.5             # s
@export var altura_rebote := 1.5            # tiles
@export var rebote_devuelve_segundo_salto := true
@export var velocidad_croissant := 3.125    # tiles/s
@export var temblor_tarta := 0.5            # s que avisa antes de caer
@export var velocidad_tarta := 12.0         # tiles/s
@export var recorrido_empuje := 4.0         # tiles que se desliza la galleta con cada carga
@export var duracion_empuje := 0.3          # s
@export var distancia_brote := 0.5          # tiles antes de su columna a los que se llega
@export var hojaldre_aviso := 0.6           # s que aguanta el hojaldre desde que se pisa
@export var hojaldre_vuelve := 2.0          # s que tarda en volver, contados desde que cae
@export var velocidad_donut := 3.0          # tiles/s, ruta marcada con *
@export var velocidad_donut_rapida := 9.0   # tiles/s, ruta marcada con !
@export var hundimiento_donut := 0.25       # tiles que baja al pisarlo
@export var inofensivo_donut := 0.3         # s sin hacer daño ni rebotar tras un pisotón
@export var alto_columna_donut := 3.5       # tiles que sube una columna de donuts desde el suelo del de abajo

const MAS_QUE_CERO: Array[StringName] = [
	&"velocidad", &"tiempo_arranque", &"tiempo_frenada", &"altura_salto", &"tiempo_subida",
	&"multiplicador_caida", &"caida_maxima", &"recorrido_carga", &"duracion_carga", &"corazones",
	&"velocidad_tarta", &"recorrido_empuje", &"duracion_empuje",
	&"hojaldre_aviso", &"hojaldre_vuelve", &"velocidad_donut", &"velocidad_donut_rapida", &"alto_columna_donut",
]
## Aquí el cero vale: apaga esa regla.
const CERO_O_MAS: Array[StringName] = [
	&"altura_segundo_salto", &"corte_salto", &"coyote", &"buffer_salto", &"espera_carga",
	&"hundimiento_caramelo", &"pausa_caramelo", &"invulnerable", &"altura_rebote", &"velocidad_croissant",
	&"temblor_tarta", &"distancia_brote", &"hundimiento_donut", &"inofensivo_donut",
]
## Tiles por segundo. A partir de aquí algo avanzaría un tile por paso y atravesaría paredes.
const VELOCIDAD_LIMITE := 60.0


## Un texto por cada número no válido, con el nombre del campo.
func errores() -> PackedStringArray:
	var lista := PackedStringArray()
	for campo in MAS_QUE_CERO:
		if not get(campo) > 0:
			lista.append("%s tiene que ser mayor que cero" % campo)
	for campo in CERO_O_MAS:
		if not get(campo) >= 0:
			lista.append("%s no puede ser negativo" % campo)
	if not lista.is_empty():
		return lista
	var velocidades := {
		"velocidad": velocidad,
		"caida_maxima": caida_maxima,
		"velocidad_croissant": velocidad_croissant,
		"recorrido_carga / duracion_carga": recorrido_carga / duracion_carga,
		"velocidad_tarta": velocidad_tarta,
		"velocidad_donut": velocidad_donut,
		"velocidad_donut_rapida": velocidad_donut_rapida,
		"recorrido_empuje / duracion_empuje": recorrido_empuje / duracion_empuje,
		"altura_salto / tiempo_subida": 2 * altura_salto / tiempo_subida,
	}
	for nombre in velocidades:
		if velocidades[nombre] >= VELOCIDAD_LIMITE:
			lista.append("%s es demasiado: %.0f tiles por segundo" % [nombre, velocidades[nombre]])
	if lista.is_empty():
		var gravedad := 2 * altura_salto / (tiempo_subida * tiempo_subida)
		for campo in [&"altura_segundo_salto", &"altura_rebote"]:
			if sqrt(2 * gravedad * get(campo)) >= VELOCIDAD_LIMITE:
				lista.append("%s es demasiado alto" % campo)
	return lista
