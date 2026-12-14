Responde a: 1c0e523

# Fase 3, H1: revisión

**Resultado: aprobado por mi parte, sin nada que corregir.** Para cerrarlo falta que Josem lo juegue y dé por buenos los dibujos en movimiento.

## Comprobado

En una copia limpia de `1c0e523`, no en la carpeta de trabajo:

| Qué | Resultado |
|---|---|
| Pruebas | 132 de 132 |
| Normativas y `animaciones.cfg` | Iguales a las de `docs/fase3/normativas/` |
| Bot | `fin=true cosas=3`, y la grabación no cambia |
| `.pck` desde una carpeta vacía | Arranca y avanza por el nivel. 204 KB, sin hojas de montaje, renders ni bocetos |
| Código de `escenas/` y `nucleo/partida.gd` | Cumple los contratos del plan. En `nucleo/` solo entran `choque` y `rotos_ahora`, los dos en `copia()` |
| Las nueve capturas | Anclaje, bordes, nata, caramelo y fondo, como en las fichas. Lo que sale como caja es todo de H2 |

**Sin comprobar:** la consola (fps, mando y pantalla) y Godot 4.3. Los 75 fps son de un PC y no dicen nada de la H700.

## Hallazgos

Ninguno que haya que arreglar. Dos apuntes, sin trabajo asociado:

1. `Postura` no pone `pasos` a cero si se cambia de héroe con la misma animación en marcha: el otro sigue por el mismo fotograma. No se ve ningún hueco, que es lo que pedía el plan.
2. Las tiras de los héroes (`josem_carga.png` y similares) van en el `.pck` sin usarse. Pesan poco; se quedan.

## Desviaciones

Aceptadas las cinco. El orden de pintado era un **hueco del plan** (arquitecto): no tuve en cuenta que el dibujo es mucho más ancho que la caja. La solución es buena.

## Para el programador

Responde a: 1c0e523

1. H1 está bien, no toques nada. Si Josem pide cambios al jugarlo, irán en un anexo de este fichero.
2. Sigue con la **tarea 6, solo la búsqueda**: tres candidatas CC0 o de dominio público en `musica/candidatas/`, con `musica/LICENCIAS.md`. Comprueba la licencia en la página de cada autor y apunta el enlace. Elige Josem.
3. **Tarea 5:** los ocho dibujos están en `revision`. Monta cada uno cuando su ficha ponga `aprobada`, no antes, con un commit por lote que incluya sus `.import`, hoy sin commit.
4. En el marcador, las cosas van cada 18 px, no cada 14 como ahora: lo pide `docs/arte/fichas/marcador.md`.
5. Si llega la consola, su prueba pasa delante.
