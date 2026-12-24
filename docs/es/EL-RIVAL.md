# El rival

Con el balón en los pies, el ordenador «pulsa» una dirección y un botón, como un jugador (`ataca`, 0x4A43). Solo mira tres cosas: dónde está el balón, dónde estás tú y, cerca de la portería, dónde está el portero.

## Qué hace en cada punto

![en la primera parte](../imagenes/decide_primera_parte.png)

*En la primera parte, atacando hacia abajo. Blanco, corre; rojo, tira; crema, centra. El punto de cada trazo es la punta. Contigo lejos y tu portero en el centro.*

![en la segunda parte](../imagenes/decide_segunda_parte.png)

*En la segunda, atacando hacia arriba.*

- **Lejos de la portería**, corre recto.
- **En las dos diagonales que acaban dentro de la portería**, tira. Por eso se ven esas dos líneas rojas.
- **En el área**, tira de frente, o cruzado si el portero lo tapa. Pegado a la banda, centra.
- **Contigo encima**, lejos de la portería la golpea hacia delante, y cerca te esquiva hacia el lado con más campo.

Nuestra copia de esas reglas (`tools/programa.py`) acierta lo que hace el cartucho en las 14.112 situaciones probadas.

## Los tres niveles

**Solo cambian dos cosas** (`tira_segun_el_nivel`, 0x4ABD, y `portero_del_programa`, 0x4B6A):

| | AMATEUR | SEMI-PROFESSIONAL | PROFESSIONAL |
|---|---|---|---|
| tira con el botón bueno | 1 de cada 16 veces | la mitad | siempre |
| su portero va al lado que no es | 15 de cada 16 | 1 de cada 4 | 1 de cada 8 |

No corren más, ni piensan más deprisa, ni cambia el tiempo. En AMATEUR, el portero **se equivoca casi siempre**.

Nuestro programa ha ganado con las teclas en los tres: 8-4, 3-1 y 1-0, y otro en PROFESSIONAL por 3-2 en la prórroga. También ha perdido muchos: cuánto más difícil es cada nivel no lo hemos medido.
