# El juego

Fútbol visto desde arriba, **seis contra seis**: cinco y el portero. Contra el ordenador o entre dos.

![el partido acelerado](../imagenes/partido_entero_acelerado.gif)

*Un partido entero ganado en PROFESSIONAL, 1-0. **Va acelerado: lleva una imagen de cada veinte.** Lo juega un programa que solo pulsa teclas (`tools/jugador.py`).*

![elegir nivel](../imagenes/elegir_nivel.gif) ![el saque inicial](../imagenes/salida.gif)

*Los demás GIF van a su velocidad.*

## Los controles

| | Jugador 1 | Jugador 2 | Mando |
|---|---|---|---|
| moverse | cursores | E, X, S y F | palanca |
| tiro o pase alto | GRAPH | CTRL | botón 1 |
| pase raso | espacio | TAB | botón 2 |

STOP es la pausa, con un toque.

Se lleva siempre al jugador **más cercano al balón**, el de la flecha roja, que cambia solo. Y **las mismas teclas mueven a la vez a tu portero**, a izquierda y derecha.

## El balón

El balón se lleva **pisándolo**: con la dirección apretada, avanza un poco por delante. Suelto rueda sin parar hasta que lo toca alguien o sale.

| Golpe | | Llega |
|---|---|---|
| pase alto, botón 1 | vuela por encima de todos | a 18 casillas |
| tiro, botón 1 cerca de la portería | raso y fuerte | a 20 |
| pase raso, botón 2 | raso y corto | a 10 |

![el pase alto](../imagenes/pase_alto.gif) ![el pase raso](../imagenes/raso.gif)

**Por alto no hay gol**: el balón tiene que entrar por el suelo. Y mientras vuela no llevas a tu jugador: lo lleva el juego hacia el balón.

![gol en PROFESSIONAL](../imagenes/gol_en_professional.gif) ![gol en AMATEUR](../imagenes/gol_en_amateur.gif) ![gol del ordenador](../imagenes/gol_del_programa.gif)

## Los saques

![saque de banda](../imagenes/saque_de_banda.gif) ![córner a favor](../imagenes/corner_del_jugador.gif)

![córner en contra](../imagenes/corner_del_programa.gif) ![parada y saque](../imagenes/para_el_portero.gif)

*De banda, dos córneres y el portero.*

El de banda se saca **solo con el botón 2**. Si no se decide, el jugador saca por su cuenta.

**No hay faltas ni fuera de juego.**

## El partido

![el cambio de campo](../imagenes/segunda_parte.gif)

Dos partes de cinco minutos. El reloj se para en los saques y mientras la tiene el portero.

![la prórroga](../imagenes/prorroga.gif) ![el gol de oro](../imagenes/gol_de_oro_y_final.gif)

Con empate hay **prórroga sin reloj**, y el primer gol acaba el partido.

**No hay final**: sale GAME OVER, ganes o pierdas, y se vuelve al título. Ni campeonato ni récords.

![dos jugadores](../imagenes/dos_jugadores.gif)

*Con dos jugadores.*

![la demostración](../imagenes/muestra.gif)

*La demostración.*

## Los compañeros

Los cuatro que no llevas tienen su puesto: **a nueve casillas en diagonal del que mandas**, uno a cada lado. Uno se queda de defensa, otro en el centro y otro de delantero; el cuarto va por libre (0x4C73).
