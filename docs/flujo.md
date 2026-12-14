# Flujo de trabajo de Rebe Bros

Cómo se reparten el juego Josem y cuatro roles de Claude: quién hace qué, en qué orden, cómo se pasan el
trabajo y dónde aprueba Josem. Adoptado el 2026-12-13 (D10). Los puntos que quedaron abiertos se cerraron el 2026-12-14 (D11).

Para el código sigue valiendo entera la convención arquitecto–programador del vault
(`99-meta/arquitecto-programador/arquitecto-programador.md`). El resto bebe de dos artículos de la gaceta,
el de Sirramza (2026-12-06) y el de flujos visuales (2026-12-10), y de lo aprendido con el croissant y con
Rebe corriendo. Lo que sale de una prueba nuestra se dice; lo demás está por probar.

## 1. La idea

**El juego manda sobre el arte.** Primero se decide qué se juega, luego se juega con cajas y solo entonces se dibuja. Así no se dibuja nada que el juego acabe descartando.

**Cada tipo de trabajo tiene su propio juez**, y quien produce nunca aprueba lo suyo:

| Trabajo | Cómo se sabe que está bien |
|---|---|
| Código | Pasa una prueba, y el claudquitecto lo revisa |
| Arte | Un script mide lo medible, el claudesigner lo compara con la ficha y Josem lo mira a tamaño real |
| Sonido | Un script mide duración y volumen, y Josem lo aprueba de oído |
| Que sea divertido | Josem lo juega. Ningún Claude puede certificarlo |

## 2. Los roles

| Rol | Hace | No hace |
|---|---|---|
| **Josem** | Decide, pide los bocetos a Grok, elige la música, juega y aprueba | |
| **Claudesigner** | Mecánicas, retos, niveles, fichas de sprite, prompts para Grok, lista de sonidos. Filtra el estilo antes de que lo vea Josem | Código. Dibujar |
| **Claudquitecto** | Arquitectura, formatos de datos, plan técnico, revisión del código. Dice cuánto cuesta cada idea | Decidir si algo es divertido. Código de producto |
| **Claudcoder** | Motor, herramientas, pruebas, montaje de niveles, sprites y sonido en el juego | Decisiones de diseño: las escala |
| **Claudartist** | Sprites, animaciones, tiles y fondos, en Blender, Python o GIMP | Cambiar la ficha. Aprobar lo suyo |

**Son roles, no cuatro ventanas abiertas.** Se abre la sesión que toca y se cierra al entregar. Lo normal será tener una o dos.

**Modelos:** claudquitecto con Opus y claudcoder con Sonnet, como hasta ahora. Para claudesigner y claudartist propongo Opus, sin haberlo comparado.

**Un reto** es la unidad del diseño: un obstáculo, la habilidad que pide y cómo se supera. Un nivel es una cadena de retos.

## 3. El recorrido completo

```mermaid
flowchart TD
    V[Visión] --> M["1. Mecánicas y retos<br/>claudesigner"]
    M --> A1{{Josem aprueba}}
    A1 --> G["2. Gimnasio con cajas<br/>claudquitecto + claudcoder"]
    G --> A2{{"Josem juega:<br/>¿da gusto moverse?"}}
    A2 -- no --> G
    A2 -- "sí: medidas fijadas" --> N["3. Nivel sobre el papel<br/>claudesigner"]
    N --> C["4. Nivel con cajas<br/>claudcoder"]
    C --> A3{{"Josem juega:<br/>¿es divertido?"}}
    A3 -- no --> N
    A3 -- sí --> F["5. Fichas de sprite<br/>claudesigner"]
    F --> B["6. Boceto<br/>Josem con Grok"]
    B --> D["7. Dibujo<br/>claudartist"]
    D --> A4{{Josem aprueba el lote}}
    A4 -- no --> D
    A4 -- sí --> J["8. Montaje<br/>claudcoder"]
    J --> A5{{Josem juega en la consola}}
    A5 -- siguiente nivel --> N
    T["Prueba técnica<br/>en la consola"] -. en paralelo, desde el principio .-> G
```

| Paso | Qué se entrega | Cuándo está terminado |
|---|---|---|
| **1. Mecánicas y retos** | `mecanicas.md` y `retos.md` | Josem aprueba. El claudquitecto ha dicho qué es caro o arriesgado |
| **2. Gimnasio** | Una sala de pruebas con cajas: suelos, huecos y alturas | A Josem le gusta cómo se mueve. Se apuntan las **medidas**: cuánto salta cada uno, a lo alto y a lo largo |
| **3. Nivel en papel** | La cadena de retos y el mapa en ASCII | Cada hueco y cada altura respetan las medidas |
| **4. Nivel con cajas** | El nivel jugable, sin arte | Un bot demuestra que se puede acabar, y Josem dice si divierte |
| **5. Fichas** | Una ficha por sprite que el nivel necesita | Cada ficha dice en qué reto aparece. Si no aparece en ninguno, sobra |
| **6. Boceto** | Imagen de referencia | Josem elige. Si un sketch actual sirve, el paso se salta |
| **7. Dibujo** | Sprites y hoja de revisión | Pasa el control automático y la ficha, y Josem aprueba el lote |
| **8. Montaje** | El nivel con su arte | 60 fps en la consola, y Josem lo juega allí |

**Las medidas van antes que los niveles** porque, si el salto cambia después, hay que rehacer todos los huecos. Por eso el gimnasio es el paso 2.

**Un nivel entero antes de empezar el segundo.** El primero prueba el flujo completo. Con él se mide cuánto cuestan un nivel y un sprite, y se decide si el alcance es realista. A partir de ahí, los pasos 3 a 8 se repiten por nivel.

**La prueba técnica no espera a nadie.** Comprobar que Godot corre en la consola no depende del diseño, y si falla cambia el motor.

## 4. Cómo se pasan el trabajo

Como en la convención: **por archivos del repo, con commit, sin copiar y pegar.** Josem solo avisa («tienes fichas», «tienes bocetos»).

```text
docs/
  vision.md  decisiones.md  estilo.md  status.md
  diseno/
    mecanicas.md        qué puede hacer cada personaje, y las medidas del gimnasio
    retos.md            catálogo de retos
    sonidos.md          lista de sonidos y ambiente de cada música
    niveles/N1.md       la cadena de retos, la intención y los resultados de jugarlo
  arte/fichas/          una ficha por sprite
  fase<n>/              el buzón claudquitecto–claudcoder de siempre
niveles/N1.txt          el mapa, en ASCII
sprites/                bocetos, fuentes (.blend, .py) y PNG generados
```

| De | A | Por dónde |
|---|---|---|
| Claudesigner | Claudquitecto | `docs/diseno/`. El claudquitecto contesta en la sección `## Viabilidad` del mismo documento |
| Claudquitecto | Claudcoder | El buzón de `docs/fase<n>/`, sin cambios |
| Claudesigner | Claudartist | La ficha |
| Claudartist | Claudcoder | Los PNG y la ficha en estado `aprobada`. Si falta arte, el juego sigue con la caja |
| Josem | Todos | Lo que dice al jugar lo apunta en `niveles/N<n>.md` la sesión que esté abierta |

**Automensaje (opcional).** Con `/automensaje-on`, la sesión avisa ella misma al rol que toca, con una línea y la ruta, después del commit. Se activa en cada ventana, viene apagado y se quita con `/automensaje-off`. Solo es el timbre: el contenido sigue en los archivos, y lo que necesita el «sí» de Josem sigue esperándole. Si el rol no está abierto, se lo dice a Josem. La tabla de quién avisa a quién está en la skill.

**El mapa y los números del juego son datos, no código.** El claudesigner puede cambiarlos sin pasar por el claudcoder; el formato lo fija el claudquitecto. Un cambio en las medidas del gimnasio lo aprueba Josem, porque afecta a todos los niveles.

**Nadie edita a la vez el mismo archivo.** Se hace commit solo de lo propio, como en el §6 de la convención.

## 5. La ficha de sprite

La ficha es el encargo y también el buzón: el campo `estado` dice de quién es el turno.

| Estado | Le toca a |
|---|---|
| `borrador` | Claudesigner |
| `boceto` | Josem, con Grok |
| `lista` | Claudartist |
| `revision` | Claudesigner, y luego Josem. Si hay correcciones, vuelve a `lista` |
| `aprobada` | Claudcoder, para montarla. Ya no se toca sin una decisión nueva |

```markdown
---
sprite: croissant
estado: lista
tecnica: blender        # blender | codigo | mixta
tamano: 24x24
intentos: 0             # tope: 3; 5 si es Rebeca, Josem o un sobrino
---
## Para qué sirve      reto y nivel donde aparece, qué debe entender el jugador al verlo
## Rasgos              3 o 4. A 24 px no sobreviven más
## Animaciones         nombre, fotogramas y velocidad
## Colores             rampas de mundo/paleta.hex
## Boceto              ruta y recorte, o el prompt para Grok
## Revisión            qué falla y qué se pide, una entrada por intento
```

**Qué técnica** (D9, más la opción mixta):

| Técnica | Para | Probada con |
|---|---|---|
| **Blender** y reducción | Enemigos, objetos que giran, plataformas | El croissant |
| **Código**, píxel a píxel | Personas y caras | Rebe corriendo |
| **Mixta:** cuerpo en Blender y cara por código encima | Personas en posturas difíciles: trepar, nadar, girar | Nada todavía |

GIMP sirve para retoques, siempre en una capa o archivo aparte: si se pinta sobre el PNG generado, se pierde al regenerarlo.

**Tres intentos como máximo, y cinco para Rebeca, Josem y los sobrinos**, que tienen que reconocerse. Solo cuenta la hoja que llega a `revision`; lo que no pasa el control automático no gasta intento. Al llegar al tope, el claudartist para y lo devuelve: casi seguro que falla la ficha, el boceto o la técnica. El claudesigner revisa la ficha y Josem decide si se cambia el boceto, se cambia la técnica o se acepta la mejor versión. El tope de tres sale del croissant, que necesitó tres versiones; el de cinco no está medido.

**Un lote por reto.** Josem aprueba juntos todos los sprites de un reto, para verlos como saldrán en pantalla. Rebeca y Josem van en su propio lote y los primeros, porque marcan la escala del resto. Si falla una pieza, solo vuelve esa, y se revisa junto a las ya aprobadas.

**Quién guarda el estilo.** El claudesigner compara cada hoja con la ficha y con `docs/estilo.md`, y devuelve lo que falle; a Josem solo le llega lo que pasa ese filtro, y la aprobación final es suya. Las reglas de `docs/estilo.md` solo cambian con su «sí».

**Control automático antes de enseñar nada:** tamaño, colores dentro de la paleta, pies en la línea del suelo y número de fotogramas.

## 6. Un ejemplo de principio a fin

Un reto inventado para ver moverse las piezas. No es una propuesta de nivel.

1. **Claudesigner** escribe el reto «La tarta que cae». Una plataforma de tarta descansa sobre un bizcocho agrietado, y la salida está demasiado alta. Josem rompe el bizcocho con el golpe, la tarta cae y hace de escalón, y Rebeca llega arriba con el doble salto. Pide a los dos, que es el pilar «dos héroes, un mando».
2. **Claudquitecto** anota en `## Viabilidad` que hace falta una pieza nueva, la plataforma que cae, y que hay que poder reiniciarla para no dejar al jugador atascado.
3. **Josem** aprueba el reto.
4. **Claudesigner** lo coloca en el mapa, con la salida a una altura que solo se alcanza desde la tarta.
5. **Claudcoder** lo monta con cajas de colores. El bot lo completa, y comprueba también que sin romper el bizcocho no se llega.
6. **Josem** lo juega y dice que no se entiende que el bizcocho se rompe. **Claudesigner** añade antes un bizcocho suelto, sin peligro, para enseñarlo.
7. Ya divierte. Salen dos fichas: el bizcocho agrietado y la plataforma de tarta. Los sketches de bloques tienen las dos, así que no hace falta Grok.
8. **Claudartist** hace las dos en Blender y entrega la hoja de revisión.
9. **Josem** aprueba el lote, **claudcoder** cambia las cajas por los sprites y se prueba en la consola.

El cambio del punto 6 costó mover unas letras de un mapa. Después del arte habría costado sprites.

## 7. Reglas comunes

- **Original de verdad**, como dice el `CLAUDE.md` del juego. El claudesigner lo comprueba en cada reto y en cada ficha, antes de que nadie dibuje.
- **Lo rechazado se apunta** en `decisiones.md`, para que no vuelva.
- **Lo aprobado se congela.**
- **Las decisiones D<n> van en una sola lista.** Las de diseño las apunta el claudesigner y las técnicas, el claudquitecto.
- **Si diseño y técnica chocan,** cada uno escribe su postura en dos líneas y decide Josem.
- **Un solo claudartist a la vez con Blender abierto:** dos sesiones se pisarían la escena.

## 8. Por dónde empezamos

1. **Claudesigner:** mecánicas y catálogo de retos, partiendo de la visión, de la historia (D13, el rescate de los sobrinos) y de los sketches.
2. **En paralelo, Josem:** la prueba técnica en la consola, que ya está preparada en `pruebas/smoke/`.
3. **Claudquitecto y claudcoder:** el gimnasio. Para probar el motor bastan los sprites que ya hay, Rebe corriendo y el croissant.

**Avisos para el claudesigner al usar los sketches**
- Hay elementos demasiado parecidos a los de Mario: bloques con interrogación, tuberías y la palmera con caparazón. Necesitan otra idea, no solo otro dibujo.
- Conseguir poderes con objetos sí vale: es una mecánica general del género. Lo que se evita es la combinación reconocible de Mario (seta que sale de un bloque, dobla la altura y encoge al recibir daño).
- El cupcake y el donut son rosas, y la paleta elegida no tiene rosa. O cambian ellos o cambia la paleta, y eso se decide antes de dibujarlos.

## 9. Música y sonido

Ningún Claude puede oír si algo suena bien: el juez es el oído de Josem.

| Quién | Qué hace |
|---|---|
| **Claudesigner** | `docs/diseno/sonidos.md`: cada sonido, qué transmite y en qué reto suena, y el ambiente de la música de cada nivel |
| **Claudcoder** | Genera los efectos por código, iguala volúmenes y los monta. Si hace falta, busca sonidos y músicas libres |
| **Josem** | Elige la música entre las candidatas y aprueba los efectos |

- **De fuera, solo CC0 o dominio público.** «Gratis» o «sin royalties» no basta. Junto al archivo se apuntan autor, enlace y licencia.
- **Cuándo:** salto, golpe y daño entran en el gimnasio (paso 2), aunque sean provisionales, porque influyen en si da gusto moverse. El resto y la música, en el montaje (paso 8).
- **Lo que falte no frena el juego:** sigue en silencio, igual que el arte que falta sigue con la caja.

## 10. Las skills

Los cuatro roles son skills de este repo, en `.claude/skills/`, y solo existen al abrir Claude Code dentro de él:
`/claudesigner`, `/claudquitecto`, `/claudcoder` y `/claudartist`. Las del claudquitecto y el claudcoder son
versiones para este juego de las de seb01. Tras cambiar una, se reinician las sesiones abiertas.

Hay dos más, `/automensaje-on` y `/automensaje-off` (§4), también adaptadas de las de seb01: aquí sirven para los cuatro roles.
