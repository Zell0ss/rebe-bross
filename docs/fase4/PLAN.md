---
fase: 4
titulo: Reyes
plan: arquitecto        # crea contratos: letras nuevas del mapa, la cebolla en nucleo/, el guardado
fecha: 2026-12-15
aprobado: Josem, 2026-12-15
---

# Fase 4: Reyes — plan

**Objetivo:** los niveles 2 y 3, la pelea con la cebolla y el final con los sobrinos, jugables en la consola el 6 de enero, después del nivel del 25.

**Arquitectura:** las reglas siguen en `nucleo/`, sin nodos (D15), y todo lo nuevo entra como letras del mapa (D16) y números en `.tres`. La cebolla es una pieza de `Partida`, como los croissants: se copia con ella, así que el bot puede buscar cómo ganarle. Primero se juega con cajas; el arte entra al final por nombre de fichero (D22).

**Diseño:** `docs/diseno/cebolla.md` y `docs/diseno/retos.md` (R9 a R15), con sus viabilidades. Los números de partida salen de ahí.

**Rama:** `fase4-reyes`, que sale de `fase3-graficos`. El nivel del 25 se queda en `fase3-graficos`, y los arreglos que pida la consola van allí. Josem los une.

| Hito | Qué | Como muy tarde |
|---|---|---|
| H1 | La sala de la cebolla con cajas, y el paraguas | 18 de diciembre |
| H2 | El nivel 2 con cajas: hojaldre y donut | 23 de diciembre |
| H3 | El nivel 3, el final y el juego de principio a fin, con guardado | 30 de diciembre |
| H4 | Arte, música y sonidos de Reyes, y el paquete | 3 de enero |

Del 4 al 5 de enero, solo arreglos. **Lo que pida la consola pasa delante de todo.**

## Restricciones

- Las de las fases anteriores. Las medidas del movimiento (D18) no cambian.
- **El nivel 1 no cambia:** su grabación del bot se rejuega igual en todos los hitos, y su prueba sigue pasando sin tocarla. Lo único que cambia es qué pasa después de Brote (tarea 10).
- Los números nuevos, en `mundo/parametros.tres` (los del héroe y el terreno) o en `mundo/cebolla.tres` (la pelea). Ninguno en los scripts.
- Lo que no tenga dibujo sale como caja, como siempre.

**Lista previa (convención §4).**
- **¿Borra o sobrescribe datos?** Sí: el guardado escribe un fichero. Las pruebas usan siempre una ruta en una carpeta temporal; ninguna toca `user://` real. La ruta es un parámetro de quien guarda.
- **¿API externa?** No. La música, a mano y solo CC0, como en la fase 3.
- **¿Producción?** No. La SD la copia Josem.

## Qué puede morder

| Caso | Qué debe pasar | Tarea |
|---|---|---|
| Una regla nueva cambia algo del nivel 1 | Su grabación da el mismo resultado | todas |
| Morir a mitad de pelea | Al banco, con la cebolla entera, la puerta abierta y el paraguas otra vez en el suelo | 3 |
| La puerta se cierra con el héroe a medio pasar | Solo se cierra con él entero dentro | 2 |
| Pausa o cambio de héroe en medio de una frase o del empujón tras la capa | Nada se descoloca: el empujón acaba igual | 3 |
| Al volver el hojaldre, alguien está en esa celda | Espera a que esté libre | 6 |
| Un donut que no desaparece al pisarlo | Rebota una vez por pisotón, no en cada paso | 7 |
| El fichero de guardado no existe o está roto | Se empieza de cero, con un aviso en el registro | 9 |

---

## Contratos

### Letras nuevas del mapa

| Letra | Qué | Notas |
|---|---|---|
| `P` | Paraguas | Con suelo debajo |
| `|` | Puerta de la sala | Celdas seguidas en una columna. Aire hasta que se cierra |
| `K` | La cebolla | La celda de sus pies. Solo una por mapa, y con `|` y `X` |
| `X` | Puerta de salida | Celdas seguidas en una columna. Sólida hasta que la cebolla se rinde |
| `S` | Los sobrinos | Como `F`: acaban el nivel. Un mapa tiene `F` o `S`, no las dos |
| `H` | Hojaldre (H2) | Terreno sólido con reloj |
| `D` | Donut (H2) | La celda de su centro |
| `*` | Fin de la ruta de un donut (H2), a velocidad normal | Es del `D` más cercano a su izquierda en su fila; si no hay, del más cercano debajo en su columna (revisión de H2) |
| `!` | Fin de la ruta, a velocidad rápida (H2) | La de la columna de R14 |

Errores, con línea y columna: `K` sin `|` o sin `X`; entre `|` y `X` no hay 18 columnas; `F` y `S` en el mismo mapa; un `*` o `!` sin donut en su fila o columna.

**La sala** es lo que va de la columna de `|` a la de `X`, ambas incluidas: 20 columnas, justo una pantalla.

### La pelea

**`ParametrosCebolla`** (`nucleo/parametros_cebolla.gd`, `Resource`; valores en `mundo/cebolla.tres`). En tiles y segundos:

| Campo | Valor | Para qué |
|---|---|---|
| `ancho`, `alto` | 3, 3.5 | Su caja con la primera capa |
| `encoge` | 0.25 | Lo que pierde de alto con cada capa |
| `fases` | `[["onda","onda"], ["onda","rama","rama"], ["aros","rama","aros","onda"]]` | Una por capa. Quitar la última es el recorte de `cebolla.md` |
| `avisos` | `[0.6, 0.7, 0.8]` | Uno por fase |
| `bostezo` | 3.0 | Empieza cuando el último ataque ha salido de la sala |
| `aviso_fin_bostezo` | 0.5 | Al final del bostezo cierra la boca |
| `pausa_capa` | 1.0 | De arrancar la capa a la fase siguiente |
| `rebote_capa` | 3.0 | Lo que retrocede Josem al arrancarla |
| `onda_velocidad`, `onda_alto` | 8, 1 | |
| `rama_velocidad`, `rama_alto`, `rama_ancho` | 9, 3.5, 1 | |
| `aros_bote`, `aros_periodo`, `aros_velocidad`, `aros_lado`, `aros_separacion` | 3.5, 1.3, 6, 1, 1.0 | El segundo aro sale `aros_separacion` segundos después |

**`Cebolla`** (`nucleo/cebolla.gd`, `RefCounted`): `estado`, `capa: int` (las arrancadas), `ataque: StringName`, `pasos: int` (los que lleva en el estado), `peligros: Array[Rect2]`, `caja() -> Rect2` y `copia()`.

| Estado | Qué pasa | Sale a |
|---|---|---|
| `ESPERA` | Fuera de la sala. Nada | `PRESENTA`, al cerrarse la puerta |
| `PRESENTA` | Habla. El héroe no obedece | `AVISO`, al llamar a `callar()` |
| `AVISO` | La postura del próximo ataque, lo que diga `avisos` | `ATAQUE` |
| `ATAQUE` | Lanza el ataque y espera a que salga de la sala | `AVISO` con el siguiente de la fase, o `BOSTEZO` |
| `BOSTEZO` | No hace daño. Josem cargando que la toque le arranca la capa | `HERIDA`, o la misma fase desde el principio |
| `HERIDA` | Josem retrocede. No hace daño | `AVISO` de la fase siguiente, o `RINDE` sin más capas |
| `RINDE` | Habla. El héroe no obedece | Rendida, al llamar a `callar()`: se abre `X` |

**`Partida`** añade:
- `paraguas: bool`, `cebolla: Cebolla` (`null` sin `K`), `sala_cerrada: bool`, `salida_abierta: bool` y `veces_en_sala: int`.
- `callar()`: la escena la llama al acabar las frases. Sin frases pendientes, no hace nada.
- Eventos: `paraguas` (cogido), `paraguas_roto`, `sala` (se cierra), `aviso`, `ataque`, `bostezo`, `capa` y `rendida`.
- Todo lo nuevo va en `copia()`.

### Reglas

1. **El paraguas.** Tocar su celda lo coge. Con paraguas, `_perder_corazon()` lo gasta en lugar del corazón, con el mismo parpadeo; también en el caramelo, que te devuelve al borde igual. Al volver al banco o al inicio, el paraguas vuelve a su celda y el héroe lo pierde.
2. **La puerta.** Se cierra cuando la caja del héroe está entera a la derecha de `|`: sus celdas pasan a ser sólidas. Suma 1 a `veces_en_sala`. Al volver al banco se abre.
3. **Tocar la cebolla** quita un corazón en `AVISO` y `ATAQUE`. Tocar un peligro, siempre. En el resto de estados no hace daño.
4. **Arrancar la capa.** En `BOSTEZO`, si Josem está cargando y la toca: `capa += 1`, se acaba su carga y retrocede `rebote_capa` en 0,3 s, sin obedecer y sin daño.
5. **Fin del bostezo con alguien encima:** lo aparta hacia la izquierda, sin daño.
6. **Morir en la sala:** todo como al volver al banco, y la cebolla vuelve a `ESPERA` con todas sus capas.
7. **Los sobrinos** acaban el nivel como Brote: `llegando`, y `fin` al pisar suelo.

**La escena.** Con la sala cerrada, la cámara se queda quieta en ella. Las frases salen con el sistema de Brote (fase 3, anexo de H2) y la voz de Brote más grave; los números, en la escena. `Textos` añade tres claves: `cebolla_entra` (la primera vez), `cebolla_vuelve` (las demás) y `cebolla_rinde`.

---

## H1. La sala de la cebolla, con cajas

### Tarea 1: el mapa y el paraguas

- [ ] Las letras `P`, `|`, `K`, `X` y `S` en `Mapa`, con sus errores. Las de H2 todavía no.
- [ ] El paraguas en `Partida` (regla 1).
- [ ] `niveles/cebolla.txt`, la sala de pruebas, tal cual:

```text
nombre: La sala de la cebolla
mapa:
............####################..........
............####################..........
............####################..........
............####################..........
............####################..........
............####################..........
............#..................#..........
............#..................#..........
............#..................#..........
............#..................#..........
............#..................#..........
............|..................X..........
............|..................X..........
.R...B...P..|................K.X.....S....
##########################################
```

**Pruebas pedidas:** cada error nuevo del mapa; el paraguas gasta un golpe y el segundo quita corazón; también en el caramelo; vuelve a su sitio al volver al banco; la grabación del nivel 1 sigue igual.

### Tarea 2: la puerta y la cebolla quieta

- [ ] `ParametrosCebolla` y `mundo/cebolla.tres`. `Cebolla` con sus estados, sin ataques todavía.
- [ ] Reglas 2, 3, 5 y 6, y `callar()`.

**Pruebas pedidas:** la puerta no se cierra con el héroe a medio pasar; cerrada, no se sale; `PRESENTA` no deja moverse hasta `callar()`; morir lo pone todo como al principio, salvo `veces_en_sala`.

### Tarea 3: los ataques y las fases

- [ ] Onda, rama y aros como peligros, con los números de `cebolla.tres`. Las fases, leídas de `fases`.
- [ ] Reglas 4 y 7. Cuando se rinde, se abre `X`.

**Pruebas pedidas, con los números de `cebolla.tres`:**
- Ningún salto de Josem pasa la rama: parado, corriendo y saliendo de la carga, probando cada paso en que se pulsa B.
- Rebeca sí la pasa, parada y corriendo hacia ella.
- Hay sitios del suelo donde los dos aros pasan sin tocar a quien está quieto.
- Desde la pared izquierda, saliendo cuando empieza el bostezo, Josem llega a embestir antes de que acabe.
- Arrancar la capa devuelve a Josem `rebote_capa` tiles y la fase siguiente empieza `pausa_capa` después.
- Con `fases` de dos entradas, se rinde con dos capas.

### Tarea 4: la sala jugable y el bot

- [ ] `escenas/sala_cebolla.tscn`, con `jugar.bat cebolla`. Cajas: la cebolla, de un color por capa; los peligros; las puertas; el paraguas en el suelo y en el marcador. Cada aviso se tiene que distinguir sin dibujos: por ejemplo, la caja cambia de forma.
- [ ] Frases en `niveles/cebolla-textos.txt`, con las de `cebolla.md`. Al rendirse se abre `X`, y al llegar a `S`, «FIN».
- [ ] El bot gana la pelea: `pruebas/recorridos/cebolla.guion` y su grabación, y una prueba que la rejuega. Si hace falta una orden nueva en el guion, se añade.
- [ ] Sonidos provisionales para `aviso`, `ataque`, `capa`, `paraguas` y `paraguas_roto`, generados como los demás.

**PARADA H1.** Informe. Josem juega la sala en el PC: lo que diga se apunta en `cebolla.md` y los números se ajustan en `cebolla.tres`.

---

## H2. El nivel 2, con cajas

Necesita `niveles/N2.txt` del claudesigner, con las letras de este plan.

### Tarea 5: el mapa del nivel 2

- [ ] Las letras `H`, `D`, `*` y `!`, con sus errores.
- [ ] **Columnas de donuts:** varias `D` seguidas en vertical son una columna. El de abajo va centrado en su celda, el de arriba llega a `alto_columna_donut` (3,5 tiles) sobre el suelo del de abajo, y los de en medio se reparten a partes iguales. Se mueven a la vez.

### Tarea 6: el hojaldre

- [ ] Terreno sólido. Pisado, cuenta `hojaldre_aviso` (0,6 s), se vuelve aire y reaparece a los `hojaldre_vuelve` (2 s), pero no con alguien dentro. Lo que se ve caer es solo dibujo.

### Tarea 7: el donut

- [ ] Caja de 1 tile. Va hasta su marca y vuelve, a `velocidad_donut` o a `velocidad_donut_rapida` (3 y 9 tiles por segundo, a ajustar); sin marca, quieto.
- [ ] Se pisa como el croissant, con rebote, y devuelve el segundo salto, pero no desaparece: baja `hundimiento_donut` (0,25 tiles), vuelve y no hace daño durante `inofensivo_donut` (0,3 s). De lado, hace daño.

**Pruebas pedidas:** con las medidas de R12 (río de 13, donuts a 4,5 y 8,5, a 1,5 de alto), sin donuts no se cruza y con ellos sí; un pisotón da un solo rebote; la columna de R14 deja fuera a Josem, también rebotando; Rebeca la pasa.

### Tarea 8: el nivel 2 jugable

- [ ] Escena del nivel 2, con sus textos. Bot que lo acaba con las tres cosas, y su prueba.
- [ ] Yo repito `docs/fase2/atajos.gd`: cada reto, sin su habilidad, no se pasa.

**PARADA H2.** Informe. Josem lo juega.

---

## H3. El nivel 3 y el juego entero

Necesita `niveles/N3.txt` del claudesigner: el camino hasta la sala, la sala con estas medidas y la mazmorra.

**Encargo con los detalles (guardado, portada según D26, mazmorra):** `docs/fase4/H3-encargo.md`.

### Tarea 9: el guardado

- [ ] Al acabar cada nivel se guardan el último nivel acabado y las cosas recogidas de cada uno. La ruta la recibe quien guarda; en el juego, `user://partida.cfg`.
- [ ] Sin fichero, o con uno roto: se empieza de cero y se avisa en el registro.
- [ ] **En la consola:** comprobar que se escribe y que sigue ahí al apagarla.

### Tarea 10: de un nivel al siguiente

- [ ] Después de Brote, el nivel siguiente, no la portada. Después de los sobrinos, «Fin», los nombres si Josem los quiere y la portada.
- [ ] La portada ofrece seguir donde se guardó. **Cómo se empieza de cero lo deciden el claudesigner y Josem**; hace falta antes de esta tarea.
- [ ] Los textos del final del nivel 1 cambian: ya no es «Continuará... en Reyes». Los escribe el claudesigner.

### Tarea 11: el final

- [ ] La mazmorra: los sobrinos y, alrededor, las cosas recogidas en los tres niveles, según el guardado. Sus frases y las de Rebeca y Josem sentándose.
- [ ] Bot que juega los tres niveles seguidos.

**PARADA H3.** Informe. Josem juega el juego entero en el PC.

---

## H4. Arte, música y sonidos

El claudesigner escribe las fichas y el claudartist dibuja desde ya, sin esperar a H1. **Primero la cebolla**, que es lo más caro: sus tres capas comparten cuerpo.

**Fichas que faltan** (2026-12-15). La cebolla está aprobada entera; donut, hojaldre y paraguas, en revisión. Faltan, por este orden:

| Ficha | Qué | Para |
|---|---|---|
| `cosa` (ampliar) | Zapatilla, medalla y botella de agua, como las del nivel 1 | N2 |
| `puerta` | La de la sala, abierta y cerrada, y la de salida en la pared, cerrada y abierta | N3 |
| `mazmorra` | El fondo de la mazmorra: cojines, restos de merienda y luz cálida | N3 |
| `sobrinos` | Lo que dibuje Josem, normalizado: sentados jugando (2 fotogramas) y girando la cabeza | N3 |
| `consola` | La Penny Arcade de los sobrinos, con este juego en su pantalla, 2 fotogramas | N3 |
| `mantel` | La cebolla dormida, tapada con el mantel del banco | N3 |
| `fondo` (ampliar o nuevo) | Si el nivel 2 o el 3 llevan otro fondo, lo decide el claudesigner | N2, N3 |

### Tarea 12: montar el arte

- [ ] Como la tarea 5 de la fase 3: cada lote, cuando su ficha esté `aprobada`, con un commit por lote.

### Tarea 13: música y sonidos

- [ ] Tres candidatas CC0 por cada nivel nuevo, o las que Josem quiera reutilizar. Elige Josem.
- [ ] Los sonidos nuevos, ya definitivos, y Josem los escucha.

### Tarea 14: el paquete

- [ ] Paquete con los tres niveles. Comprobación desde una carpeta vacía y prueba en la consola.

**PARADA H4. Pasa** si Josem juega el juego entero en la consola, a unos 60 fps y con el guardado funcionando.

**D32 (2026-12-19): el juego entero se regala el 25.** H4 es esa entrega: `export/reyes/` con D30, D31 y los sobrinos de la fábrica. `fase3-graficos` se cierra sin entrega propia. Después del 25 hay **una actualización para Reyes**: el aspecto nuevo de los héroes (D29). Se copia el `.pck` nuevo y la partida guardada sigue (el formato del guardado no puede romper las partidas de antes). Su encargo, cuando la ficha de la fábrica esté aprobada.

## Para el programador

Responde a: f1e5a07

1. Josem lo ha aprobado. Rama `fase4-reyes`: empieza por la tarea 1 y **para en H1**.
2. No hay pruebas normativas copiadas esta vez: escribe tú las «Pruebas pedidas» de cada tarea, con estos números, y las reviso contra el plan. Que fallen antes de escribir el código.
3. Las cifras de la rama, los aros y el bostezo salen de simular ataques de prueba con las reglas de verdad (`cebolla.md`, viabilidad). Si tus pruebas dicen otra cosa, para y lo dices.
4. Si llega la consola, su prueba pasa delante, en la rama `fase3-graficos`.
