Responde a: c395fbb

# Fase 4, H4: encargo

Josem ha jugado el juego entero en el PC y da H3 por bueno. El 2026-12-16 dijo: «sí, empieza H4 con la cebolla». Haz las tareas 12, 13 y 14 de `docs/fase4/PLAN.md` con lo que sigue. Esto manda sobre el plan donde no coincidan.

## Tarea 12: montar el arte

Como la tarea 5 de la fase 3: por nombre de fichero y `mundo/animaciones.cfg` (D22), **un commit por lote** y la grabación de cada nivel sin cambios (el arte no toca `nucleo/`). Cada ficha dice sus ficheros en su `## Revisión`. Todas están `aprobada`, salvo los sobrinos.

| Lote | Fichas | Notas |
|---|---|---|
| 1. La cebolla | `cebolla` (las tres capas, la rendida, `onda`, `rama`, `aro`, `capa`) y `mantel` (la cebolla dormida) | Lienzo 64×72 con los pies en la fila 70. **No se voltea nunca:** mira a la izquierda. La rendida solo tiene `hablar`: úsalo también en reposo. Para `capa` hay tres ficheros (`capa`, `capa2`, `capa3`): uno por capa arrancada |
| 2. El nivel 2 | `donut`, `hojaldre`, `paraguas` y `cosa-n2` | En el nivel 2, `nombres_cosas` deja de estar vacío |
| 3. La sala y la mazmorra | `puerta`, `mazmorra`, `consola` y `heroes-sentados` | En la sala, el fondo de la mazmorra sin cojines ni merienda (`docs/diseno/niveles/N3.md`) |
| 4. La intro | `heroes-andar` | Se acaba el plan barato: `andar` en lugar de `correr` a la mitad. Los tiempos los ajusta el claudesigner en `mundo/intro.cfg` |

**Los sobrinos** siguen con cajas hasta que la fábrica los entregue. Esa ficha está `lista`, no `aprobada`: no los montes.

**Pruebas pedidas:** que cada animación que use la escena tenga sus ficheros (como en la fase 3); que la cebolla no se voltee; que cambie de dibujo al cambiar de estado y de capa; las cuatro grabaciones, iguales.

## Tarea 13: música y sonidos

- Tres candidatas CC0 para el nivel 2 y tres para el nivel 3 (o la sala), con su licencia comprobada y apuntada en `musica/LICENCIAS.md`. **Elige Josem.** Puede querer repetir A o B.
- Los sonidos nuevos de H1 y H2, definitivos, con `sonidos.py --comprobar`. Josem los escucha.

## Tarea 14: el paquete

- El mismo `rebebros.pck` y `Rebe Bross.sh` (D23), en `export/reyes/`. No toques `export/nivel1/`: es el del 25.
- Comprobación desde una carpeta vacía, como siempre.
- La prueba en la consola, con Josem: que se ve a unos 60 fps y que el guardado sigue al apagarla. Lo que haya que mirar, apúntalo en `pruebas/smoke/README.md`.

## Para el programador

Responde a: c395fbb

1. Empieza por el **lote 1, la cebolla**. Para tras él: Josem lo quiere ver en el PC antes de seguir.
2. Antes, la prueba de `test_nivel3.gd` (línea 48): el final ya tiene dos líneas (`df94aae`).
3. Si llega la consola, su prueba pasa delante, en `fase3-graficos`.
