# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `championsoccer.rom` (16.384 bytes, sha1 `821c611b851ddd4cf8cfb4e77cecbc882f12eb72`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # las pruebas (las del juego necesitan gcc y una BIOS de MSX)
    make imagenes     # las imágenes de la web (necesita PIL)
    make gif          # los GIF
    make musica       # los MP3 (necesita lameenc)
    make web          # las páginas, con Jekyll

## Las cifras

| | |
|---|---|
| bytes del cartucho | 16.384 |
| de ellos, código | 6.289 |
| y datos, con nombre | 10.095 |
| bytes sin identificar | 0 |
| instrucciones | 3.166 |
| instrucciones comentadas | 1.623 (51,3 %) |
| rutinas y etiquetas | 485 |

Cuatro partidos enteros jugados con las teclas, 60.693 cuadros, pintados desde la ROM y comparados con toda la memoria de vídeo del cartucho ejecutado: 0 bytes distintos. Todo está medido en nuestro emulador, no en un MSX.

## Un juego que mira su propia pantalla

Los jugadores no son sprites: son **seis caracteres pintados sobre el campo**, dos de ancho y tres de alto. Y para saber quién toca el balón, el programa no compara posiciones, sino que **mira qué hay dibujado debajo** (0x45DA). Según el número del carácter sabe si es del equipo rojo, del azul o un portero.

Los sprites son solo el balón, su sombra y las flechas.

## Un campo de 66 filas con 27

De las 66 filas del campo solo están guardadas 27: las de las dos porterías y las del centro. **El resto es hierba**, y se pone sola.

## Un resto de otra máquina

En 0x6670 hay 48 bytes de programa que no ejecuta nadie. Mandan datos a los puertos 0xBE y 0xBF, y en el MSX ahí no hay nada. Son los del chip de vídeo de la **SG-1000**, la máquina de Sega para la que se hizo el original.

Lo más probable es que se quedaran del cartucho de aquella. No lo hemos comparado con él.

## Lo que comparte con los otros de Sega

El motor de sonido. De sus 507 instrucciones están también:

| En | |
|---|---|
| [Champion Pro Wrestling](https://antxiko.github.io/ChampionProWrestling-disassembly/es/) | 368 |
| [Champion Boxing](https://antxiko.github.io/ChampionBoxing-disassembly/es/) | 271 |
| [Bank Panic](https://antxiko.github.io/BankPanic-disassembly/es/) | 152 |

Fuera del sonido no comparten casi nada.

## La memoria

| Zona | Qué hay |
|---|---|
| 0x4010-0x54CC | el programa |
| 0x54CD-0x59FF | los textos, las posiciones y parte del campo |
| 0x5A00-0x62FF | el sonido |
| 0x6300-0x64BF | el resto del campo |
| 0x64C0-0x669F | los dibujos de los jugadores, y el resto de la SG-1000 |
| 0x66A0-0x7FFF | los caracteres, los sprites y el título |
