"""Efectos provisionales del gimnasio, generados por código (docs/diseno/sonidos.md).

    python herramientas/sonidos.py              escribe sonidos/<evento>.wav
    python herramientas/sonidos.py --comprobar  sale con 1 si alguno falta, es largo o su volumen se aparta
"""
import array
import math
import random
import sys
import wave
from pathlib import Path

CARPETA = Path(__file__).resolve().parent.parent / "sonidos"
FRECUENCIA = 22050          # muestras por segundo
PICO_DB = -6.0              # dBFS
MARGEN_DB = 1.0
DURACION_MAXIMA = 0.5       # segundos
TOPE = 32767


def tono(desde, hasta, segundos, armonicos=(1.0,), ataque=0.005):
    """Nota que se desliza de una frecuencia a otra y se apaga."""
    total = int(segundos * FRECUENCIA)
    fase, muestras = 0.0, []
    for i in range(total):
        t = i / total
        fase += 2 * math.pi * desde * (hasta / desde) ** t / FRECUENCIA
        volumen = min(i / FRECUENCIA / ataque, 1.0) * (1 - t) ** 2
        muestras.append(volumen * sum(a * math.sin(fase * (n + 1)) for n, a in enumerate(armonicos)))
    return muestras


def ruido(segundos, suavidad, azar, caida=2.0):
    """Ruido que se apaga. `suavidad` de 0 (áspero) a 1 (sordo)."""
    total = int(segundos * FRECUENCIA)
    valor, muestras = 0.0, []
    for i in range(total):
        valor = suavidad * valor + (1 - suavidad) * azar.uniform(-1, 1)
        muestras.append(valor * (1 - i / total) ** caida)
    return muestras


def a_pico(muestras, pico):
    mayor = max(abs(m) for m in muestras)
    return [m * pico / mayor for m in muestras]


def mezcla(*pistas):
    """Suma pistas. Cada una es (segundo en que entra, volumen, muestras)."""
    total = max(int(inicio * FRECUENCIA) + len(m) for inicio, _, m in pistas)
    salida = [0.0] * total
    for inicio, volumen, muestras in pistas:
        desde = int(inicio * FRECUENCIA)
        for i, m in enumerate(a_pico(muestras, volumen)):
            salida[desde + i] += m
    return salida


def salto(agudo=1.0):
    return tono(330 * agudo, 620 * agudo, 0.12, (1.0, 0.15))


def carga():
    azar = random.Random(1)
    return mezcla((0, 1.0, tono(130, 60, 0.28, (1.0, 0.5, 0.25))), (0, 0.4, ruido(0.22, 0.85, azar)))


def bizcocho():
    azar = random.Random(2)
    migas = [(0.05 + 0.035 * i, 0.35 - 0.05 * i, ruido(0.03, 0.5, azar)) for i in range(5)]
    return mezcla((0, 1.0, ruido(0.14, 0.93, azar)), *migas)


def croissant():
    azar = random.Random(3)
    return mezcla(*[(0.022 * i, 1.0 - 0.12 * i, ruido(0.02, 0.1, azar, 3.0)) for i in range(6)])


def cambio(primera, segunda):
    return mezcla((0, 0.8, tono(primera, primera, 0.06, (1.0, 0.2))), (0.05, 1.0, tono(segunda, segunda, 0.09, (1.0, 0.2))))


def golpe():
    return mezcla((0, 1.0, tono(440, 300, 0.14, (1.0, 0.0, 0.3))), (0.13, 0.9, tono(290, 170, 0.22, (1.0, 0.0, 0.3))))


def caramelo():
    azar = random.Random(4)
    return mezcla((0, 1.0, tono(260, 70, 0.38, (1.0, 0.4), ataque=0.03)), (0.02, 0.35, ruido(0.3, 0.95, azar)))


def banco():
    return mezcla((0, 0.9, tono(523, 523, 0.14, (1.0, 0.2))), (0.11, 1.0, tono(784, 784, 0.24, (1.0, 0.2))))


def cosa():
    notas = (659, 880, 1319)
    return mezcla(*[(0.045 * i, 0.8 + 0.1 * i, tono(f, f, 0.12, (1.0, 0.15))) for i, f in enumerate(notas)])


def brote():
    """Una sílaba. El juego la repite mientras Brote escribe, cambiando el tono (voz_base_hz en escenas/nivel.gd)."""
    return tono(300, 330, 0.06, (1.0, 0.6, 0.4))


def tarta_cae():
    azar = random.Random(6)
    return mezcla((0, 1.0, tono(150, 55, 0.2, (1.0, 0.3))), (0, 0.5, ruido(0.12, 0.92, azar)))


def empuje():
    azar = random.Random(7)
    return mezcla((0, 1.0, ruido(0.3, 0.88, azar, 0.6)), (0, 0.4, tono(90, 80, 0.3, (1.0, 0.7))))


def aviso():
    """Dos notas bajas que suben: algo se prepara."""
    return mezcla((0, 0.8, tono(220, 220, 0.09, (1.0, 0.3))), (0.1, 1.0, tono(330, 330, 0.14, (1.0, 0.3))))


def ataque():
    azar = random.Random(8)
    return mezcla((0, 1.0, tono(200, 70, 0.3, (1.0, 0.5, 0.3), ataque=0.02)), (0, 0.5, ruido(0.28, 0.8, azar, 1.0)))


def capa():
    azar = random.Random(9)
    return mezcla((0, 1.0, ruido(0.1, 0.4, azar, 3.0)), (0.04, 0.9, tono(520, 260, 0.2, (1.0, 0.2))))


def paraguas():
    notas = (392, 587)
    return mezcla(*[(0.06 * i, 0.8 + 0.2 * i, tono(f, f, 0.12, (1.0, 0.25))) for i, f in enumerate(notas)])


def paraguas_roto():
    azar = random.Random(10)
    return mezcla((0, 1.0, tono(700, 250, 0.16, (1.0, 0.0, 0.3))), (0, 0.4, ruido(0.12, 0.6, azar, 2.0)))


def donut():
    """Un boing blando: se hunde y devuelve."""
    return mezcla((0, 1.0, tono(420, 210, 0.08, (1.0, 0.25))), (0.07, 0.9, tono(230, 560, 0.16, (1.0, 0.2))))


def hojaldre_tiembla():
    """Cuatro crujidos secos y bajos de volumen que se aprietan: avisa."""
    azar = random.Random(11)
    return mezcla(*[(t, 0.55 + 0.15 * i, ruido(0.025, 0.25, azar, 3.0)) for i, t in enumerate((0, 0.12, 0.21, 0.28))])


def hojaldre_cae():
    """Se rompe en láminas: un crujido y migas cada vez más graves."""
    azar = random.Random(12)
    migas = [(0.04 + 0.05 * i, 0.6 - 0.1 * i, ruido(0.05, 0.5 + 0.08 * i, azar)) for i in range(5)]
    return mezcla((0, 1.0, ruido(0.07, 0.2, azar, 3.0)), *migas)


SONIDOS = {
    "donut": donut,
    "hojaldre_tiembla": hojaldre_tiembla,
    "hojaldre_cae": hojaldre_cae,
    "salto": salto,
    "salto_doble": lambda: salto(1.5),
    "carga": carga,
    "bizcocho": bizcocho,
    "cambio_rebeca": lambda: cambio(660, 880),
    "cambio_josem": lambda: cambio(440, 330),
    "golpe": golpe,
    "croissant": croissant,
    "caramelo": caramelo,
    "banco": banco,
    "cosa": cosa,
    "brote": brote,
    "tarta_cae": tarta_cae,
    "empuje": empuje,
    "aviso": aviso,
    "ataque": ataque,
    "capa": capa,
    "paraguas": paraguas,
    "paraguas_roto": paraguas_roto,
}


def escribir():
    CARPETA.mkdir(exist_ok=True)
    for nombre, generar in SONIDOS.items():
        muestras = a_pico(generar(), 10 ** (PICO_DB / 20) * TOPE)
        datos = array.array("h", (round(m) for m in muestras))
        if sys.byteorder == "big":
            datos.byteswap()
        with wave.open(str(CARPETA / f"{nombre}.wav"), "wb") as w:
            w.setparams((1, 2, FRECUENCIA, 0, "NONE", ""))
            w.writeframes(datos.tobytes())


def fallos_de(ruta):
    if not ruta.exists():
        return ["falta"]
    with wave.open(str(ruta), "rb") as w:
        formato = (w.getnchannels(), w.getsampwidth(), w.getframerate())
        segundos = w.getnframes() / w.getframerate()
        datos = array.array("h", w.readframes(w.getnframes())) if formato[1] == 2 else array.array("h")
    if sys.byteorder == "big":
        datos.byteswap()
    pico = max((abs(d) for d in datos), default=0)
    db = 20 * math.log10(pico / TOPE) if pico else -math.inf
    print(f"{ruta.name:20} {segundos:5.2f} s  {db:6.1f} dBFS")
    fallos = []
    if formato != (1, 2, FRECUENCIA):
        fallos.append(f"formato {formato}")
    if segundos > DURACION_MAXIMA:
        fallos.append(f"dura {segundos:.2f} s")
    if abs(db - PICO_DB) > MARGEN_DB:
        fallos.append(f"pico a {db:.1f} dBFS")
    return fallos


def comprobar():
    mal = 0
    for nombre in SONIDOS:
        for fallo in fallos_de(CARPETA / f"{nombre}.wav"):
            print(f"MAL {nombre}: {fallo}")
            mal += 1
    return 1 if mal else 0


if __name__ == "__main__":
    if sys.argv[1:] == ["--comprobar"]:
        sys.exit(comprobar())
    if sys.argv[1:]:
        sys.exit(__doc__)
    escribir()
