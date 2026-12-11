# Tres propuestas de estilo (16 bits)

Las tres comparten lo técnico: 320×240 lógicos, tiles de 16×16, escala ×2 sin filtrado, fondo con
parallax de 2-3 capas. Cambian proporciones, paleta y tono. La elegida se convierte en `docs/estilo.md`
con sus reglas como datos (paleta en archivo, tamaños, contorno, luz).

## A. «Tarde de domingo» — cálida y clásica

- **Personajes:** 24×32 px, proporción 1:2,5 (cabeza grande pero no chibi). Contorno oscuro de color,
  no negro puro.
- **Paleta:** 32 colores, cálidos (ocres, naranjas, verdes oliva), cielo de atardecer.
- **Mundo:** sitios reconocibles de vuestra vida convertidos en niveles: el barrio, un parque, la
  cocina en grande, el tejado.
- **Pros:** la más legible en la pantalla de 3,5"; la que mejor tolera sprites venidos de Grok.
- **Contras:** la menos llamativa.

## B. «Bolsillo» — chibi y pastel

- **Personajes:** 16×24 px, proporción 1:1,5 (chibi), muy expresivos con pocos píxeles.
- **Paleta:** 24 colores pastel, sin contorno en los fondos y con contorno en lo que se puede tocar.
- **Mundo:** un mundo de juguete: objetos cotidianos gigantes por los que se camina.
- **Pros:** animar es barato (pocos frames, pocos píxeles); muy simpático.
- **Contras:** a ese tamaño cuesta que Rebeca y Josem se parezcan a vosotros; Grok ayuda menos.

## C. «Noche de recreativa» — contraste y neón

- **Personajes:** 32×32 px, más detalle (pelo, ropa, gafas se ven bien).
- **Paleta:** 32 colores, fondos oscuros y acentos saturados (magenta, cian, ámbar).
- **Mundo:** una ciudad de noche, azoteas, luces, un salón recreativo como nivel final.
- **Pros:** la que más se luce en la pantalla IPS; los personajes se parecen más.
- **Contras:** más píxeles por frame = más trabajo de limpieza tras Grok; riesgo de fondos que
  compiten con el personaje.

## Mi recomendación

**A**, con el tamaño de personaje de C si las caras no se reconocen a 24×32. Es la que mejor casa con
el pilar «Somos nosotros» (niveles hechos de vuestros sitios) y la que menos sufre al convertir
imágenes de Grok a pixel art.
