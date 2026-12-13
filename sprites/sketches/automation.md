# De boceto a sprite con Blender

Método probado el 2026-12-13 con el croissant (`../enemigos/croissant/`). El boceto manda en el
**diseño**; Blender aporta **volumen y animación coherentes**; un script lo convierte en pixel art.

    boceto (PNG) → modelo 3D simple → render 192×192 → normalizar.py → sprite 24×24 + hoja

## Cuándo usarlo

| Sprite | Vía | Motivo |
|---|---|---|
| Enemigos, proyectiles | Blender | Formas simples, varios fotogramas |
| Objetos que giran, plataformas | Blender | El giro sale gratis y sin deformarse |
| Rebeca, Josem y otras personas | Píxeles por código (`../personajes/rebe/dibujar.py`) | La cara ocupa unos 8 px y en un render reducido se emborrona |
| Destellos, partículas, texto | A mano o por código | El 3D no aporta nada |

Probados: el croissant (Blender) y Rebe corriendo (código). El resto de la tabla es la previsión. Ver D9.

## Los bocetos

| Archivo | Contenido |
|---|---|
| `1797071910301.png` | Personajes: Jose y Rebe |
| `1797073220085.png` | Enemigos |
| `1797085913336.png` | Ítems y objetos |
| `1797086293236.png` | Bloques e interactivos |
| `1797086447307.png` | Efectos |

Son copia de los del vault (`30-projects/rebe.bross/sprites/`). No se editan.

**Antes de modelar, pasar el filtro de originalidad (`CLAUDE.md` → «Original de verdad»).** Hay que rediseñar:
bloques con interrogación, tuberías, la palmera con caparazón que gira y la comida que hace crecer.
Revisar también la estrella de invencibilidad, la moneda dorada y el «1UP».

## Paso a paso

### 1. Leer el boceto
Apuntar silueta, 3-4 rasgos que lo identifican y poses. A 24 px solo sobrevive eso.

### 2. Escena de Blender
Una escena por sprite, en su propio `.blend`.

- **Escala: 1 píxel de sprite = 0,1 unidades.** Un sprite de 24 px son 2,4 unidades.
- **Cámara** ortográfica de frente (mira hacia +Y), `ortho_scale = 2.4`, centrada en z = 1,1. Deja 1 px bajo el suelo (z = 0) para el contorno.
- **Render** 192×192 (8× el sprite), fondo transparente, EEVEE, transformación de vista **Standard** (otra cambia los colores de la paleta).
- **Luz**: un sol desde arriba a la izquierda, igual en todos los sprites.

### 3. Modelo
- Formas básicas (esferas, cilindros, cajas). El detalle fino desaparece al reducir.
- **Material de tonos planos**: Diffuse → Shader to RGB → ColorRamp constante de 3 colores → Emission. Los colores salen de la paleta.
- **Juntas entre piezas**: un disco oscuro algo mayor detrás de cada pieza, y las piezas en capas de profundidad. En cámara ortográfica, la profundidad no se nota.
- **Cara sobre la rejilla**: cajas con posición y tamaño múltiplos exactos de 0,1. Es lo que la hace legible. Dejar 1 px libre entre ceja y ojo, y entre la cara y las juntas.
- El sprite **mira a la derecha**; la izquierda se hace volteando en el juego.

### 4. Animación
Un fotograma de Blender por fotograma de sprite. Andar son 4: contacto, paso, contacto, paso.
En los de paso, el cuerpo sube 0,1 (1 px exacto) y un pie se levanta. A 10 fotogramas por segundo.

### 5. Render
Desde la carpeta del sprite; escribe en `renders/render_<n>.png`:

    & "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" -b croissant.blend -a

### 6. Normalización

    python normalizar.py      # necesita pillow y numpy

1. Reduce 8× promediando cada bloque de 8×8.
2. Descarta los píxeles con opacidad menor del 50 %.
3. Lleva cada píxel al color más cercano de la paleta, sin tramado.
4. Añade contorno oscuro de 1 px donde falte.
5. Escribe los fotogramas, la tira, el GIF y `hoja_comparativa.png`.

### 7. Revisión
Mirar la hoja **a tamaño real (×2)**, no ampliada: ¿se reconoce la silueta?, ¿se lee la cara?,
¿se distinguen las patas? Si falla, se corrige el modelo, no el PNG. Josem aprueba.

## Para el siguiente sprite

1. Crear `sprites/<tipo>/<nombre>/` y copiar ahí `croissant.blend` y `normalizar.py`.
2. En el `.blend`, conservar cámara, luz y materiales; cambiar piezas, cara y animación.
3. En `normalizar.py`, cambiar a mano: `PAL` (colores de `mundo/paleta.hex`; el primero es el contorno), `BOCETO`, los recortes de `G=[...]`, el número de fotogramas y los nombres de salida.

El recorte del boceto separa el fondo por color **anaranjado** (`rojo - azul > 45`). Con otros
colores (donut, cupcake) hay que cambiar esa condición. Solo afecta a la comparación, no al sprite.

Con Claude Code y el MCP de Blender basta con pedir: «haz el cupcake lanzador siguiendo
`sprites/sketches/automation.md`».

## Errores ya cometidos

| Síntoma | Causa | Regla |
|---|---|---|
| Todos los fotogramas salen iguales | La escena no era la activa en Blender | Activarla antes de renderizar |
| Parece un racimo de bolas | Piezas del mismo tamaño | Una pieza central dominante y las demás por detrás |
| La cara se pierde | Cejas pegadas a ojos y juntas | 1 px de aire alrededor de cada rasgo |
| El `.blend` abre vacío | Exportado con `libraries.write` | Abrirlo y guardarlo como archivo normal |

## Flujo de trabajo (propuesta, sin decidir)

Se está estudiando en otra sesión, junto con los flujos de otra gente que hace videojuegos.

**Lo observado con el croissant**
- Hicieron falta tres versiones del modelo. Los fallos se vieron en la imagen; un plan no los habría previsto.
- Lo medible (tamaño, colores, fotogramas) lo comprueba un script. Si *queda bien*, solo lo dice el ojo.
- El MCP trabaja sobre el Blender abierto: dos sesiones a la vez se pisarían.

**Por qué no encaja el buzón arquitecto–programador:** no hay un test que decida y las vueltas son
cortas y visuales. Para el código del juego, ese flujo sigue igual.

**Propuesta**
1. **Ficha corta por sprite** (arquitecto): rasgos, poses, tamaño y rampas de color.
2. **Una sola sesión** modela, renderiza, mira y corrige, con un máximo de intentos.
3. **Control automático:** tamaño, colores dentro de `mundo/paleta.hex`, línea de suelo, número de fotogramas.
4. **Josem aprueba por lotes**, a tamaño real. Lo aprobado se congela.

**Preguntas abiertas**
- ¿Cómo se mantiene la coherencia entre sprites hechos en días distintos?
- ¿Cuántos intentos antes de pasar a retocar a mano?
- ¿Cuándo compensa el lote y cuándo ir de uno en uno?

**Qué la pondría a prueba:** un segundo sprite distinto, como el cupcake lanzador (otros colores, un
brazo que lanza y un proyectil). Si pide rehacer la escena o el script casi enteros, el método no
escala y hay que replantearlo.

## Pendiente

- **Croissant:** puntas menos caídas, lado derecho más claro y patas separadas en los fotogramas de paso.
- **Script común:** con el segundo sprite, sacar `normalizar.py` a un sitio compartido y pasar a un archivo de datos lo que hoy se cambia a mano.
