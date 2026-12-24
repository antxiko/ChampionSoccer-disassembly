#!/usr/bin/env python3
"""Juega un partido con las teclas y nada mas, mirando la memoria como quien mira la pantalla. Las reglas salen del listado:

  - basta pisar el balon para llevarlo, y si lo pisan los dos equipos manda el 1 (0x499F);
  - con el boton 1, cerca de la porteria contraria, sale un tiro raso de veinte casillas, dos cada cinco cuadros (0x4AE8, 0x4606);
  - el portero anda media casilla cada dos cuadros hacia la columna del balon, sin pasar de la 11 a la 19 (0x4B6A, 0x4B9E): el tiro que se le
    escapa es el que cruza en diagonal, y aqui se calcula antes de darle;
  - las flechas de izquierda y derecha mueven a la vez al portero propio (0x4BF4): al defender, van con el balon.
"""
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos  # noqa: E402
import maquina as M  # noqa: E402

F_LADOS = formatos.B(0x582A, 9)

PASO = {0: (0, 0), 1: (-1, 0), 2: (-1, 1), 3: (0, 1), 4: (1, 1), 5: (1, 0), 6: (1, -1), 7: (0, -1), 8: (-1, -1)}
FLECHAS = {0: (), 1: ("arriba",), 2: ("arriba", "derecha"), 3: ("derecha",), 4: ("abajo", "derecha"), 5: ("abajo",), 6: ("abajo", "izquierda"),
           7: ("izquierda",), 8: ("arriba", "izquierda")}
RUMBO = {v: k for k, v in PASO.items()}


ERRORES = {1: 32, 2: 64, 3: 240}                                       # de 256, las veces que el portero del programa se equivoca (0x4B6A)


def signo(x):
    return (x > 0) - (x < 0)


def _tiro(r, c, d, k, nivel, arriba, az):
    """Un tiro con el portero en la columna k, cuadro a cuadro como en 0x4606, 0x4706 y 0x4B6A: entra o no."""
    dr, dc = PASO[d]
    h, toca, fila = 2 * k, az.random() < .5, 4 if arriba else 58
    for _ in range(10):
        r, c = r + 2 * dr, c + 2 * dc
        if not 2 <= c < 29 or not 1 <= r < 64:
            return 0
        if 12 <= c <= 18 and (r <= 3 if arriba else r >= 61):
            return 1
        for q in range(5):
            y, x = (r * 8 + 3 * q * dr) // 8, (c * 8 + 3 * q * dc) // 8
            if toca:
                a = az.randrange(256)                                  # equivocarse por debajo de 0x80 es ir a la derecha
                p = (-1 if c < h // 2 else 1) if a >= ERRORES[nivel] else 1 if a < 0x80 else -1
                if 0x16 <= h + p < 0x27:
                    h += p
            toca = not toca
            if fila <= y + 1 and y <= fila + 2 and abs(h // 2 - x) < 2:
                return 0
    return 0


_memo = {}


def entra(r, c, d, k, nivel, arriba, n=60):
    """Que parte de los tiros entra."""
    q = (r, c, d, k, nivel, arriba)
    if q not in _memo:
        az = random.Random(1)
        _memo[q] = sum(_tiro(r, c, d, k, nivel, arriba, az) for _ in range(n)) / n
    return _memo[q]


def buenas(nivel, arriba):
    """Las casillas desde las que el tiro entra casi siempre, con el portero donde le toca."""
    return [(r, c) for r in (range(7, 24) if arriba else range(41, 55)) for c in range(4, 28)
            if max(entra(r, c, d, 15 if nivel == 3 else min(19, max(11, c)), nivel, arriba) for d in ((8, 1, 2) if arriba else (6, 5, 4))) >= .9]


class Jugador:
    def __init__(self, m, tira=True, umbral=.5, miedo=8, pase=8):
        self.m, self.pase, self.miedo, self.tira, self.umbral, self.metas = m, pase, miedo, tira, umbral, {}

    def fichas(self):
        t = bytes(self.m.mem[M.FICHAS:M.FICHAS + 36])
        return [(t[3 * i], t[3 * i + 1]) for i in range(12)]

    def teclas(self):
        d, boton = self.piensa()
        return FLECHAS[d] + (("graph",) if boton == 1 else ("espacio",) if boton == 2 else ())

    def pisa(self, f, r, c):
        """La ficha f (2 x 3) pisa el balon (2 x 2) de la casilla (r, c)."""
        return -3 < f[0] - r < 2 and -2 < f[1] - c < 2

    def mascara(self, f, r, c):
        """Los caracteres del balon que pisa la ficha, como los da 0x5165."""
        o = 0
        for y in (r, r + 1):
            for x in (c, c + 1):
                o = o << 1 | (0 <= y - f[0] < 3 and 0 <= x - f[1] < 2)
        return o

    def cerca(self, f, r, c):
        """Lo pisa, o lo pisa en cuanto de un paso."""
        return -4 < f[0] - r < 3 and -3 < f[1] - c < 3

    def libre(self, F, r, c, d, portero):
        """Nadie quieto en el camino, sin contar al portero."""
        dr, dc = PASO[d]
        return not any(self.pisa(f, r + n * dr, c + n * dc) for n in range(3, 12) for i, f in enumerate(F) if i not in (0, 5, 11))

    def piensa(self):
        m = self.m.mem
        F, r, c, va, parte = self.fichas(), m[M.BALON], m[M.BALON + 1], m[M.COMO_VA], m[M.PARTE]
        yo, el, arriba = F[0], F[6], parte != 1
        s = -1 if arriba else 1                                        # hacia donde ataca
        mio, suyo = (5, 11) if arriba else (11, 5)
        # balon parado
        if va == 0 and (c < 2 or c >= 29):
            return RUMBO[s, 1 if c < 2 else -1], 2
        if m[M.MARCAS] & 8 and va == 0 and r in (4, 60) and c in (1, 2, 3, 27, 28, 29) and m[0xE391] and abs(yo[0] - r) < 2:
            return RUMBO[1 if r < 30 else -1, 1 if c < 15 else -1], 2      # del corner, en diagonal hacia el area
        if m[0xE396] >= 0x0F:
            return RUMBO[s, 0], 1
        # donde estara el balon al acabar este cuadro, y donde yo con cada tecla (0x4172: seis jugadores, luego el balon y luego quien lo toca)
        if m[0xE390] == 1:
            n = 1 if va < 3 else 2
            r, c = r + n * PASO[m[M.RUMBO]][0], c + n * PASO[m[M.RUMBO]][1]
        me_toca = m[0xE38E] in (2, 3, 4, 5, 6, 7)
        h, w = m[0xE357], m[0xE358]
        nivel = m[M.NIVEL] if not m[M.MARCAS] & 4 else 1
        q = (nivel, arriba)
        if q not in self.metas:
            self.metas[q] = buenas(nivel, arriba)
        alto = 3 <= va < 0x0B or m[0xE396] > 1

        def falta(r, c):
            """Pasos hasta la casilla de tiro mas cercana."""
            if c < 3 or c > 27:
                return 60
            return min(max(abs(a - r), abs(b - c)) + 2 * max(0, s * (r - a)) + .1 * abs(b - c) for a, b in self.metas[q])

        mejor = (-999, 0, 0)
        for d in range(9):
            a, b = (h + PASO[d][0], w + PASO[d][1]) if me_toca else (h, w)
            f = (a // 2, b // 2)
            if not alto and d and self.mascara(f, r, c) & F_LADOS[d]:
                if self.tira and (r < 26 if arriba else r >= 40) and PASO[d][0] == s and self.libre(F, r, c, d, suyo):
                    p = entra(r, c, d, F[suyo][1], nivel, arriba)
                    if p >= self.umbral:
                        mejor = max(mejor, (100 + p, d, 1))
                x, y = r + PASO[d][0], c + PASO[d][1]                  # donde queda tras el empujon
                v = -falta(x + PASO[d][0], y + PASO[d][1])
                for g in F[6:11]:
                    if self.cerca(g, x, y):                            # si lo pisan ellos y no yo, lo pierdo
                        v -= self.miedo if not self.mascara(f, x, y) else self.miedo / 4
                # pase alto desde el medio: dieciocho casillas por el aire, sin que lo toque nadie (0x5174)
                if self.pase and 26 <= r < 40 and PASO[d][0] == s:
                    x, y = r + 18 * s, c + 18 * PASO[d][1]
                    if 3 <= y <= 27 and falta(x, y) < self.pase:
                        mejor = max(mejor, (40 - falta(x, y), d, 1))
                if s * (r - 31) < -14:                                 # en su area no juega: pelotazo por alto
                    if PASO[d][0] == s:
                        mejor = max(mejor, (50 - abs(c + 12 * PASO[d][1] - 15), d, 1))
                    elif PASO[d][0]:
                        v -= 90
            else:
                v = -falta(r, c) - 3 - .4 * max(abs(a - 2 * r), abs(b - 2 * c)) - .01 * (abs(a - 2 * r) + abs(b - 2 * c))
            mejor = max(mejor, (v, d, 0))
        d, boton = mejor[1:]
        # defendiendo: el portero. Los tiros del programa salen en diagonal hacia el centro (0x4A57, 0x4AB7): se espera ahi
        if not boton and m[M.MARCAS] & 8 and (r > 34 if arriba else r < 30) and not self.mascara(yo, r, c):
            k, dr, dc = F[mio][1], *PASO[m[M.RUMBO]]
            queda = 58 - r if arriba else r - 5
            tiro = va >= 0x0C and dr == -s
            meta = c + dc * queda if tiro else c if queda < 7 else 15
            q = signo(min(18, max(12, meta)) - k)
            if tiro or abs(min(18, max(12, meta)) - k) > 1:
                d = RUMBO[PASO[d][0], q]
        return d, boton


TECLAS_2 = {"arriba": "e", "abajo": "x", "izquierda": "s", "derecha": "f", "espacio": "tab", "graph": "ctrl"}


class Contrario:
    """El jugador 2 con sus teclas: corre al balon y hace con el lo que haria el programa (tools/programa.py)."""

    def __init__(self, m):
        self.m = m

    def teclas(self):
        import programa
        m = self.m.mem
        r, c, f, arriba = m[M.BALON], m[M.BALON + 1], (m[M.FICHAS_2], m[M.FICHAS_2 + 1]), m[M.PARTE] == 1
        if m[M.COMO_VA] == 0 and (c < 2 or c >= 29):                   # saque de banda: boton 2 y hacia dentro
            t = FLECHAS[3 if c < 2 else 7] + ("espacio",)
        elif m[0xE396] >= 0x0F:                                        # la tiene su portero
            t = FLECHAS[1 if arriba else 5] + ("graph",)
        elif -3 < f[0] - r < 2 and -2 < f[1] - c < 2:
            d, que = programa.decide(r, c, (m[M.FICHAS], m[M.FICHAS + 1]), m[0xE343], arriba)
            t = FLECHAS[d] + {"lleva": (), "centra": ("espacio",), "tira": ("graph",)}[que]
        else:
            t = FLECHAS[RUMBO[signo(r + (1 if arriba else -2) - f[0]), signo(c - f[1])]]
        return tuple(TECLAS_2[x] for x in t)


def empieza(m, nivel=3, dos=False):
    """Del titulo al partido. nivel: 3 AMATEUR, 2 SEMI-PROFESSIONAL, 1 PROFESSIONAL."""
    m.cuadros(60)
    m.pulsa("2" if dos else "1")
    if not dos:
        assert m.hasta(0x418B)
        m.pulsa()
        for _ in range(3 - nivel):
            assert m.hasta(0x4261) and m.hasta(0x4261)
            n = m.mem[M.NIVEL]
            m.pulsa("abajo")
            while m.mem[M.NIVEL] == n:
                m.cuadros(1)
            m.pulsa()
        m.cuadros(40)
        assert m.mem[M.NIVEL] == nivel
        m.pulsa("espacio")
    assert m.hasta(0x411D)
    m.pulsa()
