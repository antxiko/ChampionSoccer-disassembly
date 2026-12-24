# Champion Soccer - commented disassembly

*(También [en español](README.es.md).)*

The commented disassembly of **Champion Soccer** (Sega / Pony Canyon, 1985) for the MSX, a 16 KB cartridge.

- **100 %** of the binary explained: 6,289 bytes of code and 10,095 of named data; not one byte unassigned.
- **51.3 %** of the instructions commented, 485 routines and labels.
- The listing reassembles into the dump **byte for byte** (`make verify`).
- The whole pitch, the kicks and the restarts: [THE GAME](docs/THE-GAME.md). What the computer does at each point of the pitch: [THE RIVAL](docs/THE-RIVAL.md).
- The shot that always goes in, the goalkeeper who only errs one way and other finds: [SECRETS AND BUGS](docs/SECRETS-AND-BUGS.md).
- Every picture and sound comes from reading the ROM or running it on an MSX emulated by us.

The site: <https://antxiko.github.io/ChampionSoccer-disassembly/>
(in Spanish: <https://antxiko.github.io/ChampionSoccer-disassembly/es/>).

## Rebuilding it

The image of the original is not distributed. Put yours in the root as `championsoccer.rom` (sha1 `821c611b...`) and run `make`. The details are in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal

The game belongs to its rights holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
