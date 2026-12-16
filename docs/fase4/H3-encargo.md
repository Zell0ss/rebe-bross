Responde a: c6e128c

# Fase 4, H3: encargo

Ya está lo que faltaba: el mapa del nivel 3 (`niveles/N3.txt` y `docs/diseno/niveles/N3.md`, aprobados por Josem), D26 (empezar de cero) y los finales de los niveles 1 y 2. Haz las tareas 9, 10 y 11 de `docs/fase4/PLAN.md` con lo que sigue. Esto manda sobre el plan donde no coincidan.

## Tarea 9: el guardado

`nucleo/guardado.gd`, `class_name Guardado`, sin nodos:

| Qué | Contrato |
|---|---|
| `var acabado: int` | El último nivel acabado: 0 (ninguno) a 3 |
| `var cogidas: Dictionary` | Nivel (1, 2, 3) → `Array[bool]`, en el orden de `mapa.cosas` |
| `var errores: PackedStringArray` | Vacío si se leyó bien o no había fichero |
| `static func leer(ruta: String) -> Guardado` | Sin fichero: vacío, sin errores. Roto: vacío, con su error, y se avisa en el registro |
| `func apuntar(nivel: int, cogidas_del_nivel: Array[bool]) -> void` | `acabado` es el mayor de los dos. Las cosas se suman: lo recogido una vez se queda |
| `func escribir(ruta: String) -> Error` | Con `ConfigFile` |
| `static func borrar(ruta: String) -> void` | Para «Empezar de cero» |

En el juego la ruta es `user://partida.cfg`. **Las pruebas solo usan rutas temporales**, nunca esa.

## Tarea 10: de un nivel al siguiente

- **Orden:** N1 → N2 → N3. Al acabar un nivel se guarda. En la pantalla final («¡Bien hecho!» y «Sigue: …»), B lleva al nivel siguiente, no repite el mismo.
- **La portada, según D26.** Sin guardado, como ahora. Con guardado: «Seguir» y «Empezar de cero», elegidos con la cruceta y A.
  - «Seguir» abre el nivel `acabado + 1`. Si ya se acabó el juego (`acabado == 3`), abre el nivel 3.
  - «Empezar de cero» pregunta «¿Seguro? Se borra lo guardado». A borra y abre el nivel 1; B vuelve atrás sin borrar nada.
- Los textos ya están: `N1-textos.txt` y `N2-textos.txt`. No los cambies.

## Tarea 11: el nivel 3 y el final

- `escenas/nivel3.tscn` con `niveles/N3.txt` y los textos de `niveles/cebolla-textos.txt`. El nivel 3 no tiene cosas perdidas.
- **La mazmorra** enseña, alrededor de los sobrinos, las cosas de los niveles 1 y 2 que diga el guardado (hasta seis). Las pones donde quepan y con cajas hasta H4: el sitio exacto lo dirán los dibujos.
- Después de los sobrinos: «FIN» y la portada. Los nombres los decide Josem; hasta entonces, no salen.
- **Bot:** `pruebas/recorridos/N3.guion` y su grabación, con `fin=true cosas=0`. Y una prueba que encadene los tres niveles, con el guardado en una ruta temporal: después de cada nivel, `acabado` sube y las cosas se suman; en la mazmorra salen seis.

## Pruebas pedidas

- Guardado: escribir y leer da lo mismo; sin fichero, vacío y sin errores; un fichero roto da vacío y su error; `apuntar` no baja `acabado` ni pierde cosas.
- Portada: sin guardado no hay menú; «Empezar de cero» y B no borra; A sí borra y abre el nivel 1; «Seguir» abre el nivel que toca.
- Las tres grabaciones de antes salen iguales. Si el claudesigner cambia el N3 (ver su `## Viabilidad`), solo se regraba el N3.

## Para el programador

Responde a: c6e128c

1. Empieza H3 por la tarea 9. Prueba primero, código después.
2. La comprobación del guardado en la consola (que siga ahí al apagarla) se hace con la consola, en H4. No la cuentes como pendiente tuya.
3. Para en H3: informe, y Josem juega el juego entero en el PC.

## Anexo: la intro (tarea 10b)

Responde a: 50c7dd7

Josem aprobó la intro: `docs/diseno/intro.md`. Va en H3, con cajas, junto a la portada.

- `escenas/intro.gd` (y su `.tscn`) y el guion en `mundo/intro.cfg`. Una sección por personaje (`rebeca`, `josem`, `sobrino1`, `sobrino2`), cada una con `pasos`: lista de `[segundo, x, animacion, mira]`, con `mira` 1 o -1. Un paso de salto lleva además su alto en tiles. Entre dos pasos, x va en línea recta; y es el suelo, salvo en los saltos (parábola). El fundido a negro, con su segundo, en una sección `[escena]`.
- Sale al elegir «Empezar» o «Empezar de cero». Con «Seguir», no. Al acabar, o con A o Start, empieza el nivel 1. **Solo salta la intro una pulsación que empiece durante ella:** la A de «¿Seguro?» no cuenta.
- Sin `andar` dibujado, `correr` a la mitad de velocidad.

**Pruebas pedidas:** el guion se lee sin errores y dura como mucho 12 s. En el segundo 0 y en el último, cada uno está donde dice el guion. Si A ya estaba pulsada al empezar, no se salta; una pulsación nueva sí. «Seguir» no la enseña.

## Para el programador

Responde a: 50c7dd7

1. Añade la tarea 10b a H3, después de la 10.
2. El nivel 3 ha cambiado (`47d92dd`: el muro mide 6). Usa ese mapa para el bot del N3.
