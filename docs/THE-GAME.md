# The game

Football seen from above, **six a side**: five and the goalkeeper. Against the computer or between two.

![the match, speeded up](imagenes/partido_entero_acelerado.gif)

*A whole match won at PROFESSIONAL, 1-0. **It is speeded up: it has one picture in every twenty.** It is played by a program that only presses keys (`tools/jugador.py`).*

![choosing a level](imagenes/elegir_nivel.gif) ![the kick-off](imagenes/salida.gif)

*The other GIFs run at their own speed.*

## The controls

| | Player 1 | Player 2 | Joystick |
|---|---|---|---|
| move | cursor keys | E, X, S and F | stick |
| shot or high pass | GRAPH | CTRL | button 1 |
| low pass | space | TAB | button 2 |

STOP is the pause, with a tap.

You always have the player **nearest the ball**, the one with the red arrow, which changes by itself. And **the same keys move your goalkeeper at the same time**, left and right.

## The ball

You carry the ball by **stepping on it**: with the direction held, it moves a little ahead. Loose, it rolls without stopping until somebody touches it or it goes out.

| Kick | | Reaches |
|---|---|---|
| high pass, button 1 | flies over everybody | 18 cells |
| shot, button 1 near the goal | low and hard | 20 |
| low pass, button 2 | low and short | 10 |

![the high pass](imagenes/pase_alto.gif) ![the low pass](imagenes/raso.gif)

**There are no goals through the air**: the ball has to go in along the ground. And while it flies you do not control your player: the game takes him towards the ball.

![a goal at PROFESSIONAL](imagenes/gol_en_professional.gif) ![a goal at AMATEUR](imagenes/gol_en_amateur.gif) ![a goal by the computer](imagenes/gol_del_programa.gif)

## The restarts

![throw-in](imagenes/saque_de_banda.gif) ![corner for you](imagenes/corner_del_jugador.gif)

![corner against you](imagenes/corner_del_programa.gif) ![save and goal kick](imagenes/para_el_portero.gif)

*A throw-in, two corners and the goalkeeper.*

The throw-in is taken **only with button 2**. If you do not decide, the player takes it on his own.

**There are no fouls and no offside.**

## The match

![changing ends](imagenes/segunda_parte.gif)

Two halves of five minutes. The clock stops at restarts and while the goalkeeper has the ball.

![extra time](imagenes/prorroga.gif) ![the golden goal](imagenes/gol_de_oro_y_final.gif)

A draw leads to **extra time with no clock**, and the first goal ends the match.

**There is no ending**: you get GAME OVER, win or lose, and go back to the title. No championship and no high scores.

![two players](imagenes/dos_jugadores.gif)

*With two players.*

![the demo](imagenes/muestra.gif)

*The demo.*

## The team mates

The four you do not control have their place: **nine cells away, diagonally, from the one you lead**, one on each side. One stays in defence, another in midfield and another up front; the fourth roams free (0x4C73).
