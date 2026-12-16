Responde a: e2d2ed9

# Fase 4, H2: el nivel 2 con cajas (tareas 5 a 8)

Rama `fase4-reyes`. Pruebas: **277 de 277** (25 scripts), con las grabaciones del nivel 1 y de la cebolla iguales. El bot recorre el nivel 2 entero sin un golpe y con las tres cosas: `RECORRIDO fin=true cosas=3 segundos=57.2`.
Para jugarlo: `jugar.bat 2`. Sin dibujos todavía: cajas, y las cosas perdidas como círculos.

## Hecho

- **Tarea 5.** `Mapa`: `H` (terreno), `D`, `*`, `!`; `hojaldres`, `donuts`, `destino_de()`, `es_rapido()`, `columnas`, `columna_de()`. Errores con línea y columna: «un * o ! sin donut a su izquierda ni debajo» y «dos marcas para el mismo donut». `N2.txt` se lee sin errores: 30 hojaldres, 12 donuts (8 se mueven, 4 quietos), en dos columnas de tres.
- **Tarea 6.** Hojaldre en `Partida`: pisado, tiembla; cae a los 36 pasos (0,6 s); vuelve 120 pasos (2 s) después de caer, y espera si hay alguien dentro. Eventos `hojaldre_tiembla`, `hojaldre_cae`, `hojaldre_vuelve`. Vuelven todos a su sitio al morir y al salir del caramelo.
- **Tarea 7.** `Donut` (`nucleo/donut.gd`). Se pisa y rebota, devuelve el segundo salto y no desaparece; baja 0,25 tiles y no hace daño durante 0,3 s; de lado o desde abajo, daño. Una columna de n sube desde el suelo del de abajo hasta 3,5 tiles, repartida por igual, y se mueve a la vez. Siete números nuevos en `parametros.tres` (`hojaldre_aviso`, `hojaldre_vuelve`, `velocidad_donut`, `velocidad_donut_rapida`, `hundimiento_donut`, `inofensivo_donut`, `alto_columna_donut`).
- **Tarea 8.** `escenas/nivel2.tscn`, `niveles/N2-textos.txt`, `jugar.bat 2`, dibujo con cajas de hojaldres (tiemblan) y donuts (cambian de color mientras no hacen daño). Bot: `pruebas/recorridos/N2.guion` y su grabación, con una prueba que la rejuega (`test_nivel2.gd`). Dos órdenes nuevas en `recorrer.gd`: `centrar <columna>` y `cargar_ya`.

## Gasto

Ninguno. Sin API.

## Desviaciones

1. **El plan deja abierto de quién es cada marca.** «La más cercana» contradice el mapa (el `*` de la columna 233 está más cerca del donut de la columna 240 que del suyo, el de la 220). Regla que he usado: un `*` o `!` es del donut **más cercano a su izquierda en su misma fila**; si no hay, del de **más cerca debajo en su columna**; si no, error. Con ella N2 sale como dice su documento (R11 vertical lento, bajo de R14 lento, dos columnas de tres rápidas, cuatro quietos). **Necesito que lo confirmes** para dejarlo en el plan.
2. **«Vuelve a los 2 s»:** lo cuento desde que cae, no desde que se pisa (2,6 s en total).
3. **Margen de pisotón del donut: 2 px** (`MARGEN_PISAR_DONUT`), no los 6 del croissant. Con 6, Josem, en lo más alto de su salto (3,3 tiles = 52,8 px), queda a 3,2 px por debajo de la cima de la columna (3,5) y la pisaría y rebotaría por encima: R14 dejaría de dejarle fuera. Con 2 sigue sin llegar. La holgura real es de 1,2 px entre 2 y 3,2: conviene que lo sepas si cambias 3,3 o 3,5.
4. **Cosa 2 (la cueva): el hueco del hojaldre es de 1 tile y el héroe mide 12.** Solo cae si queda entre 2 px del centro; con un pie en el suelo de al lado, el hojaldre cae y no cae él. El bot lo consigue con `centrar 163`, pero a un jugador le va a parecer que «no cae». **Propuesta para el diseñador:** dos hojaldres juntos (cabe 20 px) o hacer el hueco de 2. No lo he tocado: el mapa no es mío.
5. **`final:` de `N2-textos.txt` provisional («Continuará...»):** N2.md no dice qué pone al terminar el nivel 2.
6. **El bot** tiene un tope de 60 000 estados por orden y ahora cuenta como golpe romper el paraguas. Para repetir un estado cuentan los donuts a menos de 120 px: los de más lejos no, porque si no ninguno se repetía nunca. Sale en el nivel 2 sin una orden manual de relevo en el aire: R13 se resuelve aterrizando con Rebeca en el hojaldre, `josem` y `cargar_ya d`.
7. **Pruebas.** `test_reglas.gd` (no normativa): la prueba de `copia()` salta también `donuts`, que tiene la suya en `test_donut.gd`. `test_nivel2_mapa.gd` es nueva.
8. **Orden de TDD:** pruebas del mapa, hojaldre y donut escritas y vistas fallar antes del código. Tras implementar, 10 fallos de la tanda eran de las propias pruebas (fila de partida mal puesta, hero detrás del donut, contar rebotes en 80 pasos cuando el rebote de vuelta es legal) y los corregí; ninguno cambió una regla. Comprobación a propósito: `velocidad_donut` 3→2 y `hojaldre_vuelve` 2→1 hacen fallar la grabación.
9. **Cosas perdidas sin dibujo:** `nivel.gd` tiene `nombres_cosas`; el nivel 2 lo deja vacío para no enseñar el balón y la consola del nivel 1.

## Decisiones que necesito

1. Regla de las marcas (desviación 1).
2. Hueco de la cueva (desviación 4): ¿lo cambia el diseñador o se queda?
3. `final:` del nivel 2.

Josem aún tiene que jugar la sala de la cebolla y ahora el nivel 2 (`jugar.bat cebolla`, `jugar.bat 2`).

## Anexo: mapa cambiado por el diseñador (bdf4ea8)

La cosa 2 tiene ahora dos hojaldres y la cueva es 1 más ancha: la desviación 4 queda resuelta y la decisión 2 ya no hace falta. `N2.txt` tiene 31 hojaldres (la prueba del mapa lo dice); el guion pasa por `ir 162 16` y espera a caer, sin `centrar` (la orden se queda en el bot). Grabación repetida: `fin=true cosas=3 segundos=56.9`. Pruebas: **277 de 277**. El `final:` lo decide el diseñador con Josem.

## Anexo 2: los finales aprobados (f978d4e)

El diseñador cambió `niveles/N1-textos.txt` («¡Bien hecho!» y «Sigue: La puerta de la cebolla») y `N2-textos.txt` («¡Bien hecho!»; el «Sigue: …» del nivel 3 se añade cuando exista). Actualicé `test_escena.gd` (no normativa) a esos textos. **Falla `test_textos.gd`, línea 13** (`finales == ["Continuará...", "...en Reyes"]`): es NORMATIVA y no la toco. Pruebas: 276 de 277; la que falla es esa. Hace falta que el arquitecto la cambie a los textos aprobados.
