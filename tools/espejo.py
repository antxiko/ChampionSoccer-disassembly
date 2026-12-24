#!/usr/bin/env python3
"""Un partido pintado desde la ROM: el cartucho corre en nuestra maquina y se para en las rutinas que pintan; aqui se repite lo mismo con
los datos de la ROM en otra VRAM (tools/pinta.py). Las dos se comparan en cada cuadro: `distintos` cuenta los bytes que no coinciden.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maquina as M  # noqa: E402
from pinta import Pintor  # noqa: E402

CUADRO = 0x508C                                                        # la copia y los sprites acaban de subir


class Espejo:
    def __init__(self, m):
        self.m, self.p, self.distintos, self.mirados, self.al_cuadro = m, Pintor(), 0, 0, None
        self.p.v[:], self.p.r[:], self.p.copia[:] = bytes(m.vram), bytes(m.vr), bytes(m.mem[0xE065:0xE065 + 704])
        self.q = {0x4087: self.p.titulo, 0x4195: self.p.nivel, 0x4129: self.p.marcador, 0x4FF1: self.registro, 0x43A1: self.campo, 0x5226: self.rotulo,
                  0x4507: lambda: self.p.texto("prorroga", 11, 11), 0x5090: self.p.graficos, 0x537A: self.p.portero_con_balon, 0x53BE: self.cifras,
                  0x44D4: self.minutos, 0x4574: self.minutos, CUADRO: self.cuadro}

    def hasta(self, *dirs, tope=40000):
        """Corre pintando hasta una de esas direcciones."""
        m, para = self.m, tuple(self.q) + tuple(d for d in dirs if d not in self.q)
        fin = m.cuadro + tope
        while m.cuadro < fin:
            d = m.hasta(*para, tope=fin - m.cuadro)
            if d is None:
                return None
            if d in self.q:
                self.q[d]()
            if d in dirs:
                return d
        return None

    def cuadros(self, n):
        for _ in range(n):
            assert self.hasta(CUADRO)

    def cuadro(self):
        m = self.m
        self.p.sube(bytes(m.mem[0xE375:0xE38A]))
        self.mirados += 1
        a, b = bytes(m.vram), bytes(self.p.v)
        if a != b:
            self.distintos += sum(x != y for x, y in zip(a, b))
        self.distintos += bytes(m.vr) != bytes(self.p.r)
        if self.al_cuadro:
            self.al_cuadro(self)

    def registro(self):
        self.p.r[self.m.z.l & 7] = self.m.z.b

    def campo(self):
        t = bytes(self.m.mem[0xE333:0xE333 + 36])
        self.p.campo(self.m.mem[0xE374], [tuple(t[3 * i:3 * i + 3]) for i in range(12)])

    def rotulo(self):
        self.p.bloque(11, 11, self.m.z.h << 8 | self.m.z.l, 11)

    def cifras(self):
        self.p.cifras(self.m.z.h << 8 | self.m.z.l, self.m.z.a)

    def minutos(self):
        self.p.v[self.m.z.h << 8 | self.m.z.l] = self.m.z.a


def arranca(rom=None):
    m = M.Maquina(rom)
    m.enciende()
    e = Espejo(m)
    e.p.prepara()
    return e
