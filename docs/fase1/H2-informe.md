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
