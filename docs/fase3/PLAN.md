---
fase: 3
titulo: El nivel 1, con gráficos y música
plan: arquitecto        # crea un contrato: cómo entrega el arte sus ficheros y cómo los lee el juego
fecha: 2026-12-14
aprobado: Josem, 2026-12-14, con la portada y D22
---

# Fase 3: el regalo del 25 — plan

**Objetivo:** «La merienda perdida» con su arte, su música y una portada, jugable en la consola el 25 de diciembre.

**Arquitectura:** las reglas no cambian. La escena deja de pintar cajas y pinta sprites, que se describen en `mundo/animaciones.cfg` (D22). Lo que no tenga dibujo sigue saliendo como caja: el arte entra por tandas y el juego nunca se queda sin funcionar.

**Arte y diseño:** las fichas de `docs/arte/fichas/` mandan en cómo se monta cada cosa. `docs/estilo.md`, `docs/diseno/niveles/N1.md` y `docs/diseno/sonidos.md`.

| Hito | Qué | Como muy tarde |
|---|---|---|
| H1 | Lo ya aprobado: héroes, croissant, terreno y fondo | 16 de diciembre |
| H2 | El resto del arte del nivel | 20 de diciembre |
| H3 | Música, sonidos, portada y paquete final | 22 de diciembre |

Del 22 al 24, solo arreglos. **La prueba en la consola (H3 de la fase 1) va delante de todo en cuanto llegue.**

## Restricciones

- Las de las fases 1 y 2. Los números de movimiento y el mapa no se tocan.
- Solo se montan fichas en estado `aprobada`. Nadie retoca un PNG para que encaje: si algo no casa, se dice en el informe.
- Los ficheros de `docs/fase3/normativas/` se copian sin cambiarlos. `animaciones.cfg` es la excepción: se amplía con cada lote.
- Todo se carga al abrir el nivel, nada mientras se juega.
- El gimnasio usa los mismos sprites y se sigue pudiendo jugar.

**Lista previa (convención §4).** ¿Borra o sobrescribe datos? No. ¿API externa? No; la música se descarga a mano y solo si es CC0, gasto 0. ¿Producción? No; la SD la copia Josem.

## Qué puede morder

| Caso | Qué debe pasar | Tarea |
|---|---|---|
| Falta un fichero o una animación | Sale la caja y un aviso en el registro | 1 |
| El `.pck` sin los sprites: hoy `exclude_filter` los quita todos | Se comprueba con el `.pck`, no con el editor | 1 |
| Cambiar de héroe a mitad de una animación suya | Se ve la del otro, nunca un hueco | 2 |
| Muchas piezas pequeñas por pantalla en la H700 | Se mide en la consola. Si baja de 60 fps, se juntan en un atlas | 3 |
| Un fondo o una capa que se repite y se nota la costura | Las posiciones se redondean a píxel entero | 4 |

## Contratos

**Ficheros del arte:** `sprites/<carpeta>/<sprite>_<animación>_<n>.png`, desde 1; con un solo fotograma, el `_1` se puede omitir. `mundo/animaciones.cfg` dice cuántos hay y a qué velocidad van. Las velocidades se ajustan ahí, sin tocar código.

**Anclaje,** igual para todo lo que se apoya en el suelo: el centro del lienzo va en el centro de los pies y su última fila, 1 px por debajo del suelo. Se dibujan mirando a la derecha y el juego los voltea.

**`Sprites`** (`escenas/sprites.gd`, `RefCounted`): `static desde_archivo(ruta) -> Sprites`, `errores`, `tiene(sprite, animacion) -> bool`, `fotogramas(sprite, animacion) -> int`, `fotograma(sprite, animacion, pasos) -> int` (da la vuelta) y `textura(sprite, animacion, n := 0) -> Texture2D`, o `null`.

**`Postura`** (`escenas/postura.gd`, `RefCounted`): decide qué animación toca. `paso(partida)` después de cada paso, `reiniciar()`, `animacion: StringName` y `pasos: int`, los que lleva en ella. Por orden:

| Cuándo | Animación |
|---|---|
| Hundido, o 18 pasos desde el último golpe | `golpe` |
| Cargando: los 2 primeros pasos, y después | `carga_prep`, `carga` |
| 6 pasos desde que la carga se para contra algo | `choque` |
| En el aire: 12 pasos desde el segundo salto; si no, subiendo o bajando | `segundo_salto`; `salto`, `caida` |
| En el suelo: moviéndose o parado | `correr`, `quieto` |

Al cambiar de héroe, `choque` y `segundo_salto` se cortan.

**`Partida`** añade el evento `choque`, cuando la carga se para contra algo sólido (pared, tarta o galleta), y `rotos_ahora: Array[Vector2i]`, las celdas de bizcocho rotas en el último paso. Nada más cambia en `nucleo/`.

---

## H1. Lo ya aprobado

### Tarea 1: leer los sprites

- [ ] Copiar `animaciones.cfg` a `mundo/` y `test_sprites.gd` a `pruebas/unidad/`. Verlo fallar. Escribir `Sprites`.
- [ ] Commit de los `.import` de `sprites/`. En `renders/` del croissant, un `.gdignore`, y fuera sus `.import`.
- [ ] `export_presets.cfg`: incluir `mundo/*.cfg`, y de `sprites/` excluir solo hojas, renders y sketches. Comprobar que el `.pck` pinta sprites y apuntar cuánto pesa.

### Tarea 2: héroes y croissant

- [ ] Copiar `test_postura.gd` y verlo fallar. Escribir `Postura`, el evento y `rotos_ahora`. Repetir el bot: la grabación no debe cambiar.
- [ ] La escena los pinta con su anclaje. El parpadeo y el hundirse funcionan como con las cajas.

### Tarea 3: el terreno

- [ ] Montarlo como dicen las fichas y como hace `montar()` en `sprites/terreno/hoja.py`: interior, bordes hacia lo que no sea del mismo material, finales de la nata, suelo sin nata bajo el caramelo, y las variantes repartidas siempre igual según la celda.
- [ ] Bizcocho: `romper` en cada celda de `rotos_ahora`, en lugar de las migas de ahora. Los bordes de los vecinos se recalculan.
- [ ] Caramelo: superficie, interior, burbujas con el ritmo de la ficha y `salpicadura` al caer, por delante del líquido.

### Tarea 4: el fondo

- [ ] Las cuatro capas, con las posiciones de la revisión de `docs/arte/fichas/fondo.md`. El Pirulí, una sola vez. Fuera las líneas del cielo en el nivel; en el gimnasio, como quede mejor.
- [ ] Rejugar la grabación del bot en ventana, de principio a fin. Capturas en `docs/fase3/capturas/` de R2, R4, el río de R5, el banco con el Pirulí, R6 y R8. Apuntar los fps. Exportar a `export/nivel1/`.

**PARADA H1.** Informe. Después de la revisión lo ve Josem. El gesto de cada animación se ajusta en `animaciones.cfg`.

---

## H2. El resto del arte

Lo que falta por dibujar, con el nombre y el lienzo con que el juego lo buscará. La ficha la escribe el claudesigner y la dibuja el claudartist; **no hace falta esperar a H1 para empezar.** Si una ficha pide otro tamaño, vale, pero lo que es sólido (tarta y galleta) tiene que medir esto justo.

| Sprite | Animaciones | Tamaño |
|---|---|---|
| `tarta` | `grande`, `pequena` | 64×32 y 32×16, exacto |
| `galleta` | `grande`, `pequena` | 48×48 y 32×32, exacto |
| `banco` | `libre`, `apuntado` | libre; ocupa 1 tile de ancho en el mapa |
| `cartel` | `salto`, `cambio`, `doble`, `carga` | libre; hoy, unos 30×28 |
| `cosa` | `futbol`, `baloncesto`, `consola` | 16×16 |
| `brote` | `quieto`, `hablar` | libre; hoy, unos 22×30 |
| `croissant` | `pisado` | 24×24 |
| `marcador` | `corazon`, `corazon_vacio`, `cosa_vacia` | hasta 12×12 |

**Orden, por si no da tiempo a todo:** tarta y galleta, cosas, Brote, carteles, croissant pisado, banco y marcador.

### Tarea 5: montar cada lote

- [ ] Según se aprueben las fichas, añadirlas a `animaciones.cfg` y pintarlas en lugar de su caja. Un commit por lote. El temblor de la tarta, las migas y el flotar de las cosas los sigue haciendo el juego.

**PARADA H2.** Informe cuando esté todo, o el 20 de diciembre con lo que haya. Lo que no llegue se queda con su caja arreglada o se quita, y lo decide Josem.

---

## H3. Música, sonidos y portada

### Tarea 6: música y sonidos

- [ ] Buscar **tres candidatas** para el nivel, solo CC0 o dominio público, con el ambiente de `sonidos.md` («tarde de domingo, tranquila y con algo de pillería»). Dejarlas en `musica/candidatas/`, con autor, enlace y licencia en `musica/LICENCIAS.md`. Elige Josem, de oído.
- [ ] La elegida, en `.ogg`, en bucle sin corte, por debajo de los efectos. No se reinicia al perder los corazones; baja en pausa y se calla en el «Continuará...». La C no va al `.pck`.
- [ ] Josem escucha los 14 efectos y dice cuáles cambiar.

### Tarea 7: la portada

- [ ] El nombre es **«Rebe Bross»**, con dos eses (D23): en la portada y en `config/name` de `project.godot`.
- [ ] Una pantalla con el nombre del juego, el fondo del nivel moviéndose despacio y Rebeca y Josem corriendo. B empieza. Después del «Continuará...» se vuelve aquí. Con `--auto` se salta.
- [ ] Música propia en la portada, en bucle: la candidata B (Josem, 2026-12-14). En el nivel suena la A. Las dos van en el `.pck`.

### Tarea 8: el paquete

- [ ] Renombrar el lanzador a `Rebe Bross.sh` (D23), también en `## Comandos` y en las instrucciones de copia. La carpeta `ports/rebebros/` se queda igual.
- [ ] Paquete final, instrucciones de copia a la SD y comprobación desde una carpeta vacía.

**PARADA H3. Pasa** si Josem lo juega entero **en la consola**, a unos 60 fps y con los botones bien.

## Para el programador

Responde a: e08d6ad (anexo de H2 de la fase 2)

1. Josem lo ha aprobado. Rama `fase3-graficos`, que sale de `fase2-nivel1`. Empieza por la tarea 1 y **para en H1**.
2. Las normas pasan en un prototipo desechable mío con los PNG de verdad, junto a las 104 pruebas que ya había. Los sprites aprobados cumplen todos: ficheros, lienzo y paleta.
3. Puedes adelantar la búsqueda de música (tarea 6) mientras esperas una revisión.
4. Si llega la consola, su prueba pasa delante.
