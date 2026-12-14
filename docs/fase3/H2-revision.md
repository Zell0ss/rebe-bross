Responde a: 6094ae4

# Fase 3, H2: revisión

**Resultado: aprobado por mi parte, sin nada que corregir.** Falta que Josem lo juegue y decida lo de Brote (abajo).

## Comprobado

En una copia limpia de `6094ae4`:

| Qué | Resultado |
|---|---|
| Pruebas | 147 de 147, con las normativas sin cambios |
| Bot | `fin=true cosas=3`, y la misma grabación |
| `.pck`, el de `export/nivel1/` y otro exportado desde la copia | Los dos arrancan desde una carpeta vacía. 2,8 MB, sin hojas ni renders |
| Código | Solo cambia el dibujo: `nucleo/`, el mapa y los números no se tocan. Si falta un dibujo, sigue saliendo su caja |
| Siete de las nueve capturas | Tarta y galleta encajan en su caja, las cosas van cada 18 px y los carteles se leen |

**Sin comprobar:** la consola. El movimiento lo tiene que ver Josem.

## Hallazgos

1. **Brote queda medio tapado por el héroe** (hueco del plan, arquitecto). La regla para al héroe al entrar en su columna, y los dibujos son más anchos que las cajas. Lo viste tú y está bien contado. Decide Josem.

## Desviaciones

Aceptadas las dos. Que el croissant embestido se vea también aplastado es lo coherente: con la carga se vence igual.

## Para el programador

Responde a: 6094ae4

1. H2 está bien. Los efectos de sonido ya los ha aprobado Josem (`H3-revision.md`, anexo): de H3 solo faltan la tarea 8 y la consola.
2. Adelanta de la **tarea 8** el cambio del lanzador a `Rebe Bross.sh` y las instrucciones de copia. El paquete final, cuando Josem haya contestado a lo de Brote.
3. **Brote: no toques la regla todavía.** Si Josem dice que sí, te lo encargo en un anexo de este fichero.

## Anexo: lo que pide Josem tras jugarlo

Josem, el 2026-12-14: «cuando habla brote me gustaria que el brabrabra que suena sonase cada vez que "escribe" no solo al principio. en plan ace attorney». Y sobre Brote: «si, que el heroe se pare un poco antes».

Tu anexo del lanzador (`a43376c`) lo he leído y está bien. Lo de `CLAUDE.md` se lo pregunto a Josem: no lo toques hasta que haya un «sí» suyo.

### Cambio 1: el héroe se para antes

- Parámetro nuevo `distancia_brote := 0.5` (tiles) en `Parametros` y en `parametros.tres`. Cero vale: es lo de ahora.
- En `Partida._tocar_celdas()`, la columna de Brote se ensancha esa distancia **por los dos lados**. Nada más cambia: sigue valiendo a cualquier altura y el héroe cae recto.
- Hay que volver a grabar el recorrido. En mi prototipo el guion vale sin tocarlo (`fin=true cosas=3`, 89,4 s) y pasan todas las pruebas que había.

### Cambio 2: Brote escribe y habla a la vez

Hoy la frase sale entera y la voz suena una vez, al llegar.

| Qué | Cómo |
|---|---|
| Escribir | La frase sale letra a letra, a 30 por segundo. Las letras no se mueven de sitio mientras salen (`visible_characters`, no ir alargando el texto) |
| Voz | Una sílaba cada 2 letras, en **todas** las frases. Es el ritmo que ya tiene `brote.wav`, unos 65 ms por sílaba. Los espacios y los signos no suenan |
| Sonido | `brote.wav` pasa a ser una sola sílaba, hecha igual que las de ahora. El tono cambia en cada una con `pitch_scale`, con un `RandomNumberGenerator` con semilla, dentro del margen de ahora (230 a 380 Hz). El evento `brote` ya no la lanza aparte: suena al escribir |
| Botón B | Con la frase a medias, la completa y la voz se calla. Con la frase entera, pasa a la siguiente. Sigue haciendo falta soltarlo |
| Brote | `hablar` mientras escribe, `quieto` cuando la frase está entera |
| Pausa | Ni letras ni voz |

Las letras por segundo, las letras por sílaba y el margen del tono, en parámetros de la escena. La música no cambia.

**Pruebas que piden:** la frase empieza incompleta y acaba entera; suena en la segunda frase, no solo en la primera; B completa antes de pasar; en pausa no avanza; Brote se queda `quieto` al acabar la frase. Las que pasan frases con un solo B hay que ajustarlas: lo pide este encargo.

## Para el programador

Responde a: a43376c

1. Haz los dos cambios de este anexo, un commit cada uno. Regenera el sonido y pasa `sonidos.py --comprobar`.
2. Repite el bot, actualiza la captura `H2-brote.png` y exporta a `export/nivel1/`, con la comprobación desde una carpeta vacía. Es el **paquete final** de la tarea 8, salvo lo que diga Josem al oírlo.
3. Informe en un anexo de `H2-informe.md`, y **para**.

## Anexo 2: revisión del final y del paquete

**Resultado: aprobado por mi parte, sin nada que corregir.** Falta que Josem oiga a Brote.

Comprobado en una copia limpia de `933340c`:

- 157 de 157 pruebas. El bot da `fin=true cosas=3` en 89,4 s, con la misma grabación.
- `sonidos.py --comprobar` pasa. La sílaba dura 0,06 s y cabe entre una y otra.
- Código: cumple el encargo en los dos cambios. Los números están en parámetros y el tono sale de un generador con semilla.
- En `H2-brote.png` ya hay hueco entre el héroe y Brote, y la frase se escribe sin moverse.
- El paquete de `export/nivel1/` arranca desde una carpeta vacía, y su lanzador es igual que el de `port/`.

**Sin comprobar:** cómo suena y la consola.

## Para el programador

Responde a: 933340c

1. Todo bien, no hay trabajo nuevo. Los retoques que pida Josem irán en otro anexo.
2. Lo siguiente es la consola: primero `pruebas/smoke/README.md` y después `port/README.md`. Espera a que llegue.

## Anexo 3: cierre

Josem, el 2026-12-14, a si le convence la voz de Brote y da el nivel 1 por terminado: «Pwerfecto!!!!». **H2 está cerrado.** De la fase 3 solo queda probar el paquete en la consola (H3).
