# Secretos y fallos

## El tiro que entra siempre

![el mapa de tiros](../imagenes/tiros_que_entran.png)

*Desde dónde entra el tiro en PROFESSIONAL, sin nadie en medio, en 20 intentos. Amarillo, los 20; naranja, 10 o más; gris, menos. Está medido colocando el balón y los jugadores a mano.*

**Desde la derecha, cruzado hacia la otra esquina, con el botón 1.** Desde los cuatro mejores sitios entraron 40 de 40. El balón cruza la portería más deprisa de lo que anda el portero.

Desde los mismos sitios de la izquierda entraron 20 de 40, o menos.

## Un portero que solo falla hacia un lado

En los dos niveles altos, cuando el portero del ordenador se equivoca **va siempre a la derecha**. El programa saca un número al azar para saber si falla, y usa el mismo para elegir el lado. Pero los números que hacen fallar son todos pequeños, y con ellos el lado sale siempre igual (0x4B7D).

## Mira al portero que no es

En la segunda parte, para decidir si tira recto o cruzado, el ordenador debería mirar a tu portero. **Mira al suyo**, que está en la otra punta del campo (0x4A22).

## Los porteros no cambian de campo

![el cambio](../imagenes/segunda_parte.gif)

En el descanso, el programa cambia de lado a cinco de cada equipo, no a seis. Cada portero se queda en su portería y **pasa a jugar con el otro equipo** (`cambia_de_campo`, 0x531A). No se nota: los dos visten igual, de negro.

## En las disputas gana el 1

Si los dos equipos le dan al balón en el mismo momento, se mira primero al equipo 1, y al otro **ni se le mira** (0x49B5). También entre dos personas.

## La versión brasileña

![el título](../imagenes/copa_do_mundo_titulo.png) ![el menú](../imagenes/copa_do_mundo_nivel.png) ![el partido](../imagenes/copa_do_mundo_partido.png)

*Copa do Mundo, de Disprosoft, 1986.*

Es este mismo cartucho pasado a cinta, con los textos en portugués y la firma de Sega borrada. De los 166 bytes que cambian, 165 son letras.

El que queda es del programa, y es un solo bit: **el portero que llevas a mano ya no puede ir a la derecha** (0x4C0A). Lo más probable es que sea un error de la grabación.

## Cosas menores

- **La pausa que no se está quieta**: si se deja apretada STOP, el juego entra y sale de la pausa solo (`en_pausa`, 0x502F).
- **El primer segundo dura tres**: el reloj empieza contando 60 cuadros y luego 20 por segundo (0x56CF).
- **Cien goles son cero**: el marcador tiene dos cifras (0x44A3).
- **Sin usar**: dos flechas, una segunda línea de firma, dos rutinas y una tabla.
