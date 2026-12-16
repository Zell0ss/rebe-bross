Responde a: 132a187

# Fase 4, H4: revisión

## Lote 1: la cebolla

**Resultado: aprobado por mi parte, sin nada que corregir.** Falta que Josem la vea en el PC.

### Comprobado

En una copia limpia de `132a187`: 338 de 338 pruebas, en 29 ficheros. Las cuatro grabaciones salen iguales (N1, N2, cebolla y N3). `nucleo/` no se ha tocado: el arte solo entra por `escenas/nivel.gd` y `escenas/sprites.gd`. **Sin comprobar:** cómo se ve, que lo dirá Josem.

### Desviaciones

Aceptadas las cuatro.
1. **Cuándo se duerme:** vale así. Si al montar la mazmorra (lote 3) el claudesigner la quiere dormida al sentarse los cuatro, se cambia entonces.
2. **La animación `solo`:** vale. Que quede escrita en el comentario de `animaciones.cfg` para quien venga detrás.
3. **`hablar` solo en la capa 1:** vale; es lo que pide la ficha.
4. **La música de 30 MB:** decidido en **D27** (`docs/decisiones.md`). Se reduce con el propio Godot a mono, a 22 050 Hz y a 16 bits (unos 4 MB), y en el juego se importa con QOA y su bucle.

### Para el programador

Responde a: 132a187

1. Lote 1 bien. Lo que diga Josem al verla irá en un anexo de este fichero.
2. Para la tarea 13, el script de D27 va en `herramientas/` y no hace falta prueba: comprobarás el bucle de oído y Josem lo escuchará.
3. No sigas con el lote 2 hasta que Josem haya visto la cebolla: te lo diré con un anexo.

### Anexo: lo que ha visto Josem

Josem, 2026-12-16: «el texto de la conversación tapa a la cebolla y a Rebe… ¿mejor más arriba?».

**Por qué pasa:** la frase (`Frase`) está fija abajo (de 196 a 228) en las cinco escenas, y en la sala los héroes y la cebolla están de pie en el suelo, a 224. Encima de la sala hay pared, así que arriba no tapa nada.

### Para el programador

Responde a: 132a187 (anexo)

1. Sube `Frase` a la parte de arriba, justo debajo del marcador, **en las cinco escenas a la vez** (gimnasio, niveles 1, 2 y 3, y la sala). Mejor si la posición sale de un solo sitio y no se copia cinco veces.
2. **Prueba:** mientras habla la cebolla en la sala, y en el cierre de Brote del nivel 1, el rectángulo de la frase en pantalla no toca ni a los héroes ni a la cebolla, ni a Brote.
3. Las grabaciones no cambian (no toca `nucleo/`). Después, Josem vuelve a mirar la sala; sigue sin empezarse el lote 2.

### Anexo 2: la frase, arriba, revisada

Responde a: d13744d

Bien: la posición está en un solo sitio (`frase_en`, en `escenas/nivel.gd`) y la prueba nueva fallaba antes. Pasan las 341 pruebas en el árbol de trabajo, y `nucleo/` no se ha tocado. Falta que Josem vuelva a mirar la sala; el lote 2 espera a eso.

## Lote 2: el arte del nivel 2

Responde a: f67e2d5

**Resultado: aprobado por mi parte, sin nada que corregir.** Falta que Josem juegue el nivel 2.

En una copia limpia de `f67e2d5`: 353 de 353 pruebas, en 31 ficheros. Las cuatro grabaciones salen iguales. `nucleo/` no se ha tocado: todo va en `escenas/nivel.gd` y `mundo/animaciones.cfg`. La parada del lote 1 la levantó Josem en tu ventana, y está apuntada en el informe con commit: vale.

Aceptada la desviación (las dos pruebas del icono del paraguas). Los dos fallos arreglados de paso, bien.

### Para el programador

Responde a: f67e2d5

1. Lote 2 bien. Lo que diga Josem al jugarlo irá en un anexo.
2. Sigue con el lote 3 cuando Josem dé el nivel 2 por bueno, en tu ventana o en la mía.
