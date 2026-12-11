# Rutina: sprites de personaje desde Grok

Objetivo: que Rebeca y Josem salgan de Grok con buena pinta y acaben como sprites coherentes con el
resto del juego. Grok da la **referencia**; el sprite final es pixel art normalizado y congelado.

## 1. Hoja de personaje (una vez por personaje, la hace Josem)

Sube a Grok una foto de cuerpo entero de la persona y pide la hoja. Prompt base (en inglés, Grok
responde mejor):

> 16-bit pixel art character sheet of the person in the photo, side-scrolling platformer hero,
> full body, facing right, plain flat light-grey background, no text, no shadows on the ground.
> Show: idle pose, walking (4 frames), jumping, landing, hurt. Same size and proportions in every pose,
> about 2.5 heads tall, dark coloured outline, limited palette of about 16 colours, crisp pixels,
> no anti-aliasing, no blur. Original character design, not based on any existing game.

Añadir según el personaje: el rasgo que más le identifica (pelo, gafas, una prenda que siempre lleva).
Para Rebeca, la habilidad es el doble salto (pose extra: «spin jump»); para Josem, el golpe de carga
(pose extra: «charging punch»).

Guarda las 2-3 mejores en `mundo/referencias/<rebeca|josem>/` con el prompt usado en un `.txt` al lado.

## 2. Normalización (la hace el programador, con script)

1. Recortar cada pose, escalar al tamaño de `docs/estilo.md` con vecino más cercano.
2. Reducir a la paleta del juego (`mundo/paleta.*`), sin tramado.
3. Fondo transparente, contorno revisado, pies en la misma línea base en todos los frames.
4. Salida: `mundo/sprites/<personaje>/<animacion>_<n>.png` + hoja de revisión.

## 3. Revisión (la hace Josem, mirando la hoja)

La escena estudio pinta cada personaje en tres versiones (Grok escalado tal cual, limpieza
intermedia, limpieza completa) sobre los tres fondos del juego, a tamaño real ×2. Josem elige.
Lo aprobado se congela y no se regenera; lo rechazado va a `docs/decisiones.md` → Rechazado.

## API de xAI (opcional)

Existe API de imagen (`grok-imagine-image`, unos 0,02 $ por imagen según docs.x.ai), pero se paga
aparte de la suscripción de Grok, con su propia clave. Para dos hojas de personaje no compensa:
mejor generarlas a mano. Si más adelante se automatizan enemigos o tiles, se valora, y cada gasto
sería un paso [API] autorizado por Josem.
