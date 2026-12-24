#!/usr/bin/env python3
"""Las laminas y las pantallas fijas, dibujadas desde la ROM con tools/pinta.py. No ejecuta el juego.

Uso: imagenes.py <carpeta>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
import pinta  # noqa: E402
import programa  # noqa: E402
import vdp  # noqa: E402

B, PAL = F.B, vdp.PALETA
FONDO = F.REGISTROS[7] & 15
ESCONDIDOS = bytes([0xC0] + [0] * 3) * 5 + b"\xd0"


def _pil():
    from PIL import Image, ImageDraw
    return Image, ImageDraw


def caracter(im, x, y, c, titulo=False, pat=None, col=None):
    """Un caracter de 8 x 8 en una imagen RGB; el color 0 es el fondo de la pantalla."""
    p = B((0x78C0 if titulo else 0x66A0) + 8 * c, 8) if pat is None else B(pat + 8 * c, 8)
    q = B((0x7C60 if titulo else 0x6EA0) + 8 * c, 8) if col is None else B(col + 8 * c, 8)
    for j in range(8):
        for i in range(8):
            k = q[j] >> 4 if p[j] >> (7 - i) & 1 else q[j] & 15
            im.putpixel((x + i, y + j), PAL[k or FONDO])


def guarda(im, carpeta, nombre, escala=1):
    Image, _ = _pil()
    if escala > 1:
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST)
    im.save(os.path.join(carpeta, nombre + ".png"))
    print("%-28s %d x %d" % (nombre, *im.size))


def pantallas(d):
    def nueva():
        p = pinta.Pintor()
        p.prepara()
        p.titulo()
        return p

    def pon(p, n, sprites=ESCONDIDOS):
        p.sube(sprites)
        p.r[1] |= 0x40
        guarda(p.imagen().convert("RGB"), d, n, 2)
    p = nueva()
    pon(p, "pantalla_titulo")
    for n, y in (("amateur", 0x4C), ("semi", 0x5C), ("profesional", 0x6C)):
        p = nueva()
        p.nivel()
        pon(p, "pantalla_nivel_" + n, bytes([0xC0, 0, 0, 0, y, 0x2C, 0x38, 6]) + ESCONDIDOS[8:])
    uno = F.fichas()
    for n, t in (("primera_parte", "primera"), ("cambio_de_campo", "cambio"), ("segunda_parte", "segunda"), ("prorroga", "prorroga"), ("game_over", "final")):
        p = nueva()
        p.marcador()
        p.campo(0x16, segunda() if t == "segunda" else uno)
        p.texto(t, 11, 11)
        if t in ("cambio", "prorroga", "final"):                       # el reloj ya esta a cero
            p.v[0x3838] = 0
            p.cifras(0x383B, 0)
        pon(p, "pantalla_" + n)


def segunda():
    """Las fichas tras 0x531A y 0x5331: los cinco de cada equipo cambian de lado y los porteros no."""
    f = F.fichas()
    return [(r, c, k - 32) for r, c, k in f[6:11]] + [f[5]] + [(r, c, k + 32) for r, c, k in f[:5]] + [f[11]]


def campo(fichas=()):
    Image, _ = _pil()
    im = Image.new("RGB", (256, 8 * F.ALTO))
    m = [f[:] for f in F.campo()]
    for r, c, k in fichas:
        t = F.dibujo(k)
        for i in range(6):
            m[r + i // 2][c + i % 2] = t[i]
    for y, f in enumerate(m):
        for x, c in enumerate(f):
            caracter(im, 8 * x, 8 * y, c)
    return im


def ficha(im, x, y, k, **kw):
    for i, c in enumerate(F.dibujo(k)):
        caracter(im, x + 8 * (i % 2), y + 8 * (i // 2), c, **kw)


def laminas(d):
    Image, Draw = _pil()
    guarda(campo(), d, "campo_entero", 2)
    im = campo().resize((128, 4 * F.ALTO), Image.BOX)
    guarda(im, d, "campo_entero_peq")
    guarda(campo(F.fichas()), d, "campo_salida_primera", 2)
    guarda(campo(segunda()), d, "campo_salida_segunda", 2)
    # los jugadores: una fila por direccion, cuatro dibujos; el equipo 1 a la izquierda y el 2 a la derecha
    verde = PAL[FONDO]
    im = Image.new("RGB", (4 * 20 * 2 + 12, 8 * 28 + 4), verde)
    for e in (0, 1):
        for q in range(8):
            for b in range(4):
                ficha(im, 4 + e * 84 + 20 * b, 2 + 28 * q, 32 * e + 4 * q + b)
    guarda(im, d, "jugadores", 4)
    im = Image.new("RGB", (4 * 20 + 4, 2 * 28), verde)
    for e in (0, 1):
        for b in range(4):
            ficha(im, 4 + 20 * b, 2 + 28 * e, 64 + 4 * e + b)
    guarda(im, d, "porteros", 4)
    # con el balon: el juego de caracteres de 0x5880 en el sitio del de los porteros
    im = Image.new("RGB", (4 * 20 + 4, 2 * 28), verde)
    for e, (pat, col, c0) in enumerate(((0x5880, 0x5940, 0x71), (0x58E0, 0x59A0, 0xC5))):
        for b in range(4):
            ficha(im, 4 + 20 * b, 2 + 28 * e, 64 + 4 * e + b, pat=pat - 8 * c0, col=col - 8 * c0)
    guarda(im, d, "porteros_con_balon", 4)
    for n, tit, cuantos in (("caracteres_partido", False, 256), ("caracteres_titulo", True, 116)):
        im = Image.new("RGB", (16 * 9 + 1, (cuantos + 15) // 16 * 9 + 1), (90, 90, 90))
        for c in range(cuantos):
            caracter(im, 1 + c % 16 * 9, 1 + c // 16 * 9, c, tit)
        guarda(im, d, n, 4)
    balon(d)


def sprite(im, x, y, n, color):
    p = B(0x76A0 + 8 * n, 32)
    for j in range(16):
        for i in range(16):
            if p[j + (16 if i > 7 else 0)] >> (7 - i % 8) & 1:
                im.putpixel((x + i, y + j), PAL[color])


def balon(d):
    """Los cinco tamanos del balon, cada uno con sus manchas negras y su sombra a la altura que le da 0x581E, y las cuatro flechas."""
    Image, _ = _pil()
    im = Image.new("RGB", (5 * 24 + 4, 48), PAL[FONDO])
    for i, (alto, b, m, s) in enumerate([(0, 0, 4, None), (0, 8, 12, None)] + F.ALTURAS):
        x, y = 4 + 24 * i, 28
        if s:
            sprite(im, x, y, s, 1)
        sprite(im, x, y - alto, b, 15)
        sprite(im, x, y - alto, m, 1)
    guarda(im, d, "balon", 6)
    im = Image.new("RGB", (4 * 24, 16), PAL[FONDO])
    for i, n in enumerate((0x34, 0x38, 0x3C, 0x40)):
        sprite(im, 4 + 24 * i, 4, n, 6)
    guarda(im, d, "flechas", 6)


# ------------------------------------------------------------ lo que decide el programa
CLASES = {"lleva": (255, 255, 255), "tira": (252, 85, 84), "centra": (230, 206, 128)}
PASO = {1: (0, -1), 2: (1, -1), 3: (1, 0), 4: (1, 1), 5: (0, 1), 6: (-1, 1), 7: (-1, 0), 8: (-1, -1)}


def decisiones(d):
    """Que hace el programa en cada casilla con el jugador 1 lejos, atacando hacia abajo y hacia arriba (tools/programa.py)."""
    Image, Draw = _pil()
    for n, arriba, filas in (("decide_primera_parte", False, range(32, 61)), ("decide_segunda_parte", True, range(3, 32))):
        z = 3
        a, b = 8 * (filas[0] - (3 if arriba else 0)), 8 * (filas[-1] + (0 if arriba else 5))
        im = campo().crop((0, a, 256, b)).resize((256 * z, (b - a) * z), Image.NEAREST)
        w = Draw.Draw(im)
        for r in filas:
            for c in range(3, 28):
                q, que = programa.decide(r, c, (0 if not arriba else 65, 0), 15, arriba)
                x, y = (8 * c + 8) * z, (8 * r + 8 - a) * z
                dx, dy = PASO[q]
                col = CLASES[que]
                w.line((x - 8 * dx, y - 8 * dy, x + 8 * dx, y + 8 * dy), fill=col, width=2)
                w.ellipse((x + 8 * dx - 3, y + 8 * dy - 3, x + 8 * dx + 3, y + 8 * dy + 3), fill=col)
        guarda(im, d, n)


def tiros(d):
    """Desde que casillas entra el tiro del boton 1 contra el portero en PROFESSIONAL: lo medido por tools/tiros.py, de 20 intentos."""
    import json
    import tiros as T
    Image, Draw = _pil()
    with open(T.SALIDA, encoding="utf-8") as f:
        medido = json.load(f)
    z = 3
    im = campo().crop((0, 0, 256, 26 * 8)).resize((256 * z, 26 * 8 * z), Image.NEAREST)
    w = Draw.Draw(im)
    mejor = {}
    for r, c, q, n in medido:
        if n > mejor.get((r, c), (0, 0))[0]:
            mejor[r, c] = (n, q)
    for (r, c), (n, q) in mejor.items():
        x, y = (8 * c + 8) * z, (8 * r + 8) * z
        col = (255, 255, 0) if n == 20 else (255, 160, 60) if n >= 10 else (170, 200, 170)
        dx, dy = PASO[q]
        w.line((x, y, x + 9 * dx, y + 9 * dy), fill=col, width=3)
        w.ellipse((x - 4, y - 4, x + 4, y + 4), fill=col)
    guarda(im, d, "tiros_que_entran")


def andar(d):
    """Los dos equipos andando en las ocho direcciones: media casilla cada dos cuadros del juego, seis del MSX (0x4172, 0x4DC1)."""
    Image, _ = _pil()
    ims = []
    for n in range(2):
        im = Image.new("RGB", (8 * 24 + 4, 60), PAL[FONDO])
        for q in range(8):
            # las mitades de fila y columna que se alternan en cada direccion (0x4E00 y 0x4E0C cuadran las diagonales)
            b = {1: (0, 2), 5: (0, 2), 3: (0, 1), 7: (0, 1), 2: (1, 2), 6: (1, 2), 4: (0, 3), 8: (0, 3)}[q + 1][n]
            for e in (0, 1):
                ficha(im, 6 + 24 * q, 3 + 29 * e, 32 * e + 4 * q + b)
        ims.append(im.resize((im.width * 4, im.height * 4), Image.NEAREST).quantize(32, dither=0))
    ims[0].save(os.path.join(d, "andar.gif"), save_all=True, append_images=ims[1:], duration=100, loop=0)
    print("andar.gif")


if __name__ == "__main__":
    c = sys.argv[1] if len(sys.argv) > 1 else os.path.join(RAIZ, "work", "web")
    os.makedirs(c, exist_ok=True)
    for f in (pantallas, laminas, decisiones, tiros, andar):
        f(c)
