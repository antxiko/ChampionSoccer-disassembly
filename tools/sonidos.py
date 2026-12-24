#!/usr/bin/env python3
"""Las musicas y los sonidos, sacados ejecutando el motor del cartucho: se deja el numero en 0xE000 y se llama a 0x5A00 sesenta veces por
segundo. Lo que escribe en el PSG va a tools/psg_sintesis.py.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from bios import Msx  # noqa: E402

PIEZAS = [("musica_salida", 0x86), ("fx_gol", 0x81), ("musica_final", 0x87), ("fx_silbato", 0x82), ("fx_pasos", 0x83), ("fx_raso", 0x84),
          ("fx_pase_alto", 0x85), ("fx_portero", 0x88), ("fx_banda", 0x89)]
MOTOR, PEDIDO, VOCES, FICHA = 0x5A00, 0xE000, 0xE004, 0x16


class Motor(Msx):
    def __init__(self):
        super().__init__(F.ROM, 0x4000)
        self.escr = []
        self.mem[PEDIDO] = 0x80

    def _bios(self):
        if self.pc == 0x0093:
            self.escr.append((self.a & 15, self.e))
        super()._bios()

    def cuadro(self):
        self.escr = []
        self.llama(MOTOR)
        return self.escr

    def suena(self):
        return self.mem[PEDIDO] != 0x80 or any(self.mem[VOCES + FICHA * v] & 0x80 for v in range(4))


def captura(n, tope=6000):
    """Las escrituras en el PSG, cuadro a cuadro, hasta que calla. 0x86 acaba pidiendo el silbato (orden 0x8A) y se oye seguido."""
    m = Motor()
    m.mem[PEDIDO] = n
    out = []
    while m.suena():
        out.append(m.cuadro())
        assert len(out) < tope
    return out


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, d in PIEZAS:
        c = captura(d)
        assert not ps.sonido_mudo(c), n
        print("%-16s 0x%02X %4d cuadros, %.1f s" % (n, d, len(c), len(c) / 60), flush=True)
        ps.a_mp3(ps.sintetiza(c + [[]] * 12, 60, {7: 0xB8}), os.path.join(carpeta, n + ".mp3"), 0)


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "work/web")
