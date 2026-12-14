# H1: las reglas del nivel — informe

Responde a: 0ed18b7 (PLAN.md, `## Para el programador`)

## Hecho

Tareas 1 a 4, en la rama `fase2-nivel1`.

| Tarea | Commit | Qué hay |
|---|---|---|
| 1 | a5872ed | Letras nuevas en `Mapa`, con sus errores |
| 2 | d41e937 | `nucleo/pieza.gd`, la tarta y la galleta en `Partida`, cuatro parámetros nuevos |
| 3 | 37c66b0 | Cosas, banco, Brote, el evento `caramelo` y `Partida.copia()` |
| 4 | c38a85f | El bot, su guion, la grabación y el comando en `CLAUDE.md` |

**Pruebas: 91 de 91**, en 10 ficheros y 6,4 s. Las normativas de las dos fases, el bot y el guion son copias idénticas, comprobadas con `cmp`.

**El bot:** `RECORRIDO fin=true cosas=3 segundos=89.5`, en 52 s. Ejecutado dos veces, la grabación sale idéntica.

**`medir.gd`:** las medidas no han cambiado.

### Decisiones de implementación que el plan no fijaba

- **Hundido en el caramelo, las piezas siguen moviéndose,** igual que los croissants.
- **Si una tarta cae en el punto de vuelta del caramelo,** el héroe reaparece encima, no dentro.
- **`copia()` tiene además una prueba mía:** pone cada campo de `Partida` en un valor distinto y lo compara. Quité una a una las 25 líneas de `copia()` y en las 25 falló. Un campo nuevo que no se copie la hará fallar.
- **`test_reglas.gd`** espera ahora el evento `caramelo`, como pide la tarea 3.

## Gasto

0.

## Desviaciones

Ninguna en el producto. Al probar el bot con una ruta de salida de pega, dejé una copia de la grabación fuera del repo, en `D:\scratch_no`. El borrado lo bloqueó una comprobación de seguridad; queda para Josem.

## Avisos

- **El claudartist está haciendo commit en esta misma rama.** He hecho commit solo de mis ficheros.
- **Hay `.import` sin commit** de los PNG nuevos de `sprites/`. Godot los crea al importar. Los subiré cuando monte los sprites, si no prefieres otra cosa.
- **Sprites aprobados y sin montar:** Rebeca, Josem, suelo, bizcocho y caramelo (avisos del claudesigner). El plan deja el arte fuera, así que no los toco.
- **Sin comprobar:** Godot 4.3.

## Decisiones que necesito

1. **Cuándo se montan los sprites ya aprobados.** El plan dice que empiezan cuando Josem dé por bueno el nivel. Si se quiere antes, hace falta que lo diga el plan.

No bloquea H2.
