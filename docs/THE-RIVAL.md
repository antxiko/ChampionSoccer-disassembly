# The rival

With the ball at its feet, the computer "presses" a direction and a button, like a player (`ataca`, 0x4A43). It looks at only three things: where the ball is, where you are and, near the goal, where the goalkeeper is.

## What it does at each point

![in the first half](imagenes/decide_primera_parte.png)

*In the first half, attacking downwards. White, it runs; red, it shoots; cream, it centres. The dot on each stroke is its tip. With you far away and your goalkeeper in the middle.*

![in the second half](imagenes/decide_segunda_parte.png)

*In the second, attacking upwards.*

- **Far from the goal**, it runs straight.
- **On the two diagonals that end inside the goal**, it shoots. That is why you see those two red lines.
- **In the area**, it shoots straight, or across if the goalkeeper is in the way. Next to the touchline, it centres.
- **With you on top of it**, far from the goal it kicks the ball forward, and near it dodges to the side with more room.

Our copy of those rules (`tools/programa.py`) matches what the cartridge does in all 14,112 situations tried.

## The three levels

**Only two things change** (`tira_segun_el_nivel`, 0x4ABD, and `portero_del_programa`, 0x4B6A):

| | AMATEUR | SEMI-PROFESSIONAL | PROFESSIONAL |
|---|---|---|---|
| shoots with the right button | 1 time in 16 | half | always |
| its goalkeeper goes the wrong way | 15 in 16 | 1 in 4 | 1 in 8 |

They do not run faster, or think faster, and the time does not change. At AMATEUR, the goalkeeper **is wrong almost every time**.

Our program has won with the keys at all three: 8-4, 3-1 and 1-0, and another at PROFESSIONAL by 3-2 in extra time. It has also lost many: we have not measured how much harder each level is.
