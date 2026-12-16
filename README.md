<div align="center">

<img src="docs/readme/titulo.png" alt="Rebe Bross" width="672">

### Un plataformas 2D original para dos héroes y un solo mando

![Godot 4.7](https://img.shields.io/badge/Godot-4.7-478CBF?logo=godotengine&logoColor=white)
![Resolución 320×240](https://img.shields.io/badge/resolución-320×240_×2-E88A5A)
![Consola RG35XX](https://img.shields.io/badge/consola-RG35XX_2024-553A5C)
![Pruebas GUT](https://img.shields.io/badge/pruebas-GUT_headless-8C9A3E)
![Regalo](https://img.shields.io/badge/hecho_para-Navidad_y_Reyes-CF5240)

<img src="docs/readme/rebe_correr.gif" alt="Rebeca corriendo" height="144">
&nbsp;&nbsp;&nbsp;
<img src="docs/readme/josem_carga.gif" alt="Josem embistiendo" height="144">

</div>

---

## ¿Qué es esto?

**Rebe Bross** es un juego de plataformas hecho como regalo de Navidad, que se termina en Reyes. Rebeca y Josem cruzan el Mundo Dulce persiguiendo a sus dos sobrinos, que se les han escapado. Por el camino van recogiendo las cosas que se les caen.

Se juega en una consola portátil, la **Anbernic RG35XX 2024**, y también en el PC.

Todo es **original**: personajes, enemigos, niveles y dibujos. No es una copia de ningún otro juego.

## Dos héroes, un mando

Llevas a los dos a la vez, pero solo se mueve uno. Se cambia en cualquier momento, incluso en el aire. Cada reto pide al que toca.

| | Rebeca | Josem |
|---|---|---|
| **Salta** | Alto, con **doble salto** (5,3 tiles) | Bajo (3,3 tiles) |
| **Cruza** | Huecos de hasta 9 tiles | Huecos de hasta 5 tiles |
| **Especial** | Rebotar en un enemigo le devuelve el segundo salto | **Embiste**: rompe muros de bizcocho y aparta lo que encuentra |

## Los niveles

1. **El Mundo Dulce.** Suelo de chocolate, ríos de caramelo, croissants que patrullan y Brote, que sabe más de lo que dice.
2. **La puerta de la cebolla.** Hojaldre que cruje y se hunde, donuts con alas y un paraguas que aguanta un golpe.
3. **La siesta de la cebolla.** La pelea contra una cebolla que no es tan mala como parece. Lleva tres días sin dormir.

<div align="center">
<img src="docs/readme/donut.gif" alt="Donut volador" height="96">
&nbsp;&nbsp;&nbsp;&nbsp;
<img src="docs/readme/cebolla_dormida.gif" alt="La cebolla, por fin dormida" height="216">
</div>

## Controles

| Acción | Teclado | Mando del PC | Consola |
|---|---|---|---|
| Moverse | ← → | Cruceta | Cruceta |
| Saltar | Z o Espacio | Botón de abajo | B |
| Embestir (Josem) | X | Botón de la derecha | A |
| Cambiar de héroe | C | Gatillo derecho (RB) | R1 |
| Pausa | Intro | Start | Start |
| Reiniciar (en la sala de pruebas y en la de la cebolla) | R | Back / Select | Select |

## Jugar en el PC

Necesitas [Godot 4.7](https://godotengine.org/) (editor estándar, sin .NET).

```bash
GODOT="/c/Program Files/godot/Godot_v4.7.2-stable_win64_console.exe"   # tu ruta
"$GODOT" --headless --path . --import    # la primera vez, tras clonar
```

En Windows, doble clic en `jugar.bat`: abre la portada, con la partida guardada. Busca Godot en `C:\Program Files\godot\`; si lo tienes en otra carpeta, cambia la ruta dentro del `.bat`.

- `jugar.bat 2` abre el nivel 2.
- `jugar.bat cebolla` abre la sala de la cebolla.
- `jugar.bat gimnasio` abre la sala de pruebas.

## En la consola

El juego se exporta como `.pck` para arm64 y lo arranca **PortMaster** sobre **muOS**, con su runtime de Godot. La copia a la tarjeta SD está paso a paso en [`port/README.md`](port/README.md).

## Cómo está hecho

- **Motor:** Godot 4.7, renderer *Compatibility*. Resolución lógica de 320×240, escalada ×2 sin filtrado.
- **Simulación propia** en `nucleo/`: determinista, con semilla por sistema y sin `randf()` global.
- **La obra son datos:**
  - los niveles, en ASCII (`niveles/*.txt`);
  - la física, en `mundo/parametros.tres`;
  - la paleta de 32 colores, en `mundo/paleta.hex`;
  - las animaciones, en `mundo/animaciones.cfg`.
- **Pruebas** con [GUT](https://github.com/bitwes/Gut), en modo headless. Un bot recorre cada nivel siguiendo un guion, y su partida grabada se vuelve a jugar como prueba.
- **Hecho a cuatro roles:** diseño, arquitectura, código y arte. Josem aprueba cada paso y juega en la consola. El flujo está en [`docs/flujo.md`](docs/flujo.md) y las decisiones, en [`docs/decisiones.md`](docs/decisiones.md).

## Créditos y atribuciones

Personajes, enemigos, niveles, dibujos, textos y efectos de sonido son originales de este proyecto. Los sonidos se generan con [`herramientas/sonidos.py`](herramientas/sonidos.py).

Lo que viene de fuera:

### Música

Todas son **CC0** (dominio público). No es obligatorio citarlas, pero aquí van con nuestro agradecimiento.

| Dónde suena | Tema | Autor | Fuente |
|---|---|---|---|
| Portada | Overworld Theme (versión alternativa) | Louswan | [OpenGameArt](https://opengameart.org/content/overworld-theme-0) |
| Nivel 1 y la intro | Flowerbed Fields (Loop) | Zane Little Music | [OpenGameArt](https://opengameart.org/content/flowerbed-fields-loop) |
| Nivel 2 y el camino del nivel 3 | Children's March Theme | Cleyton Kauffman | [OpenGameArt](https://opengameart.org/content/childrens-march-theme) |
| La pelea de la cebolla | OMG the big bad has awakened | Fupi | [OpenGameArt](https://opengameart.org/content/omg-the-big-bad-has-awakened) |
| La mazmorra y el final | Apple Cider Juiced! | Zane Little Music | [OpenGameArt](https://opengameart.org/content/apple-cider-juiced) |

La licencia de cada tema, con la fecha en que se comprobó, se apunta en [`musica/LICENCIAS.md`](musica/LICENCIAS.md). Los tres temas de Reyes están elegidos, pero aún sin montar: su licencia se confirma en su página al descargarlos.

### Modelos 3D

Los sobrinos parten de muñecos **KayKit** de Kay Lousberg ([kaylousberg.com](https://kaylousberg.com/)), **CC0**. Se llevan a pixel art con nuestra paleta mediante Blender.

### Herramientas

- [Godot Engine](https://godotengine.org/), licencia MIT.
- [GUT](https://github.com/bitwes/Gut), licencia MIT. Va incluido en `addons/gut/`.
- [PortMaster](https://portmaster.games/), para arrancar el juego en la consola.

---

<div align="center">

**FIN**

*...¡nos vemos en Arias Bros!*

</div>
