"""Lo que se comprueba ejecutando el cartucho en nuestra maquina (hace falta la BIOS y gcc; sin ellos, falla)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import escenas as S  # noqa: E402
import espejo as E  # noqa: E402
import formatos as F  # noqa: E402
import jugador as J  # noqa: E402
import maquina as M  # noqa: E402
import pinta  # noqa: E402
import programa  # noqa: E402
import sonidos  # noqa: E402

_e = {}


def en_partido(nivel=3, dos=False):
    """La maquina en la primera vuelta del bucle del partido; se guarda y se vuelve a ese punto."""
    if "m" not in _e:
        _e["m"] = M.Maquina()
        _e["m"].enciende()
        _e["ini"] = _e["m"].guarda()
    m = _e["m"]
    q = (nivel, dos)
    if q not in _e:
        m.recupera(_e["ini"])
        J.empieza(m, nivel, dos)
        assert m.hasta(0x4112)
        _e[q] = m.guarda()
    m.recupera(_e[q])
    return m


def llama(m, d, vuelve=0x4112, **reg):
    """call d, y sigue hasta 0x4112."""
    for k, v in reg.items():
        setattr(m.z, k, v)
    m.z.sp = 0xE7FD
    m.pw(0xE7FD, vuelve)
    m.z.pc = d
    m.z.iff = 1
    return m.hasta(vuelve, tope=6000)


def lejos(m, *menos):
    """Aparta a todos los jugadores, menos esas fichas (1 a 12), a una esquina que no estorbe."""
    for i in range(1, 13):
        if i not in menos and i not in (6, 12):
            m.mem[M.FICHAS + 3 * i - 3], m.mem[M.FICHAS + 3 * i - 2] = 55 if m.mem[M.BALON] < 36 else 6, 3 + 2 * i
            for k in (0, 1):                                           # y sus medias casillas
                m.mem[0xE357 + 2 * i - 2 + k] = 2 * m.mem[M.FICHAS + 3 * i - 3 + k]


class Pantallas(unittest.TestCase):
    def test_muestra(self):
        """Titulo de 200 cuadros, muestra de 300 en PROFESSIONAL, sin un byte distinto entre la VRAM y lo pintado desde la ROM."""
        p = S.muestra()
        self.assertEqual(p.cotejo, (532, 0))
        c = {n: i for i, n, _, _ in p.sucesos}
        self.assertEqual(c["muestra"], 200)
        self.assertAlmostEqual((p.cuadros[190][0] - p.cuadros[10][0]) / 180, 3, delta=.05)

    def test_campo(self):
        """Las 66 filas del campo, contra lo que monta 0x438F con la vista en cada sitio."""
        m = en_partido()
        lejos(m)
        t = bytes(m.mem[M.FICHAS:M.FICHAS + 36])
        fichas = [tuple(t[3 * i:3 * i + 3]) for i in range(12)]
        p = pinta.Pintor()
        for vista in range(45):
            m.mem[M.VISTA] = m.mem[0xE373] = vista
            llama(m, 0x438F)
            p.campo(vista, fichas)
            self.assertEqual(bytes(m.mem[0xE065:0xE065 + 704]), bytes(p.copia), vista)

    def test_partido_en_cada_nivel(self):
        """Cuatro partidos enteros con las teclas: ganados en los tres niveles y uno en la prorroga; 0 bytes distintos en todos."""
        for n, res, cuadros in (("amateur", (8, 4), 15746), ("semi", (3, 1), 14106), ("pro", (1, 0), 14010), ("prorroga", (3, 2), 16831)):
            p = S.PARTIDAS[n]()
            self.assertEqual((p.resultado, p.cotejo), (res, (cuadros, 0)), n)
            q = [s for _, s, _, _ in p.sucesos]
            self.assertEqual(q.count("descanso"), 1)
            self.assertEqual(q.count("prorroga"), n == "prorroga")
            self.assertEqual(q[-2:], ["final", "titulo"])
            if n == "prorroga":
                i = [k for k, s, _, _ in p.sucesos if s == "prorroga"][0]
                self.assertEqual({x[1:3] for x in p.reloj[i:-1]}, {(0, 0)})   # el reloj no corre

    def test_dos_jugadores(self):
        p = S.dos()
        self.assertEqual(p.cotejo[1], 0)
        self.assertTrue(any(s == "patada" and d[2] for _, s, d, _ in p.sucesos))


class Reglas(unittest.TestCase):
    def test_teclas(self):
        m = en_partido()
        for t, d, b in ((("arriba",), 1, 0), (("arriba", "derecha"), 2, 0), (("derecha",), 3, 0), (("abajo",), 5, 0), (("izquierda",), 7, 0), (("espacio",), 0, 2), (("graph",), 0, 1)):
            m.pulsa(*t)
            llama(m, 0x4261)
            self.assertEqual((m.z.a, m.z.b), (d, b), t)
            m.pulsa(*(J.TECLAS_2[x] for x in t))
            llama(m, 0x425E)
            self.assertEqual((m.z.a, m.z.b), (d, b), t)

    def test_mando(self):
        m = en_partido()
        for q, d, b in (("arriba", 1, 0), ("derecha", 3, 0), ("abajo", 5, 0), ("izquierda", 7, 0), ("boton1", 0, 1), ("boton2", 0, 2)):
            m.mando(q)
            llama(m, 0x4261)
            self.assertEqual((m.z.a, m.z.b), (d, b), q)
        m.mando()

    def test_lo_que_decide(self):
        """tools/programa.py contra el cartucho: todas las casillas, las dos partes, cuatro sitios del jugador 1 y tres del portero."""
        m = en_partido()
        n = 0
        for parte in (0, 1):
            m.mem[M.PARTE], m.mem[M.NIVEL] = parte, 1
            for r in range(1, 64):
                for c in range(2, 30):
                    for yo, por in (((0, 0), 11), ((r, c), 15), (((r + 4) & 63, c + 3), 19), ((65, 29), c)):
                        m.mem[M.BALON], m.mem[M.BALON + 1] = r, c
                        m.mem[M.FICHAS], m.mem[M.FICHAS + 1], m.mem[0xE343] = yo[0], yo[1], por
                        m.z.sp, m.z.pc = 0xE7F0, 0x4A43
                        tira = m.hasta(0x4ABD, 0x49C5) == 0x4ABD
                        que = "tira" if tira else {0: "lleva", 2: "centra"}[m.z.b]
                        self.assertEqual((m.z.a, que), programa.decide(r, c, yo, por, parte == 1), (parte, r, c, yo, por))
                        n += 1
        self.assertEqual(n, 14112)

    def test_mira_al_portero_que_no_es(self):
        """0x4A22: en la segunda parte cambia el tiro segun el portero de abajo (0xE343), y el que tiene delante (0xE355) le da igual."""
        m = en_partido()

        def tiro(abajo, arriba):
            m.mem[M.PARTE], m.mem[M.BALON], m.mem[M.BALON + 1], m.mem[0xE343], m.mem[0xE355] = 1, 7, 15, abajo, arriba
            m.z.sp, m.z.pc = 0xE7F0, 0x4A43
            m.hasta(0x4ABD)
            return m.z.a
        self.assertEqual([tiro(15, k) for k in range(11, 20)], [2] * 9)
        self.assertEqual([tiro(k, 15) for k in (11, 13, 14, 15, 16, 17, 19)], [1, 1, 2, 2, 2, 1, 1])

    def test_boton_por_nivel(self):
        """0x4ABD con los 256 valores del azar: 0, 128 y 240 veces el boton 2."""
        m = en_partido()
        for nivel, veces in ((1, 0), (2, 128), (3, 240)):
            n = 0
            for a in range(256):
                m.mem[M.NIVEL], m.mem[M.AZAR] = nivel, a
                m.z.pc = 0x4ABD
                m.hasta(0x49C5)
                self.assertEqual(m.z.b, programa.boton(nivel, a))
                n += m.z.b == 2
            self.assertEqual(n, veces)

    def test_portero_por_nivel(self):
        """0x4B6A con los 256 valores: se equivoca 32, 64 y 240 veces, y en los dos niveles altos siempre hacia la derecha."""
        m = en_partido()
        for nivel, mal, izq in ((1, 32, 0), (2, 64, 0), (3, 240, 112)):
            iz = 0
            for a in range(256):
                m.mem[M.NIVEL], m.mem[M.AZAR], m.mem[M.BALON + 1] = nivel, a, 20
                m.z.d, m.z.pc = 15, 0x4B6A
                m.hasta(0x4B8D)
                self.assertEqual(m.z.a, programa.portero(nivel, a, 20, 15))
                iz += m.z.a == 7                                       # el balon esta a la derecha: ir a la izquierda es fallar
            self.assertEqual(iz, izq)
            self.assertEqual(sum(a < programa.PORTERO[nivel] for a in range(256)), mal)

    def patea(self, r, c, tecla, boton, parte=0):
        m = en_partido()
        lejos(m, 1)
        m.mem[M.PARTE], m.mem[M.COMO_VA], m.mem[M.BALON], m.mem[M.BALON + 1], m.mem[M.RUMBO] = parte, 0, r, c, 0
        m.mem[M.FICHAS], m.mem[M.FICHAS + 1] = r, c
        v = 0 if r < 18 else r - 4 if r < 26 else 0x16 if r < 40 else r - 18 if r < 48 else 0x2C
        m.mem[M.VISTA] = m.mem[0xE373] = v
        m.pulsa(tecla, *boton)
        self.assertTrue(m.hasta(0x4AE8, tope=30))
        m.hasta(0x4112)
        m.pulsa()
        lejos(m)
        a = m.mem[M.COMO_VA]
        o = [m.mem[M.BALON]]
        for _ in range(60):
            m.hasta(0x508C)
            if m.mem[M.COMO_VA] < 3:
                break
            if o[-1] != m.mem[M.BALON]:
                o.append(m.mem[M.BALON])
        return a, abs(m.mem[M.BALON] - o[0])

    def test_golpes(self):
        """Lo que recorre cada golpe hacia arriba, en filas."""
        self.assertEqual(self.patea(33, 15, "arriba", ("graph",)), (3, 18))
        self.assertEqual(self.patea(33, 15, "arriba", ("espacio",)), (0x0C, 10))
        self.assertEqual(self.patea(24, 24, "arriba", ("graph",)), (0x11, 20))
        self.assertEqual(self.patea(33, 15, "arriba", ())[0], 1)
        self.assertEqual(self.patea(24, 24, "abajo", ("graph",))[0], 3)
        self.assertEqual(self.patea(42, 24, "abajo", ("graph",))[0], 0x11)

    def test_el_tiro_que_entra(self):
        """En PROFESSIONAL y sin nadie en medio: el tiro en diagonal desde la derecha entra 40 de 40; el mismo desde la izquierda, 20 o menos."""
        import tiros
        en_partido(1)
        m, p = _e["m"], _e[1, False]
        for r in (11, 13, 15, 17):
            self.assertEqual(tiros.goles(m, p, r, r + 9, 8, 19, 40), 40, r)
        for r in (11, 13, 15, 17):
            self.assertLessEqual(tiros.goles(m, p, r, 21 - r, 2, 11, 40), 20, r)
        self.assertEqual(tiros.goles(m, p, 13, 15, 1, 15), 0)

    def test_manda_el_equipo_1(self):
        """0x49B6: pisando los dos el balon con tecla, se lo lleva siempre el equipo 1."""
        m = en_partido(dos=True)
        for a, b in (("arriba", "x"), ("izquierda", "f")):
            lejos(m, 1, 7)
            m.mem[M.COMO_VA], m.mem[M.RUMBO], m.mem[0xE396] = 0, 0, 0
            m.mem[M.BALON], m.mem[M.BALON + 1] = 33, 15
            m.mem[M.FICHAS], m.mem[M.FICHAS + 1], m.mem[M.FICHAS_2], m.mem[M.FICHAS_2 + 1] = 32, 14, 32, 15
            llama(m, 0x438F)
            m.pw(0xE37D, m.mem[0xE37D] | 0)
            m.mem[0xE37D], m.mem[0xE37E] = (33 - m.mem[M.VISTA] + 2) * 8, 15 * 8
            m.pulsa(a, b)
            m.z.sp, m.z.pc = 0xE7FD, 0x499F
            m.pw(0xE7FD, 0x4112)
            self.assertEqual(m.hasta(0x4ADC, 0x4AE3), 0x4ADC)
            m.pulsa()

    def test_los_porteros_no_cambian_de_campo(self):
        m = en_partido()
        a = [tuple(m.mem[M.FICHAS + 3 * i:M.FICHAS + 3 * i + 3]) for i in range(12)]
        self.assertEqual((F.fichas()[5], F.fichas()[11]), ((58, 15, 64), (4, 15, 68)))
        for d in (0x5302, 0x531A, 0x5331):
            llama(m, d)
        b = [tuple(m.mem[M.FICHAS + 3 * i:M.FICHAS + 3 * i + 3]) for i in range(12)]
        self.assertEqual((b[5], b[11]), ((58, 15, 64), (4, 15, 68)))
        self.assertTrue(all(f[0] < 33 for f in b[:5]) and all(f[0] > 27 for f in b[6:11]))
        self.assertEqual(len(a), 12)
        # y quien los lleva: con la derecha apretada, en la primera parte se mueve el de abajo; en la segunda, el de arriba
        for parte, mio, suyo in ((0, 6, 12), (1, 12, 6)):
            m = en_partido(1)
            m.mem[M.PARTE], m.mem[M.AZAR], m.mem[M.BALON + 1] = parte, 0xFF, 3
            m.pulsa("derecha")
            for k, d in ((mio, 3), (suyo, 7)):
                m.z.a, m.z.sp, m.z.pc = k, 0xE7FD, 0x4C51
                m.pw(0xE7FD, 0x4112)
                m.hasta(0x4B8D)
                self.assertEqual(m.z.a, d, (parte, k))
            m.pulsa()

    def test_por_alto_no_es_gol(self):
        """0x476E: cruzar la linea por el aire es saque de puerta; a ras, gol."""
        for dibujo, sale in ((0, 0x488A), (8, 0x488A), (0x10, 0x4E93), (0x20, 0x4E93)):
            m = en_partido()
            m.mem[M.BALON], m.mem[M.BALON + 1], m.mem[0xE37F], m.mem[M.RUMBO] = 2, 15, dibujo, 1
            m.z.sp, m.z.pc = 0xE7F0, 0x4745
            self.assertEqual(m.hasta(0x488A, 0x4E93), sale)
        for col, sale in ((11, 0x4E93), (12, 0x488A), (18, 0x488A), (19, 0x4E93)):
            m = en_partido()
            m.mem[M.BALON], m.mem[M.BALON + 1], m.mem[0xE37F] = 2, col, 0
            m.z.sp, m.z.pc = 0xE7F0, 0x4745
            self.assertEqual(m.hasta(0x488A, 0x4E93), sale, col)

    def test_no_obedece_con_el_balon_alto(self):
        """0x4B22: con el balon por el aire, la ficha 1 no lee el mando."""
        m = en_partido()
        for va, lee in ((0, True), (2, True), (3, False), (0x0B, False), (0x0C, True)):
            m.mem[M.COMO_VA] = va
            m.z.a, m.z.sp, m.z.pc = 1, 0xE7FD, 0x4C51
            m.pw(0xE7FD, 0x4112)
            self.assertEqual(m.hasta(0x4261, 0x4112) == 0x4261, lee, va)

    def test_primer_segundo(self):
        """El primer segundo del partido dura 60 cuadros del juego; los demas, 20."""
        m = en_partido()
        n, v = 0, []
        s = m.mem[M.SEGUNDOS]
        while len(v) < 4:
            m.hasta(0x44BA)
            m.hasta(0x4112)
            n += 1
            if m.mem[M.SEGUNDOS] != s:
                s = m.mem[M.SEGUNDOS]
                v.append(n)
                n = 0
        self.assertEqual(v, [60, 20, 20, 20])

    def test_cien_goles(self):
        """Los goles van en dos cifras: tras el 99, el 00."""
        m = en_partido()
        m.mem[M.GOLES_1] = 0x99
        llama(m, 0x4494)
        self.assertEqual(m.mem[M.GOLES_1], 0)

    def test_stop(self):
        """STOP para el partido; dejandola apretada, para y sigue ella sola una y otra vez."""
        m = en_partido()
        m.pulsa("stop")
        cambios, antes = [], m.mem[M.MARCAS] & 2
        for _ in range(600):
            m.cuadros(1)
            if m.mem[M.MARCAS] & 2 != antes:
                antes ^= 2
                cambios.append(m.cuadro)
        m.pulsa()
        pasos = [b - a for a, b in zip(cambios, cambios[1:])]
        self.assertGreater(len(cambios), 20)
        self.assertTrue(set(pasos[0::2]) <= {18, 19} and set(pasos[1::2]) <= {32, 33, 34}, pasos)
        # un toque corto, soltada en la cuenta atras: se queda en pausa hasta el toque siguiente
        for queda in (2, 0):
            m.pulsa("stop") if queda == 0 else None
            if queda == 2:
                m = en_partido()
                m.pulsa("stop")
            while not m.mem[0xE329]:
                m.hasta(0x4078, tope=5)
            m.pulsa()
            m.cuadros(300)
            self.assertEqual(m.mem[M.MARCAS] & 2, queda)

    def test_flechas_sin_uso(self):
        """Las flechas de arriba y abajo se suben a la VRAM, pero en un partido entero ningun sprite las lleva."""
        m = en_partido()
        vistos = set()
        m.pulsa("arriba")
        for _ in range(3000):
            m.hasta(0x508C)
            vistos |= {m.vram[0x1C02 + 4 * i] for i in range(5)}
        m.pulsa()
        self.assertEqual(bytes(m.vram[0x1800 + 0x3C * 8:0x1800 + 0x44 * 8]), F.B(0x76A0 + 0x3C * 8, 64))
        self.assertFalse(vistos & {0x3C, 0x40})


class Sonido(unittest.TestCase):
    def test_duraciones(self):
        self.assertEqual({n: len(sonidos.captura(d)) for n, d in sonidos.PIEZAS},
                         {"musica_salida": 282, "fx_gol": 169, "musica_final": 113, "fx_silbato": 89, "fx_pasos": 11, "fx_raso": 15, "fx_pase_alto": 172,
                          "fx_portero": 27, "fx_banda": 11})


if __name__ == "__main__":
    unittest.main()
