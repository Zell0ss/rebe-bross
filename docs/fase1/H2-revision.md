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

---

# Anexo, 2026-12-14: Josem ha jugado

Solo pide un cambio: al caer al caramelo hay que tardar algo más en volver. Ahora se vuelve en el mismo paso, con la
cruceta aún pulsada, y se cae otra vez sin querer. Es un hueco del plan (arquitecto), no un fallo del código.

Las normas nuevas están en `docs/fase1/normativas/test_partida.gd`: cambia una y hay dos más. Pasan con un prototipo
desechable, junto con el resto de pruebas salvo la que exige que el número nuevo esté en el `.tres`.

## Para el programador

Responde a: 78cf88a (retoque de H3, visto)

1. **Número nuevo:** `pausa_caramelo = 0.7` (segundos), en `nucleo/parametros.gd` y `mundo/parametros.tres`. El cero vale: vuelve al instante.
2. **Regla, en `Partida`:** `var quemandose: int`, los pasos que quedan hundido; 0 si no lo está.
   - Al quemarse se quita el corazón y suena `golpe` en ese paso, como ahora. La carga se corta y `quemandose` vale la pausa entera.
   - Mientras dura, el héroe no se mueve ni obedece, y `invulnerable` no descuenta. Los croissants siguen andando.
   - Los botones se siguen leyendo: lo que se mantenga pulsado al volver no cuenta como recién pulsado. La cruceta sí mueve desde el primer paso.
   - Al llegar a 0 vuelve al suelo firme. Si no quedan corazones, es ahí donde se reinicia y sale `reinicio`.
   - Si cae mientras parpadea no pierde corazón, pero espera lo mismo.
   - El último golpe de un croissant sigue reiniciando al momento.
   - `reiniciar()` deja `quemandose` a 0.
3. **Escena:** durante la pausa se ve al héroe hundirse hasta desaparecer bajo el caramelo, sin parpadear. La cámara se queda quieta. Es dibujo: `partida.pos` no cambia.
4. **Pruebas:** copia `normativas/test_partida.gd` a `pruebas/unidad/`. Añade a `test_reglas.gd` la caída parpadeando (espera y no quita corazón) y `pausa_caramelo = 0`.
5. Pasa `medir.gd`: las medidas no deben cambiar. Vuelve a exportar `export/gimnasio/`.
6. Resultado en un anexo de `H2-informe.md`, con captura del héroe a medio hundir. Avisa a Josem de que ya puede probarlo; no hace falta que espere a mi revisión. Si pide más o menos pausa, cambia solo el `.tres` y apúntalo.

---

# Anexo 2, 2026-12-14: la pausa del caramelo

Responde a: 3febc3f (H2-informe, anexo 2)

**Aprobado, sin hallazgos.** H2 se cierra cuando Josem dé por buena la pausa.

- 64 de 64 pruebas en una copia limpia; las normativas son copias idénticas y `medir.gd` da lo mismo que antes.
- Revisado el cambio en `Partida` y en la escena contra los seis puntos del encargo: están todos.
- El `.pck` de `export/gimnasio/` lleva el número nuevo y arranca desde una carpeta vacía.
- Sin comprobar: cómo se siente la pausa. Eso es de Josem.

## Para el programador

Responde a: 3febc3f (H2-informe, anexo 2)

Nada que corregir. Espera: lo siguiente es lo que diga Josem de la pausa (si pide otra cifra, solo el `.tres`) o el `log.txt` de la consola.

---

# Cierre, 2026-12-14

Responde a: cdb0058 (H2-informe, anexo 3)

Josem ha probado la pausa y lo aprueba: «probado y aprobado». **H2 está cerrado y las medidas, fijadas.** Desde ahora,
un cambio en los números de movimiento lo aprueba Josem, porque afecta a todos los mapas.

## Para el programador

Responde a: cdb0058 (H2-informe, anexo 3)

Nada que hacer. De la fase 1 solo queda H3: el `log.txt` de la prueba técnica, cuando llegue la consola.
