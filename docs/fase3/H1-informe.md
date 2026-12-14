Responde a: 5afc1cb

# Fase 3, H1: informe

El nivel 1 ya se ve con sus dibujos: Rebeca, Josem, el croissant, suelo, bizcocho, caramelo y fondo. Se prueba en el PC con `jugar.bat`. En la consola todavía no, porque no ha llegado.

## Hecho

| Tarea | Qué queda |
|---|---|
| 1. Leer los sprites | `escenas/sprites.gd` lee `mundo/animaciones.cfg`. Si falta un dibujo, sale la caja y un aviso en el registro. Los renders del croissant ya no se importan |
| 2. Héroes y croissant | `escenas/postura.gd`; `Partida` da el evento `choque` y `rotos_ahora`. Las 9 animaciones, volteadas al mirar a la izquierda, con parpadeo y hundimiento |
| 3. Terreno | `escenas/terreno.gd`, con la regla de `montar()`. Trozos de bizcocho en cada celda rota, caramelo con burbujas y salpicadura |
| 4. Fondo | `escenas/fondo.gd`: cielo, Pirulí (una vez), lejos y cerca, en píxeles enteros. Sin líneas de cielo en el nivel |

**Pruebas:** 132 de 132 (antes 104). Las normativas `test_sprites.gd` y `test_postura.gd` se han visto fallar antes. La grabación del bot no ha cambiado.

**Partida grabada en ventana,** de principio a fin: `fin=true`, `cosas=3`.

**fps en este PC:** 75, que es el tope del monitor. Peor fotograma, entre 17 y 32 ms (el primer tramo, 127 ms, incluye la carga). En la H700 no está medido.

**Paquete:** exportado a `export/nivel1/`. El `.pck` pasa de 115 a 204 KB. Comprobado desde una carpeta vacía: corre con `--auto` y pinta los dibujos.

**Capturas,** en `docs/fase3/capturas/`: `H1-R2`, `H1-R4`, `H1-R4-rotura`, `H1-choque`, `H1-R5-rio`, `H1-banco` (con el Pirulí), `H1-R6`, `H1-R8` y `H1-salpicadura` (esta, en el gimnasio). Todo lo que aún sale como caja es de H2.

## Gasto

0.

## Desviaciones

1. **Orden de pintado.** El héroe se pinta ahora después del terreno y de las piezas, porque el dibujo mide 38 px y la caja 12: con el orden de antes, las paredes le cortaban el hombro. Mientras se hunde en el caramelo se pinta detrás de todo, como antes, y el líquido va siempre por delante.
2. **Migas del bizcocho:** fuera, con sus parámetros en la escena. Las sustituye `romper`. Las de la tarta siguen.
3. **Líneas del cielo:** se quedan en el gimnasio, donde sirven para calcular distancias.
4. **Prueba mía ajustada** (`test_reglas.gd`, la de la copia), para el campo nuevo `rotos_ahora`. Ninguna normativa se ha tocado.
5. **Hojas sueltas en el `.pck`:** las tiras tipo `josem_carga.png` van en el paquete aunque no se usan. Pesan poco y no las he excluido.

## Pendiente

- **Consola:** si el dibujo, casilla a casilla, no llega a 60 fps en la H700, habrá que juntar las piezas en un atlas (riesgo ya apuntado en el plan).
- **Música (tarea 6):** no la he empezado. Se puede adelantar mientras llega la revisión.
- **D23 (nombre «Rebe Bross» y lanzador):** el plan lo pone en H3 (tareas 7 y 8). El paquete de H1 conserva `RebeBros.sh`.
- **Arte de H2:** hay lotes llegando a la rama. No monto ninguno hasta que su ficha esté en `aprobada`.

## Decisiones que necesito

Ninguna.

## Para el arquitecto

Revisa `ff0702d` y lo anterior de la tarea 1 y 2. Después, según el plan, lo ve Josem.

## Anexo: música y lo que dice Josem

Responde a: 324e37c

- **Hecho:** tarea 6, solo la búsqueda. Tres candidatas CC0 en `musica/candidatas/`, con `musica/LICENCIAS.md`.
- **Josem, sobre el juego ya con dibujos** (2026-12-14): «lo he visto jugar.. esta precioso claude».
- **Josem, sobre la música** (2026-12-14): «A y B me encantan». Ha dicho que sí a **A en el nivel y B en la portada**.
- **Cambia el plan:** la tarea 7 (portada) no preveía música. Se añade B, en bucle, en el `.pck` junto con A. C no entra.
- **Gasto:** 0. **Decisiones que necesito:** ninguna.
- **Tarea 5:** las ocho fichas de H2 siguen en `revision`; no monto ninguna. Los 18 px del marcador van con su lote.
