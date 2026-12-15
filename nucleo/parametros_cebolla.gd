class_name ParametrosCebolla extends Resource
## Los números de la pelea con la cebolla, en tiles y segundos (docs/diseno/cebolla.md).
## Los que se juegan están en mundo/cebolla.tres; los de aquí son el punto de partida que usan las pruebas.

@export var ancho := 3.0                    # su caja con la primera capa
@export var alto := 3.5
@export var encoge := 0.25                  # lo que pierde de alto con cada capa
## Una lista por capa: los ataques que hace antes de bostezar. Quitar la última lista es el recorte de la fase 3.
@export var fases: Array = [["onda", "onda"], ["onda", "rama", "rama"], ["aros", "rama", "aros", "onda"]]
@export var avisos: Array[float] = [0.6, 0.7, 0.8]   # uno por fase
@export var bostezo := 3.0                  # empieza cuando el último ataque ha salido de la sala
@export var aviso_fin_bostezo := 0.5        # al final del bostezo cierra la boca
@export var pausa_capa := 1.0               # de arrancar la capa a la fase siguiente
@export var rebote_capa := 3.0              # lo que retrocede Josem al arrancarla
@export var rebote_duracion := 0.3          # s que tarda en retroceder
@export var onda_velocidad := 8.0
@export var onda_alto := 1.0                # también su ancho
@export var rama_velocidad := 9.0
@export var rama_alto := 3.5
@export var rama_ancho := 1.0
@export var aros_bote := 3.5                # alto del bote
@export var aros_periodo := 1.3             # s de un bote
@export var aros_velocidad := 6.0
@export var aros_lado := 1.0
@export var aros_separacion := 1.0           # s entre el primer aro y el segundo

const ATAQUES: Array[StringName] = [&"onda", &"rama", &"aros"]
const MAS_QUE_CERO: Array[StringName] = [
	&"ancho", &"alto", &"bostezo", &"onda_velocidad", &"onda_alto", &"rama_velocidad", &"rama_alto",
	&"rama_ancho", &"aros_bote", &"aros_periodo", &"aros_velocidad", &"aros_lado", &"rebote_duracion",
]
const CERO_O_MAS: Array[StringName] = [
	&"encoge", &"aviso_fin_bostezo", &"pausa_capa", &"rebote_capa", &"aros_separacion",
]


## Un texto por cada número no válido, con el nombre del campo.
func errores() -> PackedStringArray:
	var lista := PackedStringArray()
	for campo in MAS_QUE_CERO:
		if not get(campo) > 0:
			lista.append("%s tiene que ser mayor que cero" % campo)
	for campo in CERO_O_MAS:
		if not get(campo) >= 0:
			lista.append("%s no puede ser negativo" % campo)
	if fases.is_empty():
		lista.append("fases necesita al menos una capa")
	for i in fases.size():
		if not fases[i] is Array or (fases[i] as Array).is_empty():
			lista.append("la fase %d necesita algún ataque" % (i + 1))
			continue
		for ataque in fases[i]:
			if not StringName(ataque) in ATAQUES:
				lista.append("la fase %d tiene un ataque que no existe: «%s»" % [i + 1, ataque])
	if avisos.size() < fases.size():
		lista.append("hace falta un aviso por cada fase: hay %d y %d fases" % [avisos.size(), fases.size()])
	if alto - encoge * fases.size() <= 0:
		lista.append("con tantas capas la cebolla se queda sin alto")
	if aviso_fin_bostezo > bostezo:
		lista.append("aviso_fin_bostezo no puede pasar de bostezo")
	return lista
