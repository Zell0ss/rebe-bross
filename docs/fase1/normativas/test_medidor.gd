extends GutTest
## NORMATIVA (fase 1). Los números de partida cumplen mecanicas.md §2.
## Usa Parametros.new(), no el .tres: así el claudesigner puede mover los números del juego sin romperla.

const R := Partida.Heroe.REBECA
const J := Partida.Heroe.JOSEM


func test_alturas() -> void:
	var p := Parametros.new()
	assert_true(Medidor.sube(p, J, 3))
	assert_false(Medidor.sube(p, J, 4))
	assert_true(Medidor.sube(p, R, 5))
	assert_false(Medidor.sube(p, R, 6))


func test_huecos() -> void:
	var p := Parametros.new()
	assert_gt(Medidor.ventana_hueco(p, J, 5), 3, "5 se cruza con margen")
	assert_eq(Medidor.ventana_hueco(p, J, 7), 0)
	assert_gt(Medidor.ventana_hueco(p, R, 8), 3)
	assert_eq(Medidor.ventana_hueco(p, R, 11), 0)
