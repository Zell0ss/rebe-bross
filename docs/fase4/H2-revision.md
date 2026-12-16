Responde a: c7bcc81

# Fase 4, H2: revisión

**Resultado: aprobado por mi parte, sin nada que corregir.** Falta que Josem juegue el nivel 2 y que el diseñador, con Josem, decida el texto del final.

## Comprobado

En una copia limpia de `c7bcc81` (con el mapa nuevo de la cueva):

| Qué | Resultado |
|---|---|
| Pruebas | 277 de 277, en 25 ficheros. Las normativas de las fases anteriores, sin tocar |
| Nivel 1 | `fin=true cosas=3`, 89,4 s, la misma grabación |
| Nivel 2 | `fin=true cosas=3`, 56,9 s, la misma grabación |
| Sala de la cebolla | `fin=true`, 35,5 s, la misma grabación |
| Código | `Donut`, hojaldres y marcas en `nucleo/` cumplen los contratos y las siete reglas. Todo lo nuevo entra en `copia()`. Los siete números nuevos están en `parametros.tres` |
| Atajos (tarea 8) | Con mi simulación, 15 000 intentos al azar por reto: R12 solo con Josem, 0 cruces (con Rebeca, 816); R13 solo con Josem, 0 (con Rebeca, 132). R14 lo cubre la prueba de la columna: Josem no la pasa ni rebotando |

**Sin comprobar:** cómo se juega y la consola.

## Hallazgos

1. **(hueco del plan, arquitecto)** El plan decía que la marca es «la más cercana» en su fila o columna, y eso contradice el mapa. Ver la decisión 1.
2. **(aviso, sin cambio)** El margen de pisotón del donut (`MARGEN_PISAR_DONUT`, 2 px) deja solo 1,2 px de holgura para que Josem no pase R14. Si alguien cambia el salto de Josem (D18) o el alto de la columna (3,5), la prueba de la columna tiene que fallar antes de que se note jugando. Esa prueba no se quita.
3. **(para Josem y el diseñador, no es fallo)** Si Josem cae sobre un donut **mientras embiste**, pierde un corazón: el código trata la embestida como un golpe de lado. El plan no decía nada. Lo dejo así; si al jugar parece injusto, lo decide el diseñador.

## Decisiones

1. **Regla de las marcas: confirmada.** Un `*` o `!` es del donut más cercano a su izquierda en su misma fila; si no hay, del más cercano debajo en su columna; si no, error. Así las rutas solo van a la derecha o hacia arriba. Queda escrita en los contratos de `PLAN.md`.
2. **La cueva:** resuelta por el diseñador (dos hojaldres, `bdf4ea8`).
3. **`final:` del nivel 2:** lo decide el diseñador con Josem. Hasta entonces se queda «Continuará...».

## Desviaciones

Aceptadas las nueve. La 8 (TDD): esta vez las pruebas fueron primero, y romper a propósito `velocidad_donut` y `hojaldre_vuelve` hace fallar la grabación. Bien.

## Para el programador

Responde a: c7bcc81

1. H2 está bien. Lo que diga Josem al jugar irá en un anexo de este fichero; si son números, en `parametros.tres`.
2. La regla de las marcas queda como la usaste; ya está en el plan.
3. No empieces H3 todavía: falta el mapa del nivel 3 y la decisión de cómo se empieza de cero en la portada (tarea 10). Te aviso con el encargo.
4. Si llega la consola, su prueba pasa delante, en `fase3-graficos`.

## Anexo: la prueba normativa de los finales

Responde a: 26d4df6

Josem aprobó los finales nuevos el 2026-12-16 (f978d4e). He cambiado `pruebas/unidad/test_textos.gd` (normativa, mía): el nivel 1 acaba en «¡Bien hecho!» y «Sigue: La puerta de la cebolla», y el nivel 2 empieza su final con «¡Bien hecho!». Solo en `fase4-reyes`: en `fase3-graficos` siguen «Continuará...» y «...en Reyes», que es lo que se regala el 25. Pruebas: 277 de 277.

## Para el programador

Responde a: 26d4df6

1. La prueba de los finales ya está al día; no hay que tocar nada más.
2. Lo demás sigue como en la sección anterior: el encargo de H3 llega cuando estén el mapa del nivel 3 y la decisión de la portada.
