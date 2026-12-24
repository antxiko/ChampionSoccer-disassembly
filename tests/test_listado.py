"""Lo que se comprueba leyendo la ROM y el listado, sin ejecutar el juego. Sin numpy ni PIL."""
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


class Listado(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.asm = lee("src", "championsoccer.asm")
        cls.notas = lee("src", "championsoccer.notes")
        cls.traza = json.loads(lee("work", "championsoccer.trace.json"))
        cls.ins = {}
        for ln in cls.asm.splitlines():
            m = re.match(r"\t(?!def)([^;]*);([0-9a-f]{4})\b(.*)", ln)
            if m:
                cls.ins[int(m.group(2), 16)] = (m.group(1).strip(), m.group(3).strip())

    def nombra(self, a, b):
        """Las instrucciones que llevan una direccion entre a y b."""
        return [d for d, (t, _) in self.ins.items() for x in re.findall(r"0([0-9a-f]{4})h", t) if a <= int(x, 16) < b]

    def test_cobertura(self):
        cod = sum(b - a for k, a, b in self.traza["blocks"] if k == "c")
        self.assertEqual((cod, 0x4000 - cod), (6289, 10095))
        self.assertEqual(len(self.ins), 3166)
        con = sum(1 for _, c in self.ins.values() if ";" in c)
        self.assertGreater(con / len(self.ins), 0.50)

    def test_datos_sin_huecos_ni_pisados(self):
        v = [0] * 0x4000
        for k, a, b in self.traza["blocks"]:
            if k == "c":
                for i in range(a, b):
                    v[i - 0x4000] += 1
        for a, b in re.findall(r"^D 0x(\w+) 0x(\w+)", self.notas, re.M):
            for i in range(int(a, 16), int(b, 16)):
                v[i - 0x4000] += 1
        self.assertEqual([hex(i + 0x4000) for i, n in enumerate(v) if n != 1], [])

    def test_rutinas_con_nombre(self):
        for t, _ in self.ins.values():
            self.assertNotRegex(t, r"^call .*L_(?!5047)")

    def test_quien_firma(self):
        self.assertEqual(F.texto(0x5540, 25), "ORIGINAL GAME:(C)  SEGA 1984")
        self.assertEqual(F.texto(0x55A1, 29), "REPROGRAMMED GAME:(C)  SEGA 1985")
        for x in ("PONY", "CANYON"):
            self.assertNotIn(bytes(F.LETRAS.index(c) for c in x), F.ROM)
            self.assertNotIn(x.encode(), F.ROM)

    def test_el_nivel_solo_se_lee_en_dos_sitios(self):
        """Fuera del menu, 0xE395 solo la miran la patada del programa y su portero; la muestra la escribe."""
        d = [a for a, (t, _) in self.ins.items() if t == "ld a,(0e395h)"]
        self.assertEqual(d, [0x4202, 0x4AC1, 0x4B6A])

    def test_restos(self):
        """0x6670: `out` a los puertos 0xBE y 0xBF. Y nadie nombra las direcciones de lo que damos por no usado."""
        r = F.B(0x6670, 0x30)
        self.assertGreaterEqual(r.count(b"\xd3\xbf"), 5)
        self.assertEqual(r.count(b"\xd3\xbe"), 1)
        for a, b in ((0x6671, 0x66A0), (0x62F9, 0x6300), (0x5606, 0x5616), (0x5D32, 0x5D42), (0x5873, 0x5880), (0x4FE7, 0x4FE8), (0x5DD4, 0x5DE3), (0x5E94, 0x5EA8)):
            self.assertEqual([hex(x) for x in self.nombra(a, b) if not a <= x < b], [], hex(a))

    def test_campo(self):
        m = F.campo()
        self.assertEqual((len(m), {len(f) for f in m}), (66, {32}))
        self.assertEqual([f[2] for f in m[4:54]], [0xE4] * 50)

    def test_fichas(self):
        """Seis por equipo: cinco y el portero."""
        f = F.fichas()
        self.assertEqual([k // 32 for _, _, k in f], [0] * 5 + [2] + [1] * 5 + [2])

    def test_sonidos(self):
        self.assertEqual(sorted(F.SONIDOS), list(range(0x81, 0x8A)))

    def test_no_quedan_nombres_de_otros(self):
        for f in ("src/championsoccer.notes", "Makefile", "work/INFORME-WEB.md", "tools/escenas.py", "tools/pinta.py", "tools/maquina.py", "tools/maquina.c",
                  "tools/formatos.py", "tools/sonidos.py", "tools/imagenes.py", "tools/jugador.py", "tools/espejo.py", "tools/programa.py"):
            t = lee(*f.split("/")).lower()
            for x in ("hal lab", "butamaru", "boxeador", "guardia", "golpe_jab", "atracador", "conso" + "la", "conso" + "le"):
                self.assertNotIn(x, t, f)


if __name__ == "__main__":
    unittest.main()
