"""Los formatos de Champion Soccer: donde esta cada cosa en la ROM y como se lee. No ejecuta nada."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "championsoccer.rom"), "rb") as _f:
    ROM = _f.read()


def b(d):
    return ROM[d - 0x4000]


def B(d, n):
    return ROM[d - 0x4000:d - 0x4000 + n]


def W(d):
    return b(d) | b(d + 1) << 8


REGISTROS = list(B(0x5027, 8))[::-1]                                   # la tabla va del registro 7 al 0

# los caracteres del partido: cifras y letras; no hay Q, y donde iria la W hay un guion (0x1F). En el tercio de arriba del titulo si hay W.
LETRAS = "0123456789ABCDEFGHIJKLMNOPRSTUV-XY"
SIGNOS = {0x22: " ", 0x23: "\"", 0x24: "(C) ", 0x25: "S", 0x26: "E", 0x27: "G", 0x28: "A", 0xD1: " ", 0xFF: ":"}


def letra(c):
    return LETRAS[c] if c < len(LETRAS) else SIGNOS.get(c, "<%02X>" % c)


def texto(d, n):
    return "".join(letra(c) for c in B(d, n))


# nombre: (direccion, columnas, filas)
TEXTOS = {"nivel": (0x54CD, 11, 1), "amateur": (0x54D8, 7, 1), "semi": (0x54DF, 17, 1), "profesional": (0x54F0, 12, 1), "final": (0x54FC, 11, 1),
          "prorroga": (0x5507, 12, 2), "primera": (0x551F, 11, 1), "cambio": (0x552A, 11, 1), "segunda": (0x5535, 11, 1), "original": (0x5540, 25, 1),
          "uno": (0x5559, 24, 3), "version": (0x55A1, 29, 1), "dos": (0x55BE, 24, 3), "firma_sin_uso": (0x5606, 16, 1), "marcador": (0x5833, 32, 2)}

VALORES = 0x5678                                                       # 98 bytes que van a 0xE333


def fichas(d=VALORES, n=12):
    """[(fila, columna, dibujo)]"""
    t = B(d, 3 * n)
    return [tuple(t[3 * i:3 * i + 3]) for i in range(n)]


ANCHO, ALTO = 28, 66                                                   # el campo, sin las bandas


def campo():
    """Las 66 filas de 32 caracteres del campo entero, bandas incluidas, como las monta 0x438F."""
    m = [[0x22] * 32 for _ in range(ALTO)]
    for f in m:
        f[2], f[29] = 0xE4, 0xE5
    for f0, n, d in ((0, 11, 0x56EA), (31, 4, 0x6300), (54, 12, 0x6370)):
        for i in range(n):
            m[f0 + i][2:30] = B(d + ANCHO * i, ANCHO)
    return m


def dibujo(n):
    """Los seis caracteres del dibujo n: 2 de ancho y 3 de alto."""
    return B(0x64C0 + 6 * n, 6)


# de quien es cada caracter: (desde, hasta) sin incluir
EQUIPO_1, PORTERO_ABAJO, EQUIPO_2, PORTERO_ARRIBA = (0x29, 0x71), (0x71, 0x7D), (0x7D, 0xC5), (0xC5, 0xD1)

DIRECCION = list(B(0x56DA, 16))
ALTURAS = [tuple(B(0x581E + 4 * i, 4)) for i in range(3)]              # puntos que sube, balon, manchas, sombra
SONIDOS = {b(0x5A45 + i): W(0x5A4E + 2 * i) for i in range(9)}
