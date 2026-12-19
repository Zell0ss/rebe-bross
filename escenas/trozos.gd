class_name Trozos extends Node2D
## D31: el suelo, en tiras de celdas que Godot guarda ya dibujadas. La cámara solo mueve este nodo; una tira se
## vuelve a dibujar únicamente si algo de sus celdas (o de las de al lado) cambia. Las de la vista se dibujan en
## el mismo fotograma; las de alrededor, de una en una, para que cruzar a la siguiente no se note.

@export var celdas_por_trozo := 8
@export var por_delante := 2                # tiras de más, a cada lado de la vista, que se van adelantando

var lista: Array[Trozo] = []
var _nivel: Node2D
var _ancho: int
var _primera := -1                          # la primera columna que cubre: una de margen, como el dibujo del borde


## Una tira: sabe cuántas veces se ha dibujado.
class Trozo extends Node2D:
	var desde: int
	var hasta: int
	var sucio := true
	var dibujos := 0
	var dueno: Node2D

	func _draw() -> void:
		dibujos += 1
		dueno.dibujar_suelo(self, desde, hasta)


func preparar(nivel: Node2D, ancho: int) -> void:
	for t in lista:
		t.queue_free()
	lista.clear()
	_nivel = nivel
	_ancho = ancho
	var x := _primera
	while x < ancho + 1:
		var t := Trozo.new()
		t.desde = x
		t.hasta = mini(x + celdas_por_trozo, ancho + 1)
		t.dueno = nivel
		t.visible = false                    # al entrar en el árbol, un nodo visible se dibuja sí o sí: así, hasta que haga falta, no
		add_child(t)
		lista.append(t)
		x += celdas_por_trozo


func trozo_de(x: int) -> int:
	return clampi(floori(float(x - _primera) / celdas_por_trozo), 0, lista.size() - 1)


func ensuciar_todo() -> void:
	for t in lista:
		t.sucio = true


## Cambia la celda: ella y sus vecinas de los lados (el borde de una depende de la de al lado).
func ensuciar_celda(c: Vector2i) -> void:
	for x in range(c.x - 1, c.x + 2):
		lista[trozo_de(x)].sucio = true


## Cada fotograma: coloca la cámara y dibuja lo sucio que se ve (y, de uno en uno, lo que está por llegar).
func actualizar(origen: Vector2, pantalla: Vector2, tile: int) -> void:
	if lista.is_empty():
		return
	position = -origen
	var primero := trozo_de(floori(origen.x / tile) - 1)
	var ultimo := trozo_de(ceili((origen.x + pantalla.x) / tile) + 1)
	for i in range(primero, ultimo + 1):
		_pedir(lista[i])
	var adelantado := false
	for paso in range(1, por_delante + 1):
		for i in [ultimo + paso, primero - paso]:
			if not adelantado and i >= 0 and i < lista.size() and lista[i].sucio:
				_pedir(lista[i])
				adelantado = true


func _pedir(t: Trozo) -> void:
	if not t.sucio:
		return
	t.sucio = false
	if t.visible:
		t.queue_redraw()
	else:
		t.visible = true                    # al mostrarse se dibuja
