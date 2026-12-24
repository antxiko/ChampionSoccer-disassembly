#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Champion Soccer'
EDITOR = 'Sega'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/ChampionSoccer-disassembly'
SHA1 = '821c611b851ddd4cf8cfb4e77cecbc882f12eb72'
TAM = 16384
CODIGO = 6289
DATOS = 10095
RUTINAS = 485
INSTRUCCIONES = 3166
COMENTARIOS = 1623


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Champion Soccer</em> es un juego de Sega de 1985 para MSX. Todos los derechos sobre el juego siguen siendo de sus '
       'titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Champion Soccer</em> is a 1985 Sega game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Champion Soccer - desensamblado comentado',
        'claim': 'F&uacute;tbol visto desde arriba, seis contra seis. Aqu&iacute; est&aacute; <b>el campo entero</b>, <b>lo que '
                 'decide el ordenador en cada punto</b> y un partido ganado en cada nivel. Y sus secretos: <b>un tiro que entra '
                 'siempre en el nivel m&aacute;s dif&iacute;cil</b>, un portero que solo se equivoca hacia la derecha, y <b>los '
                 'porteros, que no cambian de campo en el descanso</b>.',
        'ficha': ['Sega - <b>(c) 1984, 1985</b>',
                  'editado por <b>Pony Canyon</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>821c611b...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro, y los partidos est&aacute;n jugados con las teclas.'},
 'en': {'titulo': 'Champion Soccer - commented disassembly',
        'claim': 'Football seen from above, six a side. Here is <b>the whole pitch</b>, <b>what the computer decides at each '
                 'point of it</b> and a match won at every level. And its secrets: <b>a shot that always goes in at the hardest '
                 'level</b>, a goalkeeper who only errs to the right, and <b>goalkeepers who do not change ends at half '
                 'time</b>.',
        'ficha': ['Sega - <b>(c) 1984, 1985</b>',
                  'published by <b>Pony Canyon</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>821c611b...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours, and the matches are played with the keys.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the pitch, the three kicks, the restarts and extra time',
   'el campo, los tres golpes, los saques y la pr&oacute;rroga'),
  ('THE-RIVAL.html',
   'EL-RIVAL.html',
   'The rival',
   'El rival',
   'what the computer does at each point, and the three levels',
   'qu&eacute; hace el ordenador en cada punto, y los tres niveles'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'the players, the ball, the pitch and the screens',
   'los jugadores, el bal&oacute;n, el campo y las pantallas'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'two tunes and seven effects, in MP3',
   'dos m&uacute;sicas y siete efectos, en MP3'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'everything it says, translated, and who signs it',
   'todo lo que dice, traducido, y qui&eacute;n lo firma')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the shot that always goes in, the goalkeepers and the Brazilian tape',
   'el tiro que entra siempre, los porteros y la cinta brasile&ntilde;a')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the ROM, a game that looks at its own screen and the memory',
   'rehacer la ROM, un juego que mira su propia pantalla y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'pantalla_titulo.png'
