# Errores

Formato: **qué pasó → regla que lo evita.** Cada error se paga una vez.

- **2026-12-20. En la pelea de la cebolla del nivel 3, la cámara se quedaba arriba y el suelo de la sala salía de la pantalla.** La sala suelta (`cebolla.txt`) mide justo una pantalla de alto y la prueba solo miraba la x, así que en el PC no se vio → **toda prueba de cámara se hace también con un mapa más alto que la pantalla, y comprueba la x y la y.**
- **2026-12-16. El filtro del paquete (`sprites/*hoja*`, para las hojas de prueba) también dejaba fuera la carpeta `hojaldre`;** en el PC se veía bien y nadie lo notó hasta abrir el paquete desde una carpeta vacía → **al comprobar el paquete, ninguna línea `falta` en la salida.** Y los filtros, con el nombre exacto (`hoja_*.png`), nunca con un trozo de palabra.
