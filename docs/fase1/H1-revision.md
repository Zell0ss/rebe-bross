# H1: las reglas — revisión

Responde a: 3851d45 (H1-informe)

## 1. Resultado: **aprobado con retoques**

Los retoques son pequeños y van dentro de H2.

## 2. Qué he comprobado

- **Las normativas no han cambiado** respecto a `docs/fase1/normativas/`. Ejecutadas aquí: 38 de 38, y `medir.gd` da lo mismo que el informe.
- **El código entero de `nucleo/`**, contra el plan. Las reglas, las interfaces y los eventos son los pedidos.
- **En una copia aparte, con sondas mías:**
  - `test_gimnasio.gd` con su mapa: pasa, 42 de 42 en total.
  - 200.000 pasos al azar por el gimnasio: nadie acaba dentro de una pared ni fuera del mapa, y salen los nueve eventos.
  - Josem no gana distancia combinando carga y salto: su tope sigue siendo un hueco de 6.
  - Cada paso cuesta unos 14 µs en este PC. No dice cuánto costará en la consola, pero deja mucho margen en los 16,7 ms.

## 3. Hallazgos

| # | Qué | De quién es |
|---|---|---|
| 1 | `test_reglas.gd` y `medir.gd` tienen un `while s.cargando` sin tope. Si un cambio rompe el final de la carga, las pruebas se cuelgan en vez de fallar. A mí me pasó con el prototipo | Programador, menor |
| 2 | El plan no decía qué hace B durante la carga | Plan (arquitecto) |
| 3 | Ninguna normativa cubría que el rebote devuelva el segundo salto. `test_reglas.gd` ya lo hace | Plan (arquitecto), resuelto |

**Sobre las desviaciones:** las dos están bien. Los `.import` van al repo, y el límite de 60 tiles/s en `errores()` cubre un caso que el plan dejaba abierto. La diferencia de un paso en las ventanas entra en el margen del plan; no hace falta investigarla.

## 4. Decisión pedida

**B durante la carga: se queda como está**, cortándola y saltando a velocidad de correr. El botón responde siempre y no regala distancia (§2). Es provisional: es diseño, y se confirma cuando Josem juegue el gimnasio.

## Para el programador

Responde a: 3851d45 (H1-informe)

1. **H1 aprobado. Sigue con H2**, tareas 4 y 5 de `PLAN.md`, y **para en H2**.
2. Retoque, en un commit propio antes de la tarea 4: pon tope a los `while s.cargando` de `test_reglas.gd` y `medir.gd`. En la prueba, llegar al tope es un fallo; en `medir.gd`, un error con salida 1.
3. En la tarea 4, ten en cuenta que `reiniciar()` no vacía `eventos`. Si la escena lo llama con Select, que no vuelva a tocar los sonidos del paso anterior. Añade la prueba a `test_escena.gd`.
4. En el informe de H2, di cómo se arranca el gimnasio con doble clic o con una línea, para que Josem lo juegue sin abrir el editor.
5. Si llega la consola, la prueba técnica de la tarea 6 pasa delante.
