Responde a: 92d0bf2

# Fase 3, H3: informe parcial (lo adelantado)

El juego abre ya en la portada, con su música, y el nivel suena. Probado en el PC con `jugar.bat`; en la consola no, porque no ha llegado. H3 no está cerrado.

## Hecho

| Tarea | Qué queda |
|---|---|
| 6. Música | A (`musica/flowerbed-fields.ogg`) en el nivel, en bucle. No se reinicia al perder los corazones, baja en pausa y se calla en el «Continuará...» |
| 7. Portada | `escenas/juego.tscn` es la escena principal: nombre «Rebe Bross», fondo en marcha, los dos corriendo y B en bucle. B empieza; después del «Continuará...» se vuelve. Con `--auto` no sale. `config/name`, «Rebe Bross» |

**Sin tirón entre portada y nivel:** se cargan a la vez al abrir.

**Volumen,** en parámetros de la escena: A a -10 dB (en pausa, -20) y B a -2 dB. Quedan las dos en unos -32 dB de media, frente a los -15 a -22 de los efectos.

**Unión de los bucles,** medida sobre el sonido decodificado. No la he oído.

| Canción | Silencio al empezar y al acabar | Salto entre la última muestra y la primera | Lectura |
|---|---|---|---|
| A | 0 y 0 ms | 0,049 (dentro de la pieza llega a 0,283) | No debería notarse |
| B | 0 y 264 ms | 0,000 | El silencio es como los que tiene dentro (266 ms): una pausa de la pieza |

**Pruebas:** 139 de 139 (antes 132), siete nuevas en `test_portada.gd`. Una cazó que al volver a la portada el nivel arrancaba otra vez su música. El bot no se ha repetido: no cambian ni las reglas, ni el mapa, ni los números, y su prueba sigue pasando.

**Paquete:** `export/nivel1/`, 2,8 MB (antes 204 KB, sin música). La C y las candidatas no van. Desde una carpeta vacía corre con `--auto` sin avisos.

**Captura:** `docs/fase3/capturas/H3-portada.png`.

## Gasto

0.

## Desviaciones

1. Con `--auto` no suena la música: al salir con ella sonando, Godot escribía un aviso de recursos sin liberar.
2. Cambiada mi prueba de la escena principal (`test_escena.gd`), que ya no es el nivel.

## Falta de H3

- **Josem:** escuchar los 14 efectos y decir cuáles cambiar.
- **Tarea 8** (paquete final y `Rebe Bross.sh`): cuando esté H2.
- **Consola.** Al salir en la consola con Start+Select puede que Godot escriba en el registro el aviso de la desviación 1; no afecta al juego.

## Decisiones que necesito

Ninguna.

## Para Josem

Los ocho dibujos de H2 han pasado el filtro del claudesigner y esperan tu visto bueno en su ventana. Sin eso no puedo montarlos.

## Anexo: el título dibujado (2026-12-15)

Responde a: 62e70d1

**Hecho.** El dibujo aprobado (`sprites/portada/titulo_portada.png`) sustituye a la letra lisa, en (48, 27). Si falta, sale la letra de antes. Dos pruebas nuevas, que fallaban antes del cambio; 159/159. Paquete de `export/nivel1/` rehecho y arrancado con `--auto` desde una carpeta vacía. Captura: `capturas/H3-titulo.png`.

**Gasto.** Ninguno.

**Desviaciones.** Ninguna.

**Decisiones que necesito.** Ninguna.
