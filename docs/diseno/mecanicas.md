# Mecánicas

Estado: **aprobadas por Josem el 2026-12-14 (D14).** Viabilidad respondida el 2026-12-14.
Medidas fijadas en el gimnasio (§7, D18). 1 tile = 16 px; los héroes miden 2 de alto.

## 1. Controles

| Botón | Qué hace |
|---|---|
| Cruceta | Moverse. Una sola velocidad, sin botón de correr |
| B | Saltar. Más alto cuanto más se mantiene |
| A | Carga, solo con Josem |
| R1 | Cambiar de héroe |
| Start | Pausa. Dentro, ← → quita o pone la música (D30) |

## 2. Los dos héroes

Corren igual y su salto normal es el mismo. Cambia lo que cada uno añade:

| | Rebeca | Josem |
|---|---|---|
| Habilidad | Segundo salto en el aire | Carga: embestida corta hacia delante |
| Sirve para | Llegar alto, cruzar huecos largos, corregir una caída | Romper bizcocho agrietado, empujar cosas pesadas, tumbar enemigos de frente |
| Límite | Uno por cada vez que despega | Solo desde el suelo, para que no sustituya al doble salto |
| Punto de partida | Salto normal: 3 tiles de alto. Con el doble: 5 | 4 tiles de recorrido |

**Cuándo vuelve el segundo salto:** al pisar suelo y al rebotar en un enemigo. El rebote cuenta como un despegue nuevo, y vale aunque rebote Josem y luego se cambie a Rebeca. Se confirma jugando el gimnasio.

**La carga se acaba al saltar y al salirse de una plataforma,** para que no sirva de salto.

**Cambio de héroe**
- Instantáneo, en el sitio y sin límite, también en el aire. Durante la carga, espera a que acabe.
- Cambiar en el aire no devuelve el segundo salto si ya se ha gastado.
- Como siempre están los dos disponibles, ningún reto puede dejar atascado por llevar al héroe equivocado.

## 3. Daño y volver a intentarlo

- **Tres corazones compartidos.** Tras un golpe, 1,5 segundos de parpadeo sin recibir más.
- **Caer al caramelo** quita un corazón y devuelve al último suelo firme. Quema al hundirse medio tile, no al rozarlo, y retiene 0,7 segundos antes de devolver.
- **Sin corazones**, se vuelve al último banco con los tres. No hay vidas ni fin de partida.
- **El banco** es el punto de control: al pasar, los dos quedan apuntados. Uno a mitad de cada nivel.
- Al volver al banco, los bloques, plataformas y enemigos se colocan de nuevo. Lo recogido no se pierde.

## 4. Enemigos

Se vencen cayéndoles encima, con cualquiera de los dos y con un rebote, o con la carga de Josem. Tocarlos de lado hace daño.

| Enemigo | Qué hace | Entrega |
|---|---|---|
| **Croissant** | Anda y se da la vuelta en los bordes | 25 |
| **Palmera** | Rueda como una rueda hasta chocar y se queda mareada. No se esconde ni sirve de proyectil | Reyes |
| **Donut** | Vuela en una ruta fija | Reyes |
| **Cupcake** | Lanza gominolas en arco | Reyes |

## 5. Cosas que se recogen

- **Lo que pierden los sobrinos:** tres por nivel, cada una distinta y escondida en un desvío. No hacen falta para acabar. En el final se ven en la mazmorra las que se han encontrado.
- **El paraguas (P2):** aguanta un golpe, se da la vuelta y sale volando. Lo comparten los dos. No sirve para planear.
- No hay monedas, puntos ni vidas extra. Si al jugar se echa en falta algo que guíe el camino, se revisa.

## 6. La cebolla y el final (Reyes)

**Manda `cebolla.md`,** aprobada por Josem el 2026-12-15. Lo de abajo es el resumen de partida.

**La pelea.** La cebolla tiene tres capas y cada una es una fase. En todas hacen falta los dos héroes: Rebeca esquiva con el doble salto y Josem arranca la capa con la carga cuando la cebolla se para a bostezar.

| Capa | Ataque nuevo | Pista de que está agotada |
|---|---|---|
| 1 | Golpea el suelo y sale una onda que se salta | Bosteza |
| 2 | Barre con una rama, que pide el doble salto | Ojeras |
| 3 | Suelta aros de cebolla que cruzan la sala a botes. Antes eran lágrimas: se parecían a un jefe de *Cuphead* | Se duerme de pie |

Las fases se acumulan, pero cada capa perdida la hace más lenta: nunca aprieta más de lo que se ha enseñado. Si se pierde, se repite desde la puerta, no desde el nivel.

**El final.** Sin capas, la cebolla se sienta y señala la puerta. En la mazmorra están los sobrinos jugando a la consola, tan tranquilos, con sus cosas perdidas alrededor. No quieren irse.
Juegan con la Penny Arcade porque perdieron la suya por el camino: es la tercera cosa perdida del nivel 1 (D19).
Propuesta: en su pantalla se ve este mismo juego.

## 7. El gimnasio

Una sala con cajas que debe contestar, en este orden:
1. ¿Da gusto correr, saltar y parar?
2. ¿Se nota la diferencia entre los dos y sale solo cambiar de uno a otro?
3. ¿La carga se siente fuerte sin descontrolarse?

Necesita escalones de 1 a 6 tiles de alto, huecos de 2 a 10 de largo, un bizcocho agrietado, un croissant y una zona de caramelo. Con los sonidos provisionales de `sonidos.md`.

**Medidas aprobadas por Josem el 2026-12-14** (D18). En tiles:

| Medida | Josem | Rebeca |
|---|---|---|
| Altura máxima que sube | 3 | 5 |
| Hueco máximo con margen, el que usan los mapas | 5 | 9 |
| Hueco justísimo, no se usa | 6 | 10 |
| Recorrido de la carga | 4 | no tiene |

## Viabilidad

_Claudquitecto, 2026-12-14. Las cifras salen de un prototipo desechable con los números de partida; la sensación está sin probar._

**1. Qué es caro o arriesgado para el 25**

| Coste | Qué |
|---|---|
| Barato | Correr, saltar, doble salto, cambio, carga, bizcocho, caramelo, croissant, corazones. Entra todo en el gimnasio |
| Barato, en el nivel | Banco, carteles, cosas perdidas, Brote con su texto |
| Medio | La pieza que se mueve: tarta y galleta (ver `retos.md`) |
| Arriesgado | La consola, que no ha llegado: ni rendimiento ni botones están probados. Y el arte, porque no sabemos cuánto cuesta un sprite |

El **paraguas** (ningún reto de R1 a R8 lo pide) y el **guardado** (con un solo nivel basta el banco) quedan para Reyes, o antes si sobra tiempo (D17).

**2. Volver al banco: casi nada.** El mapa no cambia nunca; lo roto y lo movido se apunta aparte. Volver al banco es borrar esos apuntes y conservar lo recogido.

**3. El visor y el editor no condicionan nada más.** El mapa es un texto con una letra por tile, que el visor lee tal cual y el editor podrá escribir (D16). El formato está en `docs/fase1/PLAN.md`, tarea 1.

**Lo que sale con los números de partida**

| | Josem | Rebeca |
|---|---|---|
| Altura máxima | 3 tiles | 5 tiles |
| Hueco con margen | 5 | 9 |
| Hueco justísimo (despegar en 3 fotogramas) | 6 | 10 |

**Aprobadas por Josem el 2026-12-14, jugando el gimnasio.** Los números de partida no han cambiado, así que valen las cifras de esta tabla para §7. La carga recorre 4 tiles, y saltar la corta.

**Lo que necesito del claudesigner.** Entre paréntesis, lo que hace el gimnasio mientras tanto:
- ¿Rebotar en un enemigo devuelve el segundo salto a Rebeca? (Sí. La idea del donut de Reyes lo necesita.)
- El caramelo quema al hundirse medio tile, no al rozarlo. Si no, saltar justo en el borde falla siempre. (Así está.)
- Tras quemarse hay una pausa de 0,7 s, hundido y sin control, antes de volver. La pidió Josem al jugar: volviendo al instante se cae dos veces sin querer. (Hecho y aprobado por Josem.)
- La carga se acaba al salirse de una plataforma, para que no sirva de salto. (Así está.)

**Respuesta del claudesigner, 2026-12-14:** sí a las tres; están en §2 y §3.

Preguntas para el claudquitecto:
1. ¿Qué de lo marcado para el 25 es caro o arriesgado?
2. ¿Cuánto cuesta que bloques y plataformas vuelvan a su sitio al volver al banco?
3. Para Reyes o después: el visor de niveles en scroll y el futuro editor que pide `docs/vision.md`. ¿Condicionan ya el formato del mapa?
