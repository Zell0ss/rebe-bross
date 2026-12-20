# Fase 4, H7: revisión (muro al volver a empezar; paquete único)

Revisado contra el código, en copia limpia de `4aa4af0` (rama `trabajo`).

## Comprobado

- **Diff:** dos líneas en `_physics_process`: con `reinicio` en los eventos del paso, se llama a `trozos.ensuciar_todo()`. `nucleo/` no cambia. Es lo que pedía el contrato.
- **Prueba contra retrocesos:** `test_el_muro_roto_se_vuelve_a_dibujar_al_volver_a_empezar`, con mapa propio. Pasa por el camino real (`_physics_process`, croissant y `reinicio`), comprueba que el bizcocho ha vuelto a las reglas y que el trozo se vuelve a dibujar. Está nombrada en `errores.md`.
- **Repaso del programador** (hojaldre, puertas, `reiniciar()`): es coherente con el código que he leído.
- **Pruebas:** 424/424. Grabaciones de N1, N2, cebolla y N3: iguales.
- **`export/consola/`:** desde carpeta vacía, `--auto` llega a avance=162, 0 líneas `falta` o `ASPECTO`. Lleva los 40 dibujos del aspecto nuevo y la cámara de la sala da (1280, 32). Copiado a la tarjeta: el sha256 coincide (`a090c91d…`).

## Notas

- El `fps=11.7` de la primera pasada de `--medir` se midió en el PC y en modo headless, quizá con otras sesiones de Godot a la vez. No dice nada de la consola, y la segunda pasada dio 60. La cifra que vale es la de la consola. (Ni del programador ni del arquitecto: es el entorno.)
- Mi `.pck` hecho desde la copia limpia mide 864 B más que el del programador. En H5 pasó exactamente lo mismo, así que es la diferencia entre una copia limpia y la carpeta de trabajo, no un cambio de código.

## Veredicto

**H7 aprobado.** Falta lo de Josem: probarlo en la consola (romper el muro, morir sin corazones y ver que el muro se dibuja) y, si va bien, decir «vale» para unir `trabajo` a `main`.

## Para el programador

Responde a: 4aa4af0

Aprobado. Nada que cambiar.
