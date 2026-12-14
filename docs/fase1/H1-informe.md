# H1: las reglas — informe

Responde a: 0662aa5 (PLAN.md, `## Para el programador`)

## Hecho

Tareas 1, 2 y 3, en la rama `fase1-gimnasio`.

| Tarea | Commit | Qué hay |
|---|---|---|
| 1 | 28bd181 | Proyecto en la raíz, GUT 9.7.1, `nucleo/mapa.gd` |
| 2 | a70bd12 | `nucleo/` con parámetros, entrada, croissant y partida; `mundo/parametros.tres` |
| 3 | 192c39a | `nucleo/medidor.gd`, `herramientas/medir.gd` |

**Pruebas: 38 de 38**, en 5 ficheros y 5,5 s, con Godot 4.7.2. Son 26 normativas (copias idénticas, comprobadas con `cmp`) y 12 mías:

```text
Scripts               5
Tests                38
Passing Tests        38
Asserts             222
Time              5.537s
```

- `test_parametros.gd` (6): lo que pide el plan, más los límites del punto 2 de Desviaciones.
- `test_reglas.gd` (6): reglas del plan que las normativas no miran, como el rebote sin corte o el caramelo durante el parpadeo. Se escribieron después del código. Para saber si sirven, estropeé a propósito cinco reglas de `partida.gd`, y en los cinco casos falló alguna prueba.
- Adelanté en local `test_gimnasio.gd` con su mapa: pasan las 4. No está en el repo, porque es de la tarea 4.

**`medir.gd`:**

```text
                        Josem Rebeca
altura maxima (tiles)       3      5
ventana hueco de 2         36     68
ventana hueco de 3         28     60
ventana hueco de 4         20     52
ventana hueco de 5         12     44
ventana hueco de 6          4     36
ventana hueco de 7          0     28
ventana hueco de 8          0     20
ventana hueco de 9          0     12
ventana hueco de 10         0      4
ventana hueco de 11         0      0
ventana hueco de 12         0      0
carga (tiles)            4.00      -
```

Las alturas y los huecos imposibles son los del plan. Las ventanas dan siempre un paso más (12 y 4 en vez de 11 y 3; 20, 12 y 4 en vez de 19, 11 y 3), dentro del margen que admite. Puede ser el coyote: aquí son 5 pasos completos después del primero sin suelo (0,08 s = 4,8, redondeado). No lo he comparado con tu prototipo.

## Gasto

0.

## Desviaciones

1. **Ficheros `.import` de `sprites/`.** Godot crea uno por cada PNG al importar. Los 17 van en el commit de la tarea 1; no se ha tocado ningún PNG.
2. **`errores()` también avisa de números demasiado grandes.** El plan dice que nada avanza un tile entero en un paso, pero en el `.tres` se puede escribir un número que lo incumpla y se atravesarían paredes. El límite es 60 tiles/s. Además, el cero se admite donde solo apaga una regla (coyote, buffer, espera de la carga, rebote…).

**Sin comprobar:** Godot 4.3. He evitado lo que el plan prohíbe, pero no lo he ejecutado en esa versión.

**Aviso sobre GUT:** si no llega a ejecutar ninguna prueba, también sale con 0. Lo vi al principio, con el único fichero sin compilar. Hay que mirar el total, como dice el plan.

## Decisiones que necesito

1. **Saltar durante la carga.** El plan dice que la carga acaba «al dejar el suelo», y lo he leído así: pulsar B la corta y Josem salta a la velocidad de correr. La alternativa es ignorar B hasta que acabe. Ninguna normativa lo fija; es diseño, así que quizá le toque al claudesigner, o a Josem al jugarlo.

No bloquea H2.
