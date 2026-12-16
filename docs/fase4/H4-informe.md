Responde a: d2dae57

# Fase 4, H4: informe

## Lote 1: la cebolla

Rama `fase4-reyes`. Pruebas: **338 de 338** (29 scripts). `nucleo/` sin tocar y las grabaciones iguales.
Para verla: `jugar.bat cebolla` (flechas, Z saltar, X carga, C cambiar, R reinicia).

### Hecho

- Las tres capas con sus avisos, ataques, bostezo y herida; habla mientras salen sus frases; la rendida, con `hablar` también en reposo; la dormida con el mantel.
- Onda, rama y aros con su dibujo, apoyado en la caja de cada peligro. Al arrancar una capa sale volando la piel de su color.
- No se voltea. Los pies, en la fila 70 del lienzo.
- `test_arte_cebolla.gd`, 13 pruebas. Mirado además con ventana, rejugando la pelea del bot: onda, piel, rama, aros, bostezo y dormida.
- Antes, el punto 2 del encargo: las dos pruebas que decían `final: FIN` (`test_nivel3.gd` y `test_textos_cebolla.gd`) esperan ya las dos líneas.
- Las tres músicas elegidas están en `musica/candidatas/` con su licencia (59478e8), descargadas con el permiso de Josem. Sin montar.

### Gasto

Ninguno.

### Desviaciones

1. **Cuándo se duerme.** El encargo no lo dice: está rendida mientras el héroe siga en la sala y pasa a dormida en cuanto sale por la puerta. Si con la mazmorra (lote 3) tiene que ser al sentarse con los sobrinos, se cambia ahí.
2. **`Sprites` entiende la animación `solo`,** para los ficheros sin nombre de animación (`onda_1.png`, `aro_1.png`, `capa.png`). No he renombrado ningún PNG.
3. **Solo la capa 1 tiene `hablar`,** que es la única con la que habla antes de rendirse.
4. **`F-apple-cider-loop.wav` pesa 30 MB,** no viene en OGG y aquí no hay con qué convertirla. No está en git. Hay que decidir cómo se comprime antes de la tarea 13.

### Decisiones que necesito

Ninguna para seguir. **PARADA:** Josem quiere ver la cebolla en el PC antes del lote 2.

## Anexo: la frase, arriba

Responde a: 9ce7582

**Hecho** (6ddde35). La frase sale de 18 a 50, debajo del marcador, en las cinco escenas. La posición está una sola vez: `frase_en`, en `escenas/nivel.gd`, y se ha quitado de los cinco `.tscn`. Prueba nueva: `pruebas/unidad/test_frase_arriba.gd` (posición en las cinco, la sala y el cierre de Brote; antes fallaban las dos primeras, la de Brote ya pasaba y queda de guarda). 341 de 341, en 30 ficheros. `nucleo/` y las grabaciones, sin tocar. Visto en ventana en la sala: no tapa a nadie.

**Gasto:** ninguno. **Desviaciones:** ninguna. **Decisiones que necesito:** ninguna. Falta que Josem vuelva a mirar la sala; el lote 2 sigue sin empezar.
