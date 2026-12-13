# Flujo de trabajo de Rebe Bros

Cómo se reparten el juego Josem y cuatro roles de Claude: quién hace qué, en qué orden, cómo se pasan el
trabajo y dónde aprueba Josem. Adoptado el 2026-12-13 (D10). Los puntos del apartado 9 siguen abiertos.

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
| Que sea divertido | Josem lo juega. Ningún Claude puede certificarlo |

## 2. Los roles

| Rol | Hace | No hace |
|---|---|---|
| **Josem** | Decide, pide los bocetos a Grok, juega y aprueba | |
| **Claudesigner** | Mecánicas, retos, niveles, fichas de sprite, prompts para Grok. Guarda la coherencia del estilo | Código. Dibujar |
| **Claudquitecto** | Arquitectura, formatos de datos, plan técnico, revisión del código. Dice cuánto cuesta cada idea | Decidir si algo es divertido. Código de producto |
| **Claudcoder** | Motor, herramientas, pruebas, montaje de niveles y sprites en el juego | Decisiones de diseño: las escala |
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
intentos: 0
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

**Tres intentos como máximo.** Al tercero sin aprobar, el claudartist para y lo devuelve: casi seguro que falla la ficha, el boceto o la técnica. El tope sale del croissant, que necesitó tres versiones.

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

1. **Claudesigner:** mecánicas y catálogo de retos, partiendo de la visión, de la propuesta P1 (el rescate de los sobrinos) y de los sketches.
2. **En paralelo, Josem:** la prueba técnica en la consola, que ya está preparada en `pruebas/smoke/`.
3. **Claudquitecto y claudcoder:** el gimnasio. Para probar el motor bastan los sprites que ya hay, Rebe corriendo y el croissant.

**Avisos para el claudesigner al usar los sketches**
- Hay elementos demasiado parecidos a los de Mario: bloques con interrogación, tuberías, la palmera con caparazón y crecer al comer. Necesitan otra idea, no solo otro dibujo.
- El cupcake y el donut son rosas, y la paleta elegida no tiene rosa. O cambian ellos o cambia la paleta, y eso se decide antes de dibujarlos.

## 9. Para decidir juntos

1. **¿Quién guarda el estilo?** Aquí es el claudesigner. La alternativa es que lo haga solo Josem, con más revisiones para él.
2. **¿Tres intentos por sprite** es buen tope?
3. **¿Lotes de qué tamaño?** Propongo aprobar todos los sprites de un reto juntos, para verlos en conjunto.
4. **Música y sonido** no tienen dueño en este flujo.

## 10. Las skills

Los cuatro roles son skills de este repo, en `.claude/skills/`, y solo existen al abrir Claude Code dentro de él:
`/claudesigner`, `/claudquitecto`, `/claudcoder` y `/claudartist`. Las del claudquitecto y el claudcoder son
versiones para este juego de las de seb01. Tras cambiar una, se reinician las sesiones abiertas.
