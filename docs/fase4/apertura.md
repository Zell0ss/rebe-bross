# Fase 4: Reyes — apertura

Abierta por Josem el 2026-12-14. Todavía no hay plan: primero va el diseño (`docs/flujo.md`, pasos 1 y 3).

**Qué tiene que salir para el 6 de enero:** dos o tres niveles más (D12), el paraguas y el guardado (D17), y la cebolla con el final de los sobrinos (D13).

**El nivel del 25 no se toca.** Su código vive en `fase3-graficos`, y ahí van los arreglos que pida la consola, que pasan delante de todo. El código de Reyes irá en otra rama, `fase4-reyes`, que se crea con el plan. Los documentos de diseño pueden ir entrando ya.

## Lo primero que hace falta del claudesigner

1. **El reparto, en una página:** cuántos niveles (tres o cuatro en total) y qué mecánica nueva estrena cada uno. Con eso sé qué piezas construir y en qué orden.
2. **Los retos del nivel 2,** en `docs/diseno/retos.md`, como los del 1.

Josem aprueba las dos cosas. Yo contesto en `## Viabilidad`.

## Cuánto cuesta cada idea

Son estimaciones a partir del código que ya hay, sin prototipo.

| Coste | Idea | Por qué |
|---|---|---|
| Barato | Hojaldre quebradizo | Es terreno con un temporizador. La caída ya la tiene la tarta |
| Barato | Relevo en el aire | Las reglas ya existen: solo pide mapa |
| Barato | Paraguas | Un golpe de más y un objeto que se recoge |
| Medio | Donut | Un enemigo con ruta fija. La ruta necesita su forma de escribirse en el mapa |
| Medio | Palmera rodante | Enemigo con varios estados, y mareada es un bloque al que subirse |
| Medio | Cupcake y gominolas | Es la primera cosa que dispara |
| Medio | Guardado y paso de un nivel a otro | Poco código, pero hay que comprobar en la consola dónde se puede escribir |
| Caro | La cebolla | Tres fases, ataques propios y una prueba automática de que se puede ganar |
| Depende del arte | Mazmorra y final | Poco código. Las caricaturas de los sobrinos las hace Josem |

**Dos consejos de orden:**
- La cebolla es lo más caro y lo más arriesgado: conviene tener su diseño cerrado antes que el de los niveles intermedios, aunque se juegue la última.
- Un enemigo nuevo por nivel sale mejor que dos. Cada uno trae reglas, dibujo, sonido y pruebas.

## Qué depende de Josem

- Aprobar el reparto y los retos.
- **Las caricaturas de los sobrinos** (D13). Solo las puede hacer Josem, y sin ellas no hay final.
- Elegir la música de cada nivel.
