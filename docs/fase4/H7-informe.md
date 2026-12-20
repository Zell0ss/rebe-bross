Responde a: 0db9f9d

# Fase 4, H7: el muro roto se dibuja al volver a empezar, y el paquete único

## Hecho
- **Arreglo (93d5915, rama `trabajo`):** si el paso trae `reinicio`, `nivel.gd` llama a `trozos.ensuciar_todo()` en `_physics_process`, justo después de `partida.paso()`.
- **Prueba:** `test_el_muro_roto_se_vuelve_a_dibujar_al_volver_a_empezar` (`test_suelo_en_trozos.gd`), con mapa propio de bizcocho y caramelo. Fallaba antes (el trozo se quedaba en 2 dibujos) y pasa después. Nombrada en `docs/errores.md`. Suite **424/424**; `nucleo/` sin tocar, así que la simulación y las grabaciones no cambian.
- **Repaso de otros cambios de celdas:** no hay más.
  - Hojaldre (cae y vuelve): lo dibuja el nivel en su capa, no `Trozos`, y los bordes del suelo no dependen de él.
  - Puertas de la sala: las sigue `_actualizar_suelo()`.
  - `partida.reiniciar()` (pausa, portada, final): sus tres llamadas pasan por `_empezar_de_nuevo()`.
- **Paquete:** `export/consola/` hecho desde `trabajo` (pck 7 897 456 B, SHA-256 `A090C91D…BFAC72`, y `Rebe Bross.sh`). Desde carpeta vacía, `--auto` (avance=162) y `--medir` (`fps=60.0`), 0 líneas `falta` o `ASPECTO`.
- **Paquetes antiguos:** `export/reyes/` y `export/actualizacion/` están en la Papelera de D:, no borrados del todo.

## Gasto
Ninguno.

## Desviaciones
- Los dos paquetes antiguos van a la Papelera en lugar de borrarse, para que se puedan recuperar.
- La primera pasada de `--medir` sobre el paquete nuevo dio `fps=11.7` (5350 fotogramas). Al repetirla, `fps=60.0` en 89 s, igual que el paquete de `export/reyes/` medido a continuación. No sé la causa; no la he reproducido.
- `export/consola/` no lleva `PortMaster-libs`: la tarjeta ya los tiene, y hay copia en `export/nivel1/` y en `E:\Dropbox\rebe.bross-consola\`.

## Decisiones que necesito
Ninguna. Pendiente de Josem: copiar `export/consola/` a la tarjeta y probar en la consola; con su «vale», `trabajo` pasa a `main`.
