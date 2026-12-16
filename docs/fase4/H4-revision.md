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
