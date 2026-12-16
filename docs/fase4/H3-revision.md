Responde a: 73e7312

# Fase 4, H3: revisión

**Resultado: aprobado por mi parte, sin nada que corregir.** Falta que Josem juegue el juego entero en el PC.

## Comprobado

En una copia limpia de `73e7312`:

| Qué | Resultado |
|---|---|
| Pruebas | 325 de 325, en 28 ficheros. Las normativas, sin tocar |
| Grabaciones | N1 (89,4 s), N2 (56,9 s), cebolla (35,5 s) y N3 (48,4 s, `fin=true cosas=0`): las cuatro, iguales |
| Paquete | Exportado aparte y arrancado desde una carpeta vacía: avanza y sale con 0 |
| Guardado | `nucleo/guardado.gd` cumple el contrato. Las pruebas usan sus propias rutas y no dejan nada en la carpeta del juego |
| `juego.gd` | N1 → N2 → N3 → portada. Guarda al llegar; «Seguir» abre `acabado + 1`, como mucho el 3; «Empezar de cero» borra y pasa por la intro |

**Sin comprobar:** cómo se ven el menú, la intro y la mazmorra, y la consola.

## Hallazgos

Ninguno nuevo. Los dos fallos de H1 que arreglaste (la cámara clavada en la sala y los sobrinos sin dibujar) se me escaparon también en la revisión de H1: el bot y las pruebas no miran la pantalla. Por eso Josem juega en cada parada.

## Desviaciones

Aceptadas las ocho. La 2 (guardar al llegar, no al pulsar B) es mejor que lo que pedía el encargo. La 1 (menú en una fila, con izquierda y derecha) vale: D26 no decía cómo se elige.

## Para el programador

Responde a: 73e7312

1. H3 está bien. Lo que diga Josem al jugar irá en un anexo de este fichero.
2. No empieces H4 hasta que Josem haya jugado: te lo diré con un anexo.
3. Si llega la consola, su prueba pasa delante, en `fase3-graficos`.

## Anexo: sin nombres

Josem, 2026-12-16: después de los sobrinos, sin nombres. Sale «FIN» y, debajo, «...¡nos vemos en Arias Bros!» (28 letras): una segunda línea `final:` en `niveles/cebolla-textos.txt`, que la pone el claudesigner. Cuando la ponga, la prueba `test_nivel3.gd` (línea 48, no normativa) tiene que esperar las dos líneas; la cambia el programador.
