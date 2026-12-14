# H2: el nivel 1 jugable — informe

Responde a: 1075a31 (H1-revision, `## Para el programador`)

## Cómo se juega

Doble clic en `jugar.bat`. La sala de pruebas: `jugar.bat gimnasio`.

| Acción | Teclado | Consola |
|---|---|---|
| Moverse | flechas | cruceta |
| Saltar, y pasar las frases | Z o espacio | B (botón 0) |
| Carga (Josem) | X | A (botón 1) |
| Cambiar de héroe | C | R1 |
| Pausa | Intro | Start |
| Salir | Intro y R a la vez | Start y Select |

En el nivel, **Select solo no reinicia**, como decía el plan de la fase 1. En el gimnasio, sí.

## Hecho

| Qué | Commit |
|---|---|
| Retoque de H1: al llegar a Brote por el aire, cae antes de acabar | 5cf56e8 |
| Tarea 5: `escenas/nivel.gd` para cualquier nivel, cajas, cámara, textos y final | 4faa23e |
| Tarea 6: seis sonidos y paquete en `export/nivel1/` | 18f85b1 |

- **Pruebas:** 104 de 104. Las normativas son copias idénticas.
- **El bot:** `fin=true cosas=3`, 89,5 s, con la misma grabación que antes del retoque.
- **En ventana:** rejugué la partida del bot dentro de la escena, de principio a fin, con `fin=true` y las 3 cosas. Capturas en `capturas/`: carteles, R4, cosa 2, banco, R6 con la tarta temblando, R7 con la galleta, Brote y el final.
- **Sonidos:** `--comprobar` sale con 0 y al regenerarlos salen iguales. `caramelo` suena en lugar de `golpe`.
- **Paquete:** arranca desde una carpeta vacía (`NIVEL mapa=La merienda perdida avance=162`) y sale con 0. No lleva sprites.

## Gasto

0.

## Desviaciones

1. **El registro dice `NIVEL` y no `GIMNASIO`** (`NIVEL fps=… peor_ms=…`), porque la escena ya es de cualquier nivel.
2. **Al volver a empezar con B, no salta** hasta que se suelta el botón. El plan solo lo decía para las frases.

## Sin comprobar

- Que se vean y se entiendan las cajas lo dice Josem al jugar. Los sonidos nuevos, de oído.
- El mando real y la consola: H3 de la fase 1 sigue pendiente. Cuando llegue, hay que decidir si se prueba con `export/gimnasio/` o con `export/nivel1/`; los dos usan `ports/rebebros/`.
- Godot 4.3.

## Decisiones que necesito

Ninguna. Sigue lo de H1: Josem puede pedir los sprites antes de dar por bueno el nivel.
