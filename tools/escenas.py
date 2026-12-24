#!/usr/bin/env python3
"""Los partidos jugados con las teclas (tools/jugador.py) y los GIF que se cortan de ellos. Cada imagen la pinta tools/pinta.py con los datos
de la ROM y se coteja con la VRAM del cartucho (tools/espejo.py); lo que dura es lo que tardo el MSX, medido en su reloj.

Uso: escenas.py <carpeta> [partida ...]
"""
import os
import pickle
import sys
import zlib

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import espejo as E  # noqa: E402
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402

SUCESOS = {0x411D: "campo", 0x4AE8: "patada", 0x4E18: "banda", 0x4E93: "fondo", 0x4F62: "corner", 0x4F5E: "corner", 0x47D5: "para_abajo", 0x47E0: "para_arriba",
           0x4494: "gol_1", 0x449C: "gol_2", 0x455A: "descanso", 0x44F2: "acaba", 0x4507: "prorroga", 0x452B: "final", 0x418B: "menu", 0x4242: "muestra",
           0x4034: "titulo"}


class Partida:
    """Los cuadros [(reloj, pantalla comprimida)] y los sucesos [(numero de cuadro, nombre, datos)]."""

    def __init__(self):
        self.cuadros, self.sucesos, self.cotejo, self.resultado, self.reloj = [], [], None, None, []

    def pantalla(self, i):
        return zlib.decompress(self.cuadros[i][1])


class Grabadora:
    def __init__(self):
        self.p = Partida()
        self.e = E.arranca()
        self.m = self.e.m
        self.teclas = lambda: ()
        self.e.al_cuadro = self.cuadro

    def cuadro(self, e):
        m = self.m
        self.p.cuadros.append((m.cuadro, zlib.compress(e.p.indices(), 1)))
        self.p.reloj.append((m.mem[M.PARTE], m.mem[M.MINUTOS], m.mem[M.SEGUNDOS], m.mem[M.GOLES_1], m.mem[M.GOLES_2]))
        m.pulsa(*self.teclas())

    def hasta(self, *dirs, tope=400000):
        """Sigue, apuntando los sucesos, hasta una de esas direcciones."""
        m, fin = self.m, self.m.cuadro + tope
        while m.cuadro < fin:
            d = self.e.hasta(*SUCESOS, *[x for x in dirs if x not in SUCESOS], tope=fin - m.cuadro)
            if d in SUCESOS:
                dato = (m.z.b, m.z.c, m.mem[M.MARCAS] >> 3 & 1) if d == 0x4AE8 else None
                self.p.sucesos.append((len(self.p.cuadros), SUCESOS[d], dato, (m.mem[M.BALON], m.mem[M.BALON + 1])))
            if d in dirs or d is None:
                return d

    def acaba(self):
        self.p.cotejo = (self.e.mirados, self.e.distintos)
        self.p.resultado = (self.m.mem[M.GOLES_1], self.m.mem[M.GOLES_2])
        return self.p


def una_tecla(g, t, hasta, cada=8):
    """Aprieta y suelta hasta llegar a esa direccion."""
    n = [0]

    def f():
        n[0] += 1
        return (t,) if n[0] % cada < cada // 2 else ()
    g.teclas = f
    assert g.hasta(hasta)
    g.teclas = lambda: ()


def partido(nivel, espera):
    """Un partido entero para uno. `espera`: cuadros del juego en el titulo antes de tocar nada; cambia el azar."""
    g = Grabadora()
    m = g.m
    for _ in range(espera):
        g.hasta(0x508C)
    j = J.Jugador(m)
    una_tecla(g, "1", 0x418B)
    for _ in range(30):                                                # el menu sale en AMATEUR
        g.hasta(0x508C)
    for _ in range(3 - nivel):
        n = m.mem[M.NIVEL]
        g.teclas = lambda: ("abajo",)
        while m.mem[M.NIVEL] == n:
            g.hasta(0x508C)
        g.teclas = lambda: ()
        for _ in range(12):
            g.hasta(0x508C)
    una_tecla(g, "espacio", 0x411D)
    assert m.mem[M.NIVEL] == nivel
    g.teclas = j.teclas
    assert g.hasta(0x452B) and g.hasta(0x4034)
    p = g.acaba()
    p.resultado = p.reloj[-2][3:]
    return p


def muestra():
    g = Grabadora()
    assert g.hasta(0x4242) and g.hasta(0x4034)
    return g.acaba()


def dos():
    """Dos jugadores, los dos con teclas, hasta el descanso."""
    g = Grabadora()
    una_tecla(g, "2", 0x411D)
    a, b = J.Jugador(g.m), J.Contrario(g.m)
    g.teclas = lambda: a.teclas() + b.teclas()
    assert g.hasta(0x455A)
    for _ in range(200):
        g.hasta(0x508C)
    p = g.acaba()
    return p


PARTIDAS = {"muestra": muestra, "dos": dos, "amateur": lambda: partido(3, 1), "semi": lambda: partido(2, 8), "pro": lambda: partido(1, 8),
            "prorroga": lambda: partido(1, 14)}


def guarda(nombre):
    r = os.path.join(RAIZ, "work", "partida_%s.pkl" % nombre)
    if not os.path.exists(r):
        with open(r, "wb") as h:
            pickle.dump(PARTIDAS[nombre](), h)
    with open(r, "rb") as h:
        return pickle.load(h)


def gif(p, a, b, ruta, escala=2, salta=1):
    """Los cuadros a..b-1, cada uno lo que duro. Los iguales seguidos se juntan."""
    from PIL import Image
    import vdp
    pal = [v for c in vdp.PALETA for v in c] + [0] * (768 - 48)
    ims, tt, ant = [], [], None
    for i in range(a, b, salta):
        d = p.cuadros[min(i + salta, len(p.cuadros) - 1)][0] - p.cuadros[i][0]
        x = p.pantalla(i)
        if x == ant:
            tt[-1] += d
            continue
        ant = x
        im = Image.frombytes("P", (256, 192), x)
        im.putpalette(pal)
        ims.append(im.resize((256 * escala, 192 * escala), Image.NEAREST) if escala > 1 else im)
        tt.append(d)
    ms, t, u = [], 0, 0                                                # en centesimas, redondeando el tiempo acumulado
    for d in tt:
        t += d
        v = round(t * 100 / 59.92)
        ms.append(max(2, v - u) * 10)
        u = v
    ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False)
    print("%-34s %4d cuadros %.1f s %d KB" % (os.path.basename(ruta), len(ims), sum(ms) / 1000, os.path.getsize(ruta) // 1024), flush=True)


def acelerado(p, a, b, ruta, cada=20, ms=80):
    """Un cuadro de cada tantos: el partido entero de un vistazo."""
    from PIL import Image
    import vdp
    pal = [v for c in vdp.PALETA for v in c] + [0] * (768 - 48)
    ims = []
    for i in range(a, b, cada):
        im = Image.frombytes("P", (256, 192), p.pantalla(i))
        im.putpalette(pal)
        ims.append(im)
    ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False)
    print("%-34s %4d cuadros %.1f s %d KB" % (os.path.basename(ruta), len(ims), len(ims) * ms / 1000, os.path.getsize(ruta) // 1024), flush=True)


def busca(p, que, n=0, desde=0, dato=None):
    """El cuadro del suceso numero n de esa clase."""
    v = [i for i, s, d, b in p.sucesos if s == que and i >= desde and (dato is None or dato(d, b))]
    return v[n]


# nombre: (partida, suceso, cual, desde, cuadros antes, cuadros despues, condicion sobre los datos de la patada)
GIFS = {
    "muestra": ("muestra", "campo", 0, 0, 0, 330, None),
    "elegir_nivel": ("pro", "menu", 0, 0, 0, 63, None),
    "salida": ("pro", "campo", 0, 0, 0, 130, None),
    "gol_en_professional": ("pro", "gol_1", 0, 0, 75, 60, None),
    "gol_en_amateur": ("amateur", "gol_1", 1, 0, 75, 60, None),
    "gol_del_programa": ("prorroga", "gol_2", 0, 0, 75, 60, None),
    "segunda_parte": ("pro", "descanso", 0, 0, 20, 230, None),
    "prorroga": ("prorroga", "prorroga", 0, 0, 90, 130, None),
    "gol_de_oro_y_final": ("prorroga", "gol_1", 2, 0, 75, 170, None),
    "para_el_portero": ("prorroga", "para_abajo", 0, 0, 40, 80, None),
    "saque_de_banda": ("pro", "banda", 0, 0, 30, 110, None),
    "corner_del_programa": ("semi", "corner", 0, 0, 40, 90, None),
    "corner_del_jugador": ("dos", "corner", 0, 2200, 40, 90, None),
    "pase_alto": ("pro", "patada", 0, 300, 10, 60, lambda d, b: d[0] == 1 and not d[2] and 28 <= b[0] < 40),
    "raso": ("amateur", "patada", 0, 0, 12, 24, lambda d, b: d[0] == 2 and d[2]),
    "dos_jugadores": ("dos", "gol_1", 0, 0, 180, 60, None),
}


def todos(carpeta, *cuales):
    os.makedirs(carpeta, exist_ok=True)
    for n in cuales or PARTIDAS:
        p = guarda(n)
        print("%-9s %d-%d, %d cuadros, %d bytes distintos" % (n, *p.resultado, *p.cotejo), flush=True)
        assert p.cotejo[1] == 0
        for g, (q, que, k, desde, a, b, f) in GIFS.items():
            if q == n:
                i = busca(p, que, k, desde, f)
                gif(p, max(0, i - a), min(i + b, len(p.cuadros) - 1), os.path.join(carpeta, g + ".gif"))
        if n == "pro":
            acelerado(p, busca(p, "campo"), busca(p, "final") + 40, os.path.join(carpeta, "partido_entero_acelerado.gif"))


if __name__ == "__main__":
    todos(sys.argv[1] if len(sys.argv) > 1 else os.path.join(RAIZ, "work", "web"), *sys.argv[2:])
