---
fase: 1
titulo: Gimnasio y consola
plan: arquitecto        # crea contratos: formato de mapa, parámetros, simulación, export
fecha: 2026-12-14
aprobado: Josem, 2026-12-14, con D15 y D16
---

# Fase 1: gimnasio y consola — plan

**Objetivo:** una sala con cajas en la que Josem decida si da gusto moverse y fije las medidas, y la prueba de que Godot corre en la Penny Arcade.

**Arquitectura:** las reglas del juego viven en una simulación sin nodos (`nucleo/`), que avanza de 1/60 en 1/60 s. La escena solo lee botones, llama a `paso()` y dibuja (D15). El mapa es un texto (D16) y los números, un `.tres`.

**Técnica:** Godot 4.7.2 (`C:\Program Files\godot\Godot_v4.7.2-stable_win64_console.exe`, abajo `$GODOT`), GDScript, GUT 9.7.1. Sonidos con Python y su biblioteca estándar.

**Diseño:** `docs/diseno/mecanicas.md` (§1-§4 y §7) y `docs/diseno/sonidos.md`. Lo que aquí no se nombra no entra: banco, paraguas, tarta, galleta, carteles, cosas perdidas, arte y música.

**Fecha que manda:** que Josem juegue el gimnasio como muy tarde el 17 de diciembre. El nivel del 25 no puede empezar sin las medidas.

## Restricciones para todo el plan

- **Que valga también en Godot 4.3** (D8). Nada de diccionarios con tipo, `@abstract` ni argumentos variables. Si se baja, GUT pasa a la 9.4.0.
- Renderer Compatibility, 320×240 ×2 entero y sin filtrado, física a 60 pasos por segundo.
- `nucleo/` no usa nodos, `Input`, física de Godot, tiempo real ni azar.
- Nada de números del juego en los scripts de escena: salen de `mundo/parametros.tres`. Los valores por defecto de `parametros.gd` son solo el punto de partida que usan las pruebas.
- Colores solo de `mundo/paleta.hex`.
- Los ficheros de `docs/fase1/normativas/` se **copian** sin cambiarlos. Se pueden añadir pruebas en otros ficheros `test_*.gd`.
- Commit al acabar cada tarea, solo con sus ficheros.

**Lista previa (convención §4).** ¿Borra o sobrescribe datos? No. ¿API externa? No, gasto 0; solo se descarga GUT. ¿Producción? No; la SD la copia Josem.

## Qué puede morder

| Caso | Qué debe pasar | Tarea |
|---|---|---|
| Mapa con una errata | El juego enseña el error con línea y columna; no se cierra | 4 |
| Un número a cero o negativo en el `.tres` | Se avisa por su nombre; nada de divisiones por cero | 2 y 4 |
| El `.pck` sin los `.txt`, que Godot no exporta solo | Se incluyen y se comprueba con el `.pck`, no con el editor | 6 |
| Izquierda y derecha a la vez | Se queda quieto | 4 |
| Falta un sonido | Silencio, sin error | 5 |

## Ficheros

| Fichero | Para qué |
|---|---|
| `project.godot`, `.gutconfig.json`, `addons/gut/` | Proyecto en la raíz del repo, y pruebas |
| `nucleo/mapa.gd` | Lee y valida el mapa. No cambia después de leerse |
| `nucleo/parametros.gd`, `mundo/parametros.tres` | Los números del juego |
| `nucleo/entrada.gd`, `nucleo/croissant.gd` | Botones de un paso; datos de un croissant |
| `nucleo/partida.gd` | Todo el estado que cambia y las reglas |
| `nucleo/medidor.gd`, `herramientas/medir.gd` | Cuánto sube y cruza cada uno con los números actuales |
| `escenas/gimnasio.tscn`, `escenas/gimnasio.gd` | Botones, dibujo con cajas, cámara, marcador, sonido |
| `herramientas/sonidos.py`, `sonidos/*.wav` | Efectos provisionales |
| `niveles/gimnasio.txt` | El mapa |
| `pruebas/unidad/` | Copia de las normativas y las que añadas |

**Orden de las pruebas**, desde la raíz:

```bash
"$GODOT" --headless --path . --import
"$GODOT" --headless --path . -s addons/gut/gut_cmdln.gd -gexit
```

Sale con 0 si todo pasa. **Mira también el total:** GUT se salta un fichero que no compile, y entonces pasarían «todas» siendo menos.

---

## H1. Las reglas

### Tarea 1: proyecto y mapa

**Interfaz que produce**
```gdscript
class_name Mapa extends RefCounted
const TILE := 16
var nombre: String
var ancho: int
var alto: int
var inicio: Vector2i                # celda de la R
var croissants: Array[Vector2i]     # celdas de las C
var filas: PackedStringArray        # sin R ni C: ahí queda "."
var errores: PackedStringArray      # vacío = mapa válido
static func desde_texto(texto: String) -> Mapa
static func desde_archivo(ruta: String) -> Mapa
func celda(x: int, y: int) -> String   # "." aire, "#" suelo, "~" caramelo, "%" bizcocho
```

**Formato (D16).** Cabecera `clave: valor` (hoy solo `nombre`), comentarios con `;`, una línea `mapa:` y después una letra por tile. Todas las filas miden lo mismo y el mapa ocupa al menos una pantalla, 20×15.
Símbolos: `.` `#` `~` `%`, `R` (inicio, una sola) y `C` (croissant). R y C necesitan `#` justo debajo. Cualquier otro es un error con texto `linea N, columna M`, contando desde 1 y en el archivo entero. Fuera del mapa: pared a los lados, aire arriba, caramelo abajo.

- [ ] Crear `project.godot`: lo del smoke test en ventana y renderer, nombre «Rebe Bros» y `filesystem/import/blender/enabled=false` (hay `.blend` en `sprites/`). Crear `sprites/sketches/.gdignore`; `docs/.gdignore` ya está.
- [ ] Instalar GUT 9.7.1 desde `https://github.com/bitwes/Gut/archive/refs/tags/v9.7.1.zip`, solo `addons/gut/`, con su licencia. `.gutconfig.json`: directorio `res://pruebas/unidad`, prefijo `test_`.
- [ ] Copiar `test_mapa.gd` a `pruebas/unidad/`. Ejecutar: falla porque no existe `Mapa`.
- [ ] Escribir `nucleo/mapa.gd`. Ejecutar: 6 de 6. Commit.

### Tarea 2: la partida

**Interfaz que produce**
```gdscript
class_name Parametros extends Resource      # campos en la tabla
func errores() -> PackedStringArray         # un texto por cada número no válido, con el nombre del campo

class_name Entrada extends RefCounted       # botones MANTENIDOS en este paso
var direccion: int                          # -1, 0, 1
var saltar: bool
var carga: bool
var cambiar: bool
static func de(d := 0, s := false, c := false, r := false) -> Entrada

class_name Croissant extends RefCounted
const ANCHO := 20.0
const ALTO := 18.0
var pos: Vector2                            # centro de los pies
var direccion: int                          # empieza en -1
var vivo: bool
func caja() -> Rect2

class_name Partida extends RefCounted
enum Heroe { REBECA, JOSEM }                # empieza Rebeca
const ANCHO := 12.0                         # misma caja para los dos: cambiar nunca encaja a nadie en una pared
const ALTO := 28.0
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
var croissants: Array[Croissant]
var eventos: Array[StringName]              # lo ocurrido en el último paso
func _init(m: Mapa, parametros: Parametros) -> void
func paso(e: Entrada) -> void               # 1/60 s
func reiniciar() -> void                    # todo como al empezar
func celda(x: int, y: int) -> String        # como Mapa.celda, pero "." donde el bizcocho ya se rompió
func caja() -> Rect2
```

**Eventos**, que son también los nombres de los sonidos: `salto`, `salto_doble`, `carga`, `bizcocho`, `cambio_rebeca`, `cambio_josem`, `golpe`, `croissant`, `reinicio`.

| Parámetro | Valor | Unidad |
|---|---|---|
| `velocidad` | 7.5 | tiles/s |
| `tiempo_arranque` / `tiempo_frenada` | 0.08 / 0.06 | s, de parado a tope y al revés |
| `altura_salto` | 3.3 | tiles |
| `tiempo_subida` | 0.36 | s hasta lo más alto |
| `altura_segundo_salto` | 2.0 | tiles que suma |
| `multiplicador_caida` | 1.3 | gravedad al caer, respecto a la de subir |
| `caida_maxima` | 20.0 | tiles/s |
| `corte_salto` | 0.45 | velocidad que queda al soltar B subiendo |
| `coyote` / `buffer_salto` | 0.08 / 0.1 | s |
| `recorrido_carga` / `duracion_carga` / `espera_carga` | 4.0 / 0.22 / 0.3 | tiles / s / s |
| `hundimiento_caramelo` | 0.5 | tiles que hay que hundirse para que queme |
| `corazones` | 3 | entero |
| `invulnerable` | 1.5 | s |
| `altura_rebote` | 1.5 | tiles |
| `rebote_devuelve_segundo_salto` | true | provisional, lo decide el claudesigner |
| `velocidad_croissant` | 3.125 | tiles/s (los 50 px/s de `estilo.md`) |

**Reglas que las pruebas no dejan claras del todo**
- Gravedad `2·altura/tiempo²` e impulso `2·altura/tiempo`. El desplazamiento vertical de cada paso usa la media de la velocidad de antes y la de después: así el salto mide lo que dice el parámetro.
- Se mueve primero en X y luego en Y, ajustando a la celda. Nada avanza un tile entero en un paso, así que no hace falta más.
- **Segundo salto:** Rebeca en el aire, pasado el coyote. Se recupera al pisar suelo. El gastado es común a los dos.
- **Carga:** solo desde el suelo, en la dirección pulsada o hacia donde mira. Acaba al completar el recorrido, al chocar o al dejar el suelo, y entonces la velocidad baja a la de correr. Rompe el grupo entero de `%` que se toque por los lados o en vertical, y sigue. Mientras dura, los croissants caen y no hacen daño.
- **Pisar:** cayendo, con los pies del paso anterior como mucho 6 px por debajo de lo alto del croissant. El rebote no se corta al soltar B.
- **Suelo firme**, donde devuelve el caramelo: la última posición con las dos esquinas de los pies sobre `#`. El `%` no cuenta.
- Durante el parpadeo, el caramelo devuelve a suelo firme pero no quita corazón.
- **El croissant** solo anda sobre `#`, y se da la vuelta ante `#` o `%`.

- [ ] Copiar `test_partida.gd`. Ejecutar: falla.
- [ ] Escribir los cuatro ficheros de `nucleo/` hasta que pasen las 18 pruebas.
- [ ] Añadir `test_parametros.gd`, que falle antes: `errores()` está vacío con los valores por defecto; poner a 0 `tiempo_subida`, `duracion_carga`, `velocidad` o `corazones`, uno cada vez, da un texto que contiene ese nombre; y `mundo/parametros.tres` carga, no tiene errores y **contiene escrito cada campo exportado**. Esto último, porque Godot omite los valores iguales al de por defecto y el claudesigner no vería qué puede tocar.
- [ ] Escribir `mundo/parametros.tres` a mano, en el orden de la tabla. Commit.

### Tarea 3: el medidor

**Interfaz que produce**
```gdscript
class_name Medidor extends RefCounted
static func sube(p: Parametros, heroe: int, tiles: int) -> bool
static func ventana_hueco(p: Parametros, heroe: int, tiles: int) -> int
```
Prueban con una `Partida` en un mapa hecho al vuelo, corriendo desde lejos. `sube` busca algún momento del segundo salto con el que se acabe de pie arriba. `ventana_hueco` cuenta en cuántos pasos distintos se puede despegar y llegar sin tocar el caramelo, eligiendo el mejor segundo salto para cada uno: 0 es imposible y 3 es justísimo.
**Ojo:** al buscar el segundo salto se suelta B, y soltar pronto corta el primero. Hay que incluir el caso de no soltarlo nunca; si no, a Josem le salen huecos de 3.

- [ ] Copiar `test_medidor.gd`. Falla; escribir `nucleo/medidor.gd`; pasa.
- [ ] `herramientas/medir.gd` (`extends SceneTree`) carga `mundo/parametros.tres` e imprime la altura máxima de cada uno, la ventana de los huecos de 2 a 12 y el recorrido de la carga.
  `"$GODOT" --headless --path . -s herramientas/medir.gd`. Con los números de partida debe salir:

| | Josem | Rebeca |
|---|---|---|
| Altura máxima | 3 | 5 |
| Ventana de hueco | 5 → 11, 6 → 3, 7 → 0 | 8 → 19, 9 → 11, 10 → 3, 11 → 0 |

  Un paso arriba o abajo en las ventanas no es un fallo. Commit.

**PARADA H1.** Informe en `docs/fase1/H1-informe.md`, con la salida de las pruebas y la de `medir.gd`.

---

## H2. El gimnasio jugable

### Tarea 4: la escena

**Interfaz que produce**, para poder probarla sin ventana:
```gdscript
# escenas/gimnasio.gd, extends Node2D
var partida: Partida                        # null si hay errores
var errores: PackedStringArray
func cargar(ruta_mapa: String, parametros: Parametros) -> void
func leer_entrada() -> Entrada
```

| Acción | Mando (índice de Godot) | Teclado |
|---|---|---|
| `izquierda` / `derecha` | cruceta 13 / 14 | flechas |
| `saltar` | 0 | Z o espacio |
| `carga` | 1 | X |
| `cambiar` | 10 (R1) | C |
| `pausa` | 6 (Start) | Intro |
| `reiniciar`, solo en el gimnasio | 4 (Select) | R |

Los índices del mando son una suposición hasta probar la consola (H3).

**Se dibuja** con `_draw()`, solo lo que cabe en pantalla: suelo en masa con el borde de arriba en crema, caramelo en rojo, bizcocho en crema con grietas, croissant dorado y fondo cielo. Rebeca es una caja uva y Josem, teal, con un ojo que enseña hacia dónde miran; parpadean con `invulnerable`. Cámara centrada en el héroe, en píxeles enteros y sin salirse del mapa.

**Sensación de la carga:** 2 px de temblor durante 0,1 s al romper bizcocho, y cuatro migas. Son dibujo: no tocan `Partida`. Esos números, en `@export` de la escena.

**Marcador:** corazones, héroe, y alto y largo del último salto en tiles con un decimal. Con esos dos números Josem dice «así me gusta» sobre algo medible.

- [ ] Copiar `gimnasio.txt` a `niveles/` y `test_gimnasio.gd` a `pruebas/unidad/`. Deben pasar las 4; si no, el fallo está en `nucleo/`.
- [ ] Añadir `test_escena.gd`, que falle antes: la escena abre `gimnasio.txt` sin errores; un mapa con `?` deja `partida` en null y el error visible en un `Label`; unos parámetros con `tiempo_subida = 0`, lo mismo; con izquierda y derecha pulsadas, `leer_entrada().direccion` es 0; en pausa, `partida.pos` no cambia.
- [ ] Escribir la escena y ponerla como principal. Mirarla en marcha y guardar dos capturas en `docs/fase1/capturas/`. Commit.

### Tarea 5: sonidos provisionales

- [ ] `herramientas/sonidos.py`, con `wave`, `math` y `random.Random(semilla)`, escribe `sonidos/<evento>.wav` para los ocho eventos de sonido (todos menos `reinicio`), mono, 16 bits, 22050 Hz. El carácter de cada uno, en `docs/diseno/sonidos.md`. `salto_doble` es `salto` más agudo.
- [ ] Su comprobación, `python herramientas/sonidos.py --comprobar`, sale con 1 si alguno falta, dura más de 0,5 s o su pico se aparta más de 1 dB de −6 dBFS.
- [ ] La escena los toca al leer `partida.eventos`, con varias voces. Prueba en `test_escena.gd`: con un evento sin fichero no hay error. Commit.

**PARADA H2.** Informe. Después de la revisión **juega Josem**, en el PC y mejor con mando. Responde a las tres preguntas de `mecanicas.md` §7 y pide cambios; se hacen en `mundo/parametros.tres` y se repite `medir.gd`. Cuando diga que sí, el claudesigner apunta las medidas.

---

## H3. La consola

No espera a H1 ni a H2 para la prueba técnica: **en cuanto llegue la consola, va delante.**

### Tarea 6: exportar el gimnasio

- [ ] **Josem:** prueba de `pruebas/smoke/README.md` y traer `log.txt`. Si no pasa, se para todo y se prueba la 4.3 (D8).
- [ ] Con el log, corregir los índices del mando de la tarea 4.
- [ ] `export_presets.cfg` en la raíz, como el del smoke test, con `include_filter="niveles/*.txt,mundo/*.hex"` y `exclude_filter="addons/gut/*,pruebas/*,docs/*,herramientas/*,sprites/*"`.
- [ ] La escena, con `-- --auto`, corre 3 s hacia la derecha, imprime `GIMNASIO mapa=<nombre> avance=<px>` y sale con 0 si hay partida y ha avanzado. Comprobarlo con el **`.pck`**, desde una carpeta vacía:
  `"$GODOT" --headless --main-pack <ruta>/rebebros.pck -- --auto`
- [ ] `port/RebeBros.sh`, a partir de `pruebas/smoke/port/RebeSmoke.sh`, con salida por Start+Select. Salida en `export/gimnasio/`, con la misma estructura de copia a la SD.
- [ ] Rellenar `## Comandos` de `CLAUDE.md`: importar, pruebas, medir, sonidos y exportar. Commit.

**PARADA H3.** Informe con los fps medidos en la consola. **Pasa** si Josem recorre el gimnasio entero a unos 60 fps y los botones hacen lo que dice `mecanicas.md` §1.

## Para el programador

Responde a: ninguno, es el primer mensaje de la fase.

1. Rama `fase1-gimnasio`. Empieza por la tarea 1 y **para en H1**.
2. Las pruebas normativas y el mapa se han ejecutado contra un prototipo desechable mío, en Godot 4.7.2 con GUT 9.7.1: pasan las 30, en unos 9 s. Los números se pueden cumplir. Si una no te sale, para y pregunta; no la cambies.
3. Si llega la consola a mitad de H1, la prueba técnica de la tarea 6 pasa delante.
