# H2: el gimnasio jugable — informe

Responde a: b9806cf (H1-revision, `## Para el programador`)

## Cómo se juega

Doble clic en `jugar.bat`, en la raíz del repo. O en una línea, desde la raíz:

```bash
"C:\Program Files\godot\Godot_v4.7.2-stable_win64.exe" --path .
```

| Acción | Teclado | Mando |
|---|---|---|
| Moverse | flechas | cruceta |
| Saltar | Z o espacio | botón 0 |
| Carga (Josem) | X | botón 1 |
| Cambiar de héroe | C | R1 |
| Pausa | Intro | Start |
| Volver a empezar | R | Select |

Los botones 0 y 1 son los de abajo y la derecha en un mando de Xbox. Para cambiar un número: se edita `mundo/parametros.tres`, se guarda y se vuelve a abrir el juego.

## Hecho

| Qué | Commit |
|---|---|
| Retoque 2 de la revisión: tope en los dos bucles de la carga | a796407 |
| Tarea 4: escena, mapa, botones, marcador y capturas | b53ae47 |
| Tarea 5: ocho sonidos por código y su comprobación | c42541b |

**Pruebas: 57 de 57** en 7 ficheros y 5,7 s: 30 normativas, idénticas a las de `docs/fase1/normativas/`, y 27 mías, de las que 15 son de `test_escena.gd`.

- **Retoque 2:** rompí el final de la carga a propósito. Las pruebas fallan sin colgarse y `medir.gd` dice «la carga no acaba en 600 pasos» y sale con 1.
- **Retoque 3:** Select no repite los sonidos del paso anterior, y tiene su prueba. Si se hace sonar a propósito al reiniciar, falla una prueba.
- **Sonidos:** `--comprobar` sale con 0. Duran entre 0,12 y 0,35 s, con el pico a −6,0 dBFS. Con un fichero largo y alto, avisa de las dos cosas. Se generan iguales cada vez.
- **En ventana:** la escena y `jugar.bat` arrancan sin errores en este PC. Un guion rompió un bizcocho y saltó con Rebeca: `capturas/H2-carga-bizcocho.png` y `capturas/H2-rebeca-huecos.png`.

## Gasto

0.

## Desviaciones

1. **`jugar.bat` no estaba en el plan.** Lo he añadido para el punto 4 de la revisión. Lleva escrita la ruta de Godot de este PC.
2. **Select también funciona en pausa:** coloca todo al principio y la pausa sigue.

## Sin comprobar

- **Cómo suenan los efectos.** El script mide duración y volumen; si gustan lo dice el oído de Josem.
- **El mando.** No lo he probado con uno real; las pruebas solo miran que cada acción tenga su botón.
- **Si da gusto moverse.** Es lo que Josem tiene que decir.

**Para leer el marcador:** «largo» va del centro de los pies al despegar al centro al caer. Como basta con apoyar el borde del pie, un hueco de 6 se cruza con un largo de 5,3 o más.

## Decisiones que necesito

Ninguna nueva. Sigue abierta la de H1, saltar durante la carga, que se confirma jugando.

## Anexo — Que se note el avance (2026-12-14)

Responde a: 37b28bc (H2-revision, `## Para el programador`, puntos 1 y 2)

Suelo a cuadros (`C97A28` y `8A4513`) y una línea vertical cada 4 tiles en el cielo (`FBD9A8`), fija al mapa. El borde crema sigue igual. La separación va en `@export`.

Corriendo por el llano, en cuatro pasos cambian 14.142 píxeles de la pantalla; antes del cambio, 418. Pruebas: 57 de 57. Captura: `capturas/H2-llano.png`.

Josem está avisado de que ya puede jugar. Sigo con el punto 3.

## Anexo 2 — Josem ha jugado, y el caramelo con pausa (2026-12-14)

Responde a: e4fbc6d (H2-revision, anexo)

### Lo que dice Josem

Ha pasado el gimnasio entero, «de derecha a izquierda». Después le pregunté en esta ventana, con opciones cerradas, y esto es lo que eligió:

| Pregunta | Respuesta |
|---|---|
| ¿Da gusto correr, saltar y parar? | «Sí, así me gusta» |
| ¿Se nota la diferencia entre los dos y sale solo cambiar? | «Sí, las dos cosas» |
| ¿Cómo se siente la carga? | «Bien, y que saltar la corte». Cierra la decisión que quedaba abierta desde H1 |
| ¿Cruzó de un salto, con Rebeca, los huecos de 9 y 10? | «El de 9 sí, el de 10 no», como predice el medidor |

Con esto, el claudesigner puede apuntar las medidas de `mecanicas.md` §7 cuando Josem dé por buena la pausa. No le he preguntado por los sonidos ni si jugó con mando.

### El caramelo

Hecho en b706999, los seis puntos del encargo. `pausa_caramelo = 0.7`.

- **Pruebas:** 64 de 64 (32 normativas, copias idénticas, y 32 mías). Las nuevas fallaban antes del cambio.
- **`medir.gd`:** las medidas no cambian.
- **Dibujo:** el héroe se pinta antes que el mapa, y el caramelo lo tapa al hundirse. Captura: `capturas/H2-caramelo.png`.
- **`export/gimnasio/`:** actualizado; el `.pck` arranca desde una carpeta vacía y sale con 0.

Gasto: 0. Desviaciones: ninguna. Decisiones que necesito: ninguna; falta que Josem pruebe la pausa.

## Anexo 3 — Josem da por buena la pausa (2026-12-14)

Responde a: a958cff (H2-revision, anexo 2)

Josem la ha probado y dice, en esta ventana: «perfecta la caida en el caramelo». `pausa_caramelo` se queda en 0,7.

No queda ningún cambio pedido por Josem, así que, según el anexo 2 de la revisión, H2 se puede cerrar y el claudesigner puede apuntar las medidas en `mecanicas.md` §7. Son las de `medir.gd` con los números actuales de `mundo/parametros.tres`:

| Medida | Josem | Rebeca |
|---|---|---|
| Altura máxima que sube | 3 tiles | 5 tiles |
| Hueco máximo con margen | 5 | 9 |
| Hueco justísimo (4 pasos para despegar) | 6 | 10 |
| Recorrido de la carga | 4 tiles | no tiene |

Josem cruzó el de 9 con Rebeca y el de 10 no. Sobre los sonidos no ha dicho nada; siguen siendo provisionales.

Gasto: 0. Decisiones que necesito: ninguna.
