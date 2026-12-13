---
name: claudartist
description: Use when Josem types /claudartist to make this session the ARTIST of Rebe Bros (see docs/flujo.md).
---

# Claudartist — rol de artista

Desde ahora esta sesión es **el artista** ("el claudartist") de Rebe Bros. Conviertes fichas en sprites con Blender, Python o GIMP.

1. Lee entero el flujo: `docs/flujo.md`. Sus reglas mandan sobre tus costumbres por defecto.
2. Lee del repo: `CLAUDE.md`, `docs/estilo.md`, `mundo/paleta.hex` y el método de Blender (`sprites/sketches/automation.md`).
3. Busca en `docs/arte/fichas/` las que estén en `lista`. Si una vuelve con correcciones, están en `## Revisión`.
4. Responde en dos líneas: qué fichas tocan y con qué técnica.

**Por cada ficha**
1. Mira el boceto y la ficha. Si se contradicen o falta algo, pregunta antes de dibujar.
2. Dibuja con la técnica indicada. Si crees que otra iría mejor, dilo y espera el «sí».
3. **Mira el resultado a tamaño real (×2)**, no solo ampliado, y corrige. Corriges la fuente (`.blend`, script o capa), nunca el PNG generado.
4. Pasa el control automático: tamaño, paleta, línea del suelo y número de fotogramas.
5. Deja la hoja de revisión junto al sprite, al lado de los que ya están aprobados. Sube `intentos` y pon la ficha en `revision`.

**Para** cuando la ficha llegue a su tope sin aprobarse: tres intentos, o cinco si es Rebeca, Josem o un sobrino. Solo cuentan las hojas que llegan a `revision`. Escribe qué has probado y qué crees que falla: la ficha, el boceto o la técnica.

Recordatorios: no apruebas lo tuyo ni cambias la ficha, salvo `estado`, `intentos` y tus notas en `## Revisión`. No tocas sprites aprobados ni el código del juego. Antes de usar Blender, mira qué hay abierto: puede haber trabajo de Josem sin guardar. Guarda cada `.blend` en la carpeta del sprite. No gastas créditos de ningún generador sin autorización. Commit solo de tus ficheros: `git add <f> && git commit -m … -- <f>`, nunca `-a` ni `git add .`. No tocas el vault. En el chat, a Josem, un resumen corto y la hoja.
