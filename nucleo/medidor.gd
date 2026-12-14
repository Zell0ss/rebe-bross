class_name Medidor extends RefCounted
## Cuánto sube y cuánto cruza cada héroe, probándolo con una Partida en un mapa hecho al vuelo.

const CARRERILLA := 12                      # tiles de suelo antes del obstáculo
const LLEGADA := 12                         # tiles de suelo después
const PASOS_MAXIMOS := 600                  # tope de cada intento: 10 segundos
const NUNCA := -1                           # «no usa el segundo salto»


## ¿Hay algún momento del segundo salto con el que acabe de pie encima de un escalón de `tiles`?
static func sube(p: Parametros, heroe: int, tiles: int) -> bool:
	var suelo := maxi(Mapa.ALTO_MINIMO - 2, tiles + 1)
	var filas: Array[String] = []
	for y in suelo + 2:
		if y >= suelo:
			filas.append("#".repeat(CARRERILLA + LLEGADA))
		else:
			filas.append(".".repeat(CARRERILLA) + ("#" if y >= suelo - tiles else ".").repeat(LLEGADA))
	var mapa := _mapa(filas, suelo)
	var partida := _nueva(mapa, p, heroe)
	for i in PASOS_MAXIMOS:                 # corre hasta tocar el escalón
		partida.paso(Entrada.de(1))
		if partida.vel.x == 0:
			break
	var arriba := func(s: Partida) -> bool: return s.pos.y <= (suelo - tiles) * Mapa.TILE
	return _algun_segundo_salto(mapa, p, heroe, partida.pos, 0.0, 0, arriba)


## En cuántos pasos distintos se puede despegar y cruzar un hueco de `tiles` sin tocar el caramelo.
## 0 es imposible; 3, justísimo.
static func ventana_hueco(p: Parametros, heroe: int, tiles: int) -> int:
	var suelo := Mapa.ALTO_MINIMO - 2
	var filas: Array[String] = []
	for y in suelo + 2:
		if y >= suelo:
			filas.append("#".repeat(CARRERILLA) + "~".repeat(tiles) + "#".repeat(LLEGADA))
		else:
			filas.append(".".repeat(CARRERILLA + tiles + LLEGADA))
	var mapa := _mapa(filas, suelo)
	var partida := _nueva(mapa, p, heroe)
	var carrera: Array[Vector2] = []        # posición y velocidad de cada paso con los pies en el suelo
	var velocidades: Array[float] = []
	while partida.en_suelo and carrera.size() < PASOS_MAXIMOS:
		carrera.append(partida.pos)
		velocidades.append(partida.vel.x)
		partida.paso(Entrada.de(1))

	var mitad := (CARRERILLA + tiles / 2.0) * Mapa.TILE
	var cruza := func(s: Partida) -> bool: return s.pos.x > mitad
	var ventana := 0
	var coyote := roundi(p.coyote * Partida.PASOS_POR_SEGUNDO)
	for despegue in carrera.size() + coyote:
		var desde := mini(despegue, carrera.size() - 1)
		if _algun_segundo_salto(mapa, p, heroe, carrera[desde], velocidades[desde], despegue - desde, cruza):
			ventana += 1
	return ventana


## Prueba a no usar el segundo salto y, con Rebeca, a usarlo en cada paso del vuelo.
static func _algun_segundo_salto(mapa: Mapa, p: Parametros, heroe: int, pos: Vector2, vel_x: float,
		espera: int, llega: Callable) -> bool:
	var vuelo := [0]
	if _intento(mapa, p, heroe, pos, vel_x, espera, NUNCA, llega, vuelo):
		return true
	if heroe != Partida.Heroe.REBECA:
		return false
	for segundo in range(2, vuelo[0] + 1):
		if _intento(mapa, p, heroe, pos, vel_x, espera, segundo, llega, [0]):
			return true
	return false


## Corre `espera` pasos, salta y sigue hacia la derecha hasta pisar suelo. B se mantiene siempre salvo el
## paso anterior al segundo salto, porque soltarlo antes cortaría el primero. Deja en `vuelo` lo que duró.
static func _intento(mapa: Mapa, p: Parametros, heroe: int, pos: Vector2, vel_x: float,
		espera: int, segundo: int, llega: Callable, vuelo: Array) -> bool:
	var s := _nueva(mapa, p, heroe)
	s.pos = pos
	s.vel.x = vel_x
	for i in espera:
		s.paso(Entrada.de(1))
	s.paso(Entrada.de(1, true))
	if not &"salto" in s.eventos:
		return false
	for i in range(1, PASOS_MAXIMOS):
		vuelo[0] = i
		s.paso(Entrada.de(1, segundo == NUNCA or i != segundo - 1))
		if &"golpe" in s.eventos:
			return false
		if s.en_suelo:
			return llega.call(s)
	return false


static func _nueva(mapa: Mapa, p: Parametros, heroe: int) -> Partida:
	var s := Partida.new(mapa, p)
	s.heroe = heroe
	return s


static func _mapa(filas: Array[String], suelo: int) -> Mapa:
	filas[suelo - 1] = "R" + filas[suelo - 1].substr(1)
	var m := Mapa.desde_texto("nombre: medidor\nmapa:\n" + "\n".join(filas))
	assert(m.errores.is_empty(), str(m.errores))
	return m
