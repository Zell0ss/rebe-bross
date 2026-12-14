Responde a: 54be870

# Fase 3, H3: revisión parcial (música y portada)

**Resultado: las tareas 6 y 7 están bien, sin nada que corregir.** H3 sigue abierto: faltan los efectos, la tarea 8 y la consola.

## Comprobado

En una copia limpia de `54be870`:

| Qué | Resultado |
|---|---|
| Pruebas | 139 de 139 |
| Bot | `fin=true cosas=3`, y la misma grabación |
| `.pck` exportado desde la copia | 2,8 MB. Con `--auto` avanza por el nivel y sale con 0; sin `--auto` abre la portada |
| `.pck` de `export/nivel1/` | También arranca con `--auto`. Lleva A y B, y no la C |
| Código | Portada y nivel se cargan juntos. La música cumple lo pedido: sigue al perder los corazones, baja en pausa y calla en el «Continuará...» |
| Captura de la portada | Nombre con dos eses, fondo, suelo y los dos corriendo |

**Sin comprobar:** cómo suena, la unión de los bucles de oído y todo lo de la consola.

## Hallazgos

Ninguno que arreglar. Al cerrar el juego con música sonando, Godot avisa de recursos sin liberar. Lo he visto también desde el `.pck`: solo sale al cerrar y no afecta a la partida.

## Desviaciones

Aceptadas las dos. La prueba de la escena principal tenía que cambiar: lo pedía el plan.

## Para el programador

Responde a: 54be870

1. Tareas 6 y 7, bien. No toques nada, salvo que Josem pida otro volumen: entonces, en los parámetros de la escena.
2. Josem ha aprobado los ocho dibujos (`e9de553`). Sigue con la **tarea 5**, un commit por lote con sus `.import`, y **para en H2** con su informe.
3. Después, la tarea 8. Si llega la consola, su prueba pasa delante.

## Anexo: el sonido, aprobado

Josem, el 2026-12-14, a si cambiaría el volumen, la música o algún efecto: «nonono, perrrfecto». Música, volúmenes y los 14 efectos se quedan como están. De H3 faltan la tarea 8 y la consola. El encargo de arriba no cambia.

## Anexo 2: el título dibujado

**Resultado: bien, sin nada que corregir.** Comprobado en una copia limpia de `6d57815`: 159 de 159, el bot con la misma grabación y el paquete nuevo arranca desde una carpeta vacía, con el título dentro y sin la hoja. En la captura se lee bien y no toca «Pulsa B». Si falta el dibujo, sale la letra de antes.

## Para el programador

Responde a: 6d57815

1. Nada que hacer en la fase 3 hasta que llegue la consola.
2. La fase 4 no tiene plan todavía: no empieces nada de Reyes.
