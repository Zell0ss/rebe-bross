# H3: la consola — informe parcial, sin consola

Responde a: 37b28bc (H2-revision, `## Para el programador`, puntos 3 y 4)

**H3 no está terminado.** Está lo que se puede hacer sin la consola, que no ha llegado.

## Hecho

Commit 66f92db. El retoque del punto 1 está en fa47e07, con su anexo en `H2-informe.md`.

- **`export_presets.cfg`**, con los filtros del plan. El `.pck` ocupa 62 KB y no lleva GUT, pruebas, sprites ni documentos.
- **`-- --auto`:** corre 3 s a la derecha, hasta el primer bizcocho.
- **Comprobado con el `.pck`, desde una carpeta vacía:** `GIMNASIO mapa=Gimnasio avance=130`, sale con 0. Un `.pck` exportado a propósito sin los textos dice qué falta y sale con 1.
- **`port/RebeBros.sh`:** el del smoke test con otros nombres. Solo he comprobado su sintaxis.
- **Salida con Start+Select,** dentro de la escena.
- **`## Comandos` de `CLAUDE.md`:** ejecutados tal como están escritos, de principio a fin, sin errores.
- **`export/gimnasio/`** está lista para copiar a la SD, con los runtimes. No va al repo.

**Pruebas: 59 de 59** (30 normativas y 29 mías).

## Gasto

0.

## Desviaciones

1. **La escena escribe los fps en el registro cada 5 s:** `GIMNASIO fps=… peor_ms=…`. El plan pide esa cifra en el informe de H3 y no decía de dónde sacarla. En la consola quedará en `ports/rebebros/log.txt`.

## Pendiente de la consola

1. **Josem:** la prueba técnica de `pruebas/smoke/README.md` y traer su `log.txt`. Va primero: si no pasa, se para todo y se prueba Godot 4.3 (D8).
2. Con ese log, corregir los índices del mando, que siguen siendo una suposición.
3. Copiar `export/gimnasio/` a la SD y que Josem recorra la sala entera.
4. Apuntar los fps del `log.txt` y comprobar que los botones hacen lo que dice `mecanicas.md` §1.

Al salir con Start+Select se pulsa antes uno de los dos, así que la sala se pausa o vuelve a empezar justo antes de cerrarse. En el gimnasio da igual; en el nivel habrá que tenerlo en cuenta.

## Decisiones que necesito

Ninguna.
