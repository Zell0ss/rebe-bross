Responde a: 465a9a1

# Fase 4, H1: la sala de la cebolla, con cajas (tareas 1 a 4)

Rama `fase4-reyes`. Pruebas: **231 de 231** (21 scripts), con la grabación del nivel 1 igual. El bot gana la pelea entera sin un golpe: `RECORRIDO fin=true`, 35,5 s.
Para jugarla: `jugar.bat cebolla` (flechas, Z saltar, X carga, C cambiar, Intro pausa, R reinicia). El mapa es `niveles/cebolla.txt`, tal cual el del plan.

## Hecho

- **Tarea 1.** Letras `P | K X S` en `Mapa`, con sus errores (línea y columna). El paraguas en `Partida`: gasta el primer golpe, también en el caramelo, y vuelve a su celda al volver al banco.
- **Tarea 2.** `ParametrosCebolla` + `mundo/cebolla.tres`, `Cebolla` con sus estados, la puerta (solo se cierra con el héroe entero dentro), `callar()`, y morir en la sala lo deja todo como al principio salvo `veces_en_sala`.
- **Tarea 3.** Onda, rama y aros, las fases leídas de `fases`, arrancar la capa (rebote, pausa) y la rendición, que abre `X`.
- **Tarea 4.** `escenas/sala_cebolla.tscn` con cajas: un color por capa, puertas, paraguas en el suelo y en el marcador, peligros. Cada aviso se distingue sin dibujos: onda = cuerpo en el aire con dos pies; rama = una rama verde detrás; aros = mofletes hinchados. El bostezo es una boca abierta que se cierra al final. Frases en `niveles/cebolla-textos.txt`, con la voz de Brote más grave; cámara quieta en la sala (con un desplazamiento suave al cerrarse la puerta); «FIN» al llegar a `S`. Cinco sonidos provisionales (`aviso`, `ataque`, `capa`, `paraguas`, `paraguas_roto`). El bot: orden `pelear` en `herramientas/recorrer.gd` (`pruebas/recorridos/cebolla.guion` y su grabación) y una prueba que la rejuega.

**Lo que dicen las pruebas contra las cifras de la viabilidad** (con `cebolla.tres`; ninguna dice otra cosa, todas salen más holgadas):

| Pregunta | Viabilidad | Medido |
|---|---|---|
| Josem pasa la rama (parado, corriendo, saliendo de la carga, cada paso de B) | nunca, por 3 px | nunca |
| Margen de Rebeca para el primer salto, parada | 0,32 s | 0,52 s |
| Lo mismo, corriendo hacia la rama | 0,23 s | 0,38 s |
| Zona segura de los aros, contigua | ~3,5 tiles | 3,9 tiles |
| Josem embiste desde la pared izquierda | 1,9 s de 3 | 1,15 s (1,65 s si tarda medio segundo en reaccionar) |

## Gasto

Ninguno. Sin API. Sonidos generados por código.

## Desviaciones

1. **El orden de TDD.** Escribí el código y las pruebas casi a la vez: no vi cada prueba fallar antes. Lo compensé rompiendo a propósito cuatro reglas (el paraguas, el cierre de la puerta, la altura de la rama y el apartar al final del bostezo): cada una hace fallar sus pruebas.
2. **Números que el plan no lista, y están en `cebolla.tres`:** `rebote_duracion` = 0,3 s (el plan lo dice en la regla 4 pero no en la tabla). La onda es un cuadrado de `onda_alto` de lado, sin campo de ancho.
3. **Un estado más, `RENDIDA`,** donde acaba la cebolla tras `callar()`. El evento `rendida` sale en `callar()` (cuando se abre `X`), no al empezar a rendirse: la escena sabe que toca hablar mirando el estado `RINDE`. Por lo mismo, `callar()` deja en `eventos` el primer `aviso`; la escena lo suena nada más llamarla.
4. **Errores del mapa de más:** `|` o `X` sin `K`, y las celdas de una puerta que no van seguidas en una columna. Los del plan están todos.
5. **Pruebas.** Textos de la cebolla en un fichero nuevo (`test_textos_cebolla.gd`) porque `test_textos.gd` es normativa. En `test_reglas.gd` (no normativa) la prueba de `copia()` salta `cebolla` y `_c`; la copia de la cebolla tiene la suya en `test_cebolla.gd`.
6. **El bot no es una búsqueda sino una regla por estado** (`_decidir`): la pelea es siempre igual y así tarda 0,6 s en grabarse. Coge el paraguas y no lo gasta.
7. **Extra de la escena:** `pan_px` (cámara), y tres tonos nuevos en `Tono` para las capas.
8. **La cebolla no es sólida:** se puede atravesar (solo hace daño en `AVISO` y `ATAQUE`). Lo digo por si Josem espera que sea una pared.

## Decisiones que necesito

- **Josem juega la sala en el PC** (`jugar.bat cebolla`). Lo que diga se apunta en `cebolla.md` y los números se ajustan en `cebolla.tres`. Los candidatos a ajustar: `bostezo`, `avisos`, `aros_separacion`.
- Por si interesa para H4: la ficha de la cebolla está aprobada por Josem salvo la onda (mensaje del claudesigner). Hasta H4 se queda la caja.
