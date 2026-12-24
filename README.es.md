# Champion Soccer - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Champion Soccer** (Sega / Pony Canyon, 1985) para MSX, un cartucho de 16 KB.

- **100 %** del binario explicado: 6.289 bytes de código y 10.095 de datos con nombre; ni un byte sin asignar.
- **51,3 %** de las instrucciones comentadas, 485 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- El campo entero, los golpes y los saques: [EL JUEGO](docs/es/EL-JUEGO.md). Qué hace el ordenador en cada punto del campo: [EL RIVAL](docs/es/EL-RIVAL.md).
- El tiro que entra siempre, el portero que solo se equivoca hacia un lado y otros hallazgos: [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un MSX emulado por nosotros.

La web: <https://antxiko.github.io/ChampionSoccer-disassembly/es/>
(en inglés: <https://antxiko.github.io/ChampionSoccer-disassembly/>).

## Rehacerlo

La imagen del original no se distribuye. Pon la tuya en la raíz como `championsoccer.rom` (sha1 `821c611b...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
