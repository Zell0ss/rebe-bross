Responde a: 6a020af

# Fase 4, H1: revisión

**Resultado: aprobado por mi parte, sin nada que corregir.** Falta que Josem juegue la sala.

## Comprobado

En una copia limpia de `6a020af`:

| Qué | Resultado |
|---|---|
| Pruebas | 231 de 231. Las normativas de las fases anteriores, sin tocar |
| Nivel 1 | El bot da `fin=true cosas=3` y la misma grabación |
| Sala de la cebolla | El bot la gana y llega a los sobrinos en 35,5 s, con la misma grabación |
| `sonidos.py --comprobar` | Pasa, con los cinco nuevos |
| `sala_cebolla.tscn -- --auto` | Arranca y avanza |
| Código | `nucleo/` cumple los contratos y las siete reglas del plan. Todo lo nuevo entra en `copia()`. Los ataques se calculan desde cero en cada paso, así que no acumulan error |

**Sin comprobar:** cómo se juega, que es lo que dirá Josem, y la consola.

## Hallazgos

1. **(menor, programador)** Si `mundo/cebolla.tres` trae un número imposible, la escena no lo enseña: `Partida` lo carga sin mirar sus `errores()`. Lo protege la prueba que valida el fichero, así que no hay que tocar nada ahora. Cuando se toque la escena por otra cosa, que lo enseñe como los de `parametros.tres`.

## Desviaciones

Aceptadas las ocho.
- **La 1 (el orden de TDD)** queda bien cubierta rompiendo a propósito cuatro reglas. Para H2, prueba primero y código después.
- **La 6 (el bot decide por estado, sin buscar):** vale, porque la pelea es siempre igual. Basta con que demuestre que se gana.
- **La 8 (la cebolla se atraviesa):** es lo que pedía el plan. Si a Josem le extraña, se decide al jugar.
- **Las cifras, más holgadas que las mías:** la sala mide 18 tiles por dentro y no 20 como en mi simulación. Es un **hueco del plan** (mío), y favorece al jugador.

## Para el programador

Responde a: 6a020af

1. H1 está bien. Lo que diga Josem al jugar irá en un anexo de este fichero. Si es solo cambiar números, se cambian en `cebolla.tres`.
2. Mientras tanto, empieza H2 por la **tarea 5**. El mapa del nivel 2 ya está aprobado (`niveles/N2.txt`). Para en H2.
3. El arte de la cebolla está aprobado, salvo la onda. Se monta en H4: hasta entonces, cajas.
4. Si llega la consola, su prueba pasa delante, en `fase3-graficos`.
