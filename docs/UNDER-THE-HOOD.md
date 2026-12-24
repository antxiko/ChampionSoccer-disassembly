# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `championsoccer.rom` (16,384 bytes, sha1 `821c611b851ddd4cf8cfb4e77cecbc882f12eb72`):

    make comprueba    # the sha256 of the dump
    make              # trace, listing, byte-for-byte rebuild and checks
    make test         # the tests (the game ones need gcc and an MSX BIOS)
    make imagenes     # the site's pictures (needs PIL)
    make gif          # the GIFs
    make musica       # the MP3s (needs lameenc)
    make web          # the pages, with Jekyll

## The figures

| | |
|---|---|
| bytes of the cartridge | 16,384 |
| of them, code | 6,289 |
| and data, named | 10,095 |
| unidentified bytes | 0 |
| instructions | 3,166 |
| commented instructions | 1,623 (51.3%) |
| routines and labels | 485 |

Four whole matches played with the keys, 60,693 frames, painted from the ROM and compared with the whole video memory of the cartridge running: 0 bytes of difference. Everything has been measured in our emulator, not on an MSX.

## A game that looks at its own screen

The players are not sprites: they are **six characters painted on the pitch**, two wide and three high. And to know who touches the ball, the program does not compare positions but **looks at what is drawn underneath** (0x45DA). The number of the character tells it whether it belongs to the red team, the blue one or a goalkeeper.

The only sprites are the ball, its shadow and the arrows.

## A pitch of 66 rows out of 27

Of the 66 rows of the pitch only 27 are stored: those of the two goals and those of the centre. **The rest is grass**, and it fills itself in.

## A trace of another machine

At 0x6670 there are 48 bytes of program that nobody runs. They send data to ports 0xBE and 0xBF, and on the MSX there is nothing there. They are those of the video chip of the **SG-1000**, the Sega machine the original was made for.

Most likely they were left over from that cartridge. We have not compared it.

## What it shares with the other Sega ones

The sound engine. Of its 507 instructions, these are also in:

| Game | |
|---|---|
| [Champion Pro Wrestling](https://antxiko.github.io/ChampionProWrestling-disassembly/) | 368 |
| [Champion Boxing](https://antxiko.github.io/ChampionBoxing-disassembly/) | 271 |
| [Bank Panic](https://antxiko.github.io/BankPanic-disassembly/) | 152 |

Outside the sound they share almost nothing.

## The memory

| Area | What is there |
|---|---|
| 0x4010-0x54CC | the program |
| 0x54CD-0x59FF | the texts, the positions and part of the pitch |
| 0x5A00-0x62FF | the sound |
| 0x6300-0x64BF | the rest of the pitch |
| 0x64C0-0x669F | the drawings of the players, and the SG-1000 leftover |
| 0x66A0-0x7FFF | the characters, the sprites and the title |
