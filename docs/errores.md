# Errores

Formato: **qué pasó → regla que lo evita → la prueba que lo vigila.** Cada error se paga una vez.

**Todo arreglo deja una prueba en la suite que falla si el error vuelve** (D33). La prueba se nombra en su entrada y no se borra. La revisión no aprueba un arreglo sin ella.

- **2026-12-20. Al morir sin corazones, el muro de bizcocho roto volvía a estar (había que romperlo otra vez) pero no se dibujaba.** Desde D31 el suelo se guarda dibujado por trozos: `Partida` reconstruye los bizcochos al volver a empezar (evento `reinicio`), pero el nivel solo repintaba al reiniciar desde la pausa → **cualquier cambio de celdas de `Partida` tiene que llegar al dibujo; una prueba compara lo que se dibuja con el estado de la partida después de morir.** Prueba: la de H7 (`docs/fase4/H7-encargo.md`).
- **2026-12-20. En la pelea de la cebolla del nivel 3, la cámara se quedaba arriba y el suelo de la sala salía de la pantalla.** La sala suelta (`cebolla.txt`) mide justo una pantalla de alto y la prueba solo miraba la x, así que en el PC no se vio → **toda prueba de cámara se hace también con un mapa más alto que la pantalla, y comprueba la x y la y.** Prueba: `test_nivel3.gd`, `test_con_la_puerta_cerrada_el_suelo_de_la_sala_se_ve_abajo`, `test_la_camara_de_la_sala_baja_con_ella_sin_salirse_del_mapa` y `test_en_la_mazmorra_el_suelo_se_ve`.
- **2026-12-16. El filtro del paquete (`sprites/*hoja*`, para las hojas de prueba) también dejaba fuera la carpeta `hojaldre`;** en el PC se veía bien y nadie lo notó hasta abrir el paquete desde una carpeta vacía → **al comprobar el paquete, ninguna línea `falta` en la salida.** Y los filtros, con el nombre exacto (`hoja_*.png`), nunca con un trozo de palabra. Prueba: `test_paquete.gd`, `test_ningun_dibujo_de_animaciones_cfg_queda_fuera`.
