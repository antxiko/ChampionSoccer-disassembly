#!/usr/bin/env python3
"""Que tiros entran contra el portero en PROFESSIONAL: el cartucho ejecutado desde cada casilla, sin nadie en medio.

La escena se prepara escribiendo en la memoria (el balon, los jugadores apartados y el portero en su sitio) y el resto lo hace el juego.
Uso: tiros.py     deja work/tiros.json
"""
import json
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402

SALIDA = os.path.join(RAIZ, "work", "tiros.json")


def prepara(m):
    """La maquina en un partido de PROFESSIONAL; devuelve el punto al que volver."""
    m.enciende()
    J.empieza(m, 1)
    assert m.hasta(0x4112)
    return m.guarda()


def aparta(m, fila):
    for i in range(1, 13):
        if i not in (6, 12):
            for k, v in enumerate((fila, 3 + 2 * i)):
                m.mem[M.FICHAS + 3 * i - 3 + k], m.mem[0xE357 + 2 * i - 2 + k] = v, 2 * v


def goles(m, punto, r, c, d, portero, veces=20):
    """Cuantos entran de `veces`, la mitad con el portero moviendose en los cuadros pares y la otra en los impares."""
    n = 0
    for s in range(veces):
        m.recupera(punto)
        aparta(m, 55)
        m.mem[0xE38E] = 1 if s % 2 else 7
        m.pw(M.AZAR, 257 * 13 * (s // 2) & 0xFFFF)
        m.mem[M.COMO_VA], m.mem[M.BALON], m.mem[M.BALON + 1], m.mem[M.RUMBO], m.mem[0xE390] = 0x11, r, c, d, 1
        m.mem[M.FICHAS + 33], m.mem[M.FICHAS + 34], m.mem[0xE36D], m.mem[0xE36E] = 4, portero, 8, 2 * portero
        m.mem[M.VISTA] = m.mem[0xE373] = 0
        m.z.sp, m.z.pc = 0xE7FF, 0x4112
        n += m.hasta(0x488A, 0x47E0, 0x4E93, 0x46CE, 0x4E18, tope=600) == 0x488A
    return n


def apunta(r, c, d):
    """Sin portero, entraria: a dos casillas por paso pisa las filas 1 a 3 entre las columnas 12 y 18."""
    dc = J.PASO[d][1]
    return any(12 <= c + dc * k <= 18 for k in range(0, r, 2) if 1 <= r - k <= 3)


if __name__ == "__main__":
    m = M.Maquina()
    p = prepara(m)
    t = [(r, c, d, goles(m, p, r, c, d, min(19, max(11, c)))) for r in range(7, 26) for c in range(3, 28) for d in (1, 2, 8) if apunta(r, c, d)]
    with open(SALIDA, "w", encoding="utf-8") as f:
        json.dump([x for x in t if x[3]], f)
    print(len(t), "tiros distintos,", sum(x[3] == 20 for x in t), "entran siempre")
