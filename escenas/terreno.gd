class_name Terreno
extends RefCounted
## Qué dibujos lleva cada casilla: la regla de montar() en sprites/terreno/hoja.py y de las fichas.
## «celda» es una función (x, y) -> letra del mapa. Cada pieza es [sprite, animación, fotograma].

const MATERIALES := {Mapa.SUELO: "suelo", Mapa.BIZCOCHO: "bizcocho"}
const ALMENDRA_CADA := 17                   # bloques de interior de suelo por cada uno con detalle
const BURBUJA_EN := [1, 4]                  # qué columnas de cada 7 burbujean
const BURBUJA_CICLO := 12                   # fotogramas: 4 de burbuja y 8 de descanso
const BURBUJA_DESFASE := 5                  # fotogramas de ventaja por columna


## Interior y, encima, los bordes hacia lo que no sea del mismo material. Vacía si no es macizo.
static func solido(celda: Callable, x: int, y: int) -> Array:
	var c: String = celda.call(x, y)
	if not MATERIALES.has(c):
		return []
	var sprite: String = MATERIALES[c]
	var suelo := c == Mapa.SUELO
	# Bajo el caramelo no hay borde de arriba: ahí no se pisa
	var encima: String = celda.call(x, y - 1)
	var arriba := encima != c and encima != Mapa.CARAMELO
	var izquierda: bool = celda.call(x - 1, y) != c
	var derecha: bool = celda.call(x + 1, y) != c
	var variante := (x + y) % 2
	if suelo:
		variante = 1 if azar(x, y, ALMENDRA_CADA) == 0 and not arriba else 0
	var piezas := [[sprite, "interior", variante]]
	if arriba:
		piezas.append([sprite, "arriba", azar(x, y, 2) if suelo else 0])
	if izquierda:
		piezas.append([sprite, "izquierda", 0])
	if derecha:
		piezas.append([sprite, "derecha", 0])
	if celda.call(x, y + 1) != c:
		piezas.append([sprite, "abajo", 0])
	if suelo and arriba:
		if izquierda:
			piezas.append([sprite, "arriba_fin_izquierda", 0])
		if derecha:
			piezas.append([sprite, "arriba_fin_derecha", 0])
	return piezas


## La superficie o el interior del caramelo. Vacía si no lo hay.
static func caramelo(celda: Callable, x: int, y: int, paso: int, sprites: Sprites) -> Array:
	if celda.call(x, y) != Mapa.CARAMELO:
		return []
	var animacion := "superficie" if celda.call(x, y - 1) != Mapa.CARAMELO else "interior"
	return ["caramelo", animacion, sprites.fotograma("caramelo", animacion, paso)]


## El fotograma de burbuja que toca en esta casilla de superficie, o -1.
static func burbuja(celda: Callable, x: int, y: int, paso: int, sprites: Sprites) -> int:
	if celda.call(x, y) != Mapa.CARAMELO or celda.call(x, y - 1) == Mapa.CARAMELO or not (x % 7) in BURBUJA_EN:
		return -1
	var k := (int(paso * sprites.velocidad("caramelo", "burbuja") / Sprites.PASOS_POR_SEGUNDO)
		+ x * BURBUJA_DESFASE) % BURBUJA_CICLO
	return k if k < sprites.fotogramas("caramelo", "burbuja") else -1


## Siempre lo mismo para la misma celda.
static func azar(x: int, y: int, n: int) -> int:
	return ((x * 73856093) ^ (y * 19349663)) % n
