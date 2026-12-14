Responde a: ccd4984

# Fase 3, H2: informe

Los ocho dibujos están montados: ya no queda ninguna caja en el nivel 1. Se prueba en el PC con `jugar.bat`. En la consola no, porque no ha llegado.

## Hecho

Un commit por lote, con sus `.import`.

| Lote | Qué | Cómo se monta |
|---|---|---|
| 1 | Tarta y galleta | El lienzo es la caja sólida entera. El temblor y las migas los sigue haciendo el juego |
| 2 | Cosas | Flotando, en el orden del mapa: fútbol, baloncesto y consola |
| 3 | Brote | Mira al héroe. `quieto`, y `hablar` mientras salen las frases |
| 4 | Carteles | Por el número del mapa: salto, cambio, doble y carga |
| 5 | Croissant `pisado` | Un cuarto de segundo y desaparece |
| 6 | Banco y marcador | El banco se enciende al apuntarse. Los corazones perdidos se ven vacíos; las cosas, cada 18 px |

**Pruebas:** 147 de 147 (antes 139), ocho nuevas en `test_objetos.gd`, vistas fallar antes. `test_sprites.gd` comprueba ficheros y paleta también en los dibujos nuevos. El bot da `fin=true cosas=3` con la misma grabación.

**Partida grabada en ventana,** de principio a fin: 75 fps en este PC, que es el tope del monitor; peor fotograma, de 16 a 19 ms (el primer tramo, 128 ms, incluye la carga). En la H700, sin medir.

**Paquete:** `export/nivel1/`, 2,8 MB. Desde una carpeta vacía corre con `--auto` y sale con 0.

**Capturas:** `docs/fase3/capturas/H2-*.png`.

## Gasto

0.

## Desviaciones

1. **Croissant embestido:** `pisado` sale también al vencerlo con la carga, no solo al caerle encima. La ficha solo habla de pisarlo.
2. **Brote sigue moviéndose** mientras habla: el reloj de las animaciones corre también durante las frases.

## Visto al montarlo, sin tocar

- **Al llegar, el héroe tapa parte de Brote.** Se para en cuanto entra en su columna, pegado a él, y los dibujos se solapan; si llega por el aire puede taparlo más. Ya pasaba con las cajas, pero ahora se nota. Arreglarlo es parar al héroe unos píxeles antes: cambia una regla y obliga a repetir la grabación del bot.

## Falta de H3

Efectos (los escucha Josem), tarea 8 y consola.

## Decisiones que necesito

1. **¿Se deja Brote como está o el héroe se para antes?** Es para Josem al verlo. Mi propuesta: parar unos 8 px antes.

## Anexo: lanzador y copia a la SD

Responde a: 283213d

- **Hecho:** el lanzador es `port/Rebe Bross.sh` (D23) y las instrucciones de copia del juego están en `port/README.md`. Prueba nueva, vista fallar: 148 de 148. La copia de `export/nivel1/ports/` ya tiene el nombre nuevo.
- **Brote:** sin tocar.
- **Gasto:** 0.
- **Decisiones que necesito:** cambiar en `## Comandos` de `CLAUDE.md` las dos líneas que aún dicen `RebeBros.sh`. No lo toco sin el «sí» de Josem. Hasta entonces, el `cp` de esa sección falla.
- **Queda de la tarea 8:** el paquete final, cuando Josem conteste lo de Brote, y la comprobación desde una carpeta vacía.

## Anexo 2: el final, como lo pide Josem

Responde a: 6c0458c

- **El héroe se para antes:** `distancia_brote` = 0,5 tiles en `parametros.tres`. La grabación del bot se ha repetido con el mismo guion: `fin=true cosas=3`, 89,4 s. Brote ya se ve entero (`H2-brote.png`).
- **Brote escribe y habla:** 30 letras por segundo, sin moverse de sitio; una sílaba cada 2 letras en todas las frases, con el tono entre 230 y 380 Hz; B completa y calla, y con la frase entera pasa. En pausa, nada. `brote.wav` es ahora una sola sílaba; `sonidos.py --comprobar` pasa. No la he oído.
- **Pruebas:** 157 de 157 (antes 148), vistas fallar sin cada cambio. Ajustadas las que pasaban frases con un solo B, como pedía el encargo.
- **Paquete final (tarea 8):** `export/nivel1/`, con `Rebe Bross.sh`, el `.pck` de 2,8 MB y los dos runtimes. Desde una carpeta vacía corre con `--auto` y sale con 0. Copia a la SD: `port/README.md`.
- **fps en este PC:** 75; el primer tramo, con la carga, 66 (peor fotograma, 192 ms).
- **Gasto:** 0. **Decisiones que necesito:** ninguna.
- **Queda:** que Josem lo oiga, y la prueba en la consola.
