---
fase: 2
titulo: El nivel 1, con cajas
plan: arquitecto        # crea contratos: letras del mapa, piezas, textos, grabación del bot
fecha: 2026-12-14
aprobado: pendiente de Josem
---

# Fase 2: el nivel 1 con cajas — plan

**Objetivo:** «La merienda perdida» se juega entera, con cajas, para que Josem diga si divierte.

**Arquitectura:** la de la fase 1 (D15): las reglas en `nucleo/`, sin nodos; la escena lee botones, llama a `paso()` y dibuja. La tarta y la galleta son la misma clase, `Pieza`: un rectángulo sólido que se mueve en píxeles (D20). Un bot graba los botones de una partida completa y una prueba la repite.

**Diseño:** `docs/diseno/niveles/N1.md` (mapa, letras, textos, viabilidad) y `docs/diseno/retos.md`, R6 y R7. Lo que aquí no se nombra no entra: arte, música, menú, guardado y paraguas.

**Fecha que manda:** Josem juega el nivel como muy tarde el **18 de diciembre**. Del 18 al 25 quedan sprites, música y montaje.

## Restricciones

- Las del plan de la fase 1 siguen: Godot 4.7.2 y válido en 4.3, `nucleo/` sin nodos ni azar, números en `mundo/parametros.tres`, colores de `mundo/paleta.hex`.
- **Los números de movimiento no se tocan** (D18).
- Los ficheros de `docs/fase2/normativas/` se copian sin cambiarlos. Si uno no sale, para y pregunta.
- El gimnasio se sigue pudiendo jugar, y todas las pruebas de la fase 1 siguen pasando.
- Commit al acabar cada tarea, solo con sus ficheros.

**Lista previa (convención §4).** ¿Borra o sobrescribe datos? Solo la grabación del bot, que se regenera. ¿API externa? No, gasto 0. ¿Producción? No.

## Qué puede morder

| Caso | Qué debe pasar | Tarea |
|---|---|---|
| Alguien bajo la tarta, o que se mete mientras cae | La tarta espera; nadie acaba dentro de una pieza | 2 |
| Saltar por encima de Brote | El nivel acaba igual | 3 |
| Llegar a Brote con B pulsado | No se salta la primera frase | 5 |
| Perder los corazones con cosas ya cogidas | Se conservan; lo roto y lo movido vuelve | 3 |
| Un mapa sin banco, sin Brote o sin textos (el gimnasio) | Se juega como hasta ahora | 1 y 5 |

## Contratos

**`Mapa`** (`nucleo/mapa.gd`) añade, y en `filas` queda `.` en su lugar:

| Campo | Letra |
|---|---|
| `carteles: Dictionary` (celda `Vector2i` → número) | `0` a `3` |
| `cosas: Array[Vector2i]`, de izquierda a derecha | `O` |
| `bancos: Array[Vector2i]` | `B` |
| `tartas`, `galletas: Array[Rect2i]`, un rectángulo por grupo que se toca por los lados | `T`, `G` |
| `brote: Vector2i`, o `Mapa.NINGUNA` = `Vector2i(-1, -1)` | `F`, una como mucho |

Son errores, con línea y columna: un grupo que no sea un rectángulo; más de una `F`; y que no haya `#` justo debajo de un cartel, un banco, Brote o cualquier columna de una galleta.

**`Pieza`** (`nucleo/pieza.gd`, `RefCounted`): `enum Tipo { TARTA, GALLETA }`, `enum Estado { QUIETA, TIEMBLA, CAE, DESLIZA }`, `tipo`, `estado` y `caja: Rect2` en píxeles.

**`Partida`** añade `piezas: Array[Pieza]`, `cogidas: Array[bool]` (en el orden de `mapa.cosas`), `banco: Vector2i` (o `Mapa.NINGUNA`), `fin: bool` y `copia() -> Partida`, con todo el estado y sin compartir nada que cambie.

**Eventos nuevos:** `caramelo`, `cosa`, `banco`, `tarta_tiembla`, `tarta_cae` (al tocar suelo), `empuje`, `brote`.

**Parámetros nuevos**, en `parametros.gd` y en el `.tres`: `temblor_tarta = 0.5` s (cero vale), `velocidad_tarta = 12.0` tiles/s, `recorrido_empuje = 4.0` tiles, `duracion_empuje = 0.3` s. Los tres últimos, mayores que cero y con las velocidades por debajo del límite de siempre.

---

## H1. Las reglas del nivel

### Tarea 1: las letras

- [ ] Copiar `test_mapa_nivel.gd` a `pruebas/unidad/` y verlo fallar. La última prueba, la del recorrido, no pasa hasta la tarea 4.
- [ ] Ampliar `Mapa` según el contrato. Commit.

### Tarea 2: la pieza que se mueve

Las piezas son sólidas por los cuatro lados para los héroes. En cada paso se mueven después del héroe. Los croissants las ignoran: en N1 no coinciden.

- **Tarta.** Se apoya en `#`, `%` u otra pieza, en cualquiera de sus columnas. Sin apoyo, emite `tarta_tiembla`, tiembla `temblor_tarta` y cae a `velocidad_tarta` hasta apoyarse, encajada en un tile entero. No baja mientras el héroe esté debajo, ni al empezar ni a medio caer. «Debajo» es compartir columna, por debajo de la tarta y sin nada sólido entre los dos. Quien esté encima baja con ella.
- **Galleta.** Si la carga la toca estando quieta, la carga se acaba, como contra una pared, y la galleta se desliza `recorrido_empuje` en ese sentido. Se para antes si choca con algo sólido, si delante no hay suelo o si toca al héroe. Acaba en un tile entero, salvo si la para el héroe.
- El suelo firme al que devuelve el caramelo sigue siendo solo `#`.

- [ ] Copiar `test_piezas.gd` y verlo fallar.
- [ ] `nucleo/pieza.gd`, los parámetros y el movimiento en `Partida`. Si `partida.gd` se hace incómodo de leer, las piezas pueden ir en un fichero propio. Commit.

### Tarea 3: cosas, banco y Brote

- **Cosa:** se coge al tocar su celda.
- **Banco:** al tocarlo queda apuntado, con `banco` una sola vez. No cura.
- **Sin corazones:** se vuelve al banco, o al inicio si no hay, con tres corazones y con el evento `reinicio` de siempre. Bizcochos, piezas y croissants se recolocan; `cogidas` y `banco` se conservan.
- **`reiniciar()`** empieza de cero, también banco y cosas.
- **Brote:** al entrar en su columna, a cualquier altura, `fin` pasa a `true` y sale `brote`. Desde ahí `paso()` no mueve nada ni emite nada.
- **`caramelo`** sale cada vez que alguien se hunde, también parpadeando y antes que `golpe`.

- [ ] Copiar `test_progreso.gd` y verlo fallar. Hacerlo pasar.
- [ ] `test_reglas.gd`, `test_parpadeando_el_caramelo_…`, espera cero eventos y ahora hay uno, `caramelo`. Corregirla. Commit.

### Tarea 4: el bot

- [ ] Copiar `recorrer.gd` a `herramientas/` y `N1.guion` a `pruebas/recorridos/`. Solo usa `copia()` y los contratos. Ejecutar, desde la raíz:
  `"$GODOT" --headless --path . -s herramientas/recorrer.gd -- niveles/N1.txt pruebas/recorridos/N1.guion pruebas/recorridos/N1.txt`
  Tarda alrededor de un minuto y debe decir `fin=true cosas=3`.
- [ ] Con la grabación en el repo pasan todas. Añadir la orden a `## Comandos` de `CLAUDE.md`, con la nota de que se repite si cambian el mapa, las reglas o los números. Commit.

**PARADA H1.** Informe, con la salida del bot y el total de pruebas.

---

## H2. El nivel jugable

### Tarea 5: la escena

- [ ] `escenas/gimnasio.gd` pasa a ser la escena de cualquier nivel: `escenas/nivel.gd`, con `@export` para el mapa y los textos (vacío si no tiene). La usan `gimnasio.tscn` y `nivel1.tscn`. La principal es `nivel1.tscn`; `jugar.bat` abre el nivel y `jugar.bat gimnasio`, el gimnasio. El alto y largo del salto solo salen en el gimnasio.
- [ ] **Cámara:** mira 2 tiles más arriba, con `@export var mirar_arriba_tiles := 2`. Prueba: con el héroe en el suelo, junto a la cosa 2, su celda se ve entera bajo la franja.
- [ ] **Cajas nuevas,** que se distingan sin leer nada: la tarta, con temblor visible y migas; la galleta; la cosa perdida; el banco, distinto cuando está apuntado; Brote; y los carteles, con el **botón de la consola** dibujado y no la tecla del PC: `0` B · `1` R1 · `2` B dos veces, color de Rebeca · `3` A, color de Josem. En la franja, tres huecos que se llenan con las cosas cogidas.
- [ ] **Textos:** copiar `N1-textos.txt` a `niveles/` y `test_textos.gd` a `pruebas/unidad/`. `nucleo/textos.gd`, clase `Textos`: `static desde_archivo(ruta)`, `static desde_texto(texto)`, `frases(cosas: int) -> PackedStringArray`, `finales` y `errores`. Es un error, con su línea, una clave desconocida o una frase de más de 30 letras. Un error en los textos se enseña como uno del mapa.
- [ ] **El final:** con `brote`, una caja de texto con una frase cada vez; B pasa a la siguiente y hay que soltarlo antes de que cuente. Después, pantalla con la primera línea final y, un segundo más tarde, la segunda. Desde ahí, B empieza el nivel de nuevo. La frase más larga cabe entera y se ven las tildes, «ñ», «¡» y «¿».
- [ ] Pruebas en `test_escena.gd` de la cámara, del paso de frases con B mantenido y de que sin textos, al llegar a Brote, sale directamente un «FIN» provisional. Capturas de R4, R6, R7, Brote y el final en `docs/fase2/capturas/`. Commit.

### Tarea 6: sonidos y paquete

- [ ] En `herramientas/sonidos.py`, los provisionales de `caramelo` (espeso, hacia abajo), `banco` (dos notas que suben), `cosa` (alegre y corto), `brote` (voz que farfulla), `tarta_cae` (golpe blando) y `empuje` (arrastre). `caramelo` suena en lugar de `golpe` cuando salen los dos.
- [ ] Exportar a `export/nivel1/`, con la estructura de `export/gimnasio/`. Comprobar el `.pck` desde una carpeta vacía con `-- --auto`. Actualizar `## Comandos`. Commit.

**PARADA H2.** Informe. Después de la revisión **juega Josem**, con mando si puede, y dice si divierte, dónde se atasca y cuánto ha tardado. Los cambios del mapa los hace el claudesigner; tras cada uno se repite el bot. **Pasa** cuando Josem diga que el nivel le gusta: ahí empiezan los sprites.

## Para el programador

Responde a: ninguno, es el primer mensaje de la fase.

1. **No empieces hasta que la cabecera diga que Josem lo ha aprobado.** Rama `fase2-nivel1`, que sale de `fase1-gimnasio`. Empieza por la tarea 1 y **para en H1**.
2. Las normas se han ejecutado contra un prototipo desechable mío, con el mapa, el guion y los parámetros de verdad: pasan todas, y el bot acaba el nivel con las tres cosas en 90 segundos de juego. La única prueba antigua que falla es la de `test_reglas.gd` que nombra la tarea 3.
3. Si llega la consola, el H3 de la fase 1 pasa delante.
