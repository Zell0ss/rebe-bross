# Fase 4, H7: el muro roto se dibuja al volver a empezar, y el paquete único (D33)

## 1. El fallo

Lo vio Josem en la consola (2026-12-20). Josem rompe un muro de bizcocho y luego muere sin corazones. Al volver a empezar, el muro **está**: hay que romperlo otra vez o no se pasa. Eso es correcto, pero **no se dibuja**.

**Por qué** (leído en el código; atribución: arquitecto, hueco de D31). `Partida._volver_a_empezar()` llama a `_empezar_en()`, que vacía `_rotos` y `_h_ausente`, y avisa con el evento `&"reinicio"`. Desde D31 el suelo se guarda dibujado en `Trozos`. El nivel solo marca como sucio lo que sale en `rotos_ahora` y en las puertas (`_actualizar_suelo()`), y `ensuciar_todo()` solo se llama en `_empezar_de_nuevo()`, que es el reinicio desde la pausa o al acabar. El reinicio por morir no llega al dibujo.

## Contrato

- Cuando `partida.eventos` trae `&"reinicio"`, el nivel hace `trozos.ensuciar_todo()`. Se hace en `_physics_process`, justo después de `partida.paso(...)`, que es donde se leen los eventos de ese paso. En `_process` no, porque un fotograma saltado lo perdería.
- Repasa si `Partida` cambia celdas de alguna otra forma sin que se ensucie su trozo (por ejemplo, el hojaldre que cae y vuelve, si se dibuja en `Trozos`). Si encuentras otra, arréglala igual y dilo en el informe.
- No cambia la simulación: las 4 grabaciones tienen que salir iguales.

## Pruebas contra retrocesos (`docs/errores.md`: no se borran)

1. Con un mapa pequeño de prueba que tenga un bizcocho rompible y caramelo: se rompe el bizcocho, se procesan los trozos (que queden limpios), se mata al héroe sin corazones (con `reinicio` en los eventos) y se da un paso del nivel. El trozo de esa celda tiene que estar sucio o haberse vuelto a dibujar (`dibujos` sube), y `partida.celda()` de esa casilla vuelve a ser bizcocho. Tiene que fallar antes del arreglo.
2. Si el repaso encuentra otra celda sin ensuciar, otra prueba igual para ella.
3. Pon el nombre de cada prueba en la entrada de `docs/errores.md` (la del 2026-12-20, la primera): sustituye «la de H7» por el nombre.

## 2. El paquete único (D33)

- A partir de ahora se trabaja en la rama `trabajo`, en `D:/data/rebe.bross`. La rama `main` no se toca.
- El paquete es `export/consola/` (`ports/rebebros/rebebros.pck` y `ports/Rebe Bross.sh`). Se hace desde `trabajo` con las comprobaciones de siempre: desde carpeta vacía, `--auto` y `--medir`, 0 líneas `falta` o `ASPECTO`. Lleva el aspecto nuevo (D33).
- El lanzador de medir no va en `export/consola/` (va a la tarjeta solo cuando se mide).
- Cuando `export/consola/` esté comprobado, borra `export/reyes/` y `export/actualizacion/` (no están en git; se rehacen desde sus commits si alguna vez hace falta).

## Para el programador

Responde a: ff893e7

Arregla en `trabajo` el dibujo del suelo al volver a empezar por morir, con TDD y las pruebas contra retrocesos de arriba. Después haz el paquete único `export/consola/` (D33) y borra los dos antiguos. Para con informe en `docs/fase4/H7-informe.md`.
