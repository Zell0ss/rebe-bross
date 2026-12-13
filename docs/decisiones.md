# Decisiones

Formato: **D<n> (fecha) — decisión.** Por qué. Quién.

- **D1 (2026-12-11) — Firmware muOS con PortMaster en la Penny Arcade.** Es el más extendido en la
  RG35XX 2024 y PortMaster corre ports propios. Josem.
- **D2 (2026-12-11) — Motor Godot 4, renderer Compatibility, export `.pck` arm64 lanzado por PortMaster.**
  Ya está instalado en RLyeh con el MCP Toolkit (el agente puede lanzar, simular input y capturar),
  y las escenas son texto. **Condición:** el editor tiene que ir a la misma versión que un runtime
  Godot que exista en PortMaster; si 4.7.2 no existe, se baja el proyecto a la versión que sí.
  Se comprueba en la fase 1. Plan B: LÖVE 11.5. Josem, a propuesta de Claude.
- **D3 (2026-12-11) — Estilo de 16 bits**, resolución lógica 320×240 escalada ×2. Josem.
- **D4 (2026-12-11) — Los sprites de Rebeca y Josem salen de Grok** (Josem los genera desde su
  suscripción) y se normalizan a pixel art con la rutina `docs/rutinas/sprites-con-grok.md`. Josem.
- **D5 (2026-12-11) — Un personaje cada vez, cambio con un botón**; Rebeca doble salto, Josem golpe
  de carga. Josem, a propuesta de Claude.
- **D6 (2026-12-11) — Repo en `D:\data\rebe.bross` con GitHub; dos sesiones de Claude Code:
  arquitecto Opus, programador Sonnet**, según la convención del vault. Josem.
- **D7 (2026-12-13) — Estilo A, «Tarde de domingo»**, con su paleta de 32 colores en `mundo/paleta.hex`
  y las reglas en `docs/estilo.md`. Es la más legible y la que mejor sienta al croissant de prueba. Josem.
- **D8 (2026-12-13) — Smoke test con el editor Godot 4.7.2; si va mal, directos a la 4.3.** Concreta la
  condición de D2: PortMaster no tiene runtime 4.7.2, pero sí 4.7.1 (arm64), y solo cambia el parche.
  Los Godot 4 recientes no arrancan con FRT, sino con **Westonpack** (`weston_pkg_0.2`). Prueba en
  `pruebas/smoke/`. Josem.
- **D9 (2026-12-13) — Dos vías para los sprites, según lo que sean.** Las hojas de Grok fijan el diseño en ambas.
  - **Blender + `normalizar.py`:** enemigos, objetos que giran y plataformas. Da volumen y giros coherentes;
    su punto débil son las caras. Probado con el croissant.
  - **Píxeles por código (Python + Pillow):** Rebeca, Josem y otras personas. A 24×32 la cara ocupa unos
    8 px de ancho y cada uno cuenta; retocar es cambiar una letra. Su punto débil son los volúmenes y las
    vistas giradas. Probado con Rebe corriendo (`sprites/personajes/rebe/dibujar.py`).
  - Los retoques a mano (GIMP o Python) van en script o capa aparte, nunca encima de un PNG generado.
  - Concreta D4: Grok da la referencia de Rebeca y Josem, no los fotogramas. Josem, a propuesta de Claude.
- **D10 (2026-12-13) — Flujo con cuatro roles de Claude** (`docs/flujo.md`): claudesigner, claudquitecto,
  claudcoder y claudartist. El diseño del juego va antes que el arte, hay un gimnasio con cajas para fijar el
  salto y los sprites salen de los niveles ya jugados. Las skills viven en este repo porque son a medida del
  juego. Amplía D6. Josem, a propuesta de los dos.
- **D11 (2026-12-14) — Cerradas las cuatro preguntas abiertas del flujo** (`docs/flujo.md`, §5 y §9). Josem, a propuesta del claudesigner.
  - **Estilo:** el claudesigner filtra y Josem aprueba. Así a Josem no le llegan las versiones fallidas, pero el
    «sí» es suyo, también para cambiar `docs/estilo.md`.
  - **Intentos por sprite:** tres, y cinco para Rebeca, Josem y los sobrinos, porque tienen que reconocerse y la
    cara ocupa unos 8 px. Solo cuentan las hojas que llegan a revisión.
  - **Lotes:** todos los sprites de un reto juntos, para ver si encajan. Rebeca y Josem, primero y aparte.
  - **Música y sonido:** sin quinto rol, que sería mucho para tan poco trabajo. El claudesigner hace la lista, el claudcoder genera y
    monta, y Josem elige de oído. Si hace falta, se buscan sonidos y músicas de fuera, solo CC0 o dominio público.
- **D12 (2026-12-14) — Dos entregas: un nivel para el 25 de diciembre y tres o cuatro en total para Reyes.** Josem.
  Concreta el alcance de `docs/vision.md`. El primer nivel mide cuánto cuesta cada uno y decide si en Reyes son
  tres o cuatro. La consola aún no ha llegado (se espera esta semana), así que la prueba técnica de D8 sigue pendiente.

## Propuestas (sin aprobar)

- **P1 (2026-12-13) — Historia: el rescate de los sobrinos.** Se han llevado a los sobrinos y Rebeca y
  Josem van a buscarlos. Idea de Josem; desarrollo de Claude.
  - **Brote** (`sprites/sketches/brote/`) espera al final de cada nivel y avisa de que ya no están allí,
    con un mensaje propio cada vez, cada vez más sospechoso.
  - **Giro final:** la secuestradora, la cebolla malvada, es la verdadera víctima. Los sobrinos la tienen
    agotada y no quieren volver a casa.
  - **Coleccionable posible:** cosas que los sobrinos pierden por el camino (un calcetín, un cromo, un juguete).
  - **Arte:** las caricaturas de los sobrinos las hace Josem.
  - **Por qué:** da motivo a la aventura y cumple el pilar «Somos nosotros».
  - **Si se aprueba:** pasa a ser una decisión D<n> y cierra el coleccionable pendiente.
- **P2 (2026-12-14) — Escudo en vez de crecer: un paraguas o algo así.** Idea de Josem; desarrollo del claudesigner.
  - Se recoge y aguanta un golpe sin perder corazón; al recibirlo se da la vuelta y sale volando. Lo comparten los dos héroes.
  - **Por qué:** se entiende a la primera y no cambia el tamaño del personaje, así que no toca los huecos ni obliga a redibujarlo.
  - **Fuera:** planear con él, porque le quitaría valor al doble salto de Rebeca.
  - **Por cerrar:** el objeto definitivo. Se desarrolla en `docs/diseno/mecanicas.md`.

## Pendientes

- Tema del mundo y coleccionable.
- Nombre definitivo del juego (provisional: Rebe Bros).

## Rechazado

_(lo que se propuso y no se quiere volver a oír)_

- Estilos B «Bolsillo» y C «Noche de recreativa» (2026-12-13): se eligió el A (D7).
