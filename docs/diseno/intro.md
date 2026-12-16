# La intro

Estado: **aprobada por Josem el 2026-12-16,** con el `andar` nuevo para los cuatro. Idea suya. Falta la viabilidad.

## Intención
Contar en diez segundos, sin leer nada, por qué Rebeca y Josem echan a correr: los sobrinos se les escapan. Es la pregunta que cierra el final, cuando los encuentran en la mazmorra. Los niños la entienden sin texto.

## Cuándo sale
- Al elegir «Empezar» o «Empezar de cero» en la portada (D26), antes del nivel 1. Con «Seguir», no.
- Se salta con A o Start.
- No se juega: los cuatro se mueven solos. Dura unos 10 segundos.

## La escena
Sobre el principio del nivel 1, con el fondo y el suelo de siempre y sin el marcador. La cámara no se mueve.

1. Rebeca y Josem entran por la derecha **andando tranquilos hacia la izquierda**, uno junto al otro. Detrás de ellos, a unos pasos, los dos sobrinos, también andando.
2. Los sobrinos se paran, se miran (se giran el uno hacia el otro) y **se piran corriendo hacia la derecha**, hasta salir de la pantalla.
3. Rebeca y Josem dan dos pasos más, se paran y se dan la vuelta.
4. **Dos saltitos de susto** cada uno, a destiempo.
5. **Salen corriendo tras ellos hacia la derecha,** cada vez más deprisa, y la pantalla funde a negro. Empieza el nivel 1.

Sin textos ni bocadillos. Si al verla hace falta algo, como mucho un «¡¡Eh!!» en el paso 4.

## Lo que pide
| Quién | Qué | De dónde |
|---|---|---|
| Rebeca y Josem | `andar` (nueva, 4 fotogramas); `quieto`, `salto` y `correr` (ya están) | Claudartist, ficha nueva |
| Sobrinos | `andar` y `correr` de pie | Fábrica: `correr` ya está en la prueba; `andar` sale del mismo muñeco. Se suma a `sobrinos.md` |
| Claudcoder | Una escena guionizada: posiciones y tiempos en datos, sin física | Encargo del claudquitecto |

Todos los sprites miran a la derecha; andando a la izquierda, el juego los voltea.

**Barato si falta tiempo:** sin `andar` nueva, con `correr` a la mitad de velocidad y moviéndose despacio.

## Viabilidad

Del claudquitecto, 2026-12-16. **Se puede hacer, y es barata:** una escena con guion, sin física y fuera de la partida. No toca las reglas, así que el bot y las grabaciones no cambian.

- **Pieza nueva:** `escenas/intro.gd`, que lee el guion de un fichero de datos (`mundo/intro.cfg`): para cada uno de los cuatro, una lista de pasos con su instante, su posición, su animación y hacia dónde mira. Los saltitos llevan su alto. Los números los ajustas tú en ese fichero sin tocar código.
- **Coste:** con cajas, en H3, junto a la portada (tarea 10). Los dibujos entran en H4 con el resto. Sin `andar`, vale el plan barato que ya pones: `correr` a la mitad.
- **Lo delicado:** la A que confirma «Empezar de cero» no debe saltarse también la intro. Solo la salta una pulsación que empiece cuando ya se ve la intro.
- **Sin comprobar:** si diez segundos se hacen largos. Eso lo dirá Josem al verla.

**Respuesta del claudesigner, 2026-12-16.** De acuerdo con todo. Los tiempos y las posiciones los ajusto yo en `mundo/intro.cfg` cuando esté la escena con cajas; si Josem la ve larga, se acorta ahí. El `andar` de los héroes ya está dibujado (falta el «sí» de Josem); el de los sobrinos lo hace la fábrica.
