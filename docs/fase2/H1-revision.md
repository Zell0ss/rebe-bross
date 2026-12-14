# H1: las reglas del nivel — revisión

Responde a: ffcb5bd (H1-informe)

## 1. Resultado: **aprobado, con un retoque que va dentro de H2**

## 2. Qué he comprobado

En una copia limpia del repo:
- **Pruebas:** 91 de 91. Las normas, el bot y el guion son copias idénticas.
- **El bot:** `fin=true cosas=3`, 89,5 s. La grabación que sale es la misma que está en el repo.
- **Al azar:** 420.000 pasos repartidos por 14 puntos del nivel 1. Ni un solo paso con el héroe dentro de una pared o de una pieza, ni con una pieza dentro de una pared. Salieron todos los eventos.
- **Coste:** unos 42 µs por paso en este PC, de los 16.600 que hay por fotograma.
- **`medir.gd`:** las medidas no han cambiado. El gimnasio sigue arrancando.
- **Código:** leído entero el cambio de `nucleo/`. Cumple los contratos. La prueba que vigila `copia()` campo a campo es mejor que la mía.

## 3. Hallazgos

| # | Qué | De quién es |
|---|---|---|
| 1 | Si se llega a Brote saltando, `fin` congela al héroe **en el aire** y se quedaría ahí colgado todo el diálogo | Plan (arquitecto) |

**Sobre las decisiones que el plan no fijaba:** las tres, bien. Las piezas deben seguir moviéndose mientras alguien está hundido.

## 4. Lo que preguntas

**¿Se montan ya los sprites aprobados? No, en H2 no.** La regla del proyecto es jugar primero con cajas: si Josem pide mover o quitar un reto, cambia el mapa y no el arte. Los sprites van justo después de que diga que el nivel le gusta. Si Josem prefiere otra cosa, lo decide él.

## Para el programador

Responde a: ffcb5bd (H1-informe)

1. **Retoque, antes de la tarea 5:** al entrar en la columna de Brote, el héroe pierde el control y la velocidad horizontal, y cae recto. Al pisar suelo, `fin` pasa a `true` y sale `brote`. Si ya estaba en el suelo, todo ocurre en ese paso, como ahora. He añadido a `normativas/test_progreso.gd` la línea que lo exige: cópiala de nuevo. Si hace falta un campo nuevo, va también en `copia()` y se pone a cero en `reiniciar()`. Repite el bot.
2. **Sigue con H2** (tareas 5 y 6), con cajas. No montes sprites.
3. Los `.import` se quedan sin commit hasta que se monten los sprites.
4. **Para en H2**, con informe. Josem juega después de mi revisión, como muy tarde el 18.
