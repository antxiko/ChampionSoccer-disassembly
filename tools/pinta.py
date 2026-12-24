#!/usr/bin/env python3
"""Las pantallas de Champion Soccer dibujadas desde la ROM: cada metodo hace lo que la rutina de esa direccion y pinta en una VRAM propia.

El cartucho no se ejecuta aqui. Quien llama da lo que en el juego son variables (donde esta cada jugador, la vista, los sprites).
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

B, b = F.B, F.b
CAMPO = F.campo()


class Pintor:
    def __init__(self):
        self.v = bytearray(0x4000)
        self.r = bytearray(8)
        self.copia = bytearray(32 * 22)                                # 0xE065: las filas 2 a 23

    # ------------------------------------------------------------ lo basico
    def pon(self, d, datos):
        self.v[d:d + len(datos)] = datos

    def bloque(self, fila, col, d, cols, filas=1):
        """0x4FFC, en la copia: filas de la pantalla, de la 2 a la 23"""
        for i in range(filas):
            o = 32 * (fila - 2 + i) + col
            self.copia[o:o + cols] = B(d + cols * i, cols)

    def texto(self, nombre, fila, col):
        self.bloque(fila, col, *F.TEXTOS[nombre])

    # ------------------------------------------------------------ juegos de graficos
    def prepara(self):
        """0x500E"""
        self.r[:] = bytes(F.REGISTROS)
        self.v[:] = bytes(0x4000)

    def graficos(self):
        """0x5090: los mismos 256 caracteres en los tres tercios"""
        for t in (0, 0x0800, 0x1000):
            self.pon(t, B(0x66A0, 0x0800))
            self.pon(0x2000 + t, B(0x6EA0, 0x0800))

    def portero_con_balon(self):
        """0x537A"""
        self.pon(0x1388, B(0x5880, 0x60))
        self.pon(0x3388, B(0x5940, 0x60))
        for t in (0, 0x0800):
            self.pon(0x0628 + t, B(0x58E0, 0x60))
            self.pon(0x2628 + t, B(0x59A0, 0x60))

    # ------------------------------------------------------------ pantallas
    def titulo(self):
        """0x4079"""
        self.pon(0x3800, bytes([0xD1]) * 0x300)
        self.graficos()
        self.pon(0x0000, B(0x78C0, 0x3A0))
        self.pon(0x2000, B(0x7C60, 0x3A0))
        self.pon(0x1800, B(0x76A0, 0x220))
        self.copia[:] = bytes([0xD1]) * len(self.copia)
        self.bloque(3, 8, 0x5616, 17, 5)
        for n, f, c in (("uno", 9, 4), ("dos", 14, 4), ("original", 20, 2), ("version", 23, 2)):
            self.texto(n, f, c)

    def nivel(self):
        """0x418B"""
        self.pon(0x3800, bytes([0xD1]) * 0x40)
        self.copia[:] = bytes([0xD1]) * len(self.copia)
        for n, f, c in (("nivel", 5, 10), ("amateur", 10, 8), ("semi", 12, 8), ("profesional", 14, 8)):
            self.texto(n, f, c)

    def marcador(self):
        """0x4126 a 0x4132"""
        self.graficos()
        self.pon(0x3800, B(0x5833, 0x40))

    def cifras(self, d, a):
        """0x53BE: dos cifras decimales que acaban en la casilla d"""
        self.v[d], self.v[d - 1] = a & 15, a >> 4

    def campo(self, vista, fichas):
        """0x438F. fichas: las doce de 0xE333, (fila, columna, dibujo)"""
        for i in range(22):
            self.copia[32 * i:32 * i + 32] = bytes(CAMPO[vista + i])
        orden = fichas if fichas[6][0] > fichas[0][0] else fichas[6:] + fichas[:6]
        for f, c, d in orden:
            t, y = F.dibujo(d), f - vista
            for i in range(3):
                if 0 <= y + i < 22:
                    o = 32 * (y + i) + c
                    self.copia[o:o + 2] = t[2 * i:2 * i + 2]

    def sube(self, sprites):
        """0x5074: la copia y los 21 bytes de 0xE375"""
        self.pon(0x3840, self.copia)
        self.pon(0x1C00, sprites)

    # ------------------------------------------------------------ lo que se ve
    def indices(self, sprites=True):
        import ctypes as ct
        import maquina
        o = (ct.c_uint8 * (256 * 192))()
        maquina.biblioteca().pantalla_de(o, bytes(self.v), bytes(self.r), int(sprites))
        return bytes(o)

    def imagen(self, sprites=True):
        import maquina
        return maquina.imagen(self.indices(sprites))
