# Rebe Bros

Plataformas 2D **original** protagonizado por Rebeca y Josem, para la consola «Penny Arcade». es su regalo de navidad, no para comercializar, por eso saldran hasta mis sobrinos.
(Anbernic RG35XX 2024, H700, 640×480, muOS + PortMaster).

## Reglas esenciales

- **Original de verdad.** Nada de assets, sprites, sonidos, niveles, nombres ni enemigos de Mario
  ni de ningún otro juego.
- **Flujo y roles:** `docs/flujo.md`. Cuatro roles, cada uno con su skill en `.claude/skills/`: `/claudesigner`,
  `/claudquitecto`, `/claudcoder` y `/claudartist`. Josem aprueba, juega en la consola y hace los merges.
- **El juego manda sobre el arte.** Primero se juega con cajas; solo se dibuja lo que sobrevive.
- **Sin prueba no está terminado.** Código: test que falla antes y pasa después (GUT o gdUnit4, headless).
  Arte: hoja de la escena estudio con tres versiones. Rendimiento: cifra antes/después en la consola.
- **La obra son datos.** Física y parámetros en `.tres`, niveles en ASCII (`niveles/*.txt`),
  paleta en `mundo/paleta.*`. Nada de números mágicos en scripts.
- **Determinismo:** `RandomNumberGenerator` con semilla por sistema; nunca `randf()` global en gameplay.
- **Arte de fuera** (Grok, packs CC0) entra solo normalizado: escala, paleta y licencia. Ver `docs/rutinas/sprites-con-grok.md`.

## Técnica

- Godot 4.x, renderer **Compatibility**, resolución lógica 320×240 escalada ×2 (entero, sin filtrado).
- Exporta `.pck` arm64; en la consola lo arranca PortMaster con su runtime Godot y Westonpack (D8).
  La versión del editor debe coincidir con un runtime que exista en PortMaster (ver D2).
- Controles de la RG35XX: cruceta, A/B/X/Y, L1/R1/L2/R2, Start, Select. Nada de ratón ni táctil.

## Memoria del proyecto (cada archivo, un trabajo)

| Archivo | Para qué |
|---|---|
| `docs/flujo.md` | Quién hace qué, en qué orden y cómo se pasa el trabajo |
| `docs/vision.md` | Pilares, alcance, qué entra y qué no |
| `docs/estilo.md` | Reglas de estilo como datos (se escribe al elegir propuesta) |
| `docs/decisiones.md` | D<n> con su porqué, y `## Rechazado` |
| `docs/status.md` | Dónde estamos y siguiente paso |
| `docs/errores.md` | Error → regla que lo evita |
| `docs/rutinas/` | Procedimientos repetibles |

## Comandos

En Git Bash, desde la raíz. Para jugar en el PC, doble clic en `jugar.bat` (el nivel 1); `jugar.bat gimnasio` abre la sala de pruebas.

```bash
GODOT="/c/Program Files/godot/Godot_v4.7.2-stable_win64_console.exe"

# Importar: tras clonar, o al añadir scripts, sonidos o imágenes
"$GODOT" --headless --path . --import

# Pruebas. Sale con 0 si pasan, pero mira también el total: GUT se salta un fichero que no compile
"$GODOT" --headless --path . -s addons/gut/gut_cmdln.gd -gexit

# Cuánto sube, cruza y embiste cada uno con los números de mundo/parametros.tres
"$GODOT" --headless --path . -s herramientas/medir.gd

# Bot: graba una partida entera del nivel 1 siguiendo su guion (~1 min). Debe decir fin=true cosas=3.
# Hay que repetirlo si cambian el mapa, las reglas o los números: una prueba rejuega la grabación.
"$GODOT" --headless --path . -s herramientas/recorrer.gd -- niveles/N1.txt pruebas/recorridos/N1.guion pruebas/recorridos/N1.txt

# Sonidos: generarlos (después, importar) y comprobarlos
python herramientas/sonidos.py
python herramientas/sonidos.py --comprobar

# Exportar a export/nivel1/
mkdir -p export/nivel1/ports/rebebros
"$GODOT" --headless --path . --export-pack "Consola arm64" export/nivel1/ports/rebebros/rebebros.pck
cp "port/Rebe Bross.sh" export/nivel1/ports/

# Comprobar el .pck desde una carpeta vacía: con el editor no se nota si falta un fichero
PCK="$(pwd -W)/export/nivel1/ports/rebebros/rebebros.pck"
(cd "$(mktemp -d)" && "$GODOT" --headless --main-pack "$PCK" -- --auto)
```

La copia a la SD, con los runtimes de PortMaster, está en `pruebas/smoke/README.md`: es la misma, con `rebebros` y `Rebe Bross.sh`.
