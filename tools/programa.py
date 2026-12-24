#!/usr/bin/env python3
"""Lo que decide el programa con el balon en los pies, transcrito de 0x4A43 (ataca hacia abajo) y 0x49CE (hacia arriba).

decide() devuelve (direccion, clase): "lleva" es sin botones, "centra" es el boton 2 y "tira" es la rama de 0x4ABD, donde el nivel sortea
con que boton le pega. tests/test_juego.py lo compara con el cartucho en todas las casillas.
"""


def decide(r, c, yo, portero, arriba):
    """r, c: el balon. yo: fila y columna del primero del equipo 1. portero: la columna del portero de abajo, que es la que mira siempre."""
    abs8 = lambda x: x if x >= 0 else -x                               # noqa: E731
    if not arriba:
        if r >= 0x37:
            if c < 0x0B:
                return 2, "centra"
            b = 5 if abs8(portero - c) >= 2 else 4 if c < 0x10 else 6
            return (b, "tira") if c < 0x14 else (8, "centra")
        if c < 0x10 and r - c == 0x2C:
            return 4, "tira"
        if c >= 0x10 and r + c == 0x4A:
            return 6, "tira"
        if (yo[0] - r) & 255 >= 7 or abs8(yo[1] - c) >= 4:
            return 5, "lleva"
        if r < 0x1E:
            return 5, "tira"
        return (4 if c < 0x10 else 6), "lleva"
    if r < 9:
        if c < 0x0B:
            return 4, "centra"
        b = 1 if abs8(portero - c) >= 2 else 2 if c < 0x10 else 8
        return (b, "tira") if c < 0x14 else (6, "centra")
    if c < 0x10 and r + c == 0x14:
        return 2, "tira"
    if c >= 0x10 and c - r == 0x0A:
        return 8, "tira"
    if (r - yo[0]) & 255 >= 8 or abs8(yo[1] - c) >= 4:
        return 1, "lleva"
    if r >= 0x1E:
        return 1, "tira"
    return (2 if c < 0x10 else 8), "lleva"


def boton(nivel, azar):
    """0x4AC1: el boton de la rama "tira"."""
    return 1 if nivel == 1 or azar >= (0x80 if nivel == 2 else 0xF0) else 2


PORTERO = {1: 0x20, 2: 0x40, 3: 0xF0}                                  # 0x4B6A: por debajo de eso, el portero va a un lado al azar


def portero(nivel, azar, balon, col):
    """La direccion en que anda el portero del programa: 3 o 7."""
    if azar < PORTERO[nivel]:
        return 7 if azar & 0x80 else 3
    return 7 if balon < col else 3
