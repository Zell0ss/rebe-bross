# Fallo: en la pelea de la cebolla no se ve el suelo

**Lo vio Josem en la consola (20-12).** Al entrar en la sala de la cebolla del nivel 3, cuando se cierra la puerta, el suelo baja y se sale de la pantalla.

## Por qué (lectura del claudesigner)

- `escenas/nivel.gd`, `camara()`: con la sala cerrada, la cámara va a `partida.mapa.sala().position`.
- `nucleo/mapa.gd`, `sala()`: el rectángulo empieza siempre en `y = 0` y ocupa todo el alto del mapa.
- `niveles/N3.txt` tiene 24 filas. El suelo de la sala está en la fila 16 (y = 256), pero la cámara se pone en y = 0 y solo enseña las filas 0 a 14. La cámara sube y el suelo queda por debajo.
- `niveles/cebolla.txt` (la sala suelta) tiene 15 filas, justo una pantalla, y por eso ahí no se nota.

## Lo que pide el diseño

Durante la pelea se ve la sala entera y quieta, **con el suelo abajo**: del techo de la sala (fila 8) al suelo (fila 16) son 9 filas, caben de sobra en las 15 de la pantalla. El mapa no cambia; es cosa de la cámara.

## Para quién

Claudquitecto: decidir el arreglo y encargarlo. Hace falta una prueba que falle antes, con un mapa más alto que la pantalla como N3.
