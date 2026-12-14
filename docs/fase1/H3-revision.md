# H3: la consola — revisión del informe parcial

Responde a: 9080116 (H3-informe, parcial)

## 1. Resultado: **la preparación está aprobada con un retoque; H3 sigue abierto**

Falta todo lo que pide la consola: rendimiento, botones y lanzador.

## 2. Qué he comprobado

- **El retoque de H2** (`capturas/H2-llano.png`): ahora sí se nota el avance. H2 queda a la espera de que juegue Josem.
- **Pruebas:** 59 de 59 en una copia limpia.
- **El `.pck`:** lo he exportado de cero y lo he arrancado desde una carpeta vacía, y también el de `export/gimnasio/`. Los dos dan `avance=130` y salen con 0. Lleva mapa, paleta, números y los ocho sonidos, y no lleva GUT ni las pruebas. Se cuela `.gutconfig.json`, que no molesta.
- **`port/RebeBros.sh`:** solo cambia nombres respecto al del smoke test, y la copia de `export/` es igual. Sin la consola no se puede saber más.

## 3. Hallazgos

| # | Qué | De quién es |
|---|---|---|
| 1 | El informe de fps suma el `delta` de `_process`, y Godot lo suaviza por defecto cuando hay sincronización vertical. Puede esconder tirones justo en la medida que decide H3. El smoke test mide con `Time.get_ticks_usec()`, y las dos cifras deben poder compararse | Programador, menor. El plan tampoco lo decía |
| 2 | Start+Select pausa o reinicia antes de salir. En el gimnasio da igual; queda apuntado para el plan del nivel | Plan (arquitecto) |

**Sobre la desviación:** escribir los fps en el registro está bien, y hacía falta.

## Para el programador

Responde a: 9080116 (H3-informe, parcial)

1. Mide los fps y el peor fotograma con `Time.get_ticks_usec()`, como en `pruebas/smoke/smoke.gd`. De paso, añade `.gutconfig.json` a `exclude_filter`. Vuelve a exportar a `export/gimnasio/`. Basta el commit, sin informe nuevo.
2. **Después, espera.** Lo siguiente llega de Josem: los cambios que pida al jugar, que van delante, o el `log.txt` de la prueba técnica.
3. Con la consola, sigue `## Pendiente de la consola` de tu informe, en ese orden, y cierra H3 con un anexo.
