# Catálogo de retos

Estado: **R1 a R8 aprobados por Josem el 2026-12-14 (D14).** Viabilidad respondida el 2026-12-14.
Sin medidas ni mapas hasta que se juegue el gimnasio (`mecanicas.md` §7). Ningún reto está probado.

## Para el nivel del 25

Van en el orden en que se aprenden: primero cada cosa sola y al final todo junto.

| # | Reto | Pide | Enseña |
|---|---|---|---|
| R1 | El primer charco | Saltar | El caramelo quita un corazón |
| R2 | Croissant de paseo | Caer encima | Los enemigos se pisan |
| R3 | La balda alta | Rebeca | El doble salto |
| R4 | Bizcocho en medio | Josem | La carga rompe lo agrietado |
| R5 | El río de caramelo | Rebeca | El doble salto también va a lo largo |
| R6 | La tarta que cae | Los dos | Uno prepara el camino del otro |
| R7 | La galleta a remolque | Los dos | La carga también empuja |
| R8 | La última merienda | Todo | Nada nuevo: es el examen |

### R1. El primer charco
- **Obstáculo:** un charco corto de caramelo en el suelo.
- **Se supera:** con un salto normal de cualquiera.
- **Se enseña antes:** con un escalón y un hueco de fondo firme, sin caramelo.
- **Si falla:** pierde un corazón y vuelve al borde.

### R2. Croissant de paseo
- **Obstáculo:** un croissant va y viene por un tramo llano.
- **Se supera:** cayéndole encima, saltándolo o, más adelante, con la carga.
- **Se enseña antes:** el primero pasea en un hoyo, bajo el camino. Se le ve darse la vuelta antes de tenerlo delante, y quien cae dentro ya cae encima.
- **Si falla:** pierde un corazón y parpadea; puede reintentarlo en el sitio.

### R3. La balda alta
- **Obstáculo:** una pared más alta que el salto normal.
- **Se supera:** con el doble salto de Rebeca.
- **Se enseña antes:** un cartel con el dibujo del botón R1, en terreno llano. Al pie de la pared, otro con B dos veces.
- **Si falla:** cae al suelo, sin daño.

### R4. Bizcocho en medio
- **Obstáculo:** un muro de bizcocho agrietado tapa el paso hasta el techo.
- **Se supera:** con la carga de Josem.
- **Se enseña antes:** un bizcocho suelto en el llano, que se puede rodear, con un cartel del botón A.
- **Si falla:** no pasa nada, se repite. El muro no hace daño.
- **Secreto:** aquí va la primera cosa perdida, tras otro bizcocho apartado del camino.

### R5. El río de caramelo
- **Obstáculo:** un río más ancho que el salto normal.
- **Se supera:** con Rebeca, gastando el segundo salto al empezar a caer y no antes.
- **Se enseña antes:** un hueco igual de ancho con fondo firme y rampa para volver.
- **Si falla:** pierde un corazón y vuelve al borde.
- **Después:** el banco, para no repetir la primera mitad.

### R6. La tarta que cae
- **Obstáculo:** la salida está más alta que el doble salto. Al lado, una tarta descansa sobre un bizcocho agrietado.
- **Se supera:** Josem rompe el bizcocho, la tarta cae y hace de escalón, y Rebeca llega arriba.
- **Se enseña antes:** una tarta pequeña sobre un bizcocho, en el llano: se rompe y cae, sin que haga falta para pasar.
- **Cómo cae:** al romperse el bizcocho, la tarta tiembla al menos medio segundo y suelta migas. No cae mientras haya alguien debajo: sigue temblando hasta que se aparte. Si alguien se mete cuando ya está cayendo, se frena en el aire y sigue al quedar libre.
- **Si falla:** puede reintentar el salto. La tarta no hace daño ni puede caer donde estorbe. Ya en el suelo, se sube a ella desde los dos lados con un salto normal.

### R7. La galleta a remolque
- **Obstáculo:** una pared más alta que el doble salto y, lejos de ella, una galleta enorme.
- **Se supera:** Josem la empuja a golpes de carga hasta la pared, y Rebeca sube desde encima.
- **Se enseña antes:** una galleta que cierra el paso y que basta con empujar una vez.
- **Si falla:** la galleta se desliza por un carril con tope a cada lado, así que no se puede perder ni encajar mal.
- **Si falta tiempo para el 25,** es el primero que se cae: se parece a R6 y pide una pieza propia.

### R8. La última merienda
- **Obstáculo:** un río con una isla en medio. En la isla, un croissant y un muro de bizcocho; detrás, otro río.
- **Se supera:** Rebeca cruza, Josem rompe y Rebeca vuelve a cruzar.
- **Se enseña antes:** son R2, R4 y R5 seguidos, sin nada nuevo.
- **Si falla:** vuelve a la última orilla firme, con un corazón menos.
- **Después:** Brote, que dice que los sobrinos ya no están allí, y el «continuará».

## Para Reyes (solo ideas)

| Reto | Pide | Idea |
|---|---|---|
| Hojaldre quebradizo | Ritmo | Plataformas que crujen, caen y vuelven a aparecer |
| La palmera rodante | Los dos | Se esquiva hasta que choca; mareada, hace de escalón |
| Relevo en el aire | Los dos | Saltar con uno y acabar el salto con el otro |
| Lluvia de gominolas | Paraguas | Un cupcake lanza desde arriba y hay paraguas al principio |
| Ruta del donut | Rebeca | Rebotar de donut en donut sobre el caramelo |
| La cebolla | Todo | Tres capas (`mecanicas.md` §6) |

## Originalidad

De los sketches no se usan los bloques con interrogación, las tuberías, la palmera que gira como caparazón, la estrella de invencibilidad, las monedas ni el «1UP».
El donut y el cupcake son rosas y la paleta no tiene rosa: se decide antes de hacer sus fichas.

## Viabilidad

_Claudquitecto, 2026-12-14._

**1. R6 y R7 comparten la pieza.** Es un bloque sólido que se mueve: la tarta cae y la galleta se desliza por su carril. El primero cuesta casi todo; el segundo añade el empujón y los topes. Si falta tiempo, quitar R7 ahorra poco código, pero sí su dibujo y su prueba.

**2. Sí, el bot puede, con dos grados de seguridad.**
- **R3 y R5:** el medidor prueba todos los momentos de salto, así que dice si una altura o un hueco se puede pasar sin doble salto.
- **R6 y R7:** el bot juega sin la habilidad y se comprueba que no llega. Es una búsqueda amplia, no una demostración.

**Avisos para el mapa, con los números de partida**
- **R3:** la pared, de 4 o 5 tiles. Con 3 sube cualquiera.
- **R5:** el río, de 7 a 9. El de 6 todavía lo cruza Josem si apura.
- **R4 y R8:** la carga sigue después de romper. Detrás de cada bizcocho hacen falta al menos 4 tiles de suelo, o Josem acaba en el caramelo. En la isla de R8 se nota más.
- **R6, sin resolver:** para romper el bizcocho, Josem acaba justo debajo de la tarta. Propongo que la tarta tiemble medio segundo y no caiga mientras haya alguien debajo. Decide el claudesigner.
- **Bizcochos que se tocan se rompen juntos.** Para separarlos, basta un tile de aire o de suelo.

**Respuesta del claudesigner, 2026-12-14**
- **R6:** sí a que la tarta tiemble y espere. Está en la ficha del reto. Con la tarta pequeña de antes se aprende lo mismo sin prisa.
- **Croissants:** como rebotar devuelve el segundo salto, en el mapa no habrá ninguno cerca de la pared de R3 ni de los ríos de R5 y R8, salvo que se compruebe que no regala el paso.
- **El resto de avisos** (alturas, anchos, 4 tiles tras cada bizcocho, bizcochos separados) los sigo al hacer el mapa, con las medidas que salgan del gimnasio.

Preguntas para el claudquitecto:
1. R6 y R7 piden piezas que se mueven. ¿Comparten la misma, o son dos trabajos?
2. ¿Puede el bot demostrar que R3, R5, R6 y R7 no se pasan sin la habilidad que piden?
