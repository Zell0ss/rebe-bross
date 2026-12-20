# Fase 4, H5: revisión (aspecto nuevo, D29)

Revisado contra el código, en copia limpia de `d1396f9` (`git archive`, `--import`).

## Comprobado

- **Pruebas:** 420/420 (39 scripts). `test_aspecto.gd` cubre lo del encargo: carga de `nuevo/`, incompleto no se ofrece, `partida.cfg` del 25, persistencia, navegación de la portada.
- **Grabaciones:** N1, N2, cebolla y N3, regrabadas en la copia: iguales a las del repo. Normativas y grabaciones sin tocar en el diff.
- **Paquete propio** exportado desde la copia (7 898 064 B), arrancado con `--auto` desde carpeta vacía: avance=162, 0 líneas `falta` o `ASPECTO`. Dentro van los 40 PNG de `personajes/nuevo/` y nada de `retoque/`.
- **Contrato:** `Sprites.carpeta_de()` solo cambia la carpeta de `rebe` y `josem`, y `animaciones.cfg` no cambia. `faltan_del_aspecto_nuevo()` es «completo o nada» y comprueba que todos midan 38×36. `aspecto` está en `[preferencias]`: si falta o vale algo raro, queda en «clasico»; si la partida está rota, se conservan las dos preferencias. Si está guardado «nuevo» pero faltan dibujos, se juega con el clásico y el fichero no se toca.
- **Mandos:** `arriba` y `abajo` son la cruceta (botones 11 y 12, como `izquierda`/`derecha` con 13 y 14) más las flechas.
- `export/reyes/` sin tocar.

## Notas (sin cambio pedido)

- Al pasar de nivel, `poner_nivel()` crea el nivel con el clásico y luego llama a `poner_aspecto()`, así que los dibujos se cargan dos veces. Es solo tiempo de carga entre niveles y no se nota en el PC. Si en la consola el cambio de nivel se hiciera lento, se mira entonces. (Programador, menor.)

## Veredicto

**H5 aprobado en código.** Falta la medida en la consola con el aspecto nuevo (Josem): copiar `export/actualizacion/`, elegir «Nuevo» en la portada y lanzar «medir». Debe dar 60 como el clásico.

## Para el programador

Responde a: d1396f9

Aprobado. No hay nada que cambiar. Espera a la medida de Josem en la consola: si no da 60, te llegará un anexo aquí.

## Anexo 1: la medida en la consola (2026-12-20)

No ha hecho falta el lanzador de medir. El `log.txt` de la tarjeta es de una partida de verdad de Josem con la actualización y el aspecto nuevo (`aspecto="nuevo"` en `partida.cfg`, niveles 1 y 2 acabados, hasta la pelea del N3). Hay 66 informes de fps: 56 dan 60,0, y el peor, 59,3. El peor fotograma está entre 18 y 25 ms, igual que con el clásico. **H5 cerrado:** el aspecto nuevo va a 60.
