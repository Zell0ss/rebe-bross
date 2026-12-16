extends GutTest
## D28: la rampa azul entra al final de la paleta, sin mover ningún puesto.

const Nivel := preload("res://escenas/nivel.gd")
const DE_ANTES: Array[String] = ["2B1408", "4A2A1A", "6E4630", "94684A", "8A4513", "C97A28", "E8A33D", "FFD27A", "B98A5E", "DDB98A", "F3DDB3", "FFF4DC", "C8604A", "E88A5A", "F6B680", "FBD9A8", "36401C", "5C6B2A", "8C9A3E", "BFC668", "5E1B1B", "9C2F2A", "CF5240", "EE8A6A", "16343A", "23585C", "3C8582", "7DB8A8", "2E2038", "553A5C", "85607F", "B893A4"]
const AZULES: Array[String] = ["1e2f55", "2f4f80", "4d7bb5", "8ab4e0"]


func _colores() -> Array[String]:
	var lista: Array[String] = []
	for linea in FileAccess.get_file_as_string("res://mundo/paleta.hex").split("\n", false):
		lista.append(Color(linea.strip_edges()).to_html(false))
	return lista


func test_los_32_primeros_no_se_han_movido() -> void:
	var antes := DE_ANTES.map(func(c: String) -> String: return Color(c).to_html(false))
	assert_eq(Array(_colores().slice(0, 32)), antes)


func test_los_cuatro_azules_van_al_final() -> void:
	assert_eq(Array(_colores().slice(32)), Array(AZULES))


func test_tono_cuenta_los_36_y_nombra_los_azules() -> void:
	assert_eq(Nivel.Tono.TOTAL, 36)
	assert_eq([Nivel.Tono.get("AZUL_SOMBRA"), Nivel.Tono.get("AZUL_OSCURO"), Nivel.Tono.get("AZUL"), Nivel.Tono.get("AZUL_CLARO")], [32, 33, 34, 35])
