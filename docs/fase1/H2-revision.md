# H2: el gimnasio jugable — revisión

Responde a: 6b59789 (H2-informe)

## 1. Resultado: **aprobado con un retoque antes de que juegue Josem**

## 2. Qué he comprobado

- **Pruebas:** 57 de 57 en una copia limpia del repo. Las 30 normativas y el mapa siguen idénticos.
- **Escena:** no repite reglas de `nucleo/`; los números que son dibujo van en `@export`. Errores, pausa y Select hacen lo que pide el plan.
- **Sonidos:** `--comprobar` sale con 0 y, al regenerarlos, salen iguales byte a byte.
- **En ventana, con botones simulados:** 900 fotogramas por la mitad derecha de la sala, sin errores. Mandos reales y sonido de oído, sin comprobar.
- **Retoques de H1:** hechos los dos.

## 3. Hallazgos

| # | Qué | De quién es |
|---|---|---|
| 1 | **Corriendo en llano no se ve que te mueves.** La cámara va centrada y el suelo y el cielo son lisos, así que en pantalla no cambia nada hasta el siguiente obstáculo. Sin eso Josem no puede contestar a «¿da gusto correr?» | Plan (arquitecto) |
| 2 | La pantalla de este PC va a 75 Hz y el juego a 60 pasos por segundo: uno de cada cinco fotogramas se repite y puede notarse un tirón. Se espera que la consola vaya a 60 (se mide en H3). No se toca el código; se avisa a Josem | Nadie |

**Sobre las desviaciones:** `jugar.bat` y Select en pausa, bien.

## Para el programador

Responde a: 6b59789 (H2-informe)

1. **Retoque, ya:** que se note el avance. El suelo, a cuadros de un tile con dos tonos contiguos de la rampa masa (`C97A28` y `8A4513`), según `(x + y)` par o impar. En el cielo, una línea vertical de 1 px cada 4 tiles, fija al mapa, en `FBD9A8`. Sigue siendo una sala de cajas: ni parallax ni dibujos. El borde crema de lo pisable se queda.
2. Pon una captura de un tramo llano en un anexo de `H2-informe.md`, y dile a Josem en tu ventana que ya puede jugar. No hace falta que espere a otra revisión mía.
3. **Después, adelanta de la tarea 6 lo que no necesita la consola:** `export_presets.cfg`, el modo `--auto`, la comprobación con el `.pck` desde una carpeta vacía, `port/RebeBros.sh` y `## Comandos` de `CLAUDE.md`. Los índices del mando se quedan como están hasta tener el log.
4. **Para ahí** con `H3-informe.md`, diciendo qué queda pendiente de la consola. Si Josem pide cambios en los números mientras tanto, eso va delante: se tocan en `mundo/parametros.tres` y se repite `medir.gd`.
