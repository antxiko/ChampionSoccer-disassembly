# Secrets and bugs

## The shot that always goes in

![the map of shots](imagenes/tiros_que_entran.png)

*Where the shot goes in from at PROFESSIONAL, with nobody in the way, in 20 tries. Yellow, all 20; orange, 10 or more; grey, fewer. It was measured by placing the ball and the players by hand.*

**From the right, across to the other corner, with button 1.** From the four best spots 40 out of 40 went in. The ball crosses the goal faster than the goalkeeper walks.

From the same spots on the left 20 out of 40 went in, or fewer.

## A goalkeeper who only errs one way

In the two top levels, when the computer's goalkeeper is wrong **he always goes to the right**. The program draws a random number to see whether he errs, and uses the same one to choose the side. But the numbers that make him err are all small, and with them the side is always the same (0x4B7D).

## It looks at the wrong goalkeeper

In the second half, to decide whether to shoot straight or across, the computer should look at your goalkeeper. **It looks at its own**, who is at the other end of the pitch (0x4A22).

## The goalkeepers do not change ends

![the change](imagenes/segunda_parte.gif)

At half time, the program moves five from each team to the other side, not six. Each goalkeeper stays in his goal and **goes on to play for the other team** (`cambia_de_campo`, 0x531A). It does not show: both dress the same, in black.

## In disputes, number 1 wins

If both teams hit the ball at the same moment, team 1 is looked at first, and the other **is not even looked at** (0x49B5). Between two people as well.

## The Brazilian version

![the title](imagenes/copa_do_mundo_titulo.png) ![the menu](imagenes/copa_do_mundo_nivel.png) ![the match](imagenes/copa_do_mundo_partido.png)

*Copa do Mundo, by Disprosoft, 1986.*

It is this same cartridge moved to tape, with the texts in Portuguese and Sega's signature wiped out. Of the 166 bytes that change, 165 are letters.

The one left belongs to the program, and it is a single bit: **the goalkeeper you control can no longer go right** (0x4C0A). Most likely it is a recording error.

## Smaller things

- **The pause that will not stay put**: if you hold STOP down, the game goes in and out of the pause by itself (`en_pausa`, 0x502F).
- **The first second lasts three**: the clock starts by counting 60 frames and then 20 per second (0x56CF).
- **A hundred goals are zero**: the score has two digits (0x44A3).
- **Unused**: two arrows, a second line of signature, two routines and a table.
