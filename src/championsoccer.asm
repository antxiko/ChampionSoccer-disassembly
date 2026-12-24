; ==========================================================================
; Champion Soccer - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: Cabecera del cartucho: "AB" e INIT en 0x4010
;   0x4000..0x4010  (16 bytes)

; ----------------------------------------------------------------------
; =====  Cabecera del cartucho y arranque  =====
; ----------------------------------------------------------------------
DATA_cabecera:
	defb 041h,042h,010h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............

; ======================================================================
; CODIGO 0x4010..0x4fe7  (4055 bytes)
; ======================================================================


arranque:		; INIT: pila, ranuras, gancho de la interrupcion y pantalla
	di			;4010   ; sin interrupciones hasta tenerlo todo puesto
	ld sp,0e7ffh		;4011   ; la pila, debajo de la zona de trabajo de la BIOS
	im 1		;4014   ; la BIOS atiende la interrupcion en 0x0038
	call 00138h		;4016   ; BIOS RSLREG - Reads the primary slot register | que ranura ve cada pagina
	and 00ch		;4019   ; la de la pagina 1, que es donde esta el cartucho
	rrca			;401b   ; baja los dos bits
	rrca			;401c
	ld h,080h		;401d   ; la pagina 2
	call 00024h		;401f   ; BIOS ENASLT - Switches to specified slot and page definitively | la misma ranura alli: en un cartucho de 16 KB no hay nada que ver
	ld a,0c3h		;4022   ; un JP...
	ld (0fd9ah),a		;4024   ; ...en H.KEYI, que la BIOS llama en cada interrupcion
	ld hl,interrupcion		;4027   ; y a donde salta
	ld (0fd9bh),hl		;402a
	call prepara_pantalla		;402d   ; los ocho registros del VDP y la VRAM a cero
	ld iy,0e329h		;4030   ; IY apunta siempre a la cuenta de la pausa
vuelve_al_titulo:		; Se vuelve aqui al acabar el partido y al acabar la muestra
	ld hl,0e000h		;4034   ; todas las variables, tambien las de sonido
	ld bc,003a0h		;4037   ; de 0xE000 a 0xE39F
	xor a			;403a   ; con ceros
	call llena		;403b
	call calla		;403e   ; calla las tres voces
	call valores_de_salida		;4041   ; las variables con su valor de salida
	jr titulo		;4044   ; al titulo, saltando la rutina del gancho

; ----------------------------------------------------------------------
; =====  La interrupcion: el sonido y la cuenta de cuadros  =====
; ----------------------------------------------------------------------
interrupcion:		; La llama H.KEYI
	call 0013eh		;4046   ; BIOS RDVDP - Reads VDP status register | el estado del VDP
	and a			;4049   ; bit 7: es la del cuadro?
	jp p,L_4057		;404a   ; si no, fuera
	call sonido		;404d   ; un cuadro de sonido
	ld hl,(0e325h)		;4050   ; la cuenta que mira espera_cuadros
	inc hl			;4053   ; una mas
	ld (0e325h),hl		;4054   ; interrupciones que han pasado
L_4057:
	ei			;4057   ; el resto lo hace la BIOS al volver
	ret			;4058
espera:		; B vueltas largas, C veces
	ex (sp),hl			;4059   ; los dos ex solo gastan tiempo
	ex (sp),hl			;405a
	add hl,bc			;405b
	djnz espera		;405c
	dec c			;405e   ; vuelta larga
	jr nz,espera		;405f
	ret			;4061
tecla_stop:		; Cuenta lecturas seguidas de STOP apretada: a la cuarta, para o reanuda
	push hl			;4062
	push af			;4063
	ld hl,0e398h		;4064   ; lecturas con la tecla abajo
	inc (hl)			;4067
	ld a,(hl)			;4068
	cp 004h		;4069   ; hacen falta cuatro
	jr nc,L_4070		;406b   ; a la cuarta
	pop af			;406d
	pop hl			;406e
	ret			;406f
L_4070:
	ld (hl),000h		;4070   ; y a contar de cero
	pop af			;4072
	pop hl			;4073
	ld (iy+000h),014h		;4074   ; veinte esperas antes de mirar otra vez
	ret			;4078

; ----------------------------------------------------------------------
; =====  El titulo  =====
; ----------------------------------------------------------------------
titulo:		; Monta la pantalla de titulo
	ld hl,03800h		;4079   ; la tabla de nombres entera
	ld bc,00300h		;407c   ; 24 filas
	ld a,0d1h		;407f   ; 0xD1 es el hueco
	call 00056h		;4081   ; BIOS FILVRM - Fills VRAM with value
	call sube_graficos		;4084   ; los graficos del partido, en los tres tercios
	ld hl,078c0h		;4087   ; encima, en el tercio de arriba, letras y rotulo del titulo
	ld de,00000h		;408a   ; tercio de arriba
	ld bc,003a0h		;408d   ; 116 caracteres
	call 0005ch		;4090   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,07c60h		;4093   ; y sus colores
	ld de,02000h		;4096   ; los colores del tercio de arriba
	ld bc,003a0h		;4099
	call 0005ch		;409c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,076a0h		;409f   ; los 17 sprites de 16 x 16
	ld de,01800h		;40a2   ; la tabla de dibujos de los sprites
	ld bc,00220h		;40a5   ; 544 bytes
	call 0005ch		;40a8   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0e065h		;40ab   ; la copia de la pantalla en RAM, desde la fila 2
	ld bc,002c0h		;40ae   ; 22 filas
	ld a,0d1h		;40b1   ; al hueco
	call llena		;40b3
	ld hl,0e08dh		;40b6   ; fila 3, columna 8
	ld de,05616h		;40b9   ; el rotulo CHAMPION SOCCER, 17 x 5
	ld bc,01105h		;40bc   ; 17 de ancho y 5 de alto
	call copia_bloque		;40bf
	ld hl,05540h		;40c2   ; "ORIGINAL GAME:(C) SEGA 1984"
	ld de,0e2a7h		;40c5   ; fila 20, columna 2
	ld bc,00019h		;40c8   ; 25 letras
	ldir		;40cb
	ld hl,0e149h		;40cd   ; fila 9, columna 4
	ld de,05559h		;40d0   ; la linea de la tecla 1, con el aviso de siempre
	ld bc,01803h		;40d3   ; tres filas de 24
	call copia_bloque		;40d6
	ld hl,055a1h		;40d9   ; "REPROGRAMMED GAME:(C) SEGA 1985"
	ld de,0e307h		;40dc   ; fila 23, columna 2
	ld bc,0001dh		;40df   ; 29 letras
	ldir		;40e2
	ld hl,0e1e9h		;40e4   ; fila 14, columna 4
	ld de,055beh		;40e7   ; la linea de la tecla 2
	ld bc,01803h		;40ea
	call copia_bloque		;40ed
vuelta_del_titulo:		; Una vuelta por cuadro, en el titulo y en la muestra
	ld hl,0e332h		;40f0   ; las marcas del partido
	res 7,(hl)		;40f3   ; todavia no juega nadie
	res 2,(hl)		;40f5   ; ni son dos
	call espera_un_cuadro		;40f7   ; el titulo tambien va a veinte cuadros por segundo
	call pide_un_jugador		;40fa   ; 1, espacio o un boton del mando 1?
	dec b			;40fd   ; B menos uno: queda en cero o mas si se ha pulsado algo
	jp p,elige_nivel		;40fe   ; si: a elegir nivel
	call pide_dos_jugadores		;4101   ; 2 o un boton del mando 2?
	dec b			;4104
	jp m,sin_tocar_nada		;4105   ; nada: sigue la espera
	ld hl,0e332h		;4108   ; las marcas del partido
	set 2,(hl)		;410b   ; dos jugadores
	set 7,(hl)		;410d   ; y juega alguien

; ----------------------------------------------------------------------
; =====  El partido  =====
; ----------------------------------------------------------------------
partido:		; Un partido, de uno o de dos
	call sale_el_campo		;410f
vuelta_del_partido:		; Bucle principal: un cuadro del juego cada tres del MSX
	ld sp,0e7ffh		;4112   ; la pila a su sitio: de los saques se sale a saltos
	call espera_un_cuadro		;4115   ; espera al cuadro y sube pantalla y sprites
	call un_cuadro		;4118   ; las reglas
	jr vuelta_del_partido		;411b
sale_el_campo:		; Pone el campo, el marcador y los jugadores
	call valores_de_salida		;411d
	ld bc,0a201h		;4120   ; registro 1: pantalla apagada
	call pon_registro		;4123
	call sube_graficos		;4126
	ld hl,05833h		;4129   ; HOME, VS, VSTR y TIME, y su fila de cifras
	ld de,03800h		;412c   ; las dos primeras filas
	ld bc,00040h		;412f
	call 0005ch		;4132   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,060h		;4135   ; los dos sprites del balon, fuera de la vista
	ld (0e37dh),a		;4137   ; el sprite del balon
	ld (0e381h),a		;413a   ; el sprite de las manchas
	call pinta		;413d   ; de fondo, los jugadores en su sitio
	ld bc,0e201h		;4140   ; pantalla encendida
	call pon_registro		;4143
	ld hl,0e332h		;4146   ; las marcas del partido
	bit 7,(hl)		;4149   ; es la muestra?
	jr nz,L_4154		;414b   ; juega alguien: con ceremonia
	ld a,082h		;414d   ; en la muestra, solo el silbato
	call pide_sonido		;414f
	jr L_4169		;4152
L_4154:
	ld a,086h		;4154   ; la musica de salida
	call pide_sonido		;4156
	ld b,014h		;4159   ; un segundo
	call espera_cuadros		;415b
	ld hl,0551fh		;415e   ; "FIRST HALF"
	call rotulo		;4161
	ld b,028h		;4164   ; otros dos
	call espera_cuadros		;4166   ; el campo tarda en salir tres segundos y medio
L_4169:
	call pinta		;4169   ; borra el rotulo al repintar
	ld b,01eh		;416c   ; 30 cuadros, 1,5 segundos
	call espera_cuadros		;416e
	ret			;4171
un_cuadro:		; Lo que pasa en un cuadro del juego
	ld b,006h		;4172   ; seis de los doce jugadores: cada uno se mueve un cuadro si y otro no
L_4174:
	push bc			;4174
	call mueve_al_siguiente		;4175
	pop bc			;4178
	djnz L_4174		;4179   ; seis veces
	call pinta		;417b   ; campo y jugadores, en la copia de la pantalla
	call mueve_balon		;417e   ; el balon
	call el_mas_cercano		;4181   ; quien es el mas cercano en cada equipo
	call toca_el_balon		;4184   ; quien toca el balon y que hace con el
	call reloj		;4187   ; el tiempo
	ret			;418a

; ----------------------------------------------------------------------
; =====  Elegir nivel  =====
; ----------------------------------------------------------------------
elige_nivel:		; Tres niveles, solo para un jugador
	ld hl,0e332h		;418b   ; las marcas del partido
	res 2,(hl)		;418e   ; no son dos
	set 7,(hl)		;4190   ; juega alguien
	call valores_de_salida		;4192
	ld hl,03800h		;4195   ; borra el marcador
	ld bc,00040h		;4198
	ld a,0d1h		;419b
	call 00056h		;419d   ; BIOS FILVRM - Fills VRAM with value
	ld hl,0e065h		;41a0   ; y el resto de la pantalla
	ld bc,002c0h		;41a3
	ld a,0d1h		;41a6
	call llena		;41a8
	ld hl,054cdh		;41ab   ; "SKILL LEVEL"
	ld de,0e0cfh		;41ae   ; fila 5, columna 10
	ld bc,0000bh		;41b1   ; once letras
	ldir		;41b4
	ld hl,054d8h		;41b6   ; "AMATEUR"
	ld de,0e16dh		;41b9   ; fila 10
	ld bc,00007h		;41bc   ; siete
	ldir		;41bf
	ld hl,054dfh		;41c1   ; "SEMI-PROFESSIONAL"
	ld de,0e1adh		;41c4   ; fila 12
	ld bc,00011h		;41c7   ; diecisiete
	ldir		;41ca
	ld hl,054f0h		;41cc   ; "PROFESSIONAL"
	ld de,0e1edh		;41cf   ; fila 14
	ld bc,0000ch		;41d2   ; doce
	ldir		;41d5
	ld a,02ch		;41d7   ; la flecha es el segundo sprite
	ld (0e37ah),a		;41d9   ; su columna
	ld a,04ch		;41dc   ; a la altura de AMATEUR
	ld (0e379h),a		;41de   ; la flecha del 2
	ld a,003h		;41e1   ; 3 es AMATEUR, 2 SEMI-PROFESSIONAL y 1 PROFESSIONAL
	ld (0e395h),a		;41e3   ; el nivel: 1 PROFESSIONAL, 3 AMATEUR
	ld b,014h		;41e6   ; un segundo, para soltar la tecla
	jr L_41EC		;41e8
L_41EA:
	ld b,005h		;41ea   ; lee los mandos cada cinco cuadros
L_41EC:
	call espera_cuadros		;41ec
	call lee_jugador_1		;41ef
	dec b			;41f2
	jp p,L_4221		;41f3   ; con un boton, empieza
	ld b,001h		;41f6   ; arriba, mas facil
	cp 001h		;41f8   ; 1 es arriba
	jr z,L_4202		;41fa
	ld b,0ffh		;41fc   ; abajo, mas dificil
	cp 005h		;41fe   ; 5 es abajo
	jr nz,L_41EA		;4200   ; ni arriba ni abajo
L_4202:
	ld a,(0e395h)		;4202   ; el nivel: 1 PROFESSIONAL, 3 AMATEUR
	add a,b			;4205   ; el nivel, mas o menos uno
	dec a			;4206   ; de 0 a 2
	cp 003h		;4207   ; fuera de ahi no hace nada
	jr nc,L_41EA		;4209   ; no cambia
	inc a			;420b   ; vuelve a ser de 1 a 3
	ld (0e395h),a		;420c   ; el nivel: 1 PROFESSIONAL, 3 AMATEUR
	ld b,06ch		;420f   ; altura de la flecha en PROFESSIONAL
	dec a			;4211   ; era 1?
	jr z,L_421B		;4212
	ld b,05ch		;4214   ; en SEMI-PROFESSIONAL
	dec a			;4216   ; era 2?
	jr z,L_421B		;4217
	ld b,04ch		;4219   ; en AMATEUR
L_421B:
	ld a,b			;421b
	ld (0e379h),a		;421c   ; la flecha del 2
	jr L_41EA		;421f   ; lee otra vez
L_4221:
	ld a,0c0h		;4221   ; esconde la flecha
	ld (0e379h),a		;4223   ; la flecha del 2
	jp partido		;4226

; ----------------------------------------------------------------------
; =====  Nadie toca nada: la muestra  =====
; ----------------------------------------------------------------------
sin_tocar_nada:		; Cuenta los cuadros del titulo y juega solo un rato
	ld hl,(0e392h)		;4229   ; empieza en 500
	dec hl			;422c   ; un cuadro menos
	ld a,h			;422d
	or l			;422e
	jp z,vuelve_al_titulo		;422f   ; a cero, al titulo otra vez
	ld (0e392h),hl		;4232   ; los cuadros del titulo
	or a			;4235
	ld de,0012ch		;4236   ; 300: han pasado doscientos, diez segundos de titulo
	sbc hl,de		;4239   ; cuanto falta para la muestra
	jr c,L_4250		;423b   ; ya se esta jugando la muestra
	jr z,L_4242		;423d
	jp vuelta_del_titulo		;423f   ; aun es el titulo
L_4242:
	call sale_el_campo		;4242   ; justo 300: saca el campo
	ld a,001h		;4245   ; la muestra va siempre en PROFESSIONAL
	ld (0e395h),a		;4247   ; el nivel: 1 PROFESSIONAL, 3 AMATEUR
	ld hl,0012ch		;424a   ; la muestra dura otros 300, quince segundos
	ld (0e392h),hl		;424d   ; los cuadros del titulo
L_4250:
	ld sp,0e7ffh		;4250   ; un cuadro de partido, sin que juegue nadie
	call un_cuadro		;4253
	jp vuelta_del_titulo		;4256   ; y a mirar las teclas

; ----------------------------------------------------------------------
; =====  Teclado y mandos  =====
; ----------------------------------------------------------------------
L_4259:
	and 0c0h		;4259   ; arriba y abajo del mando 2 llegan en los bits 6 y 7
	ld d,a			;425b
	jr L_4272		;425c
lee_jugador_2:		; Direccion en A (0 a 8) y botones en B
	scf			;425e   ; acarreo: jugador 2
	jr L_4262		;425f
lee_jugador_1:		; Lo mismo para el jugador 1. El bit 1 de B es el boton 2 (espacio) y el bit 0 el boton 1 (GRAPH)
	or a			;4261   ; sin acarreo: jugador 1
L_4262:
	push af			;4262
	di			;4263
	call lee_palancas		;4264   ; los dos mandos
	ld d,a			;4267
	pop af			;4268
	push af			;4269
	ld a,d			;426a
	jr c,L_4259		;426b
	and 03fh		;426d   ; los seis bits del mando 1
	ld d,a			;426f
	ld b,000h		;4270   ; nada del mando 2
L_4272:
	or b			;4272   ; algo apretado en el mando?
	ld a,d			;4273
	jr z,L_42DA		;4274   ; no: el teclado
	rlca			;4276   ; los dos bits altos, a B
	rl b		;4277   ; arriba
	rlca			;4279
	rl b		;427a   ; abajo
	srl a		;427c   ; fuera los dos bits que ya estan en B
	srl a		;427e
	ld d,a			;4280
L_4281:
	pop af			;4281   ; cual de los dos es?
	push af			;4282
	jr nc,L_4286		;4283   ; el 1 se queda como estaba
	ld d,b			;4285   ; el 2 lleva en B sus seis bits
L_4286:
	ld a,d			;4286
	ld b,000h		;4287   ; los botones, a B
	rlca			;4289   ; dos sitios de sobra
	rlca			;428a   ; los bits 4 y 5 son los botones
	rlca			;428b
	rl b		;428c   ; bit 5, el boton 2
	rlca			;428e
	rl b		;428f   ; bit 4, el boton 1
	pop af			;4291   ; jugador 1?
	jp nc,L_42A4		;4292   ; el 1
	jp L_42BF		;4295   ; el 2
L_4298:
	ld a,d			;4298   ; las cuatro direcciones
	and 00fh		;4299   ; fuera los botones
	ld e,a			;429b
direccion:		; De los cuatro bits de las flechas a una direccion de 1 a 8, en el sentido del reloj desde arriba
	ld d,000h		;429c
	ld hl,056dah		;429e   ; la tabla de 0x56DA
	add hl,de			;42a1   ; una entrada por combinacion
	ld a,(hl)			;42a2
	ret			;42a3
L_42A4:
	ld a,008h		;42a4   ; fila 8 del teclado
	call 00141h		;42a6   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;42a9   ; espacio
	jp nz,L_42B0		;42ab
	set 1,b		;42ae   ; es el boton 2, aunque se este usando la palanca
L_42B0:
	ld a,006h		;42b0   ; fila 6
	call 00141h		;42b2   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;42b5   ; GRAPH
	jp nz,L_4298		;42b7
	set 0,b		;42ba   ; es el boton 1
	jp L_4298		;42bc
L_42BF:
	ld a,007h		;42bf   ; fila 7
	call 00141h		;42c1   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 3,a		;42c4   ; TAB, boton 2 del jugador 2
	jp nz,L_42CB		;42c6
	set 1,b		;42c9
L_42CB:
	ld a,006h		;42cb   ; fila 6
	call 00141h		;42cd   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;42d0   ; CTRL, su boton 1
	jp nz,L_4298		;42d2   ; no
	set 0,b		;42d5   ; si: boton 1
	jp L_4298		;42d7
L_42DA:
	ld d,000h		;42da   ; D recoge los botones y flechas del 1 y B los del 2
	ld e,d			;42dc
	ld a,003h		;42dd   ; fila 3
	call 00141h		;42df   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;42e2   ; E: arriba
	jp nz,L_42E9		;42e4
	set 0,b		;42e7   ; arriba
L_42E9:
	bit 3,a		;42e9   ; F: derecha
	jp nz,L_42F0		;42eb
	set 3,b		;42ee   ; derecha
L_42F0:
	ld a,005h		;42f0   ; fila 5
	call 00141h		;42f2   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;42f5   ; S: izquierda
	jp nz,L_42FC		;42f7
	set 2,b		;42fa   ; izquierda
L_42FC:
	bit 5,a		;42fc   ; X: abajo
	jp nz,L_4303		;42fe
	set 1,b		;4301   ; abajo
L_4303:
	ld a,006h		;4303   ; fila 6
	call 00141h		;4305   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;4308   ; CTRL: boton 1 del jugador 2
	jp nz,L_430F		;430a
	set 4,b		;430d   ; boton 1 del 2
L_430F:
	bit 2,a		;430f   ; GRAPH: boton 1 del jugador 1
	jp nz,L_4316		;4311
	set 4,d		;4314   ; boton 1 del 1
L_4316:
	ld a,007h		;4316   ; fila 7
	call 00141h		;4318   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 3,a		;431b   ; TAB: boton 2 del jugador 2
	jp nz,L_4322		;431d
	set 5,b		;4320   ; boton 2 del 2
L_4322:
	ld a,008h		;4322   ; fila 8
	call 00141h		;4324   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;4327   ; espacio: boton 2 del jugador 1
	jp nz,L_432E		;4329
	set 5,d		;432c   ; boton 2 del 1
L_432E:
	bit 4,a		;432e   ; flecha izquierda
	jp nz,L_4335		;4330
	set 2,d		;4333   ; izquierda
L_4335:
	bit 5,a		;4335   ; flecha arriba
	jp nz,L_433C		;4337
	set 0,d		;433a   ; arriba
L_433C:
	bit 6,a		;433c   ; flecha abajo
	jp nz,L_4343		;433e
	set 1,d		;4341   ; abajo
L_4343:
	bit 7,a		;4343   ; flecha derecha
	jp nz,L_434A		;4345
	set 3,d		;4348   ; derecha
L_434A:
	ld e,b			;434a
	jp L_4281		;434b   ; a partir de aqui, igual que con el mando
pide_un_jugador:		; B sale mayor que cero si se pide jugar solo
	ld d,000h		;434e
	ld a,008h		;4350   ; fila 8
	call 00141h		;4352   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 0,a		;4355   ; espacio
	jr nz,L_435A		;4357
	inc d			;4359   ; pedido
L_435A:
	ld a,000h		;435a   ; fila 0
	call 00141h		;435c   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 1,a		;435f   ; la tecla 1
	jr nz,L_4364		;4361
	inc d			;4363   ; pedido
L_4364:
	call lee_palancas		;4364   ; los mandos
	bit 4,a		;4367   ; boton 1 del mando 1
	jr z,L_436C		;4369
	inc d			;436b   ; pedido
L_436C:
	bit 5,a		;436c   ; y el boton 2
	ld b,d			;436e
	ret z			;436f
	inc b			;4370   ; pedido
	ret			;4371
pide_dos_jugadores:		; Lo mismo para dos
	ld d,000h		;4372
	ld a,000h		;4374   ; fila 0
	call 00141h		;4376   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 2,a		;4379   ; la tecla 2
	jr nz,L_437E		;437b
	inc d			;437d   ; pedido
L_437E:
	call lee_palancas		;437e   ; los mandos
	bit 2,b		;4381   ; boton 1 del mando 2
	jr z,L_4386		;4383
	inc d			;4385   ; pedido
L_4386:
	bit 3,b		;4386   ; y el boton 2
	ld b,d			;4388
	ret z			;4389
	inc b			;438a   ; pedido
	ret			;438b

; ----------------------------------------------------------------------
; =====  Pintar el campo y los jugadores  =====
; ----------------------------------------------------------------------
L_438C:
	dec a			;438c   ; sube
	jr L_439E		;438d   ; y ahi se queda
pinta:		; Mueve la vista una fila hacia donde toca y pinta campo y jugadores en la copia de RAM
	ld a,(0e373h)		;438f   ; a donde quiere ir la vista
	ld b,a			;4392
	ld a,(0e374h)		;4393   ; donde esta
	ld c,a			;4396
	sub b			;4397   ; iguales?
	ld a,c			;4398
	jr z,L_43A1		;4399   ; ya ha llegado
	jr nc,L_438C		;439b   ; una fila mas arriba
	inc a			;439d   ; o una mas abajo
L_439E:
	ld (0e374h),a		;439e   ; la fila de arriba de la vista
L_43A1:
	ld hl,0e065h		;43a1   ; 22 filas de 32
	ld bc,002c0h		;43a4
	ld a,022h		;43a7   ; 0x22 es la hierba lisa
	call llena		;43a9
	ld a,0e4h		;43ac   ; la banda izquierda
	ld hl,0e067h		;43ae   ; columna 2
	ld c,002h		;43b1   ; las dos bandas
L_43B3:
	ld b,016h		;43b3   ; las 22 filas
L_43B5:
	ld (hl),a			;43b5
	ld de,00020h		;43b6   ; una fila mas abajo
	add hl,de			;43b9
	djnz L_43B5		;43ba
	ld hl,0e082h		;43bc   ; columna 29
	ld a,0e5h		;43bf   ; la banda derecha
	dec c			;43c1   ; falta la derecha
	jr nz,L_43B3		;43c2
	ld a,(0e374h)		;43c4   ; la fila del campo que sale arriba del todo
	ld c,a			;43c7
	push bc			;43c8
	ld a,00bh		;43c9   ; el dibujo de arriba son 11 filas
	sub c			;43cb
	jr z,L_43DC		;43cc   ; no se ve
	jr c,L_43DC		;43ce   ; nada que pintar de arriba
	ld de,056eah		;43d0   ; la porteria y el area de arriba
	call salta_filas		;43d3   ; salta las filas que han quedado por encima
	ld hl,0e067h		;43d6   ; su columna 2
	call copia_bloque		;43d9
L_43DC:
	pop bc			;43dc   ; ahora el centro: filas 31 a 34
	push bc			;43dd
	ld a,023h		;43de   ; 35
	sub c			;43e0
	jr z,L_4408		;43e1   ; pasado de largo
	jr c,L_4408		;43e3   ; ya ha pasado
	cp 004h		;43e5   ; asoma por arriba?
	jp c,L_447A		;43e7   ; solo quedan de una a tres filas
	ld a,c			;43ea
	sub 009h		;43eb   ; o por abajo?
	jr z,L_4408		;43ed
	jr c,L_4408		;43ef   ; todavia no llega
	cp 004h		;43f1   ; cuantas de las cuatro filas se ven
	jr c,L_43F7		;43f3
	ld a,004h		;43f5   ; como mucho las cuatro
L_43F7:
	push af			;43f7
	ld a,020h		;43f8   ; en que fila de la vista empieza
	sub c			;43fa
	call fila_de_campo		;43fb
	ld de,06300h		;43fe   ; la raya del medio y el circulo
L_4401:
	pop af			;4401
	ld c,a			;4402
	ld b,01ch		;4403   ; 28 columnas
	call copia_bloque		;4405
L_4408:
	pop bc			;4408
	push bc			;4409
	ld a,c			;440a
	sub 020h		;440b   ; el dibujo de abajo empieza en la fila 54
	jr z,L_4422		;440d
	jr c,L_4422		;440f   ; tampoco se ve el fondo de abajo
	push af			;4411
	ld a,037h		;4412   ; en que fila de la vista
	sub c			;4414   ; su primera fila en la vista
	call fila_de_campo		;4415
	pop af			;4418
	ld c,a			;4419
	ld b,01ch		;441a
	ld de,06370h		;441c   ; el area y la porteria de abajo
	call copia_bloque		;441f
L_4422:
	pop bc			;4422
	ld a,(0e345h)		;4423   ; la fila del primero de cada equipo
	ld b,a			;4426
	ld a,(0e333h)		;4427   ; la primera ficha del equipo 1
	cp b			;442a   ; cual esta mas arriba?
	jr nc,L_4434		;442b   ; el 1 mas abajo o igual
	ld b,00ch		;442d   ; el 1: los doce de corrido
	ld hl,0e333h		;442f   ; la primera ficha del equipo 1
	jr pinta_jugadores		;4432
L_4434:
	ld hl,0e345h		;4434   ; el 2: primero su equipo
	ld b,006h		;4437   ; seis fichas
	call pinta_jugadores		;4439
	ld hl,0e333h		;443c   ; y encima el 1
	ld b,006h		;443f   ; otras seis
pinta_jugadores:		; B fichas desde HL, cada una de 2 x 3 caracteres
	push bc			;4441
	ld a,(hl)			;4442   ; la fila
	push hl			;4443
	sub c			;4444   ; respecto a la vista
	jr c,L_448B		;4445   ; por encima de la vista
	cp 016h		;4447   ; por debajo de la vista?
	jr nc,L_4472		;4449
	call cuantas_filas		;444b
L_444E:
	pop hl			;444e   ; donde cae en la copia
	call suma_columna		;444f
	inc hl			;4452   ; la columna
	ld b,(hl)			;4453   ; el numero de dibujo
	push hl			;4454
	ld hl,064bah		;4455   ; seis caracteres por dibujo, desde 0x64C0
	inc b			;4458   ; la cuenta, de uno en adelante
	push de			;4459
	ld e,006h		;445a   ; 2 x 3
	ld d,000h		;445c
L_445E:
	add hl,de			;445e   ; uno mas porque la cuenta empieza en uno
	djnz L_445E		;445f
	inc a			;4461
L_4462:
	dec a			;4462   ; y salta las filas que tapa el borde de arriba
	jr z,L_4468		;4463   ; nada que saltar
	inc hl			;4465   ; un caracter menos
	jr L_4462		;4466
L_4468:
	pop de			;4468
	ex de,hl			;4469
	ld b,002h		;446a   ; dos columnas
	call copia_bloque		;446c
	pop hl			;446f
	jr L_4475		;4470
L_4472:
	pop hl			;4472   ; no se ve
	inc hl			;4473
	inc hl			;4474
L_4475:
	inc hl			;4475   ; el siguiente
	pop bc			;4476
	djnz pinta_jugadores		;4477   ; otra ficha
	ret			;4479
L_447A:
	push af			;447a   ; lo que asoma del centro por arriba
	ld de,06300h		;447b
	ld a,c			;447e
	sub 01fh		;447f   ; cuantas filas ya no se ven
	ld c,a			;4481
	call salta_filas		;4482   ; las salta
	ld hl,0e067h		;4485   ; su columna 2
	jp L_4401		;4488
L_448B:
	add a,002h		;448b   ; le faltan una o dos filas por arriba?
	jr nc,L_4472		;448d   ; del todo fuera
	call cortado_por_arriba		;448f   ; pinta solo el resto
	jr L_444E		;4492

; ----------------------------------------------------------------------
; =====  Goles y marcador  =====
; ----------------------------------------------------------------------
gol_del_1:		; Un gol para el jugador 1 (HOME)
	ld hl,03828h		;4494   ; fila 1, columna 8
	ld de,0e38ch		;4497   ; los goles del 1
	jr L_44A2		;449a
gol_del_2:		; Un gol para el jugador 2 o el programa (VSTR)
	ld hl,03832h		;449c   ; fila 1, columna 18
	ld de,0e38dh		;449f   ; los goles del 2
L_44A2:
	ld a,(de)			;44a2   ; el marcador
	add a,001h		;44a3   ; los goles van en decimal
	daa			;44a5
	ld (de),a			;44a6   ; guardado
	call dos_cifras		;44a7   ; y a la pantalla
	ld a,082h		;44aa   ; el silbato
	call pide_sonido		;44ac
	ld b,028h		;44af   ; dos segundos
	call espera_cuadros		;44b1
	ld a,081h		;44b4   ; y el sonido del gol
	call pide_sonido		;44b6
	ret			;44b9

; ----------------------------------------------------------------------
; =====  El reloj  =====
; ----------------------------------------------------------------------
reloj:		; Cinco minutos por parte, contados en cuadros del juego
	ld hl,0e38fh		;44ba   ; los cuadros del segundo
	dec (hl)			;44bd   ; veinte cuadros hacen un segundo
	ret nz			;44be   ; todavia no
	ld (hl),014h		;44bf   ; el segundo siguiente
	ld de,0e38ah		;44c1   ; los segundos
	ld a,(de)			;44c4   ; los segundos, en decimal
	sub 001h		;44c5   ; un segundo menos
	daa			;44c7
	jr nc,L_44DA		;44c8   ; quedaban segundos
	inc de			;44ca
	ld a,(de)			;44cb   ; los minutos
	dec a			;44cc   ; un minuto menos
	jp m,fin_de_la_parte		;44cd   ; tampoco quedan: fin de la parte
	ld (de),a			;44d0
	ld hl,03838h		;44d1   ; fila 1, columna 24
	call 0004dh		;44d4   ; BIOS WRTVRM - Writes data in VRAM
	dec de			;44d7   ; y los segundos
	ld a,059h		;44d8   ; 59 segundos
L_44DA:
	ld (de),a			;44da
	ld hl,0383bh		;44db   ; fila 1, columna 27
	call dos_cifras		;44de
	ret			;44e1
fin_de_la_parte:		; Descanso, prorroga o final
	ld hl,0e394h		;44e2   ; la parte: 0 primera, 1 segunda, 2 prorroga
	inc (hl)			;44e5   ; la parte siguiente
	ld a,(hl)			;44e6
	dec a			;44e7
	jr z,segunda_parte		;44e8   ; 1: acaba la primera
	dec a			;44ea   ; la segunda?
	jr nz,L_4526		;44eb   ; 3: la prorroga no tiene reloj
	ld a,082h		;44ed   ; el silbato
	call pide_sonido		;44ef
	ld b,03ch		;44f2   ; tres segundos
	call espera_cuadros		;44f4
	call empate		;44f7   ; empate?
	jr nz,game_over		;44fa   ; no: se acabo
	call coloca		;44fc   ; cada uno a su sitio
	call pinta_sin_balon		;44ff   ; sin balon a la vista
	ld b,014h		;4502   ; 20 cuadros, 1,0 segundos
	call espera_cuadros		;4504
	ld hl,0e190h		;4507   ; fila 11, columna 11
	ld de,05507h		;450a   ; "SUDDEN DEATH", "OVERTIME"
	ld bc,00c02h		;450d   ; doce de ancho y dos de alto
	call copia_bloque		;4510
L_4513:
	ld b,03ch		;4513   ; tres segundos con el rotulo
	call espera_cuadros		;4515
	call pinta		;4518   ; y se borra
	ld a,082h		;451b   ; el silbato
	call pide_sonido		;451d
	ld b,01eh		;4520   ; 30 cuadros, 1,5 segundos
	call espera_cuadros		;4522
	ret			;4525
L_4526:
	dec (hl)			;4526   ; la parte vuelve a ser la 2
	call empate		;4527   ; en la prorroga sigue el empate siempre: solo un gol la acaba
	ret z			;452a   ; empatados: sigue la prorroga
game_over:		; Se acabo el partido
	ld a,087h		;452b   ; la musica del final
	call pide_sonido		;452d
	ld hl,054fch		;4530   ; "GAME OVER"
	call rotulo		;4533
	ld b,03ch		;4536   ; 60 cuadros, 3,0 segundos
	call espera_cuadros		;4538
	ld a,0c8h		;453b   ; 200 cuadros, diez segundos
L_453D:
	ld (0e391h),a		;453d   ; el tiempo para sacar
	call espera_un_cuadro		;4540
	call lee_jugador_1		;4543
	dec b			;4546   ; con un boton de cualquiera, al titulo
	jp p,vuelve_al_titulo		;4547   ; el jugador 1 tiene prisa
	call lee_jugador_2		;454a
	dec b			;454d
	jp p,vuelve_al_titulo		;454e   ; o el jugador 2
	ld a,(0e391h)		;4551   ; el tiempo para sacar
	dec a			;4554   ; o al pasar el tiempo
	jp z,vuelve_al_titulo		;4555   ; se acabo la espera
	jr L_453D		;4558
segunda_parte:		; Cambio de campo
	ld a,082h		;455a   ; el silbato
	call pide_sonido		;455c
	ld b,028h		;455f   ; 40 cuadros, 2,0 segundos
	call espera_cuadros		;4561
	ld hl,0552ah		;4564   ; "CHANGE END"
	call rotulo		;4567
	ld b,028h		;456a   ; 40 cuadros, 2,0 segundos
	call espera_cuadros		;456c
	ld a,005h		;456f   ; cinco minutos otra vez
	ld hl,03838h		;4571   ; los minutos del marcador
	call 0004dh		;4574   ; BIOS WRTVRM - Writes data in VRAM
	call coloca		;4577   ; a su sitio
	call cambia_de_campo		;457a   ; pero cambiados de campo
	call cambia_camisetas		;457d
	call pinta_sin_balon		;4580
	ld hl,00500h		;4583   ; 5:00
	ld (0e38ah),hl		;4586   ; los segundos
	ld b,014h		;4589   ; 20 cuadros, 1,0 segundos
	call espera_cuadros		;458b
	ld hl,05535h		;458e   ; "SECOND HALF"
	call rotulo		;4591
	jp L_4513		;4594

; ----------------------------------------------------------------------
; =====  El balon  =====
; ----------------------------------------------------------------------
L_4597:
	xor a			;4597   ; se queda rodando
	jp L_4650		;4598
L_459B:
	ld a,001h		;459b   ; sale de un pase alto rodando
	jp L_4650		;459d
balon_bajo:		; Un pase alto, al salir y al caer: ocho puntos por encima del suelo
	ld hl,0581eh		;45a0
	jr L_45AD		;45a3
balon_medio:		; Dieciseis puntos
	ld hl,05822h		;45a5
	jr L_45AD		;45a8
balon_alto:		; Veinticuatro puntos, el balon mas grande
	ld hl,05826h		;45aa
L_45AD:
	ld (0e385h),de		;45ad   ; la sombra se queda en el suelo
	ld a,e			;45b1
	ld b,(hl)			;45b2   ; cuanto sube
	sub b			;45b3
	cp 010h		;45b4   ; por encima de la fila de arriba
	jr nc,L_45BA		;45b6
	ld a,0c0h		;45b8   ; si se sale por arriba, no se ve
L_45BA:
	ld e,a			;45ba
	ld (0e381h),de		;45bb   ; los dos sprites del balon
	ld (0e37dh),de		;45bf   ; el sprite del balon
	ld de,0e37fh		;45c3   ; los dibujos: balon, manchas y sombra
	ld b,003h		;45c6   ; de sprite en sprite hay cuatro bytes
L_45C8:
	inc hl			;45c8
	ld a,(hl)			;45c9   ; un dibujo de cada
	ld (de),a			;45ca
	inc de			;45cb
	inc de			;45cc
	inc de			;45cd
	inc de			;45ce
	djnz L_45C8		;45cf   ; los tres
	jp L_46BF		;45d1
L_45D4:
	ld hl,(0e370h)		;45d4   ; entre paso y paso no cambia de casilla
	cp a			;45d7   ; cero puesto: no toca avanzar
	jr L_4615		;45d8
quien_lo_toca:		; Mira los caracteres de alrededor: 0x29-0x70 equipo 1, 0x71-0x7C su portero, 0x7D-0xC4 equipo 2, 0xC5-0xD0 el otro portero
	ld c,002h		;45da   ; dos filas
L_45DC:
	ld b,002h		;45dc   ; de dos caracteres
L_45DE:
	ld a,(hl)			;45de
	cp 029h		;45df   ; por debajo, letras
	jr c,L_45F7		;45e1   ; letras y marcador
	cp 071h		;45e3   ; un jugador del equipo 1
	jp c,L_48B7		;45e5
	cp 07dh		;45e8   ; el portero de abajo: lo para
	jp c,para_el_de_abajo		;45ea
	cp 0c5h		;45ed   ; uno del equipo 2
	jp c,L_48C1		;45ef
	cp 0d1h		;45f2   ; el portero de arriba: lo para
	jp c,para_el_de_arriba		;45f4
L_45F7:
	dec hl			;45f7   ; el caracter de la izquierda
	djnz L_45DE		;45f8   ; y el otro de la fila
	or a			;45fa
	push de			;45fb
	ld de,0001fh		;45fc   ; la fila de encima
	sbc hl,de		;45ff   ; 31 atras
	pop de			;4601
	dec c			;4602
	jr nz,L_45DC		;4603   ; dos filas
	ret			;4605
mueve_balon:		; Un cuadro del balon. 0xE36F dice como va: 0 a 2 rodando, 3 a 0x0B pase alto, 0x0C a 0x10 raso, 0x11 a 0x1A tiro
	ld hl,0e390h		;4606   ; cuadros para el paso del balon
	dec (hl)			;4609   ; cada cinco cuadros da un paso
	ld a,(0e36fh)		;460a   ; como va el balon
	jr nz,L_45D4		;460d   ; todavia no
	ld (hl),005h		;460f   ; otros cinco para el siguiente
	ld hl,(0e370h)		;4611   ; si: la casilla en que esta
	or a			;4614
L_4615:
	push af			;4615
	jr z,L_465F		;4616   ; no toca avanzar
	pop af			;4618
	cp 003h		;4619   ; rodando va de una en una
	ld b,001h		;461b   ; una casilla
	jr c,L_4621		;461d
	ld b,002h		;461f   ; y golpeado, de dos en dos
L_4621:
	cp 002h		;4621   ; fin de rodar un paso
	jp z,L_4597		;4623   ; se para de golpe y queda rodando
	cp 010h		;4626   ; fin del raso
	jp z,L_4597		;4628
	cp 01ah		;462b   ; fin del tiro
	jp z,L_4597		;462d
	cp 00bh		;4630   ; fin del pase alto
	jp z,L_459B		;4632
	inc a			;4635   ; el estado que sigue
	push af			;4636
	cp 004h		;4637   ; acaba de salir por alto?
	jr nz,L_4642		;4639   ; no
	ld a,085h		;463b   ; su sonido
	call pide_sonido		;463d
	pop af			;4640
	push af			;4641
L_4642:
	cp 00dh		;4642   ; o raso?
	jr z,L_464A		;4644
	cp 012h		;4646   ; o a tiro?
	jr nz,L_464F		;4648   ; tampoco
L_464A:
	ld a,084h		;464a   ; el sonido del golpe
	call pide_sonido		;464c
L_464F:
	pop af			;464f
L_4650:
	ld (0e36fh),a		;4650   ; como va el balon
	push af			;4653
avanza_balon:		; B casillas en la direccion que lleva; nada lo frena
	ld a,(0e372h)		;4654   ; hacia donde va el balon
	call paso		;4657
	djnz avanza_balon		;465a   ; tantas casillas
	ld (0e370h),hl		;465c   ; fila y columna del balon
L_465F:
	call a_puntos		;465f   ; de casillas a puntos
	ex de,hl			;4662
	pop af			;4663
	cp 004h		;4664   ; al salir
	jp z,balon_bajo		;4666
	cp 009h		;4669   ; al caer
	jp z,balon_bajo		;466b
	cp 00bh		;466e   ; y en el bote
	jp z,balon_bajo		;4670
	cp 005h		;4673   ; subiendo
	jp z,balon_medio		;4675
	cp 008h		;4678   ; bajando
	jp z,balon_medio		;467a
	cp 006h		;467d   ; en lo mas alto, dos pasos
	jp z,balon_alto		;467f
	cp 007h		;4682   ; y el paso siguiente
	jp z,balon_alto		;4684
	ld hl,0e332h		;4687   ; las marcas del partido
	bit 4,(hl)		;468a   ; recien colocado: dibujo fijo
	ld hl,0e37fh		;468c   ; el dibujo del balon
	jr nz,L_46A1		;468f   ; no lo gires
	or a			;4691
	jr z,L_46AF		;4692   ; al parar tampoco
	ld a,(0e390h)		;4694   ; solo al cambiar de casilla
	cp 005h		;4697   ; recien contado?
	jr nz,L_46AF		;4699   ; alterna los dos dibujos: parece que gira
	ld a,(hl)			;469b
	or a			;469c
	ld a,008h		;469d   ; el otro dibujo
	jr z,L_46A2		;469f
L_46A1:
	xor a			;46a1
L_46A2:
	ld (hl),a			;46a2   ; el balon
	add a,004h		;46a3   ; las manchas van cuatro mas alla
	inc hl			;46a5
	inc hl			;46a6
	inc hl			;46a7
	inc hl			;46a8
	ld (hl),a			;46a9   ; las manchas
	inc hl			;46aa
	inc hl			;46ab
	ld a,0c0h		;46ac   ; sin sombra
	ld (hl),a			;46ae   ; fuera de la pantalla
L_46AF:
	ld (0e37dh),de		;46af   ; los dos sprites, en el mismo sitio
	ld (0e381h),de		;46b3   ; el sprite de las manchas
	ld hl,0e332h		;46b7   ; las marcas del partido
	bit 4,(hl)		;46ba   ; si solo se estaba colocando, no mira choques
	res 4,(hl)		;46bc   ; no: el balon, recien colocado
	ret nz			;46be   ; solo se pintaba
L_46BF:
	call contacto		;46bf   ; alguien lo toca?
	ld a,d			;46c2   ; nadie
	or e			;46c3
	jr z,suaviza_balon		;46c4   ; no hay choque
	call quien_lo_toca		;46c6   ; de que equipo? si es un portero, no vuelve
	ld a,002h		;46c9   ; se queda corto
	ld (0e36fh),a		;46cb   ; como va el balon
	ld a,(0e372h)		;46ce   ; rebota al reves
	sub 004h		;46d1   ; la contraria
	jr z,L_46D7		;46d3
	jr nc,L_46D9		;46d5
L_46D7:
	add a,008h		;46d7   ; direcciones de 1 a 8
L_46D9:
	ld b,a			;46d9
	bit 0,a		;46da   ; en linea recta solo cuenta si esta justo delante
	jr z,L_46EB		;46dc   ; las pares son las diagonales
	call lado_de		;46de   ; los dos caracteres de delante
	cpl			;46e1   ; y los dos de detras
	ld c,a			;46e2
	and d			;46e3   ; pisa los de detras?
	jr nz,suaviza_balon		;46e4   ; entonces no rebota
	ld a,c			;46e6
	and e			;46e7
	jr nz,suaviza_balon		;46e8   ; lo mismo con el equipo 2
	ld a,b			;46ea
L_46EB:
	call lado_de		;46eb   ; esta delante?
	ld c,a			;46ee
	and d			;46ef   ; el equipo 1 esta delante?
	ld a,c			;46f0
	jr nz,L_46F7		;46f1   ; si
	and e			;46f3   ; y el equipo 2?
	ld a,c			;46f4
	jr z,suaviza_balon		;46f5   ; no: pasa de largo
L_46F7:
	ld a,(0e327h)		;46f7   ; el azar
	cp 030h		;46fa   ; 48 de cada 256 veces...
	jr nc,L_4702		;46fc   ; rebota sin mas
	and 007h		;46fe   ; ...sale hacia cualquier lado
	inc a			;4700   ; de 1 a 8
	ld b,a			;4701
L_4702:
	ld a,b			;4702
	ld (0e372h),a		;4703   ; hacia donde va el balon
suaviza_balon:		; Entre casilla y casilla, los sprites van de tres en tres puntos
	ld a,(0e36fh)		;4706   ; como va el balon
	cp 003h		;4709
	jr c,donde_esta		;470b   ; rodando no hace falta
	ld a,(0e390h)		;470d   ; cuantos cuadros faltan para el paso
	ld b,a			;4710
	ld a,00fh		;4711   ; quince menos tres por cuadro que falta
L_4713:
	sub 003h		;4713   ; tres puntos por cuadro que ya ha pasado
	jr z,donde_esta		;4715
	djnz L_4713		;4717   ; una vez por cuadro
	ld b,a			;4719
	push bc			;471a
	ld hl,(0e37dh)		;471b   ; el balon
	ld a,l			;471e
	cp 0c0h		;471f   ; escondido?
	jr nc,L_4731		;4721
L_4723:
	ld a,(0e372h)		;4723   ; un punto cada vez
	call paso		;4726
	djnz L_4723		;4729   ; tantos puntos
	ld (0e37dh),hl		;472b   ; el sprite del balon
	ld (0e381h),hl		;472e   ; el sprite de las manchas
L_4731:
	pop bc			;4731
	ld hl,(0e385h)		;4732   ; y la sombra
	ld a,l			;4735
	cp 0c0h		;4736   ; no hay sombra?
	jr nc,donde_esta		;4738
L_473A:
	ld a,(0e372h)		;473a   ; hacia donde va el balon
	call paso		;473d
	djnz L_473A		;4740
	ld (0e385h),hl		;4742   ; el sprite de la sombra
donde_esta:		; Vista, porterias y lineas
	ld hl,(0e370h)		;4745   ; fila y columna del balon
	ld a,l			;4748   ; la fila
	cp 012h		;4749   ; arriba?
	ld b,000h		;474b
	jr c,L_4761		;474d   ; vista arriba del todo
	cp 01ah		;474f
	jp c,L_481C		;4751   ; entre medias, sigue al balon
	cp 028h		;4754   ; 40
	ld b,016h		;4756   ; el centro
	jr c,L_4761		;4758
	cp 030h		;475a   ; 48
	jp c,L_481A		;475c
	ld b,02ch		;475f   ; abajo del todo
L_4761:
	ld a,b			;4761
L_4762:
	ld (0e373h),a		;4762   ; a donde quiere ir la vista
	ld a,h			;4765
	cp 013h		;4766   ; por la derecha de la porteria
	jr nc,L_47BE		;4768   ; demasiado a la derecha
	cp 00ch		;476a   ; o por la izquierda: valen las columnas 12 a 18
	jr c,L_47BE		;476c   ; o a la izquierda
	ld a,(0e37fh)		;476e   ; el dibujo del balon
	or a			;4771   ; por alto no vale
	jr z,L_4778		;4772
	cp 008h		;4774   ; los dos dibujos del balon en el suelo
	jr nz,L_47BE		;4776
L_4778:
	ld a,l			;4778
	cp 03dh		;4779   ; fila 61
	jr nz,L_4793		;477b
	ld a,(0e372h)		;477d   ; si iba de lado, lo mete hacia abajo
	cp 003h		;4780   ; hacia la derecha
	jr z,L_4788		;4782
	cp 007h		;4784   ; hacia la izquierda
	jr nz,L_478D		;4786
L_4788:
	ld a,005h		;4788   ; abajo
	ld (0e372h),a		;478a   ; hacia donde va el balon
L_478D:
	call dentro		;478d   ; empuja el balon dentro
	jp gol_abajo		;4790   ; gol
L_4793:
	cp 03eh		;4793   ; fila 62
	jp z,gol_abajo		;4795
	cp 03fh		;4798   ; o 63
	jp z,gol_abajo		;479a
	dec a			;479d   ; fila 1
	jp z,gol_arriba		;479e
	dec a			;47a1   ; o 2
	jp z,gol_arriba		;47a2
	dec a			;47a5   ; o 3
	jr nz,L_47BE		;47a6   ; no ha llegado
	ld a,(0e372h)		;47a8   ; hacia donde va el balon
	cp 003h		;47ab
	jr z,L_47B3		;47ad
	cp 007h		;47af
	jr nz,L_47B8		;47b1
L_47B3:
	ld a,001h		;47b3   ; lo mismo, hacia arriba
	ld (0e372h),a		;47b5   ; hacia donde va el balon
L_47B8:
	call dentro		;47b8
	jp gol_arriba		;47bb
L_47BE:
	ld a,l			;47be
	cp 003h		;47bf   ; por la linea de fondo de arriba
	jp c,fuera_por_el_fondo		;47c1   ; fuera por arriba
	cp 03eh		;47c4   ; por la de abajo
	jp nc,fuera_por_el_fondo		;47c6   ; fuera por abajo
	ld a,h			;47c9
	cp 01dh		;47ca   ; por la banda derecha
	jp nc,fuera_de_banda		;47cc   ; fuera por la derecha
	cp 002h		;47cf   ; por la izquierda
	jp c,fuera_de_banda		;47d1   ; fuera por la izquierda
	ret			;47d4

; ----------------------------------------------------------------------
; =====  Los porteros lo paran  =====
; ----------------------------------------------------------------------
para_el_de_abajo:		; El balon ha llegado al portero de abajo
	ld hl,(0e342h)		;47d5   ; el portero de abajo
	ld (0e370h),hl		;47d8   ; el balon, donde el
	ld l,0c0h		;47db   ; el sprite del balon, escondido
	or a			;47dd   ; sin acarreo: el de abajo
	jr L_47FF		;47de
para_el_de_arriba:		; El balon ha llegado al portero de arriba
	ld hl,(0e354h)		;47e0   ; el portero de arriba
	ld (0e370h),hl		;47e3   ; fila y columna del balon
	ld hl,(0e36dh)		;47e6   ; su sitio en medias casillas
	srl l		;47e9   ; la fila, a casillas
	srl h		;47eb   ; la columna: el acarreo dice que mitad pisa
	push af			;47ed
	call a_puntos		;47ee
	ld a,l			;47f1   ; a sus pies
	add a,004h		;47f2   ; cuatro puntos mas abajo
	ld l,a			;47f4
	pop af			;47f5
	ld a,h			;47f6   ; y a la izquierda o a la derecha, segun la mitad
	jr nc,L_47FB		;47f7
	sub 002h		;47f9   ; un punto a la izquierda
L_47FB:
	add a,001h		;47fb
	ld h,a			;47fd
	scf			;47fe   ; con acarreo: el de arriba
L_47FF:
	ld (0e37dh),hl		;47ff   ; el sprite del balon
	ld (0e381h),hl		;4802   ; los sprites del balon alli
	pop bc			;4805   ; tira la vuelta de quien llamo
	push af			;4806
	call portero_con_balon		;4807   ; el dibujo del portero con el balon en las manos
	ld a,088h		;480a   ; su sonido
	call pide_sonido		;480c
	pop af			;480f
	push af			;4810
	ld a,006h		;4811   ; el jugador 6 es el portero de abajo
	jr nc,L_4817		;4813   ; el de abajo
	ld a,00ch		;4815   ; el 12, el de arriba
L_4817:
	jp lo_tiene_el_portero		;4817
L_481A:
	sub 00eh		;481a   ; 40 a 47: la vista de 22 a 29
L_481C:
	sub 004h		;481c   ; 18 a 25: la vista de 14 a 21
	jp L_4762		;481e

; ----------------------------------------------------------------------
; =====  Que hacer despues de un gol  =====
; ----------------------------------------------------------------------
L_4821:
	call gol_del_1		;4821   ; gol abajo en la segunda parte: del 1
	call tras_el_gol		;4824   ; tres segundos
	jp nc,game_over		;4827   ; en la prorroga, el primer gol acaba el partido
	call coloca		;482a   ; todos a su sitio
	call cambia_de_campo		;482d   ; cambiados de campo
	call cambia_camisetas		;4830
	call pinta_sin_balon		;4833
	jr L_484D		;4836
gol_abajo:		; Gol en la porteria de abajo
	ld a,(0e394h)		;4838   ; la parte: 0 primera, 1 segunda, 2 prorroga
	dec a			;483b   ; quien ataca ahi depende de la parte
	jr z,L_4821		;483c
	call gol_del_2		;483e   ; en la primera, del 2
	call tras_el_gol		;4841
	jp nc,game_over		;4844   ; game over
	call coloca		;4847
	call pinta_sin_balon		;484a
L_484D:
	ld b,028h		;484d   ; dos segundos
	call espera_cuadros		;484f
	ld a,082h		;4852   ; y el silbato
	call pide_sonido		;4854
	ld b,01eh		;4857   ; 30 cuadros, 1,5 segundos
	call espera_cuadros		;4859
	ret			;485c
L_485D:
	call gol_del_2		;485d   ; gol arriba en la segunda parte: del 2
	call tras_el_gol		;4860
	jp nc,game_over		;4863   ; game over
	call coloca		;4866
	call cambia_de_campo		;4869   ; cambiados
	ld hl,0566bh		;486c   ; saca el otro equipo: cambia de sitio a los dos primeros
	ld de,0e345h		;486f   ; la primera ficha del equipo 2
	ld bc,00006h		;4872   ; dos fichas
	ldir		;4875
	ld hl,05671h		;4877
	ld de,0e333h		;487a   ; la primera ficha del equipo 1
	ld bc,00006h		;487d
	ldir		;4880
	call cambia_camisetas		;4882
	call pinta_sin_balon		;4885
	jr L_484D		;4888
gol_arriba:		; Gol en la porteria de arriba
	ld a,(0e394h)		;488a   ; la parte: 0 primera, 1 segunda, 2 prorroga
	dec a			;488d
	jr z,L_485D		;488e
	call gol_del_1		;4890   ; en la primera, del 1
	call tras_el_gol		;4893
	jp nc,game_over		;4896   ; game over
	call coloca		;4899
	ld hl,0566bh		;489c   ; saca el 2: sus dos primeros, al centro
	ld de,0e333h		;489f   ; la primera ficha del equipo 1
	ld bc,00006h		;48a2   ; dos fichas
	ldir		;48a5
	ld hl,05671h		;48a7   ; y los dos del 1, atras
	ld de,0e345h		;48aa   ; la primera ficha del equipo 2
	ld bc,00006h		;48ad   ; otras dos
	ldir		;48b0
	call pinta_sin_balon		;48b2
	jr L_484D		;48b5
L_48B7:
	push hl			;48b7
	ld hl,0e332h		;48b8   ; lo ha tocado el equipo 1
	res 3,(hl)		;48bb   ; no: el ultimo en tocarlo: 1, el equipo 2
	pop hl			;48bd
	jp L_45F7		;48be
L_48C1:
	push hl			;48c1
	ld hl,0e332h		;48c2   ; lo ha tocado el equipo 2
	set 3,(hl)		;48c5   ; si: el ultimo en tocarlo: 1, el equipo 2
	pop hl			;48c7
	jp L_45F7		;48c8

; ----------------------------------------------------------------------
; =====  Quien es el mas cercano al balon  =====
; ----------------------------------------------------------------------
el_mas_cercano:		; Cambia de sitio las fichas: la primera de cada equipo es siempre la del mas cercano
	ld hl,0e333h		;48cb   ; la primera ficha del equipo 1
	ld b,002h		;48ce   ; los dos equipos
	ld a,(0e36fh)		;48d0   ; como va el balon
	sub 001h		;48d3   ; 0, 1 o 2?
	jr c,L_48E3		;48d5   ; si el balon va suelto, los dos
	cp 002h		;48d7
	jr nc,L_48E3		;48d9   ; y si va golpeado, tambien
	ld a,(0e332h)		;48db   ; las marcas del partido
	bit 3,a		;48de   ; si lo lleva el 1 no se le cambia el jugador
	jr z,L_492C		;48e0   ; solo se mira el otro equipo
	dec b			;48e2   ; lo lleva el 2: se mira solo el 1
L_48E3:
	push bc			;48e3
	ld (0e32dh),hl		;48e4   ; el equipo que se mira
	ld hl,(0e32dh)		;48e7   ; el equipo que se mira
	ld c,0ffh		;48ea   ; la distancia menor hasta ahora
	ld b,005h		;48ec   ; cinco: el portero no cuenta
L_48EE:
	push bc			;48ee
	ld de,(0e370h)		;48ef   ; fila y columna del balon
	ld a,(hl)			;48f3   ; distancia en filas
	sub e			;48f4
	jr nc,L_48F8		;48f5
	cpl			;48f7   ; cpl y no neg: hacia arriba cuenta una de menos
L_48F8:
	ld b,a			;48f8
	inc hl			;48f9
	ld a,(hl)			;48fa   ; distancia en columnas
	sub d			;48fb
	jr nc,L_4900		;48fc
	neg		;48fe
L_4900:
	cp b			;4900   ; vale la mayor de las dos
	jr nc,L_4904		;4901   ; la de las filas es mayor
	ld a,b			;4903
L_4904:
	pop bc			;4904
	cp c			;4905   ; mas cerca que el mejor?
	jr nc,L_4927		;4906   ; no
	ld c,a			;4908   ; la nueva marca
	push bc			;4909
	push hl			;490a
	dec hl			;490b   ; al principio de la ficha
	ld de,0e32ah		;490c   ; intercambia las dos fichas, por un hueco
	push de			;490f
	push hl			;4910
	ld bc,00003h		;4911   ; la mejor, al hueco
	ldir		;4914
	pop de			;4916
	ld hl,(0e32dh)		;4917   ; el equipo que se mira
	push hl			;491a
	ld c,003h		;491b   ; la primera, al sitio de la mejor
	ldir		;491d
	pop de			;491f
	pop hl			;4920
	ld c,003h		;4921   ; y el hueco, a la primera
	ldir		;4923
	pop hl			;4925
	pop bc			;4926
L_4927:
	inc hl			;4927
	inc hl			;4928
	djnz L_48EE		;4929   ; los cinco
	pop bc			;492b
L_492C:
	ld hl,0e345h		;492c   ; la primera ficha del equipo 2
	djnz L_48E3		;492f   ; y ahora el equipo 2
	ld b,00ch		;4931   ; doce fichas
	ld hl,0e332h		;4933   ; las marcas del partido
	ld de,0e356h		;4936   ; las posiciones en medias casillas
L_4939:
	push bc			;4939   ; rehace cada una
	inc hl			;493a
	ld c,(hl)			;493b
	inc hl			;493c
	ld b,(hl)			;493d
	inc hl			;493e
	ld a,(hl)			;493f   ; los dos bits bajos del dibujo son la media casilla
	rrca			;4940   ; el de la columna
	rl b		;4941   ; fila por dos, mas la mitad
	rrca			;4943   ; el de la fila
	rl c		;4944   ; columna por dos, mas la mitad
	inc de			;4946
	ld a,c			;4947
	ld (de),a			;4948
	inc de			;4949
	ld a,b			;494a
	ld (de),a			;494b
	pop bc			;494c
	djnz L_4939		;494d
	ld a,(0e36fh)		;494f   ; como va el balon
	cp 003h		;4952   ; por alto no hay flecha
	jr c,L_495A		;4954
	cp 00ch		;4956
	jr c,L_4996		;4958   ; por el aire: escondida
L_495A:
	ld hl,(0e333h)		;495a   ; la flecha del jugador 1
	call a_puntos		;495d
	ld a,00ch		;4960   ; a su derecha
	add a,h			;4962   ; doce puntos a la derecha
	cp 0f5h		;4963   ; se sale de la pantalla?
	ld c,034h		;4965   ; flecha hacia la izquierda
	jr c,L_496D		;4967   ; no
	ld c,038h		;4969   ; si: al otro lado, y mirando a la derecha
	sub 018h		;496b   ; doce a la izquierda
L_496D:
	ld h,a			;496d
	ld (0e375h),hl		;496e   ; la flecha del 1
	ld a,c			;4971
	ld (0e377h),a		;4972   ; su dibujo
	ld hl,0e332h		;4975   ; las marcas del partido
	bit 2,(hl)		;4978   ; la del jugador 2, solo si juega alguien
	jr z,L_499B		;497a
	ld hl,(0e345h)		;497c   ; la primera ficha del equipo 2
	call a_puntos		;497f
	ld a,0f4h		;4982   ; a su izquierda
	add a,h			;4984
	ld c,038h		;4985   ; flecha hacia la derecha
	jr c,L_498D		;4987   ; cabe
	ld c,034h		;4989   ; si no cabe, al otro lado
	add a,018h		;498b   ; doce a la derecha
L_498D:
	ld h,a			;498d
L_498E:
	ld (0e379h),hl		;498e   ; la flecha del 2
	ld a,c			;4991
	ld (0e37bh),a		;4992   ; su dibujo
	ret			;4995
L_4996:
	ld a,0c0h		;4996   ; esconde la del 1
	ld (0e375h),a		;4998   ; la flecha del 1
L_499B:
	ld l,0c0h		;499b   ; y la del 2
	jr L_498E		;499d

; ----------------------------------------------------------------------
; =====  Tocar el balon  =====
; ----------------------------------------------------------------------
toca_el_balon:		; Si el jugador esta en el lado bueno del balon, lo empuja o le pega
	call contacto		;499f   ; que caracteres de los cuatro del balon pisa cada equipo
	push de			;49a2
	ld hl,0e332h		;49a3   ; las marcas del partido
	bit 7,(hl)		;49a6   ; en la muestra...
	ld a,001h		;49a8   ; ...el equipo 1 le pega siempre hacia arriba
	ld b,001h		;49aa
	jr z,L_49B1		;49ac
	call lee_jugador_1		;49ae   ; los mandos del 1
L_49B1:
	call lado_del_toque		;49b1   ; en que lado hay que estar para esa direccion
	pop de			;49b4
	and d			;49b5   ; esta: le da
	jp nz,le_da_el_1		;49b6   ; el equipo 1 le da
	push de			;49b9
	ld hl,0e332h		;49ba   ; las marcas del partido
	bit 2,(hl)		;49bd   ; hay jugador 2?
	jp z,ataca		;49bf   ; no: decide el programa
	call lee_jugador_2		;49c2   ; sus mandos
L_49C5:
	call lado_del_toque		;49c5   ; lo mismo con el equipo 2
	pop de			;49c8
	and e			;49c9
	jp nz,le_da_el_2		;49ca   ; el equipo 2 le da
	ret			;49cd

; ----------------------------------------------------------------------
; =====  El programa, con el balon en los pies: ataca hacia arriba  =====
; ----------------------------------------------------------------------
ataca_arriba:		; En la segunda parte. Sale con direccion y botones, como si leyera un mando
	ld a,l			;49ce
	cp 009h		;49cf   ; muy cerca de la porteria?
	jr c,L_4A1A		;49d1   ; a rematar
	ld a,h			;49d3
	cp 010h		;49d4   ; por la izquierda del centro
	jr c,L_4A10		;49d6
	ld a,h			;49d8   ; columna menos fila igual a 10: la diagonal que acaba dentro
	sub l			;49d9
	cp 00ah		;49da
	ld a,008h		;49dc   ; en diagonal, arriba e izquierda
	jp z,tira_segun_el_nivel		;49de   ; tira
L_49E1:
	ld a,(0e333h)		;49e1   ; el jugador 1 esta cerca?
	sub l			;49e4
	neg		;49e5
	cp 008h		;49e7   ; a ocho filas o mas, por delante o por detras
	ld a,001h		;49e9   ; lleva el balon hacia arriba
	jp nc,L_4A86		;49eb   ; sigue corriendo
	ld a,(0e334h)		;49ee   ; y de lado?
	sub h			;49f1
	jr nc,L_49F6		;49f2
	neg		;49f4
L_49F6:
	cp 004h		;49f6   ; cuatro columnas
	ld a,001h		;49f8
	jp nc,L_4A86		;49fa   ; sigue corriendo
	ld a,l			;49fd   ; lo tiene encima
	cp 01eh		;49fe   ; lejos de la porteria, se lo quita de en medio
	ld a,001h		;4a00
	jp nc,tira_segun_el_nivel		;4a02   ; pelotazo hacia arriba
	ld a,h			;4a05   ; y cerca lo esquiva
	cp 010h		;4a06   ; hacia el lado que tenga mas campo
	ld a,002h		;4a08   ; arriba y a la derecha
	jr c,L_4A86		;4a0a
	ld a,008h		;4a0c   ; arriba y a la izquierda
	jr L_4A86		;4a0e
L_4A10:
	add a,l			;4a10   ; columna mas fila igual a 20: la otra diagonal
	cp 014h		;4a11
	jr nz,L_49E1		;4a13   ; no esta en la diagonal
	ld a,002h		;4a15   ; arriba y a la derecha
	jp tira_segun_el_nivel		;4a17
L_4A1A:
	ld a,h			;4a1a   ; a menos de nueve filas de la porteria
	cp 00bh		;4a1b   ; pegado a la izquierda
	ld a,004h		;4a1d   ; el centro
	jp c,L_4AB1		;4a1f   ; a centrar
	ld a,(0e343h)		;4a22   ; mira al portero de abajo, y el que tiene delante es el de arriba (0xE354)
	sub h			;4a25
	jr nc,L_4A2A		;4a26
	neg		;4a28
L_4A2A:
	cp 002h		;4a2a   ; tapa el portero?
	ld b,001h		;4a2c   ; no: de frente
	jr nc,L_4A39		;4a2e   ; tiro recto
	ld a,h			;4a30   ; si: a un lado
	cp 010h		;4a31
	ld b,002h		;4a33   ; arriba y a la derecha
	jr c,L_4A39		;4a35
	ld b,008h		;4a37   ; arriba y a la izquierda
L_4A39:
	ld a,h			;4a39
	cp 014h		;4a3a   ; pegado a la derecha
	ld a,b			;4a3c
	jr c,tira_segun_el_nivel		;4a3d   ; tira
	ld a,006h		;4a3f   ; el centro
	jr L_4AB1		;4a41

; ----------------------------------------------------------------------
; =====  El programa, con el balon en los pies: ataca hacia abajo  =====
; ----------------------------------------------------------------------
ataca:		; En la primera parte y en la prorroga
	ld hl,(0e370h)		;4a43   ; fila y columna del balon
	ld a,(0e394h)		;4a46   ; en la segunda, hacia arriba
	dec a			;4a49
	jr z,ataca_arriba		;4a4a
	ld a,l			;4a4c
	cp 037h		;4a4d   ; cerca de la porteria: fila 55
	jr nc,L_4A8B		;4a4f
	ld a,h			;4a51
	cp 010h		;4a52   ; por la izquierda del centro
	jr nc,L_4AB6		;4a54
	ld a,l			;4a56
	sub h			;4a57   ; fila menos columna igual a 44: la diagonal que acaba dentro
	cp 02ch		;4a58
	ld a,004h		;4a5a   ; en diagonal, abajo y derecha
	jr z,tira_segun_el_nivel		;4a5c   ; tira
L_4A5E:
	ld a,(0e333h)		;4a5e   ; a siete filas o mas del jugador 1, o ya lo ha pasado
	sub l			;4a61
	cp 007h		;4a62
	ld a,005h		;4a64   ; lleva el balon hacia abajo
	jr nc,L_4A86		;4a66   ; sigue corriendo
	ld a,(0e334h)		;4a68   ; y de lado?
	sub h			;4a6b
	jr nc,L_4A70		;4a6c
	neg		;4a6e
L_4A70:
	cp 004h		;4a70   ; cuatro columnas
	ld a,005h		;4a72
	jr nc,L_4A86		;4a74   ; sigue corriendo
	ld a,l			;4a76   ; lo tiene encima
	cp 01eh		;4a77   ; lejos de la porteria, le pega
	ld a,005h		;4a79
	jr c,tira_segun_el_nivel		;4a7b   ; pelotazo hacia abajo
	ld a,h			;4a7d   ; y cerca lo esquiva
	cp 010h		;4a7e   ; hacia el lado que tenga mas campo
	ld a,004h		;4a80   ; abajo y a la derecha
	jr c,L_4A86		;4a82
	ld a,006h		;4a84   ; abajo y a la izquierda
L_4A86:
	ld b,000h		;4a86   ; sin botones
	jp L_49C5		;4a88
L_4A8B:
	ld a,h			;4a8b
	cp 00bh		;4a8c   ; pegado a la izquierda
	ld a,002h		;4a8e   ; centra: arriba y derecha
	jr c,L_4AB1		;4a90   ; a centrar
	ld a,(0e343h)		;4a92   ; el portero de abajo
	sub h			;4a95
	jr nc,L_4A9A		;4a96
	neg		;4a98
L_4A9A:
	cp 002h		;4a9a   ; tapa?
	ld b,005h		;4a9c   ; no: de frente
	jr nc,L_4AA9		;4a9e
	ld a,h			;4aa0   ; si: en diagonal, al lado de mas campo
	cp 010h		;4aa1
	ld b,004h		;4aa3   ; abajo y a la derecha
	jr c,L_4AA9		;4aa5
	ld b,006h		;4aa7   ; abajo y a la izquierda
L_4AA9:
	ld a,h			;4aa9
	cp 014h		;4aaa   ; pegado a la derecha
	ld a,b			;4aac
	jr c,tira_segun_el_nivel		;4aad   ; tira
	ld a,008h		;4aaf   ; centra: arriba e izquierda
L_4AB1:
	ld b,002h		;4ab1   ; el centro es siempre raso
	jp L_49C5		;4ab3
L_4AB6:
	add a,l			;4ab6
	cp 04ah		;4ab7   ; fila mas columna igual a 74: la otra diagonal
	jr nz,L_4A5E		;4ab9   ; no esta en la diagonal
	ld a,006h		;4abb   ; abajo y a la izquierda
tira_segun_el_nivel:		; Aqui se nota el nivel: con que boton le pega
	ld b,001h		;4abd   ; el boton 1: tiro o pase alto
	push af			;4abf
	push bc			;4ac0
	ld a,(0e395h)		;4ac1   ; el nivel: 1 PROFESSIONAL, 3 AMATEUR
	sub 001h		;4ac4   ; PROFESSIONAL: siempre
	jr z,L_4AD3		;4ac6   ; en ese nivel, sin sorteo
	ld c,080h		;4ac8   ; SEMI-PROFESSIONAL: la mitad de las veces
	dec a			;4aca
	jr z,L_4ACF		;4acb
	ld c,0f0h		;4acd   ; AMATEUR: una de cada dieciseis
L_4ACF:
	ld a,(0e327h)		;4acf   ; el azar
	cp c			;4ad2   ; el sorteo
L_4AD3:
	pop bc			;4ad3
	jr nc,L_4AD8		;4ad4   ; se queda con el boton 1
	ld b,002h		;4ad6   ; las demas, el boton 2: raso y corto
L_4AD8:
	pop af			;4ad8
	jp L_49C5		;4ad9

; ----------------------------------------------------------------------
; =====  La patada  =====
; ----------------------------------------------------------------------
le_da_el_1:		; El ultimo en tocarlo es el equipo 1
	ld hl,0e332h		;4adc   ; las marcas del partido
	res 3,(hl)		;4adf   ; no: el ultimo en tocarlo: 1, el equipo 2
	jr patada		;4ae1
le_da_el_2:		; El ultimo en tocarlo es el equipo 2
	ld hl,0e332h		;4ae3   ; las marcas del partido
	set 3,(hl)		;4ae6   ; si: el ultimo en tocarlo: 1, el equipo 2
patada:		; C direccion, B botones
	ld a,c			;4ae8
	ld (0e372h),a		;4ae9   ; hacia donde va el balon
	bit 1,b		;4aec   ; boton 2?
	ld a,001h		;4aee   ; sin botones, lo empuja una casilla
	jr z,L_4AF4		;4af0
	ld a,00ch		;4af2   ; raso: cuatro pasos de dos casillas
L_4AF4:
	bit 0,b		;4af4   ; boton 1?
	jr z,L_4B19		;4af6
	ld b,003h		;4af8   ; pase alto
	ld a,(0e373h)		;4afa   ; a donde quiere ir la vista
	cp 016h		;4afd   ; con la vista en el centro, siempre alto
	jr z,L_4B18		;4aff
	ld a,c			;4b01
	jr c,L_4B0E		;4b02   ; vista arriba?
	cp 007h		;4b04   ; abajo, las tres direcciones que van hacia la porteria...
	jr nc,L_4B18		;4b06   ; izquierda y arriba izquierda: alto
	cp 004h		;4b08
	jr c,L_4B18		;4b0a   ; hacia arriba: alto
	jr L_4B16		;4b0c
L_4B0E:
	cp 008h		;4b0e   ; arriba, las otras tres
	jr nc,L_4B16		;4b10   ; arriba izquierda: tiro
	cp 003h		;4b12
	jr nc,L_4B18		;4b14   ; de 3 a 7: alto
L_4B16:
	ld b,011h		;4b16   ; ...son tiro: nueve pasos de dos casillas, a ras
L_4B18:
	ld a,b			;4b18
L_4B19:
	ld (0e36fh),a		;4b19   ; como va el balon
	ld a,001h		;4b1c   ; se mueve en el cuadro siguiente
	ld (0e390h),a		;4b1e   ; cuadros para el paso del balon
	ret			;4b21

; ----------------------------------------------------------------------
; =====  Mover a los jugadores  =====
; ----------------------------------------------------------------------
con_el_balon_alto:		; Mientras el balon va por el aire
	ld hl,(0e370h)		;4b22   ; fila y columna del balon
	ld b,000h		;4b25
	ld a,(0e38eh)		;4b27   ; el jugador al que toca
	dec a			;4b2a   ; el primero del equipo 1
	jr z,L_4B4F		;4b2b
	cp 006h		;4b2d   ; y el primero del 2
	jr z,L_4B4F		;4b2f
	ld a,(0e394h)		;4b31   ; segun la parte...
	dec a			;4b34
	ld a,(0e38eh)		;4b35   ; el jugador al que toca
	jr z,L_4B45		;4b38
	cp 002h		;4b3a   ; ...el 2 y el 10
	jr z,L_4B4F		;4b3c
	cp 00ah		;4b3e
	jr z,L_4B4F		;4b40
L_4B42:
	jp L_4C73		;4b42   ; los demas, como siempre
L_4B45:
	cp 004h		;4b45   ; o el 4 y el 8
	jr z,L_4B4F		;4b47
	cp 008h		;4b49
	jr z,L_4B4F		;4b4b
	jr L_4B42		;4b4d
L_4B4F:
	call hacia_la_fila		;4b4f   ; estos solo corren hasta la fila del balon: no obedecen al mando
	jp que_no_se_salga		;4b52
mueve_portero:		; Los porteros
	ld hl,0e332h		;4b55   ; las marcas del partido
	bit 7,(hl)		;4b58   ; juega alguien?
	set 5,(hl)		;4b5a   ; no chocan con nadie
	jr z,portero_del_programa		;4b5c   ; en la muestra, solos
	ld hl,0e397h		;4b5e   ; marcas de movimiento
	bit 2,(hl)		;4b61   ; colocandose para sacar?
	res 2,(hl)		;4b63   ; no: el portero va solo
	jr nz,L_4B83		;4b65   ; si: hacia el balon
	jp mando_de_los_porteros		;4b67
portero_del_programa:		; Segun el nivel, mas o menos despistado
	ld a,(0e395h)		;4b6a   ; el nivel: 1 PROFESSIONAL, 3 AMATEUR
	ld b,a			;4b6d
	ld a,(0e327h)		;4b6e   ; el azar
	ld c,020h		;4b71   ; PROFESSIONAL: se equivoca 32 de cada 256 veces
	dec b			;4b73
	jr z,L_4B7D		;4b74
	ld c,040h		;4b76   ; SEMI-PROFESSIONAL: 64
	dec b			;4b78
	jr z,L_4B7D		;4b79
	ld c,0f0h		;4b7b   ; AMATEUR: 240
L_4B7D:
	cp c			;4b7d   ; equivocarse es ir a un lado: hasta 0x7F a la derecha, y en los dos niveles altos no se pasa de 0x3F
	jr nc,L_4B83		;4b7e   ; acierta
	rlca			;4b80   ; el bit alto del azar decide el lado
	jr L_4B87		;4b81
L_4B83:
	ld a,(0e371h)		;4b83   ; si no, hacia la columna del balon
	sub d			;4b86   ; a que lado queda
L_4B87:
	ld a,003h		;4b87   ; derecha
	jr nc,L_4B8D		;4b89
	ld a,007h		;4b8b   ; izquierda
L_4B8D:
	call medio_paso		;4b8d
	push hl			;4b90
	ld hl,0e397h		;4b91   ; marcas de movimiento
	bit 1,(hl)		;4b94   ; viene de un jugador de campo?
	res 1,(hl)		;4b96   ; no: no es un portero
	pop hl			;4b98
	jp nz,que_no_se_salga		;4b99   ; si: con las lineas del campo como limite
	ld b,a			;4b9c
	ld a,h			;4b9d
	cp 016h		;4b9e   ; no se sale de las columnas 11 a 19
	ret c			;4ba0   ; tope izquierdo
	cp 027h		;4ba1   ; tope derecho
	ld a,b			;4ba3
	jp c,da_el_paso		;4ba4
	ret			;4ba7
L_4BA8:
	ld a,l			;4ba8   ; atacando hacia arriba: ponerse una fila por debajo del balon
	cp 009h		;4ba9   ; cerca de la porteria
	jr c,L_4BB8		;4bab
	add a,002h		;4bad   ; dos filas por debajo del balon
	cp e			;4baf
	jr z,L_4BB4		;4bb0
	jr nc,L_4BE8		;4bb2   ; esta por delante
L_4BB4:
	dec a			;4bb4
	ld l,a			;4bb5
	jr L_4BD7		;4bb6
L_4BB8:
	dec l			;4bb8
	dec l			;4bb9
	jr L_4BDE		;4bba
persigue_el_7:		; El primero del equipo 2 cuando lo lleva el programa
	set 6,(hl)		;4bbc   ; corre en diagonal sin cuadrarse
	bit 3,(hl)		;4bbe   ; lo ha tocado su equipo?
L_4BC0:
	ld hl,(0e370h)		;4bc0   ; fila y columna del balon
	jr z,L_4BD7		;4bc3   ; no: derecho al balon
	ld a,(0e394h)		;4bc5   ; la parte: 0 primera, 1 segunda, 2 prorroga
	dec a			;4bc8
	jr z,L_4BA8		;4bc9   ; ataca hacia arriba
	ld a,l			;4bcb
	cp 037h		;4bcc   ; cerca de la porteria
	jr nc,L_4BDD		;4bce
	sub 003h		;4bd0   ; si: a ponerse detras para empujarlo
	cp e			;4bd2
	jr c,L_4BE8		;4bd3   ; esta por delante
	inc a			;4bd5   ; dos filas por encima del balon
	ld l,a			;4bd6
L_4BD7:
	call hacia		;4bd7
	jp L_4C43		;4bda
L_4BDD:
	inc l			;4bdd
L_4BDE:
	ld a,h			;4bde   ; y un poco al lado, para tirar cruzado
	cp 010h		;4bdf
	jr c,L_4BE5		;4be1   ; a la izquierda del centro, una columna a la izquierda
	inc h			;4be3
	inc h			;4be4
L_4BE5:
	dec h			;4be5
	jr L_4BD7		;4be6
L_4BE8:
	ld l,a			;4be8   ; esta por delante: lo rodea por un lado
	ld a,h			;4be9
	cp d			;4bea
	jr c,L_4BEF		;4beb   ; a la izquierda del balon se queda por la izquierda
	sub 004h		;4bed   ; dos columnas
L_4BEF:
	add a,002h		;4bef
	ld h,a			;4bf1
	jr L_4BD7		;4bf2
mando_de_los_porteros:		; Quien lleva cada portero depende de la parte
	ld a,(0e38eh)		;4bf4   ; el jugador al que toca
	cp 006h		;4bf7   ; el portero de abajo
	jr nz,L_4C1A		;4bf9
	ld a,(0e394h)		;4bfb   ; la parte: 0 primera, 1 segunda, 2 prorroga
	dec a			;4bfe   ; en la segunda parte lo lleva el otro
	jr z,L_4C20		;4bff
L_4C01:
	call lee_jugador_1		;4c01   ; los mandos del 1
L_4C04:
	ld b,000h		;4c04
	cp 002h		;4c06   ; arriba no lo mueve
	jr c,L_4C16		;4c08   ; quieto o arriba
	ld b,003h		;4c0a   ; hacia la derecha
	cp 005h		;4c0c   ; direcciones 2 a 4
	jr c,L_4C16		;4c0e
	ld b,000h		;4c10
	jr z,L_4C16		;4c12   ; abajo tampoco lo mueve
	ld b,007h		;4c14   ; izquierda: 6 a 8
L_4C16:
	ld a,b			;4c16
	jp L_4B8D		;4c17
L_4C1A:
	ld a,(0e394h)		;4c1a   ; la parte: 0 primera, 1 segunda, 2 prorroga
	dec a			;4c1d   ; el de arriba, en la segunda parte, lo lleva el 1
	jr z,L_4C01		;4c1e   ; primera parte: el 2
L_4C20:
	ld hl,0e332h		;4c20   ; las marcas del partido
	bit 2,(hl)		;4c23   ; hay jugador 2?
	jp z,portero_del_programa		;4c25   ; no: el programa
	call lee_jugador_2		;4c28
	jr L_4C04		;4c2b
L_4C2D:
	ld hl,0e332h		;4c2d   ; la ficha 7: el jugador 2 o el programa
	bit 2,(hl)		;4c30   ; dos jugadores?
	jr z,persigue_el_7		;4c32
	call lee_jugador_2		;4c34
	jr L_4C43		;4c37
L_4C39:
	ld hl,0e332h		;4c39   ; la ficha 1
	bit 7,(hl)		;4c3c   ; en la muestra, tambien sola
	jr z,L_4BC0		;4c3e
	call lee_jugador_1		;4c40
L_4C43:
	call medio_paso		;4c43
	jp apunta_el_paso		;4c46
mueve_al_siguiente:		; Un jugador por llamada, del 12 al 1
	ld a,(0e38eh)		;4c49   ; el jugador al que toca
	dec a			;4c4c
	jr nz,mueve_jugador		;4c4d
	ld a,00ch		;4c4f   ; tras el 1, el 12
mueve_jugador:		; Mueve al jugador A
	ld (0e38eh),a		;4c51   ; el jugador al que toca
	ld hl,0e330h		;4c54   ; su ficha
	call ficha		;4c57
	ld a,(0e38eh)		;4c5a   ; el jugador al que toca
	cp 006h		;4c5d   ; 6, el portero de abajo
	jp z,mueve_portero		;4c5f
	cp 00ch		;4c62   ; 12, el de arriba
	jp z,mueve_portero		;4c64
	ld a,(0e36fh)		;4c67   ; como va el balon
	cp 003h		;4c6a   ; balon por el aire?
	jr c,L_4C73		;4c6c
	cp 00ch		;4c6e
	jp c,con_el_balon_alto		;4c70   ; de 3 a 0x0B
L_4C73:
	ld a,(0e38eh)		;4c73   ; el jugador al que toca
	dec a			;4c76   ; la 1, la del mando
	jr z,L_4C39		;4c77
	sub 005h		;4c79
	jr c,L_4CAA		;4c7b   ; las 2 a 5
	dec a			;4c7d   ; la 7, la del otro
	jp z,L_4C2D		;4c7e
	ld hl,(0e345h)		;4c81   ; las 8 a 11 se colocan respecto a la 7
	push af			;4c84
	ld a,(0e394h)		;4c85   ; la parte: 0 primera, 1 segunda, 2 prorroga
	dec a			;4c88   ; y al cambiar de campo cambian los puestos
	jr z,L_4CB6		;4c89
L_4C8B:
	pop af			;4c8b
	ld b,a			;4c8c
	ld c,a			;4c8d
	ld a,e			;4c8e   ; la fila en que esta
	dec c			;4c8f   ; puestos vistos desde el otro campo
	jr z,L_4CD3		;4c90
	dec c			;4c92
	jr z,L_4CCD		;4c93
	dec c			;4c95
	jr z,acompana		;4c96
	jr L_4CC0		;4c98
L_4C9A:
	ld c,005h		;4c9a   ; demasiado atras: hacia abajo
	jr L_4CA0		;4c9c
L_4C9E:
	ld c,001h		;4c9e   ; hacia arriba
L_4CA0:
	ld a,(0e327h)		;4ca0   ; el azar
	cp 0e0h		;4ca3   ; una de cada ocho veces, hacia la columna del balon
	ld a,c			;4ca5
	jr nc,L_4CE2		;4ca6   ; cambia de idea
	jr que_no_se_salga		;4ca8
L_4CAA:
	add a,005h		;4caa
	ld hl,(0e333h)		;4cac   ; las 2 a 5, respecto a la 1
	push af			;4caf
	ld a,(0e394h)		;4cb0   ; la parte: 0 primera, 1 segunda, 2 prorroga
	dec a			;4cb3
	jr z,L_4C8B		;4cb4
L_4CB6:
	pop af			;4cb6
	ld b,a			;4cb7
	ld c,a			;4cb8   ; el puesto 1 no tiene zona
	dec c			;4cb9
	jr z,acompana		;4cba
	ld a,e			;4cbc
	dec c			;4cbd   ; el 2, medio: filas 23 a 40
	jr nz,L_4CCA		;4cbe
L_4CC0:
	cp 017h		;4cc0   ; mas arriba no
	jr c,L_4C9A		;4cc2   ; demasiado arriba
	cp 029h		;4cc4   ; mas abajo tampoco
	jr nc,L_4C9E		;4cc6   ; demasiado abajo
	jr acompana		;4cc8
L_4CCA:
	dec c			;4cca   ; el 3, atras
	jr nz,L_4CD3		;4ccb
L_4CCD:
	cp 02dh		;4ccd   ; de la fila 45 para abajo
	jr c,L_4C9A		;4ccf   ; demasiado arriba
	jr acompana		;4cd1
L_4CD3:
	cp 012h		;4cd3   ; el 4, delante: por encima de la fila 18
	jr nc,L_4C9E		;4cd5   ; demasiado abajo
acompana:		; Cinco de cada ocho veces, a nueve casillas en diagonal del primero; si no, hacia la columna del balon
	ld a,(0e327h)		;4cd7   ; el azar
	rlca			;4cda   ; gira el numero para que no se repita
	ld (0e327h),a		;4cdb   ; el azar
	cp 0a0h		;4cde
	jr c,L_4CEC		;4ce0   ; a su puesto
L_4CE2:
	ld hl,0e397h		;4ce2   ; marcas de movimiento
	set 1,(hl)		;4ce5   ; aviso de que no es un portero
	ld c,020h		;4ce7   ; no se equivoca: hacia la columna del balon
	jp L_4B7D		;4ce9
L_4CEC:
	ld a,b			;4cec   ; el puesto por dos es la diagonal
	sla a		;4ced   ; puesto 1, arriba a la derecha; 2, abajo a la derecha; 3, abajo a la izquierda; 4, arriba a la izquierda
	ld b,009h		;4cef   ; nueve casillas
L_4CF1:
	call paso		;4cf1
	djnz L_4CF1		;4cf4
	call hacia		;4cf6   ; hacia alli
que_no_se_salga:		; Da media casilla, y se vuelve si llega a la linea
	push af			;4cf9
	call medio_paso		;4cfa
	ld a,l			;4cfd   ; medias casillas
	cp 006h		;4cfe   ; fila 3
	ld b,005h		;4d00   ; hacia abajo
	jp c,L_4DF6		;4d02
	cp 079h		;4d05   ; el fondo
	ld b,001h		;4d07   ; hacia arriba
	jp nc,L_4DF6		;4d09
	ld a,h			;4d0c
	cp 008h		;4d0d   ; la banda
	ld b,003h		;4d0f   ; hacia la derecha
	jp c,L_4DF6		;4d11
	cp 039h		;4d14   ; columna 28
	ld b,007h		;4d16   ; hacia la izquierda
	jp nc,L_4DF6		;4d18
	pop af			;4d1b
apunta_el_paso:		; Comprueba y guarda la posicion nueva
	push af			;4d1c
L_4D1D:
	ld a,h			;4d1d
	cp 03dh		;4d1e   ; fuera de la tabla, nada
	jp nc,L_4DFE		;4d20
	ld a,l			;4d23
	cp 07fh		;4d24
	jp nc,L_4DFE		;4d26
	pop af			;4d29
da_el_paso:		; Guarda HL si no hay nadie en medio
	or a			;4d2a   ; quieto?
	ret z			;4d2b
	push af			;4d2c
	push hl			;4d2d
	ld hl,0e332h		;4d2e   ; las marcas del partido
	bit 6,(hl)		;4d31   ; persiguiendo el balon no se cuadra
	res 6,(hl)		;4d33   ; no: persiguiendo el balon
	pop hl			;4d35
	jr nz,L_4D4C		;4d36   ; libre
	cp 002h		;4d38   ; en diagonal, fila y columna van a medio paso una de otra
	jp z,L_4E00		;4d3a   ; arriba derecha
	cp 006h		;4d3d
	jp z,L_4E00		;4d3f   ; abajo izquierda
	cp 004h		;4d42
	jp z,L_4E0C		;4d44   ; abajo derecha
	cp 008h		;4d47
	jp z,L_4E0C		;4d49   ; arriba izquierda
L_4D4C:
	ld a,h			;4d4c   ; la media posicion
	ld (de),a			;4d4d
	dec de			;4d4e
	ld a,l			;4d4f
	ld (de),a			;4d50
	ld b,000h		;4d51   ; las mitades sobrantes, para el dibujo
	srl a		;4d53   ; de medias a enteras
	rl b		;4d55   ; el bit de la fila
	push af			;4d57
	push hl			;4d58
	pop de			;4d59
	srl d		;4d5a
	rl b		;4d5c   ; y el de la columna
	push af			;4d5e
	push bc			;4d5f
	push de			;4d60
	ld hl,0e332h		;4d61   ; las marcas del partido
	ld a,(0e38eh)		;4d64   ; el jugador al que toca
	cp 001h		;4d67   ; los que van a por el balon no chocan con nadie
	jr z,L_4D7E		;4d69
	cp 007h		;4d6b
	jr z,L_4D7E		;4d6d
	ld hl,0e330h		;4d6f   ; una ficha antes de la primera
	call ficha		;4d72
	ld a,e			;4d75   ; hay alguien encima ya?
	call cabe		;4d76
	ld hl,0e332h		;4d79   ; las marcas del partido
	jr z,L_4D80		;4d7c   ; si lo hay, deja que salga
L_4D7E:
	set 5,(hl)		;4d7e   ; si: sin mirar choques
L_4D80:
	pop de			;4d80
	pop bc			;4d81
	pop af			;4d82
	bit 5,(hl)		;4d83   ; sin mirar choques?
	res 5,(hl)		;4d85   ; no: sin mirar choques
	jr nz,L_4D8E		;4d87   ; no se mira
	call cabe		;4d89
	jr nz,L_4DFD		;4d8c   ; ocupado: no se mueve
L_4D8E:
	ld hl,0e397h		;4d8e   ; colocandose para un saque?
	bit 0,(hl)		;4d91   ; no acercarse al balon?
	res 0,(hl)		;4d93   ; no: no acercarse al balon
	jr z,L_4DAF		;4d95
	ld hl,(0e370h)		;4d97   ; no se acerca a menos de cinco casillas del balon
	pop af			;4d9a
	push af			;4d9b
	sub l			;4d9c
	jr nc,L_4DA1		;4d9d
	neg		;4d9f
L_4DA1:
	cp 005h		;4da1
	jr nc,L_4DAF		;4da3   ; lejos en filas
	ld a,d			;4da5
	sub h			;4da6
	jr nc,L_4DAB		;4da7
	neg		;4da9
L_4DAB:
	cp 005h		;4dab
	jr c,L_4DFD		;4dad   ; demasiado cerca: quieto
L_4DAF:
	ld a,(0e38eh)		;4daf   ; la ficha
	ld hl,0e330h		;4db2   ; una ficha antes de la primera
L_4DB5:
	inc hl			;4db5
	inc hl			;4db6
	inc hl			;4db7
	dec a			;4db8
	jr nz,L_4DB5		;4db9
	pop af			;4dbb
	ld (hl),a			;4dbc   ; la fila
	inc hl			;4dbd
	ld (hl),d			;4dbe   ; la columna
	inc hl			;4dbf
	pop af			;4dc0
pon_dibujo:		; Cuatro dibujos por direccion: los dos pasos y la media casilla
	sub 001h		;4dc1   ; de 0 a 7
	ret c			;4dc3   ; quieto: el mismo dibujo
	sla a		;4dc4
	sla a		;4dc6   ; por cuatro
	add a,b			;4dc8   ; mas la media casilla
	ld (hl),a			;4dc9
	push hl			;4dca
	ld hl,0e332h		;4dcb   ; las marcas del partido
	bit 0,(hl)		;4dce   ; en los saques, sin ruido
	res 0,(hl)		;4dd0   ; no: el siguiente paso, sin ruido
	jr nz,L_4DD9		;4dd2
	ld a,083h		;4dd4   ; los pasos
	call pide_sonido		;4dd6
L_4DD9:
	pop hl			;4dd9
	ld a,(0e38eh)		;4dda   ; el jugador al que toca
	cp 006h		;4ddd   ; el portero de abajo
	jr z,L_4DED		;4ddf
	cp 00ch		;4de1   ; el de arriba
	jr z,L_4DF2		;4de3
	cp 007h		;4de5   ; equipo 1: 0 a 31
	ret c			;4de7
	ld a,(hl)			;4de8
	add a,020h		;4de9   ; equipo 2: 32 a 63
L_4DEB:
	ld (hl),a			;4deb
	ret			;4dec
L_4DED:
	ld a,040h		;4ded   ; 64 a 67
L_4DEF:
	add a,b			;4def   ; solo cambia con la media casilla
	jr L_4DEB		;4df0
L_4DF2:
	ld a,044h		;4df2   ; 68 a 71
	jr L_4DEF		;4df4
L_4DF6:
	ld a,b			;4df6
	call medio_paso		;4df7
	jp L_4D1D		;4dfa
L_4DFD:
	pop af			;4dfd
L_4DFE:
	pop af			;4dfe
	ret			;4dff
L_4E00:
	bit 0,l		;4e00   ; una impar y la otra par
	set 0,h		;4e02
	jp z,L_4D4C		;4e04
	res 0,h		;4e07
	jp L_4D4C		;4e09   ; a la misma altura las dos
L_4E0C:
	bit 0,l		;4e0c
	res 0,h		;4e0e
	jp z,L_4D4C		;4e10
	set 0,h		;4e13
	jp L_4D4C		;4e15

; ----------------------------------------------------------------------
; =====  Fuera de banda  =====
; ----------------------------------------------------------------------
fuera_de_banda:		; Saca el equipo contrario al ultimo que lo toco
	push af			;4e18
L_4E19:
	call quien_saca		;4e19   ; quien saca
	inc l			;4e1c   ; desde una fila por debajo
	sbc hl,de		;4e1d
	jr z,L_4E38		;4e1f   ; ya ha llegado
	add hl,de			;4e21
	call hacia		;4e22   ; un paso mas
	call da_el_paso		;4e25
	call aparta		;4e28   ; los demas se apartan
	call pinta		;4e2b
	call recoloca		;4e2e
	ld b,002h		;4e31   ; dos cuadros por paso
	call espera_cuadros		;4e33
	jr L_4E19		;4e36
L_4E38:
	ld a,(0e38eh)		;4e38   ; el jugador al que toca
	ld (0e399h),a		;4e3b   ; el jugador que saca
	ld b,064h		;4e3e   ; cien vueltas para sacar
L_4E40:
	call espera_el_saque		;4e40
	bit 1,h		;4e43   ; solo vale el boton 2
	jr nz,L_4E53		;4e45
	djnz L_4E40		;4e47   ; cien veces
	pop af			;4e49
	push af			;4e4a
	ld a,003h		;4e4b   ; si no se decide, recto hacia dentro
	jr c,L_4E60		;4e4d
	ld a,007h		;4e4f   ; recto a la izquierda
	jr L_4E60		;4e51
L_4E53:
	pop af			;4e53   ; por la derecha tiene que ir hacia la izquierda
	push af			;4e54
	ld a,d			;4e55
	jr nc,L_4E8D		;4e56
	cp 002h		;4e58   ; por la izquierda, hacia la derecha
	jr c,L_4E40		;4e5a
	cp 005h		;4e5c
	jr nc,L_4E40		;4e5e   ; no vale
L_4E60:
	ld hl,0e36fh		;4e60   ; sale raso
	ld (hl),00ch		;4e63   ; el golpe raso
	inc hl			;4e65
	inc hl			;4e66
	inc hl			;4e67
	ld (hl),a			;4e68   ; y la direccion
	push af			;4e69
	ld a,(0e399h)		;4e6a   ; el jugador que saca
	ld (0e38eh),a		;4e6d   ; el jugador al que toca
	pop af			;4e70
	call gira_al_que_saca		;4e71   ; el que saca, mirando hacia alli
	pop af			;4e74
	ld a,001h		;4e75
	ld (0e390h),a		;4e77   ; cuadros para el paso del balon
	ld hl,0e332h		;4e7a   ; las marcas del partido
	bit 3,(hl)		;4e7d   ; cambia de equipo
	set 3,(hl)		;4e7f   ; si: el ultimo en tocarlo: 1, el equipo 2
	jr z,L_4E85		;4e81
	res 3,(hl)		;4e83   ; no: el ultimo en tocarlo: 1, el equipo 2
L_4E85:
	ld a,089h		;4e85   ; el sonido del saque
	call pide_sonido		;4e87
	jp mueve_balon		;4e8a   ; la primera casilla, ya
L_4E8D:
	cp 006h		;4e8d
	jr c,L_4E40		;4e8f   ; no vale
	jr L_4E60		;4e91

; ----------------------------------------------------------------------
; =====  Fuera por el fondo: corner o saque de puerta  =====
; ----------------------------------------------------------------------
fuera_por_el_fondo:		; Acarreo si es por arriba
	push af			;4e93
	ld b,014h		;4e94   ; un segundo
	call espera_cuadros		;4e96
	pop af			;4e99
L_4E9A:
	push af			;4e9a
	push af			;4e9b
	call quien_saca		;4e9c
	push af			;4e9f
	ld a,h			;4ea0   ; por que lado ha salido?
	cp 010h		;4ea1
	ld h,003h		;4ea3   ; columna 3, y se llega desde la izquierda
	ld c,0feh		;4ea5   ; dos columnas a la izquierda
	jr c,L_4EAD		;4ea7
	ld h,01bh		;4ea9   ; columna 27, y desde la derecha
	ld c,002h		;4eab   ; dos columnas a la derecha
L_4EAD:
	pop af			;4ead
	jp z,L_4F48		;4eae   ; lo toco el ultimo el equipo 1
	ld a,(0e394h)		;4eb1   ; la parte: 0 primera, 1 segunda, 2 prorroga
	dec a			;4eb4   ; los campos, segun la parte
	jr nz,L_4EBE		;4eb5
	pop af			;4eb7
	jp nc,L_4F5E		;4eb8   ; corner para el 1 en la porteria de abajo
	jp L_4F57		;4ebb
L_4EBE:
	pop af			;4ebe
	jp c,L_4F62		;4ebf   ; corner para el 1 en la de arriba
L_4EC2:
	ld l,039h		;4ec2   ; saque de puerta abajo: fila 57
	ld a,006h		;4ec4   ; el portero de abajo
L_4EC6:
	call columna_del_saque		;4ec6
	ld (0e370h),hl		;4ec9   ; fila y columna del balon
	ld b,014h		;4ecc   ; veinte pasos
L_4ECE:
	push bc			;4ece
	push af			;4ecf
	ld hl,0e397h		;4ed0   ; marcas de movimiento
	set 2,(hl)		;4ed3   ; va solo hasta el balon
	call mueve_jugador		;4ed5
	call pinta		;4ed8
	call el_mas_cercano		;4edb
	ld hl,(0e370h)		;4ede   ; fila y columna del balon
	call a_puntos		;4ee1
	ld (0e37dh),hl		;4ee4   ; el sprite del balon
	ld (0e381h),hl		;4ee7   ; el sprite de las manchas
	ld b,002h		;4eea   ; 2 cuadros, 0,1 segundos
	call espera_cuadros		;4eec
	pop af			;4eef
	pop bc			;4ef0
	djnz L_4ECE		;4ef1   ; veinte veces
lo_tiene_el_portero:		; Espera la patada del portero
	ld (0e399h),a		;4ef3   ; el jugador que saca
	ld a,064h		;4ef6   ; cien vueltas para sacar
	ld (0e391h),a		;4ef8   ; el tiempo para sacar
L_4EFB:
	ld a,(0e399h)		;4efb   ; el jugador que saca
	ld (0e38eh),a		;4efe   ; el jugador al que toca
	call aparta		;4f01   ; los demas se apartan
	ld a,010h		;4f04   ; dieciseis cuadros sin que lo toque nadie
	ld (0e396h),a		;4f06   ; cuadros sin poder tocarlo
	ld hl,0e391h		;4f09   ; el tiempo para sacar
	dec (hl)			;4f0c   ; se acabo el tiempo
	jr z,L_4F6B		;4f0d
	call mueve_a_los_demas		;4f0f
	call pinta		;4f12
	call el_mas_cercano		;4f15
	call espera_un_cuadro		;4f18
	pop af			;4f1b
	push af			;4f1c
	jr nc,L_4F78		;4f1d   ; el de abajo?
	ld a,(0e394h)		;4f1f   ; la parte: 0 primera, 1 segunda, 2 prorroga
	dec a			;4f22   ; en la segunda parte el portero de arriba es del 1
	jr z,L_4F7E		;4f23
L_4F25:
	ld hl,0e332h		;4f25   ; las marcas del partido
	bit 2,(hl)		;4f28   ; dos jugadores?
	jr nz,L_4F33		;4f2a   ; si lo hay, que elija
L_4F2C:
	ld a,001h		;4f2c   ; el programa no espera
	ld (0e391h),a		;4f2e   ; el tiempo para sacar
	jr L_4F36		;4f31
L_4F33:
	call lee_jugador_2		;4f33   ; los mandos del 2
L_4F36:
	ld c,a			;4f36
	dec b			;4f37   ; sin boton no saca
	jp m,L_4EFB		;4f38
	inc b			;4f3b
	or a			;4f3c
	jr z,L_4EFB		;4f3d   ; ni sin direccion
	pop af			;4f3f
L_4F40:
	push bc			;4f40
	call sube_graficos		;4f41   ; los graficos del portero sin balon
	pop bc			;4f44
	jp le_da_el_2		;4f45
L_4F48:
	ld a,(0e394h)		;4f48   ; lo toco el ultimo el equipo 1
	dec a			;4f4b
	jr nz,L_4F54		;4f4c
	pop af			;4f4e
	jr c,L_4F62		;4f4f   ; corner para el 2 arriba
	jp L_4EC2		;4f51
L_4F54:
	pop af			;4f54
	jr nc,L_4F5E		;4f55   ; y abajo, en la primera parte
L_4F57:
	ld l,007h		;4f57   ; saque de puerta arriba: fila 7
	ld a,00ch		;4f59   ; el portero de arriba
	jp L_4EC6		;4f5b
L_4F5E:
	ld l,03ch		;4f5e   ; corner abajo: fila 60
	jr L_4F64		;4f60
L_4F62:
	ld l,004h		;4f62   ; corner arriba: fila 4
L_4F64:
	call va_al_corner		;4f64   ; el que saca, un paso mas cerca
	pop af			;4f67
	jp L_4E9A		;4f68
L_4F6B:
	pop af			;4f6b
	ld b,001h		;4f6c   ; por defecto, con el boton 1
	jr nc,L_4F74		;4f6e   ; abajo
	ld c,005h		;4f70   ; el de arriba, recto hacia abajo
	jr L_4F40		;4f72
L_4F74:
	ld c,001h		;4f74   ; el de abajo, recto hacia arriba
	jr L_4F93		;4f76
L_4F78:
	ld a,(0e394h)		;4f78   ; la parte: 0 primera, 1 segunda, 2 prorroga
	dec a			;4f7b
	jr z,L_4F25		;4f7c
L_4F7E:
	ld hl,0e332h		;4f7e   ; las marcas del partido
	bit 7,(hl)		;4f81   ; juega alguien?
	jr z,L_4F2C		;4f83
	call lee_jugador_1		;4f85   ; los mandos del 1
	ld c,a			;4f88
	dec b			;4f89
	jp m,L_4EFB		;4f8a
	inc b			;4f8d
	or a			;4f8e
	jp z,L_4EFB		;4f8f
	pop af			;4f92
L_4F93:
	push bc			;4f93
	call sube_graficos		;4f94
	pop bc			;4f97
	jp le_da_el_1		;4f98
corner:		; Cualquier boton vale, si va hacia dentro
	pop af			;4f9b
	push af			;4f9c
	ld a,d			;4f9d
	jr nc,L_4FC4		;4f9e
	cp 002h		;4fa0   ; por la izquierda, direcciones 2 a 4
	jr c,L_4FD2		;4fa2   ; no vale
	cp 005h		;4fa4
	jr nc,L_4FD2		;4fa6   ; no vale
L_4FA8:
	ld a,(0e399h)		;4fa8   ; el jugador que saca
	ld (0e38eh),a		;4fab   ; el jugador al que toca
	inc h			;4fae   ; deshace el dec
	ld b,h			;4faf
	ld c,d			;4fb0
	ld a,d			;4fb1
	push bc			;4fb2
	call gira_al_que_saca		;4fb3
	pop bc			;4fb6
	pop af			;4fb7
	pop af			;4fb8
	ld hl,0e332h		;4fb9   ; a quien le tocaba sacar
	bit 3,(hl)		;4fbc   ; el ultimo en tocarlo: 1, el equipo 2?
	jp z,le_da_el_2		;4fbe
	jp le_da_el_1		;4fc1
L_4FC4:
	cp 006h		;4fc4   ; por la derecha, 6 a 8
	jr c,L_4FD2		;4fc6
	jr L_4FA8		;4fc8
L_4FCA:
	add hl,de			;4fca
	pop af			;4fcb
	ld a,h			;4fcc
	cp 010h		;4fcd   ; de que lado es
	push af			;4fcf
	ld b,064h		;4fd0   ; cien vueltas
L_4FD2:
	call espera_el_saque		;4fd2
	dec h			;4fd5   ; con algun boton?
	jp p,corner		;4fd6   ; si
	djnz L_4FD2		;4fd9
	pop af			;4fdb
	push af			;4fdc
	ld h,001h		;4fdd   ; si no saca: raso y recto
	ld d,003h		;4fdf   ; recto a la derecha
	jr c,L_4FA8		;4fe1
	ld d,007h		;4fe3   ; recto a la izquierda
	jr L_4FA8		;4fe5

; ----------------------------------------------------------------------
; DATOS byte_suelto_4FE7: Un byte suelto; no lo lee nadie
;   0x4fe7..0x4fe8  (1 bytes)
DATA_byte_suelto_4FE7:
	defb 07fh	; 4fe7

; ======================================================================
; CODIGO 0x4fe8..0x5027  (63 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  Pantalla, esperas y pausa  =====
; ----------------------------------------------------------------------
pon_registro:		; El registro C del VDP con el valor B
	push bc			;4fe8
	push hl			;4fe9
	ld l,c			;4fea
	ld a,(00006h)		;4feb   ; el puerto del VDP, segun la BIOS
	inc a			;4fee   ; el de los registros
	ld c,a			;4fef
	di			;4ff0
	out (c),b		;4ff1   ; primero el valor
	ld a,l			;4ff3
	or 080h		;4ff4   ; y luego el numero, con el bit 7
	out (c),a		;4ff6   ; al VDP
	pop hl			;4ff8
	pop bc			;4ff9
	ei			;4ffa
	ret			;4ffb
copia_bloque:		; C filas de B caracteres, de DE a HL, en la copia de la pantalla
	push bc			;4ffc
	push hl			;4ffd
L_4FFE:
	ld a,(de)			;4ffe   ; una fila
	ld (hl),a			;4fff
	inc hl			;5000
	inc de			;5001
	djnz L_4FFE		;5002
	pop hl			;5004
	ld bc,00020h		;5005   ; la de abajo
	add hl,bc			;5008
	pop bc			;5009
	dec c			;500a   ; otra fila
	jr nz,copia_bloque		;500b
	ret			;500d
prepara_pantalla:		; SCREEN 2 y la VRAM a cero
	ld d,007h		;500e   ; del 7 al 0
	ld hl,05027h		;5010
L_5013:
	ld b,(hl)			;5013
	ld c,d			;5014
	call pon_registro		;5015
	inc hl			;5018
	dec d			;5019
	jp p,L_5013		;501a   ; los ocho
	xor a			;501d
	ld h,a			;501e
	ld l,a			;501f
	ld bc,04000h		;5020   ; 16 KB
	call 00056h		;5023   ; BIOS FILVRM - Fills VRAM with value
	ret			;5026

; ----------------------------------------------------------------------
; DATOS registros_vdp: Registros del VDP, del 7 al 0: SCREEN 2, sprites de 16
;   x 16 y fondo verde oscuro
;   0x5027..0x502f  (8 bytes)
DATA_registros_vdp:
	defb 00ch,003h,038h,003h,0ffh,00eh,0e2h,002h	; 5027  ..8.....

; ======================================================================
; CODIGO 0x502f..0x54cd  (1182 bytes)
; ======================================================================


en_pausa:		; Cuenta atras; a la primera se para, a la segunda sigue
	ld bc,03304h		;502f   ; un rato
	call espera		;5032
	dec (iy+000h)		;5035   ; una menos
	jr nz,en_pausa		;5038
	ld hl,0e332h		;503a   ; las marcas del partido
	bit 1,(hl)		;503d   ; estaba parado?
	set 1,(hl)		;503f   ; ahora si
	jr z,L_504A		;5041   ; a esperar a que la vuelvan a pulsar
	res 1,(hl)		;5043   ; ya no: sigue el cuadro
	jr L_5063		;5045
espera_un_cuadro:		; Un cuadro del juego
	ld b,001h		;5047
espera_cuadros:		; B cuadros del juego: tres interrupciones cada uno, y sube la pantalla
	push bc			;5049
L_504A:
	ld a,(iy+000h)		;504a   ; STOP pedida?
	or a			;504d
	jr nz,en_pausa		;504e   ; si: a esperar
	ld hl,0e332h		;5050   ; las marcas del partido
	bit 1,(hl)		;5053   ; en pausa?
	push af			;5055
	ld a,007h		;5056   ; fila 7 del teclado
	call 00141h		;5058   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	bit 4,a		;505b   ; STOP
	call z,tecla_stop		;505d   ; cuenta la lectura
	pop af			;5060
	jr nz,L_504A		;5061   ; mientras este en pausa, no sale de aqui, y con STOP apretada vuelve a contar: para y sigue sola
L_5063:
	ld hl,(0e327h)		;5063   ; el azar: cuenta mientras espera
	inc hl			;5066   ; miles de vueltas por segundo
	ld (0e327h),hl		;5067   ; el azar
	ld hl,0e325h		;506a   ; interrupciones que han pasado
	ld a,(hl)			;506d
	cp 003h		;506e   ; tres interrupciones
	jr c,L_5063		;5070   ; todavia no han pasado
	xor a			;5072
	ld (hl),a			;5073   ; y a contar otra vez
	ld hl,0e065h		;5074   ; 22 filas de la copia, desde la fila 2
	ld de,03840h		;5077   ; desde la fila 2
	ld bc,002c0h		;507a
	call 0005ch		;507d   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0e375h		;5080   ; cinco sprites y el fin de la lista
	ld de,01c00h		;5083   ; la tabla de atributos
	ld bc,00015h		;5086   ; cinco sprites de cuatro bytes, y uno
	call 0005ch		;5089   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;508c
	djnz espera_cuadros		;508d   ; otro cuadro
	ret			;508f
sube_graficos:		; Los 256 caracteres del partido, en los tres tercios
	ld de,00000h		;5090
	ld c,002h		;5093   ; dos vueltas: dibujos y colores
L_5095:
	ld b,003h		;5095
L_5097:
	push bc			;5097
	push de			;5098
	dec c			;5099   ; la segunda?
	ld hl,066a0h		;509a   ; los dibujos
	jr nz,L_50A2		;509d
	ld hl,06ea0h		;509f   ; los colores
L_50A2:
	ld bc,00800h		;50a2   ; 256 caracteres
	call 0005ch		;50a5   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;50a8
	ld a,d			;50a9   ; el tercio siguiente
	add a,008h		;50aa
	ld d,a			;50ac
	pop bc			;50ad
	djnz L_5097		;50ae   ; los tres tercios
	ld de,02000h		;50b0   ; los colores van en 0x2000
	dec c			;50b3
	jr nz,L_5095		;50b4   ; falta la vuelta de los colores
	ret			;50b6
llena:		; BC bytes de A desde HL
	ld (hl),a			;50b7
	inc hl			;50b8
	dec bc			;50b9
	ld d,a			;50ba
	ld a,b			;50bb
	or c			;50bc
	ld a,d			;50bd
	jr nz,llena		;50be
	ret			;50c0
lee_palancas:		; C, los seis bits del mando 1 y dos del 2; B, los otros cuatro del 2. A uno, apretado
	ld e,08fh		;50c1   ; el puerto 1
	ld a,00fh		;50c3
	call 00093h		;50c5   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;50c8   ; el registro 14 trae la palanca
	call 00096h		;50ca   ; BIOS RDPSG - Reads value from PSG-register
	cpl			;50cd   ; al reves: uno es apretado
	ld c,a			;50ce
	ld e,0cfh		;50cf   ; el puerto 2
	ld a,00fh		;50d1
	call 00093h		;50d3   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,00eh		;50d6
	call 00096h		;50d8   ; BIOS RDPSG - Reads value from PSG-register
	cpl			;50db   ; su arriba, al bit 6 de C
	rra			;50dc
	jp nc,L_50E5		;50dd
	set 6,c		;50e0   ; arriba, apretado
	jp L_50E7		;50e2
L_50E5:
	res 6,c		;50e5   ; suelto
L_50E7:
	rra			;50e7   ; su abajo, al bit 7
	jp nc,L_50F0		;50e8
	set 7,c		;50eb   ; abajo, apretado
	jp L_50F2		;50ed
L_50F0:
	res 7,c		;50f0   ; suelto
L_50F2:
	and 00fh		;50f2   ; izquierda, derecha y los dos botones
	ld b,a			;50f4
	ld a,c			;50f5
	ret			;50f6

; ----------------------------------------------------------------------
; =====  Cuentas de posicion  =====
; ----------------------------------------------------------------------
salta_filas:		; Avanza DE C filas de 28 caracteres
	inc c			;50f7
L_50F8:
	ld hl,0001ch		;50f8   ; el ancho del campo
	dec c			;50fb
	jr z,L_5103		;50fc
	add hl,de			;50fe
	ld d,h			;50ff
	ld e,l			;5100
	jr L_50F8		;5101
L_5103:
	ld c,a			;5103
	ld b,01ch		;5104
	ret			;5106
fila_de_campo:		; HL, columna 2 de la fila A de la vista
	ld hl,0e047h		;5107   ; una antes de la primera
	ld de,00020h		;510a   ; una fila
L_510D:
	add hl,de			;510d
	dec a			;510e
	jr nz,L_510D		;510f
	ret			;5111
fila_de_vista:		; HL y DE, columna 0 de la fila A
	ld hl,0e045h		;5112
	ld de,00020h		;5115   ; una fila
L_5118:
	add hl,de			;5118   ; A veces
	dec a			;5119
	jr nz,L_5118		;511a
	ld d,h			;511c
	ld e,l			;511d
	ret			;511e
paso:		; Mueve (L, H) una unidad en la direccion A: 1 arriba, 3 derecha, 5 abajo, 7 izquierda, y las diagonales en medio
	or a			;511f   ; 0, quieto
	ret z			;5120
	cp 003h		;5121   ; 1 y 2 suben
	call c,sube		;5123   ; una fila menos
	cp 008h		;5126   ; y 8
	call z,sube		;5128   ; una fila menos
	cp 007h		;512b
	jr nc,L_5134		;512d
	cp 004h		;512f   ; 4, 5 y 6 bajan
	call nc,baja		;5131   ; una fila mas
L_5134:
	cp 006h		;5134   ; 6, 7 y 8 van a la izquierda
	call nc,izquierda		;5136   ; una columna menos
	dec a			;5139
	jr z,L_5141		;513a
	cp 004h		;513c   ; 2, 3 y 4 a la derecha
	call c,derecha		;513e   ; una columna mas
L_5141:
	inc a			;5141
	ret			;5142
baja:		; Una fila mas
	inc l			;5143
	ret			;5144
sube:		; Una fila menos
	dec l			;5145
	ret			;5146
derecha:		; Una columna mas
	inc h			;5147
	ret			;5148
izquierda:		; Una columna menos
	dec h			;5149
	ret			;514a
a_puntos:		; De casillas del campo a puntos de la pantalla
	ld a,(0e374h)		;514b   ; la fila de arriba de la vista
	ld b,a			;514e   ; respecto a la vista
	ld a,l			;514f
	sub b			;5150
	jr c,L_5157		;5151   ; por encima
	cp 016h		;5153   ; fuera: justo por debajo de lo que se ve
	jr c,L_5159		;5155   ; se ve
L_5157:
	ld a,016h		;5157   ; fila 22, fuera
L_5159:
	add a,002h		;5159   ; el marcador son dos filas
	rlca			;515b   ; por ocho
	rlca			;515c
	rlca			;515d
	ld l,a			;515e
	ld a,h			;515f
	rlca			;5160   ; por ocho
	rlca			;5161
	rlca			;5162
	ld h,a			;5163
	ret			;5164
contacto:		; D, que caracteres del balon pisa el equipo 1; E, los del 2: un bit por cada uno de los cuatro
	ld de,00000h		;5165
	ld hl,0e396h		;5168   ; cuadros sin poder tocarlo
	ld a,(hl)			;516b   ; recien sacado no se mira
	sub 001h		;516c
	ld (hl),a			;516e
	ret nc			;516f   ; todavia no
	inc (hl)			;5170   ; se queda a cero
	ld a,(0e36fh)		;5171   ; como va el balon
	cp 004h		;5174   ; por alto no lo toca nadie
	jr c,L_517E		;5176   ; a ras
	cp 00ah		;5178
	ret c			;517a   ; por el aire
	cp 00bh		;517b   ; salvo en el bote
	ret z			;517d
L_517E:
	ld hl,(0e37dh)		;517e   ; el sprite del balon
	ld a,l			;5181
	and 0f8h		;5182   ; a caracteres
	cp 0c0h		;5184   ; fuera de la vista
	ret nc			;5186   ; escondido
	ld d,000h		;5187   ; fila por 32
	or a			;5189
	rla			;518a
	rl d		;518b   ; el bit alto de la fila por 32
	or a			;518d
	rla			;518e
	rl d		;518f
	ld e,a			;5191
	ld a,h			;5192   ; columna
	srl a		;5193
	srl a		;5195
	srl a		;5197
	ld l,a			;5199
	ld h,000h		;519a
	add hl,de			;519c   ; mas la columna
	ld de,0e025h		;519d   ; la copia de la pantalla, contando el marcador
	add hl,de			;51a0
	ld de,00000h		;51a1
	call de_que_equipo		;51a4   ; los cuatro caracteres
	inc hl			;51a7
	call de_que_equipo		;51a8
	push bc			;51ab
	ld bc,0001fh		;51ac   ; los dos de debajo
	add hl,bc			;51af   ; la fila de abajo
	pop bc			;51b0
	call de_que_equipo		;51b1
	inc hl			;51b4
	call de_que_equipo		;51b5
	ret			;51b8
lado_del_toque:		; La casilla del balon que hay que pisar para mandarlo hacia A
	ld c,a			;51b9
lado_de:		; Lo mismo que lado_del_toque, sin guardar la direccion en C
	ld hl,0582ah		;51ba
L_51BD:
	dec a			;51bd
	jp m,L_51C4		;51be   ; en su sitio
	inc hl			;51c1
	jr L_51BD		;51c2
L_51C4:
	ld a,(hl)			;51c4
	ret			;51c5
de_que_equipo:		; Mete un bit en D si el caracter es del equipo 1 y en E si es del 2
	ld a,(hl)			;51c6
	cp 029h		;51c7   ; letras, ninguno
	jr c,L_51D6		;51c9
	cp 07dh		;51cb   ; hasta 0x7C, el equipo 1
	jr c,L_51DB		;51cd
	rl d		;51cf   ; equipo 2: cero en D...
	cp 0d1h		;51d1   ; hasta 0xD0, el equipo 2
L_51D3:
	rl e		;51d3   ; ...y uno en E si no pasa de 0xD0
	ret			;51d5
L_51D6:
	or a			;51d6
	rl d		;51d7
	jr L_51D3		;51d9
L_51DB:
	rl d		;51db   ; equipo 1: uno en D y cero en E
	jr L_51D3		;51dd
ficha:		; DE, fila y columna de la ficha A
	ld b,a			;51df
L_51E0:
	inc hl			;51e0   ; tres bytes por ficha
	inc hl			;51e1
	inc hl			;51e2
	djnz L_51E0		;51e3
	ld e,(hl)			;51e5
	inc hl			;51e6
	ld d,(hl)			;51e7
	ret			;51e8
medio_paso:		; HL, las medias posiciones del jugador tras moverse en la direccion A
	push af			;51e9
	ld a,(0e38eh)		;51ea   ; el jugador que toca
	ld hl,0e355h		;51ed   ; las medias posiciones, un par antes
	call media_ficha		;51f0   ; sus medias posiciones
	ex de,hl			;51f3
	pop af			;51f4   ; una mas en esa direccion
	call paso		;51f5
	ret			;51f8
cuantas_filas:		; Tres, o menos si toca el borde de abajo
	push af			;51f9
	ld c,a			;51fa
	ld a,016h		;51fb
	sub c			;51fd
	cp 003h		;51fe
	ld c,003h		;5200   ; tres filas
	jr nc,L_5205		;5202
	ld c,a			;5204   ; las que quepan
L_5205:
	pop af			;5205
	inc a			;5206
	call fila_de_vista		;5207
	ret			;520a
suma_columna:		; DE, el sitio en la copia
	inc hl			;520b
	ld b,(hl)			;520c
	inc b			;520d
	dec de			;520e
L_520F:
	inc de			;520f
	djnz L_520F		;5210   ; una columna cada vez
	ret			;5212
cortado_por_arriba:		; Cuantos caracteres del dibujo se saltan
	inc a			;5213
	ld c,a			;5214
	ld a,003h		;5215
	sub c			;5217
	rlca			;5218   ; dos por fila
	ld de,0e065h		;5219   ; la copia de la pantalla
	ret			;521c
media_ficha:		; DE, las medias posiciones del jugador A
	ld b,a			;521d
L_521E:
	inc hl			;521e   ; dos bytes por ficha
	inc hl			;521f
	djnz L_521E		;5220
	ld e,(hl)			;5222
	inc hl			;5223
	ld d,(hl)			;5224
	ret			;5225
rotulo:		; Once letras en la fila 11
	ld de,0e190h		;5226   ; fila 11, columna 11
	ld bc,0000bh		;5229   ; once letras
	ldir		;522c
	ret			;522e
quien_saca:		; DE, donde esta el que saca; HL, el balon
	xor a			;522f   ; el balon, quieto
	ld (0e36fh),a		;5230   ; como va el balon
	ld hl,0e332h		;5233   ; las marcas del partido
	bit 3,(hl)		;5236   ; el ultimo en tocarlo
	ld de,(0e345h)		;5238   ; lo toco el 1: saca el primero del 2
	ld a,007h		;523c   ; por si es el 7
	jr z,L_5246		;523e
	ld de,(0e333h)		;5240   ; lo toco el 2: saca el 1
	ld a,001h		;5244   ; o el 1
L_5246:
	ld (0e38eh),a		;5246   ; el jugador al que toca
	ld hl,(0e370h)		;5249   ; fila y columna del balon
	ret			;524c
espera_el_saque:		; Un cuadro esperando: H y D con los botones y la direccion del que saca
	push bc			;524d
	ld hl,0e332h		;524e   ; las marcas del partido
	bit 3,(hl)		;5251   ; a quien le toca?
	jr z,L_5288		;5253   ; al otro equipo
	call lee_jugador_1		;5255   ; al 1
	ld hl,0e335h		;5258   ; su dibujo
L_525B:
	push af			;525b
	push bc			;525c
	push hl			;525d
	ld hl,0e332h		;525e   ; las marcas del partido
	set 0,(hl)		;5261   ; si: el siguiente paso, sin ruido
	pop hl			;5263
	push af			;5264
	ld a,(0e399h)		;5265   ; el jugador que saca
	ld (0e38eh),a		;5268   ; el jugador al que toca
	pop af			;526b
	call pon_dibujo		;526c   ; gira al que saca hacia donde apunta
	call mueve_a_los_demas		;526f   ; los demas se mueven
	ld a,(0e399h)		;5272   ; el jugador que saca
	ld (0e38eh),a		;5275   ; el jugador al que toca
	call aparta		;5278   ; si alguien estorba, se quita
	call pinta		;527b
	call recoloca		;527e
	call espera_un_cuadro		;5281
	pop hl			;5284
	pop de			;5285
	pop bc			;5286
	ret			;5287
L_5288:
	ld hl,0e332h		;5288   ; las marcas del partido
	bit 2,(hl)		;528b   ; hay jugador 2?
	jr nz,L_5299		;528d
	pop bc			;528f   ; no: una sola vuelta
	ld b,001h		;5290   ; con el programa, a la primera vuelta sale por defecto
	push bc			;5292
	ld a,001h		;5293   ; y mirando hacia arriba
	ld b,000h		;5295
	jr L_529C		;5297
L_5299:
	call lee_jugador_2		;5299
L_529C:
	ld hl,0e347h		;529c   ; su dibujo
	jr L_525B		;529f
columna_del_saque:		; Columna 10 o 20
	push af			;52a1
	ld a,h			;52a2
	add a,007h		;52a3   ; siete a la derecha
	cp 020h		;52a5
	jr c,L_52AB		;52a7
	sub 00eh		;52a9   ; o siete a la izquierda
L_52AB:
	ld h,a			;52ab
	pop af			;52ac
	ret			;52ad
va_al_corner:		; Un paso del que saca hacia el corner
	ld (0e370h),hl		;52ae   ; fila y columna del balon
	ld a,h			;52b1
	add a,c			;52b2   ; dos columnas mas cerca
	ld h,a			;52b3
	or a			;52b4
	sbc hl,de		;52b5
	jr z,L_52CF		;52b7   ; ha llegado
	add hl,de			;52b9
	call hacia		;52ba
	call da_el_paso		;52bd
	call aparta		;52c0
	call pinta		;52c3
	call recoloca		;52c6
	ld b,002h		;52c9   ; 2 cuadros, 0,1 segundos
	call espera_cuadros		;52cb
	ret			;52ce
L_52CF:
	ld a,(0e38eh)		;52cf   ; ya esta
	ld (0e399h),a		;52d2   ; el jugador que saca
	jp L_4FCA		;52d5
hacia:		; Medio paso hacia HL desde DE
	ld b,000h		;52d8
	ld a,h			;52da   ; de lado?
	sub d			;52db
	jr z,hacia_la_fila		;52dc
	jr nc,L_52F2		;52de   ; a la derecha
	set 2,b		;52e0   ; izquierda
hacia_la_fila:		; Lo mismo, solo arriba o abajo
	ld a,l			;52e2
	sub e			;52e3
	jr z,L_52EA		;52e4
	jr nc,L_52F6		;52e6   ; abajo
	set 0,b		;52e8   ; arriba
L_52EA:
	ld e,b			;52ea
	call direccion		;52eb   ; los cuatro bits, a direccion
	call medio_paso		;52ee
	ret			;52f1
L_52F2:
	set 3,b		;52f2   ; derecha
	jr hacia_la_fila		;52f4
L_52F6:
	set 1,b		;52f6   ; abajo
	jr L_52EA		;52f8
empate:		; Cero si van empatados
	ld hl,0e38ch		;52fa   ; los goles del 1
	ld a,(hl)			;52fd
	inc hl			;52fe
	ld b,(hl)			;52ff
	cp b			;5300   ; iguales?
	ret			;5301
coloca:		; Todas las fichas a su sitio de salida
	ld hl,05678h		;5302
	ld de,0e333h		;5305   ; la primera ficha del equipo 1
	ld bc,00057h		;5308   ; las fichas, las medias posiciones y el balon
	ldir		;530b
	ret			;530d
pinta_sin_balon:		; Pinta y esconde el balon
	call pinta		;530e
	ld a,060h		;5311   ; el balon, en la fila 96
	ld (0e37dh),a		;5313   ; el sprite del balon
	ld (0e381h),a		;5316   ; el sprite de las manchas
	ret			;5319
cambia_de_campo:		; Los cinco de cada equipo, al otro lado; los porteros se quedan
	ld hl,05678h		;531a
	ld de,0e345h		;531d   ; la primera ficha del equipo 2
	ld bc,0000fh		;5320   ; cinco fichas
	ldir		;5323
	ld hl,0568ah		;5325   ; y las otras cinco, mas adelante en la tabla
	ld de,0e333h		;5328   ; la primera ficha del equipo 1
	ld bc,0000fh		;532b   ; cinco fichas
	ldir		;532e
	ret			;5330
cambia_camisetas:		; Los dibujos que tocan tras el cambio
	ld hl,0e335h		;5331   ; su dibujo
	ld c,0e0h		;5334   ; 32 menos
	call suma_a_los_dibujos		;5336
	ld hl,0e347h		;5339   ; su dibujo
	ld c,020h		;533c   ; 32 mas
	call suma_a_los_dibujos		;533e
	ld hl,0569ch		;5341   ; y las medias posiciones
	ld de,0e363h		;5344   ; las del equipo 2
	ld bc,0000ah		;5347   ; cinco pares
	ldir		;534a
	ld hl,056a8h		;534c
	ld de,0e357h		;534f   ; las medias posiciones
	ld bc,0000ah		;5352   ; cinco pares
	ldir		;5355
	ret			;5357
suma_a_los_dibujos:		; C a cinco fichas
	ld b,005h		;5358
L_535A:
	ld a,(hl)			;535a
	add a,c			;535b   ; el dibujo del otro equipo
	ld (hl),a			;535c
	inc hl			;535d   ; la ficha siguiente
	inc hl			;535e
	inc hl			;535f
	djnz L_535A		;5360
	ret			;5362
tras_el_gol:		; Tres segundos; sin acarreo si es la prorroga
	ld b,03ch		;5363   ; 60 cuadros, 3,0 segundos
	call espera_cuadros		;5365
	ld a,(0e394h)		;5368   ; la parte: 0 primera, 1 segunda, 2 prorroga
	cp 002h		;536b   ; con 2 es la prorroga
	ret			;536d
recoloca:		; Vuelve a pintar el balon parado
	call el_mas_cercano		;536e
	ld hl,0e332h		;5371   ; las marcas del partido
	set 4,(hl)		;5374   ; con el dibujo fijo
	call mueve_balon		;5376
	ret			;5379
portero_con_balon:		; Cambia los doce caracteres de los porteros por los que llevan el balon
	ld bc,00060h		;537a   ; 12 caracteres de 8 bytes
	push bc			;537d
	push bc			;537e
	push bc			;537f
	push bc			;5380
	push bc			;5381
	ld hl,05880h		;5382   ; el de abajo, solo en el tercio de abajo
	ld de,01388h		;5385   ; el caracter 0x71 del tercio de abajo
	call 0005ch		;5388   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,058e0h		;538b   ; el de arriba, en el primero
	ld de,00628h		;538e   ; el 0xC5 del primero
	pop bc			;5391
	call 0005ch		;5392   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,058e0h		;5395   ; y en el segundo
	ld de,00e28h		;5398   ; el 0xC5 del segundo
	pop bc			;539b
	call 0005ch		;539c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,05940h		;539f   ; los colores del de abajo
	ld de,03388h		;53a2   ; los colores del 0x71
	pop bc			;53a5
	call 0005ch		;53a6   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,059a0h		;53a9   ; y los del de arriba
	ld de,02628h		;53ac   ; los del 0xC5
	pop bc			;53af
	call 0005ch		;53b0   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,059a0h		;53b3
	ld de,02e28h		;53b6   ; en el segundo tercio
	pop bc			;53b9
	call 0005ch		;53ba   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;53bd
dos_cifras:		; A en decimal, en la columna HL y la anterior
	push af			;53be
	and 00fh		;53bf   ; las unidades
	call 0004dh		;53c1   ; BIOS WRTVRM - Writes data in VRAM
	pop af			;53c4
	and 0f0h		;53c5   ; las decenas
	rrca			;53c7   ; a la derecha
	rrca			;53c8
	rrca			;53c9
	rrca			;53ca
	dec hl			;53cb   ; la cifra de delante
	call 0004dh		;53cc   ; BIOS WRTVRM - Writes data in VRAM
	ret			;53cf
pide_sonido:		; Lo deja en 0xE000 si no hay algo mas importante esperando
	push af			;53d0
	cp 083h		;53d1   ; los pasos solo suenan si no hay nada pendiente
	ld a,(0e000h)		;53d3   ; el sonido pedido
	jr nz,L_53E0		;53d6   ; no son los pasos
	cp 081h		;53d8
	jr c,L_53E0		;53da
	cp 08ah		;53dc
	jr c,L_53F9		;53de   ; pendiente de atender: los pasos, fuera
L_53E0:
	cp 081h		;53e0   ; 81, 82, 86, 87 y 89 no los quita nadie
	jr z,L_53F9		;53e2   ; no se pisa
	cp 082h		;53e4
	jr z,L_53F9		;53e6   ; no se pisa
	cp 086h		;53e8
	jr z,L_53F9		;53ea   ; no se pisa
	cp 087h		;53ec
	jr z,L_53F9		;53ee   ; no se pisa
	cp 089h		;53f0
	jr z,L_53F9		;53f2   ; no se pisa
	pop af			;53f4
	ld (0e000h),a		;53f5   ; lo recoge la interrupcion
	ret			;53f8
L_53F9:
	pop af			;53f9
	ret			;53fa
cabe:		; Cero si solo hay un jugador, el mismo, a menos de tres casillas
	push bc			;53fb
	ld b,00ch		;53fc   ; los doce
	ld e,000h		;53fe
	ld c,a			;5400
	ld hl,0e333h		;5401   ; la primera ficha del equipo 1
L_5404:
	ld a,(hl)			;5404   ; distancia en filas
	sub c			;5405
	jr nc,L_540A		;5406
	neg		;5408
L_540A:
	inc hl			;540a
	cp 003h		;540b
	jr nc,L_541A		;540d   ; lejos
	ld a,(hl)			;540f   ; y en columnas
	sub d			;5410
	jr nc,L_5415		;5411
	neg		;5413
L_5415:
	cp 003h		;5415
	jr nc,L_541A		;5417   ; lejos
	inc e			;5419   ; uno mas
L_541A:
	inc hl			;541a
	inc hl			;541b
	djnz L_5404		;541c
	pop bc			;541e
	dec e			;541f   ; uno es el mismo
	ret			;5420
gira_al_que_saca:		; Lo pinta mirando hacia alli
	ld b,000h		;5421
	ld hl,0e332h		;5423   ; las marcas del partido
	bit 3,(hl)		;5426   ; el ultimo en tocarlo: 1, el equipo 2?
	ld hl,0e347h		;5428   ; su dibujo
	jr z,L_5430		;542b
	ld hl,0e335h		;542d   ; su dibujo
L_5430:
	call pon_dibujo		;5430
	call pinta		;5433
	call espera_un_cuadro		;5436
	ret			;5439
valores_de_salida:		; 98 bytes de 0x5678: fichas, balon, sprites, reloj y goles
	ld hl,05678h		;543a
	ld de,0e333h		;543d   ; la primera ficha del equipo 1
	ld bc,00062h		;5440   ; hasta 0xE394; el nivel se queda como estaba
	ldir		;5443
	ret			;5445
aparta:		; Aleja a todos menos al que saca
	ld a,(0e38eh)		;5446   ; el jugador al que toca
	ld b,a			;5449
	ld de,0e355h		;544a   ; las medias posiciones, un par antes
	ld a,00ch		;544d   ; los doce
L_544F:
	push af			;544f
	ld hl,(0e370h)		;5450   ; fila y columna del balon
	ld a,(de)			;5453
	sub h			;5454
	jr nc,L_5459		;5455   ; a la derecha
	neg		;5457
L_5459:
	cp 006h		;5459   ; a menos de seis casillas
	dec de			;545b
	jr nc,L_5468		;545c   ; lejos de lado
	ld a,(de)			;545e
	sub l			;545f
	jr nc,L_5464		;5460
	neg		;5462
L_5464:
	cp 006h		;5464
	jr c,L_546F		;5466   ; cerca: fuera de ahi
L_5468:
	dec de			;5468   ; la pareja anterior
	dec de			;5469
	pop af			;546a
	dec a			;546b
	jr nz,L_544F		;546c
	ret			;546e
L_546F:
	pop af			;546f
	push af			;5470
	cp b			;5471   ; el que saca no
	jr z,L_5468		;5472   ; ese se queda
	push bc			;5474
	push de			;5475
	ld (0e38eh),a		;5476   ; el jugador al que toca
	ld hl,0e330h		;5479   ; una ficha antes de la primera
	call ficha		;547c
	rlca			;547f   ; cada uno a su columna
	add a,004h		;5480   ; el doble de su numero mas cuatro
	ld h,a			;5482
	ld l,020h		;5483   ; en la fila del medio
	call hacia		;5485
	push hl			;5488
	ld hl,0e332h		;5489   ; las marcas del partido
	set 5,(hl)		;548c   ; si: sin mirar choques
	pop hl			;548e
	call da_el_paso		;548f
	pop de			;5492
	pop bc			;5493
	jr L_5468		;5494
mueve_a_los_demas:		; Los once que no sacan, y un cuadro
	ld a,(0e38eh)		;5496   ; el jugador al que toca
	ld b,a			;5499
	ld a,00ch		;549a
L_549C:
	push af			;549c   ; todos menos el que saca
	push bc			;549d
	cp b			;549e
	jr z,L_54A9		;549f   ; el que saca
	ld hl,0e397h		;54a1   ; marcas de movimiento
	set 0,(hl)		;54a4   ; sin acercarse
	call mueve_jugador		;54a6
L_54A9:
	pop bc			;54a9
	pop af			;54aa
	dec a			;54ab
	jr nz,L_549C		;54ac   ; hasta el 1
	ld a,b			;54ae
	ld (0e38eh),a		;54af   ; el jugador al que toca
	call espera_un_cuadro		;54b2
	ret			;54b5
dentro:		; Mete el balon cuatro puntos mas en la porteria
	ld hl,(0e370h)		;54b6   ; fila y columna del balon
	call a_puntos		;54b9
	ld b,004h		;54bc   ; cuatro puntos
L_54BE:
	ld a,(0e372h)		;54be   ; hacia donde va el balon
	call paso		;54c1
	djnz L_54BE		;54c4
	ld (0e37dh),hl		;54c6   ; el sprite del balon
	ld (0e381h),hl		;54c9   ; el sprite de las manchas
	ret			;54cc

; ----------------------------------------------------------------------
; DATOS txt_nivel: "SKILL LEVEL"
;   0x54cd..0x54d8  (11 bytes)

; ----------------------------------------------------------------------
; =====  Textos: 0 a 9 cifras, 0x0A en adelante letras sin Q  =====
; ----------------------------------------------------------------------
DATA_txt_nivel:
	defb 01bh,014h,012h,015h,015h,0d1h,015h,00eh,01eh,00eh,015h	; 54cd  ...........

; ----------------------------------------------------------------------
; DATOS txt_amateur: "AMATEUR"
;   0x54d8..0x54df  (7 bytes)
DATA_txt_amateur:
	defb 00ah,016h,00ah,01ch,00eh,01dh,01ah	; 54d8

; ----------------------------------------------------------------------
; DATOS txt_semi: "SEMI-PROFESSIONAL"
;   0x54df..0x54f0  (17 bytes)
DATA_txt_semi:
	defb 01bh,00eh,016h,012h,01fh,019h,01ah,018h,00fh,00eh,01bh,01bh,012h,018h,017h,00ah	; 54df  ................
	defb 015h	; 54ef

; ----------------------------------------------------------------------
; DATOS txt_profesional: "PROFESSIONAL"
;   0x54f0..0x54fc  (12 bytes)
DATA_txt_profesional:
	defb 019h,01ah,018h,00fh,00eh,01bh,01bh,012h,018h,017h,00ah,015h	; 54f0  ............

; ----------------------------------------------------------------------
; DATOS txt_final: "GAME OVER"
;   0x54fc..0x5507  (11 bytes)
DATA_txt_final:
	defb 010h,00ah,016h,00eh,0d1h,018h,01eh,00eh,01ah,022h,022h	; 54fc  .........""

; ----------------------------------------------------------------------
; DATOS txt_prorroga: "SUDDEN DEATH" y "OVERTIME", dos filas de 12
;   0x5507..0x551f  (24 bytes)
DATA_txt_prorroga:
	defb 01bh,01dh,00dh,00dh,00eh,017h,0d1h,00dh,00eh,00ah,01ch,011h	; 5507  ............
	defb 018h,01eh,00eh,01ah,01ch,012h,016h,00eh,022h,022h,022h,022h	; 5513  ........""""

; ----------------------------------------------------------------------
; DATOS txt_primera: "FIRST HALF"
;   0x551f..0x552a  (11 bytes)
DATA_txt_primera:
	defb 00fh,012h,01ah,01bh,01ch,0d1h,011h,00ah,015h,00fh,022h	; 551f  .........."

; ----------------------------------------------------------------------
; DATOS txt_cambio: "CHANGE END"
;   0x552a..0x5535  (11 bytes)
DATA_txt_cambio:
	defb 00ch,011h,00ah,017h,010h,00eh,0d1h,00eh,017h,00dh,022h	; 552a  .........."

; ----------------------------------------------------------------------
; DATOS txt_segunda: "SECOND HALF"
;   0x5535..0x5540  (11 bytes)
DATA_txt_segunda:
	defb 01bh,00eh,00ch,018h,017h,00dh,0d1h,011h,00ah,015h,00fh	; 5535  ...........

; ----------------------------------------------------------------------
; DATOS txt_original: "ORIGINAL GAME:(C) SEGA 1984"
;   0x5540..0x5559  (25 bytes)
DATA_txt_original:
	defb 018h,01ah,012h,010h,012h,017h,00ah,015h,0d1h,010h,00ah,016h,00eh,0ffh,024h,0d1h	; 5540  ..............$.
	defb 025h,026h,027h,028h,0d1h,001h,009h,008h,004h	; 5550  %&'(.....

; ----------------------------------------------------------------------
; DATOS txt_uno: La tecla 1, tres filas de 24
;   0x5559..0x55a1  (72 bytes)
DATA_txt_uno:
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h	; 5559  ........................
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h	; 5571  ........................
	defb 0d1h,0d1h,0d1h,001h,019h,015h,00ah,021h,0d1h,0d1h,019h,01dh,01bh,011h,023h,001h,023h,014h,00eh,021h,0d1h,0d1h,0d1h,0d1h	; 5589  .......!......#.#..!....

; ----------------------------------------------------------------------
; DATOS txt_version: "REPROGRAMMED GAME:(C) SEGA 1985"
;   0x55a1..0x55be  (29 bytes)
DATA_txt_version:
	defb 01ah,00eh,019h,01ah,018h,010h,01ah,00ah,016h,016h,00eh,00dh,0d1h,010h,00ah,016h	; 55a1  ................
	defb 00eh,0ffh,024h,0d1h,025h,026h,027h,028h,0d1h,001h,009h,008h,005h	; 55b1  ..$.%&'(.....

; ----------------------------------------------------------------------
; DATOS txt_dos: La tecla 2, tres filas de 24
;   0x55be..0x5606  (72 bytes)
DATA_txt_dos:
	defb 0d1h,0d1h,0d1h,002h,019h,015h,00ah,021h,0d1h,0d1h,019h,01dh,01bh,011h,023h,002h,023h,014h,00eh,021h,0d1h,0d1h,0d1h,0d1h	; 55be  .......!......#.#..!....
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h	; 55d6  ........................
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h	; 55ee  ........................

; ----------------------------------------------------------------------
; DATOS txt_firma_sin_uso: (C) SEGA 1984 1985, otra linea de firma que no pide
;   nadie
;   0x5606..0x5616  (16 bytes)
DATA_txt_firma_sin_uso:
	defb 024h,0d1h,025h,026h,027h,028h,0d1h,001h,009h,008h,004h,0d1h,001h,009h,008h,005h	; 5606  $.%&'(..........

; ----------------------------------------------------------------------
; DATOS rotulo_titulo: CHAMPION SOCCER en letras grandes, 17 x 5 caracteres
;   0x5616..0x566b  (85 bytes)
DATA_rotulo_titulo:
	defb 0d1h,0d1h,029h,02ah,02bh,02ch,02dh,02eh,02fh,030h,031h,032h,033h,034h,0d1h,0d1h,0d1h	; 5616  ..)*+,-./01234...
	defb 0d1h,0d1h,035h,036h,037h,038h,039h,03ah,03bh,03ch,03dh,03eh,03fh,040h,0d1h,0d1h,0d1h	; 5627  ..56789:;<=>?@...
	defb 041h,042h,043h,044h,045h,046h,047h,048h,049h,04ah,04bh,04ch,04dh,04eh,04fh,050h,051h	; 5638  ABCDEFGHIJKLMNOPQ
	defb 052h,053h,054h,055h,056h,057h,058h,059h,05ah,05bh,05ch,05dh,05eh,05fh,060h,061h,062h	; 5649  RSTUVWXYZ[\]^_`ab
	defb 063h,064h,065h,066h,067h,068h,069h,06ah,06bh,06ch,06dh,06eh,06fh,070h,071h,072h,073h	; 565a  cdefghijklmnopqrs

; ----------------------------------------------------------------------
; DATOS saque_dos_que_sacan: Los dos primeros del equipo que saca: fila,
;   columna y dibujo
;   0x566b..0x5671  (6 bytes)
DATA_saque_dos_que_sacan:
	defb 025h,011h,007h	; 566b
	defb 025h,00dh,005h	; 566e

; ----------------------------------------------------------------------
; DATOS saque_dos_que_esperan: Los dos primeros del otro
;   0x5671..0x5677  (6 bytes)
DATA_saque_dos_que_esperan:
	defb 01dh,00dh,037h	; 5671
	defb 01ch,011h,033h	; 5674

; ----------------------------------------------------------------------
; DATOS byte_suelto_5677: Un byte entre las dos tablas; el ldir de seis no
;   llega
;   0x5677..0x5678  (1 bytes)
DATA_byte_suelto_5677:
	defb 004h	; 5677

; ----------------------------------------------------------------------
; DATOS salida_jugadores: Donde empieza cada jugador: doce fichas de fila,
;   columna y dibujo
;   0x5678..0x569c  (36 bytes)
DATA_salida_jugadores:
	defb 022h,011h,007h	; 5678
	defb 021h,00dh,005h	; 567b
	defb 021h,005h,00ah	; 567e
	defb 02eh,009h,005h	; 5681
	defb 02eh,015h,007h	; 5684
	defb 03ah,00fh,040h	; 5687
	defb 01ah,00dh,037h	; 568a
	defb 01ah,011h,033h	; 568d
	defb 01dh,019h,039h	; 5690
	defb 011h,009h,033h	; 5693
	defb 011h,015h,037h	; 5696
	defb 004h,00fh,044h	; 5699

; ----------------------------------------------------------------------
; DATOS salida_medias: Lo mismo en medias casillas, sin el dibujo
;   0x569c..0x56b4  (24 bytes)
DATA_salida_medias:
	defb 044h,022h	; 569c
	defb 042h,01ah	; 569e
	defb 042h,00ah	; 56a0
	defb 05ch,012h	; 56a2
	defb 05ch,02ah	; 56a4
	defb 074h,01eh	; 56a6
	defb 034h,01ah	; 56a8
	defb 034h,022h	; 56aa
	defb 03ah,032h	; 56ac
	defb 022h,012h	; 56ae
	defb 022h,02ah	; 56b0
	defb 008h,01eh	; 56b2

; ----------------------------------------------------------------------
; DATOS salida_balon: El balon (como va, fila, columna y direccion) y la
;   vista, a donde quiere ir y donde esta
;   0x56b4..0x56ba  (6 bytes)
DATA_salida_balon:
	defb 000h,020h,00fh,003h,016h,016h	; 56b4

; ----------------------------------------------------------------------
; DATOS salida_sprites: Los cinco sprites: dos flechas, balon, manchas y
;   sombra; y el fin de la lista
;   0x56ba..0x56cf  (21 bytes)
DATA_salida_sprites:
	defb 0c0h,000h,034h,006h	; 56ba
	defb 0c0h,000h,038h,006h	; 56be
	defb 0c0h,078h,000h,00fh	; 56c2
	defb 0c0h,078h,004h,001h	; 56c6
	defb 0c0h,000h,000h,001h	; 56ca
	defb 0d0h	; 56ce

; ----------------------------------------------------------------------
; DATOS salida_resto: Segundos, minutos, goles de los dos, jugador al que
;   toca, los cuadros del segundo, el paso del balon, el del saque, los del
;   titulo y la parte
;   0x56cf..0x56da  (11 bytes)
DATA_salida_resto:
	defb 000h,005h,000h,000h,001h,03ch,002h,002h,0f4h,001h,000h	; 56cf  .....<.....

; ----------------------------------------------------------------------
; DATOS tabla_direcciones: De los cuatro bits de las flechas (arriba, abajo,
;   izquierda, derecha) a la direccion
;   0x56da..0x56ea  (16 bytes)
DATA_tabla_direcciones:
	defb 000h,001h,005h,000h,007h,008h,006h,007h,003h,002h,004h,003h,000h,001h,005h,000h	; 56da  ................

; ----------------------------------------------------------------------
; DATOS campo_arriba: Las 11 filas de arriba del campo, de 28 caracteres
;   0x56ea..0x581e  (308 bytes)
DATA_campo_arriba:
	defb 022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0d2h,0d3h,0d3h,0d3h,0d3h,0d3h,0d3h,0d4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h	; 56ea  """"""""""........""""""""""
	defb 022h,022h,022h,022h,022h,022h,022h,022h,022h,0d5h,0d6h,0d7h,0d7h,0d7h,0d7h,0d7h,0d7h,0d8h,0d9h,022h,022h,022h,022h,022h,022h,022h,022h,022h	; 5706  """"""""".........."""""""""
	defb 022h,022h,022h,022h,022h,022h,022h,022h,022h,0d5h,0dah,0dbh,0dbh,0dbh,0dbh,0dbh,0dbh,0dch,0d9h,022h,022h,022h,022h,022h,022h,022h,022h,022h	; 5722  """"""""".........."""""""""
	defb 0e1h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0ddh,0deh,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0dfh,0e0h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e3h	; 573e  ............................
	defb 0e4h,022h,0edh,022h,022h,022h,0e4h,022h,0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h,022h,0e5h,022h,022h,022h,0ech,022h,0e5h	; 575a  ."."""."."""""""""".".""".".
	defb 0e4h,0f0h,0f1h,022h,022h,022h,0e4h,022h,0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h,022h,0e5h,022h,022h,022h,0eeh,0efh,0e5h	; 5776  ...""".".""""""""""."."""...
	defb 0e4h,022h,022h,022h,022h,022h,0e4h,022h,0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h,022h,0e5h,022h,022h,022h,022h,022h,0e5h	; 5792  ."""""."."""""""""".".""""".
	defb 0e4h,022h,022h,022h,022h,022h,0e4h,022h,0e4h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e5h,022h,0e5h,022h,022h,022h,022h,022h,0e5h	; 57ae  ."""""."............".""""".
	defb 0e4h,022h,022h,022h,022h,022h,0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h,022h,022h,022h,022h,022h,0e5h	; 57ca  ."""""."""""""""""""".""""".
	defb 0e4h,022h,022h,022h,022h,022h,0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h,022h,022h,022h,022h,022h,0e5h	; 57e6  ."""""."""""""""""""".""""".
	defb 0e4h,022h,022h,022h,022h,022h,0e4h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e5h,022h,022h,022h,022h,022h,0e5h	; 5802  ."""""................""""".

; ----------------------------------------------------------------------
; DATOS alturas_balon: Tres alturas del pase: puntos que sube y dibujos de
;   balon, manchas y sombra
;   0x581e..0x582a  (12 bytes)
DATA_alturas_balon:
	defb 008h,010h,014h,028h	; 581e
	defb 010h,018h,01ch,02ch	; 5822
	defb 018h,020h,024h,030h	; 5826

; ----------------------------------------------------------------------
; DATOS lados_del_toque: Que caracteres del balon hay que pisar para cada
;   direccion
;   0x582a..0x5833  (9 bytes)
DATA_lados_del_toque:
	defb 000h,003h,002h,00ah,008h,00ch,004h,005h,001h	; 582a  .........

; ----------------------------------------------------------------------
; DATOS marcador: Las dos filas del marcador: HOME, VS, VSTR y TIME, y las
;   cifras
;   0x5833..0x5873  (64 bytes)
DATA_marcador:
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,011h,018h,016h,00eh,0d1h,0d1h,01eh,01bh,0d1h,0d1h,01eh,01bh,01ch,01ah,0d1h,0d1h,0d1h,0d1h,01ch,012h,016h,00eh,0d1h,0d1h,0d1h,0d1h	; 5833  ................................
	defb 0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,000h,000h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,0d1h,000h,000h,0d1h,0d1h,0d1h,0d1h,0d1h,005h,0ffh,000h,000h,0d1h,0d1h,0d1h,0d1h	; 5853  ................................

; ----------------------------------------------------------------------
; DATOS relleno_5873: Relleno hasta la direccion redonda; no lo lee nadie
;   0x5873..0x5880  (13 bytes)
DATA_relleno_5873:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5873  .............

; ----------------------------------------------------------------------
; DATOS portero_abajo_balon: El portero de abajo con el balon: doce caracteres
;   0x5880..0x58e0  (96 bytes)
DATA_portero_abajo_balon:
	defb 000h,000h,000h,001h,001h,001h,000h,003h	; 5880  ........
	defb 000h,000h,0f8h,0cch,0f4h,0fch,0f8h,0feh	; 5888  ........
	defb 006h,006h,003h,003h,003h,003h,007h,006h	; 5890  ........
	defb 0fbh,0fbh,0feh,0feh,0deh,098h,018h,018h	; 5898  ........
	defb 006h,006h,00eh,006h,000h,000h,000h,000h	; 58a0  ........
	defb 01ch,00ch,006h,006h,000h,000h,000h,000h	; 58a8  ........
	defb 000h,000h,003h,007h,007h,007h,003h,00fh	; 58b0  ........
	defb 000h,000h,0e0h,030h,0d0h,0f0h,0e0h,0f8h	; 58b8  ...0....
	defb 01bh,01bh,00fh,00fh,00fh,003h,003h,003h	; 58c0  ........
	defb 0ech,0ech,0f8h,0f8h,078h,038h,01ch,00ch	; 58c8  ....x8..
	defb 007h,006h,00ch,00ch,000h,000h,000h,000h	; 58d0  ........
	defb 00ch,00ch,00eh,00ch,000h,000h,000h,000h	; 58d8  ........

; ----------------------------------------------------------------------
; DATOS portero_arriba_balon: El de arriba
;   0x58e0..0x5940  (96 bytes)
DATA_portero_arriba_balon:
	defb 000h,000h,00fh,01fh,01fh,01ah,00fh,03fh	; 58e0  .......?
	defb 000h,000h,080h,0c0h,0c0h,0c0h,080h,0e0h	; 58e8  ........
	defb 06fh,06fh,03fh,03fh,03dh,00ch,00ch,00ch	; 58f0  oo??=...
	defb 0b0h,0b0h,0e0h,0e0h,0e0h,0e0h,070h,030h	; 58f8  ......p0
	defb 01ch,018h,030h,030h,000h,000h,000h,000h	; 5900  ..00....
	defb 030h,030h,030h,018h,000h,000h,000h,000h	; 5908  000.....
	defb 000h,000h,000h,001h,001h,001h,000h,003h	; 5910  ........
	defb 000h,000h,0f8h,0fch,0fch,0ach,0f8h,0feh	; 5918  ........
	defb 006h,006h,003h,003h,003h,003h,007h,006h	; 5920  ........
	defb 0fbh,0fbh,0feh,0feh,0deh,098h,018h,018h	; 5928  ........
	defb 006h,006h,006h,00ch,000h,000h,000h,000h	; 5930  ........
	defb 01ch,00ch,006h,006h,000h,000h,000h,000h	; 5938  ........

; ----------------------------------------------------------------------
; DATOS colores_portero_abajo: Los colores del de abajo
;   0x5940..0x59a0  (96 bytes)
DATA_colores_portero_abajo:
	defb 0cch,0cch,0cch,01ch,01ch,01ch,0cch,01ch	; 5940  ........
	defb 0cch,0cch,01ch,01ch,01ch,01ch,0bch,01ch	; 5948  ........
	defb 01ch,01ch,01ch,04ch,04ch,0bch,0bch,01ch	; 5950  ...LL...
	defb 01ch,01ch,01ch,04ch,04ch,0bch,0bch,0bch	; 5958  ...LL...
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 5960  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 5968  ........
	defb 0cch,0cch,01ch,01ch,01ch,01ch,0bch,01ch	; 5970  ........
	defb 0cch,0cch,01ch,01ch,01ch,01ch,0bch,01ch	; 5978  ........
	defb 01ch,01ch,01ch,04ch,04ch,0bch,0bch,0bch	; 5980  ...LL...
	defb 01ch,01ch,01ch,04ch,04ch,0bch,0bch,01ch	; 5988  ...LL...
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 5990  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,000h	; 5998  ........

; ----------------------------------------------------------------------
; DATOS colores_portero_arriba: Los del de arriba
;   0x59a0..0x5a00  (96 bytes)
DATA_colores_portero_arriba:
	defb 0cch,0cch,01ch,01ch,0bch,0bch,0bch,01ch	; 59a0  ........
	defb 0cch,0cch,01ch,01ch,0bch,0bch,0bch,01ch	; 59a8  ........
	defb 01ch,01ch,01ch,04ch,04ch,0bch,0bch,0bch	; 59b0  ...LL...
	defb 01ch,01ch,01ch,04ch,04ch,0bch,0bch,01ch	; 59b8  ...LL...
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 59c0  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 59c8  ........
	defb 0cch,0cch,0cch,01ch,0bch,0bch,0cch,01ch	; 59d0  ........
	defb 0cch,0cch,01ch,01ch,0bch,0bch,0bch,01ch	; 59d8  ........
	defb 01ch,01ch,01ch,04ch,04ch,0bch,0bch,01ch	; 59e0  ...LL...
	defb 01ch,01ch,01ch,04ch,04ch,0bch,0bch,0bch	; 59e8  ...LL...
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 59f0  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 59f8  ........

; ======================================================================
; CODIGO 0x5a00..0x5a45  (69 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; =====  El sonido  =====
; ----------------------------------------------------------------------
sonido:		; Lo que llama la interrupcion
	jp un_cuadro_de_sonido		;5a00
calla:		; Lo que llama el arranque
	jp calla_las_tres		;5a03
un_cuadro_de_sonido:		; Atiende el pedido y mueve las cuatro voces
	call atiende_pedido		;5a06
	ld ix,0e004h		;5a09   ; la primera voz
	ld b,004h		;5a0d   ; cuatro voces de 22 bytes
L_5A0F:
	push bc			;5a0f
	bit 7,(ix+000h)		;5a10   ; en marcha?
	call nz,mueve_voz		;5a14   ; si: su cuadro
	ld de,00016h		;5a17   ; la siguiente
	add ix,de		;5a1a
	pop bc			;5a1c
	djnz L_5A0F		;5a1d
	ret			;5a1f
atiende_pedido:		; Busca el numero en 0x5A45 y salta a su rutina
	ld a,(0e000h)		;5a20   ; el sonido pedido
	bit 7,a		;5a23   ; sin el bit 7, todo a callar
	jp z,borra_voces		;5a25
	cp 000h		;5a28   ; no llega nunca: sin el bit 7 ya se ha ido
	jp z,borra_voces		;5a2a
	cp 0ffh		;5a2d   ; 0xFF tampoco llega a sonar
	jp z,borra_voces		;5a2f   ; callado
	ld hl,05a4dh		;5a32   ; la lista, desde el final
	ld bc,00009h		;5a35   ; nueve
	cpdr		;5a38   ; compara hacia atras
	ret nz			;5a3a   ; no esta: es el 0x80, nada nuevo
	ld hl,05a4eh		;5a3b   ; la cuenta que queda da el sitio en la tabla de direcciones
	add hl,bc			;5a3e
	add hl,bc			;5a3f
	ld a,(hl)			;5a40
	inc hl			;5a41
	ld h,(hl)			;5a42
	ld l,a			;5a43
	jp (hl)			;5a44   ; a la rutina de ese sonido

; ----------------------------------------------------------------------
; DATOS numeros_de_sonido: Los nueve sonidos que se pueden pedir
;   0x5a45..0x5a4e  (9 bytes)
DATA_numeros_de_sonido:
	defb 082h,081h,083h,084h,085h,086h,087h,088h,089h	; 5a45  .........

; ----------------------------------------------------------------------
; DATOS rutinas_de_sonido: La rutina de cada uno
;   0x5a4e..0x5a60  (18 bytes)
DATA_rutinas_de_sonido:
	defw 05a60h	; 5a4e  -> sonido_82
	defw 05a78h	; 5a50  -> sonido_81
	defw 05a90h	; 5a52  -> sonido_83
	defw 05aabh	; 5a54  -> sonido_84
	defw 05ac5h	; 5a56  -> sonido_85
	defw 05adfh	; 5a58  -> sonido_86
	defw 05af7h	; 5a5a  -> sonido_87
	defw 05b0ah	; 5a5c  -> sonido_88
	defw 05b27h	; 5a5e  -> sonido_89

; ======================================================================
; CODIGO 0x5a60..0x5c36  (470 bytes)
; ======================================================================


sonido_82:		; El silbato
	call borra_voces		;5a60   ; corta lo que suene
	ld c,09ch		;5a63   ; tono en las tres y ruido en la C
	call mezclador		;5a65
	ld hl,0e002h		;5a68   ; quien manda en el sonido: 0 pasos, 1 efecto, 2 musica
	set 2,(hl)		;5a6b   ; manda: los efectos se callan
	ld hl,05ebfh		;5a6d   ; la ficha
	ld de,0e004h		;5a70   ; desde la primera voz
	xor a			;5a73   ; el registro alternativo se guarda y no lo usa nadie
	ex af,af'			;5a74
	jp monta_voces		;5a75
sonido_81:		; El sonido del gol: silbato, dos barridos y ruido
	call borra_voces		;5a78
	ld c,09ch		;5a7b   ; tono en las tres y ruido en la C
	call mezclador		;5a7d
	ld hl,0e002h		;5a80   ; quien manda en el sonido: 0 pasos, 1 efecto, 2 musica
	set 2,(hl)		;5a83   ; si: una musica
	ld hl,05f32h		;5a85
	ld de,0e004h		;5a88   ; la primera voz
	xor a			;5a8b
	ex af,af'			;5a8c
	jp monta_voces		;5a8d
sonido_83:		; Los pasos
	ld hl,0e002h		;5a90   ; quien manda en el sonido: 0 pasos, 1 efecto, 2 musica
	ld a,(hl)			;5a93
	and 007h		;5a94   ; algo sonando: no se oyen
	jp nz,L_5B5D		;5a96   ; no
	set 0,(hl)		;5a99
	ld c,09ch		;5a9b
	call mezclador		;5a9d
	ld hl,06027h		;5aa0
	ld de,0e030h		;5aa3   ; la cuarta voz, la del ruido
	xor a			;5aa6
	ex af,af'			;5aa7
	jp monta_voces		;5aa8
sonido_84:		; El golpe a ras
	ld hl,0e002h		;5aab   ; quien manda en el sonido: 0 pasos, 1 efecto, 2 musica
	bit 2,(hl)		;5aae   ; una musica?
	jp nz,L_5B5D		;5ab0   ; hay musica: no suena
	set 1,(hl)		;5ab3   ; un efecto
	ld c,09ch		;5ab5
	call mezclador		;5ab7
	ld hl,0604eh		;5aba
	ld de,0e030h		;5abd   ; la cuarta voz
	xor a			;5ac0
	ex af,af'			;5ac1
	jp monta_voces		;5ac2
sonido_85:		; El balon por alto
	ld hl,0e002h		;5ac5   ; quien manda en el sonido: 0 pasos, 1 efecto, 2 musica
	bit 2,(hl)		;5ac8   ; una musica?
	jp nz,L_5B5D		;5aca   ; hay musica: no suena
	set 1,(hl)		;5acd
	ld c,09ch		;5acf
	call mezclador		;5ad1
	ld hl,06078h		;5ad4
	ld de,0e01ah		;5ad7   ; la segunda y la tercera
	xor a			;5ada
	ex af,af'			;5adb
	jp monta_voces		;5adc
sonido_86:		; La musica de salida
	call borra_voces		;5adf
	ld c,0b8h		;5ae2   ; solo tono
	call mezclador		;5ae4
	ld hl,0e002h		;5ae7   ; quien manda en el sonido: 0 pasos, 1 efecto, 2 musica
	set 2,(hl)		;5aea   ; si: una musica
	ld hl,060e7h		;5aec
	ld de,0e004h		;5aef   ; la primera voz
	xor a			;5af2
	ex af,af'			;5af3
	jp monta_voces		;5af4
sonido_87:		; La musica del final
	call borra_voces		;5af7
	ld c,0b8h		;5afa   ; solo tono
	call mezclador		;5afc
	ld hl,061a3h		;5aff
	ld de,0e004h		;5b02   ; la primera voz
	xor a			;5b05
	ex af,af'			;5b06
	jp monta_voces		;5b07
sonido_88:		; El portero lo para
	ld hl,0e002h		;5b0a   ; quien manda en el sonido: 0 pasos, 1 efecto, 2 musica
	bit 2,(hl)		;5b0d   ; una musica?
	jp nz,L_5B5D		;5b0f   ; hay musica: no suena
	set 1,(hl)		;5b12
	call borra_voces		;5b14   ; calla los pasos y el golpe
	ld c,09ch		;5b17
	call mezclador		;5b19
	ld hl,06223h		;5b1c
	ld de,0e030h		;5b1f   ; la cuarta voz, la del ruido
	xor a			;5b22
	ex af,af'			;5b23
	jp monta_voces		;5b24
sonido_89:		; El saque de banda
	ld hl,0e002h		;5b27   ; quien manda en el sonido: 0 pasos, 1 efecto, 2 musica
	bit 2,(hl)		;5b2a   ; una musica?
	jp nz,L_5B5D		;5b2c   ; hay musica: no suena
	set 1,(hl)		;5b2f
	ld c,09ch		;5b31
	call mezclador		;5b33
	ld hl,0624ch		;5b36
	ld de,0e030h		;5b39   ; la cuarta voz, la del ruido
	xor a			;5b3c
	ex af,af'			;5b3d
monta_voces:		; Copia las fichas de cada voz
	ld a,(hl)			;5b3e
	inc hl			;5b3f
	ld h,(hl)			;5b40
	ld l,a			;5b41   ; cuantas voces
	ld b,(hl)			;5b42
	inc hl			;5b43
L_5B44:
	push bc			;5b44
	ld a,(hl)			;5b45
	inc hl			;5b46
	push hl			;5b47   ; donde esta su ficha
	ld h,(hl)			;5b48
	ld l,a			;5b49
	ld bc,0000dh		;5b4a   ; trece bytes
	ldir		;5b4d   ; copiada
	xor a			;5b4f
	ld (de),a			;5b50
	inc de			;5b51
	ld b,008h		;5b52   ; y nueve a cero
L_5B54:
	ld (de),a			;5b54
	inc de			;5b55
	djnz L_5B54		;5b56
	pop hl			;5b58
	inc hl			;5b59
	pop bc			;5b5a
	djnz L_5B44		;5b5b   ; otra voz
L_5B5D:
	ld a,080h		;5b5d   ; atendido
	ld (0e000h),a		;5b5f   ; el sonido pedido
	ret			;5b62
mueve_voz:		; Un cuadro de una voz
	ld e,(ix+003h)		;5b63   ; los cuadros que lleva la nota
	ld d,(ix+004h)		;5b66   ; byte alto
	inc de			;5b69   ; un cuadro mas
	ld (ix+003h),e		;5b6a   ; los cuadros que lleva la nota
	ld (ix+004h),d		;5b6d   ; byte alto
	ld l,(ix+005h)		;5b70   ; lo que dura
	ld h,(ix+006h)		;5b73   ; byte alto
	or a			;5b76   ; acaba la nota?
	sbc hl,de		;5b77
	call z,lee_nota		;5b79   ; la siguiente
	ld e,(ix+00fh)		;5b7c   ; el periodo de la nota
	ld d,(ix+010h)		;5b7f   ; byte alto
	ld a,e			;5b82   ; periodo cero es silencio
	or d			;5b83
	jr nz,L_5B8D		;5b84   ; suena
	ld (ix+015h),000h		;5b86   ; el volumen que suena
	jp L_5C26		;5b8a
L_5B8D:
	bit 5,(ix+000h)		;5b8d   ; se desliza hacia otra nota?
	jr nz,L_5B9B		;5b91
	ld (ix+011h),e		;5b93   ; no: la nota tal cual
	ld (ix+012h),d		;5b96   ; byte alto
	jr L_5BCF		;5b99
L_5B9B:
	push de			;5b9b
	ld l,(ix+013h)		;5b9c   ; el periodo al que se desliza
	ld h,(ix+014h)		;5b9f   ; byte alto
	or a			;5ba2
	sbc hl,de		;5ba3   ; cuanto falta entre una y otra
	push af			;5ba5
	ld a,l			;5ba6
	jp p,L_5BAC		;5ba7
	neg		;5baa   ; en positivo
L_5BAC:
	ld h,a			;5bac
	ld e,(ix+003h)		;5bad   ; los cuadros que lleva la nota
	call multiplica		;5bb0   ; por los cuadros que lleva
	ld e,(ix+005h)		;5bb3   ; lo que dura
	call divide		;5bb6   ; entre los que dura
	ld e,a			;5bb9
	ld d,000h		;5bba
	pop af			;5bbc
	ld a,e			;5bbd
	jp p,L_5BC7		;5bbe   ; con su signo
	neg		;5bc1   ; hacia abajo
	jr z,L_5BC7		;5bc3
	dec d			;5bc5   ; y con signo
	ld e,a			;5bc6
L_5BC7:
	pop hl			;5bc7
	add hl,de			;5bc8   ; el periodo de este cuadro
	ld (ix+011h),l		;5bc9   ; el periodo que suena
	ld (ix+012h),h		;5bcc   ; byte alto
L_5BCF:
	ld a,(ix+00bh)		;5bcf   ; que envolvente?
	or a			;5bd2
	jr nz,L_5BDF		;5bd3
	ld a,(ix+00ch)		;5bd5   ; el volumen
	and 00fh		;5bd8   ; ninguna: el volumen fijo
	ld (ix+015h),a		;5bda   ; el volumen que suena
	jr L_5BFD		;5bdd
L_5BDF:
	dec a			;5bdf   ; busca la lista de envolventes por el primer sonido
	ld hl,05ebch		;5be0
	inc hl			;5be3
	ld b,000h		;5be4   ; el puntero que hay en 0x5EBD
	ld c,(hl)			;5be6
	inc hl			;5be7
	ld h,(hl)			;5be8
	ld l,c			;5be9
	ld c,002h		;5bea   ; y dos bytes mas alla, la tabla de envolventes
	add hl,bc			;5bec
	ld c,(hl)			;5bed
	inc hl			;5bee
	ld h,(hl)			;5bef
	ld l,c			;5bf0
	ld c,a			;5bf1
	ld b,000h		;5bf2
	add hl,bc			;5bf4   ; la que toca
	add hl,bc			;5bf5
	ld a,(hl)			;5bf6
	inc hl			;5bf7
	ld h,(hl)			;5bf8
	ld l,a			;5bf9
	call envolvente		;5bfa   ; el volumen de este cuadro
L_5BFD:
	bit 6,(ix+000h)		;5bfd   ; callada por otra?
	jr nz,L_5C26		;5c01
	ld hl,05c36h		;5c03   ; que registro del PSG es
	call registro_del_canal		;5c06
	ld a,(ix+011h)		;5c09   ; el periodo que suena
	ld e,a			;5c0c
	ld a,c			;5c0d
	call escribe_si_suena		;5c0e
	ld hl,05c3ah		;5c11
	call registro_del_canal		;5c14
	ld a,c			;5c17
	cp 006h		;5c18   ; el ruido solo tiene uno
	jr z,L_5C26		;5c1a   ; el ruido
	ld a,(ix+012h)		;5c1c   ; byte alto
	and 00fh		;5c1f   ; cuatro bits
	ld e,a			;5c21
	ld a,c			;5c22
	call escribe_si_suena		;5c23
L_5C26:
	ld hl,05c3eh		;5c26   ; el volumen
	call registro_del_canal		;5c29
	ld a,(ix+015h)		;5c2c   ; el volumen que suena
	and 01fh		;5c2f   ; el bit 4 dejaria el volumen a la envolvente del PSG
	ld e,a			;5c31
	ld a,c			;5c32
	jp escribe_si_suena		;5c33

; ----------------------------------------------------------------------
; DATOS registros_por_canal: Registros del PSG para los canales A, B, C y
;   ruido: periodo bajo, periodo alto y volumen
;   0x5c36..0x5c42  (12 bytes)
DATA_registros_por_canal:
	defb 000h,002h,004h,006h	; 5c36
	defb 001h,003h,005h,006h	; 5c3a
	defb 008h,009h,00ah,00ah	; 5c3e

; ======================================================================
; CODIGO 0x5c42..0x5d12  (208 bytes)
; ======================================================================


L_5C42:
	ld (ix+00eh),a		;5c42   ; el paso de la envolvente
envolvente:		; Un valor de 4 bits por cuadro: 0 vuelve a empezar, 1 se queda y 2 calla
	push hl			;5c45
	ld a,(ix+00eh)		;5c46   ; el paso de la envolvente
	srl a		;5c49   ; dos por byte
	push af			;5c4b
	ld c,a			;5c4c
	ld b,000h		;5c4d
	add hl,bc			;5c4f   ; el byte de este paso
	pop af			;5c50
	ld a,(hl)			;5c51
	pop hl			;5c52
	jr c,L_5C69		;5c53   ; el segundo del byte no puede ser una orden
	rrca			;5c55   ; el primero de los dos
	rrca			;5c56
	rrca			;5c57
	rrca			;5c58
	or a			;5c59
	jr z,L_5C42		;5c5a   ; 0: desde el principio
	cp 010h		;5c5c
	jr nz,L_5C65		;5c5e
	dec (ix+00eh)		;5c60   ; 1: se queda en el anterior
	jr envolvente		;5c63
L_5C65:
	cp 020h		;5c65   ; 2: silencio
	jr z,L_5C74		;5c67
L_5C69:
	inc (ix+00eh)		;5c69   ; el paso de la envolvente
	or 0f0h		;5c6c   ; resta lo que le falte al volumen de la voz
	add a,(ix+00ch)		;5c6e   ; el volumen
	inc a			;5c71
	jr c,L_5C75		;5c72   ; no baja de cero
L_5C74:
	xor a			;5c74   ; cero
L_5C75:
	ld (ix+015h),a		;5c75   ; el volumen que suena
	ret			;5c78
lee_nota:		; La nota siguiente, y las ordenes que haya por delante
	ld e,(ix+007h)		;5c79   ; por donde va leyendo
	ld d,(ix+008h)		;5c7c   ; byte alto
L_5C7F:
	ld a,(de)			;5c7f
	inc de			;5c80
	or a			;5c81
	jp m,L_5CFB		;5c82   ; de 0x80 en adelante es una orden
	bit 3,(ix+000h)		;5c85   ; periodos sueltos en vez de notas?
	jr nz,L_5CE1		;5c89
	or a			;5c8b
	jr z,L_5C91		;5c8c   ; cero es silencio
	add a,(ix+009h)		;5c8e   ; el transporte
L_5C91:
	ld hl,05de3h		;5c91   ; la tabla de notas
	ld c,a			;5c94
	ld b,000h		;5c95
	add hl,bc			;5c97
	add hl,bc			;5c98   ; dos bytes por nota
	ld a,(hl)			;5c99
	ld (ix+00fh),a		;5c9a   ; el periodo de la nota
	inc hl			;5c9d
	ld a,(hl)			;5c9e
	ld (ix+010h),a		;5c9f   ; byte alto
	bit 5,(ix+000h)		;5ca2   ; con deslizamiento viene otra nota: a donde va
	jr z,L_5CBE		;5ca6
	ld a,(de)			;5ca8
	inc de			;5ca9
	add a,(ix+009h)		;5caa   ; el transporte
	ld hl,05de3h		;5cad
	ld c,a			;5cb0
	ld b,000h		;5cb1
	add hl,bc			;5cb3
	add hl,bc			;5cb4   ; dos bytes por nota
	ld a,(hl)			;5cb5
	ld (ix+013h),a		;5cb6   ; el periodo al que se desliza
	inc hl			;5cb9
	ld a,(hl)			;5cba
	ld (ix+014h),a		;5cbb   ; byte alto
L_5CBE:
	push de			;5cbe
	ld a,(de)			;5cbf
	ld h,a			;5cc0
	ld e,(ix+002h)		;5cc1   ; la duracion, por el compas
	call multiplica		;5cc4   ; duracion por compas
	pop de			;5cc7
	ld (ix+005h),l		;5cc8   ; lo que dura
	ld (ix+006h),h		;5ccb   ; byte alto
	xor a			;5cce
	ld (ix+00eh),a		;5ccf   ; el paso de la envolvente
	inc de			;5cd2
	ld (ix+007h),e		;5cd3   ; por donde va leyendo
	ld (ix+008h),d		;5cd6   ; byte alto
	xor a			;5cd9   ; la nota, desde el principio
	ld (ix+003h),a		;5cda   ; los cuadros que lleva la nota
	ld (ix+004h),a		;5cdd   ; byte alto
	ret			;5ce0
L_5CE1:
	ld (ix+010h),a		;5ce1   ; dos bytes de periodo
	ld a,(de)			;5ce4
	inc de			;5ce5
	ld (ix+00fh),a		;5ce6   ; el periodo de la nota
	bit 5,(ix+000h)		;5ce9   ; deslizando
	jr z,L_5CBE		;5ced
	ld a,(de)			;5cef   ; y otros dos, a donde va
	inc de			;5cf0
	ld (ix+014h),a		;5cf1   ; byte alto
	ld a,(de)			;5cf4
	inc de			;5cf5
	ld (ix+013h),a		;5cf6   ; el periodo al que se desliza
	jr L_5CBE		;5cf9
L_5CFB:
	ld hl,sigue_leyendo		;5cfb   ; la vuelta, a mano en la pila
	push hl			;5cfe
	and 03fh		;5cff   ; el numero de orden
	ld hl,05d12h		;5d01   ; la tabla de ordenes
	ld c,a			;5d04
	ld b,000h		;5d05
	add hl,bc			;5d07   ; dos bytes por orden
	add hl,bc			;5d08
	ld a,(hl)			;5d09
	inc hl			;5d0a
	ld h,(hl)			;5d0b
	ld l,a			;5d0c
	jp (hl)			;5d0d
sigue_leyendo:		; Aqui vuelven las ordenes
	inc de			;5d0e
	jp L_5C7F		;5d0f

; ----------------------------------------------------------------------
; DATOS ordenes: Las once ordenes de la partitura, 0x80 a 0x8A
;   0x5d12..0x5d28  (22 bytes)
DATA_ordenes:
	defw 05d28h	; 5d12  -> orden_compas
	defw 05d2dh	; 5d14  -> orden_volumen
	defw 05d6ch	; 5d16  -> orden_fin
	defw 05d42h	; 5d18  -> orden_ruido
	defw 05d49h	; 5d1a  -> orden_envolvente
	defw 05d4eh	; 5d1c  -> orden_salta
	defw 05d54h	; 5d1e  -> orden_desliza
	defw 05d5ah	; 5d20  -> orden_no_desliza
	defw 05d60h	; 5d22  -> orden_periodos
	defw 05d66h	; 5d24  -> orden_notas
	defw 05d7ch	; 5d26  -> orden_fin_y_silbato

; ======================================================================
; CODIGO 0x5d28..0x5d32  (10 bytes)
; ======================================================================


orden_compas:		; 0x80 n: el compas
	ld a,(de)			;5d28
	ld (ix+002h),a		;5d29   ; el compas
	ret			;5d2c
orden_volumen:		; 0x81 n: el volumen
	ld a,(de)			;5d2d
	ld (ix+00ch),a		;5d2e   ; el volumen
	ret			;5d31

; ----------------------------------------------------------------------
; DATOS volumenes_sin_uso: Los numeros del 15 al 0, casi en orden; no los lee
;   nadie
;   0x5d32..0x5d42  (16 bytes)
DATA_volumenes_sin_uso:
	defb 00fh,00eh,00dh,00ch,00bh,00ah,009h,007h,008h,006h,005h,004h,003h,002h,001h,000h	; 5d32  ................

; ======================================================================
; CODIGO 0x5d42..0x5de3  (161 bytes)
; ======================================================================


orden_ruido:		; 0x83: ruido en el canal C
	ld c,09ch		;5d42
	call mezclador		;5d44
	dec de			;5d47
	ret			;5d48
orden_envolvente:		; 0x84 n: la envolvente
	ld a,(de)			;5d49
	ld (ix+00bh),a		;5d4a   ; la envolvente
	ret			;5d4d
orden_salta:		; 0x85 dir: sigue en otro sitio
	ex de,hl			;5d4e
	ld e,(hl)			;5d4f
	inc hl			;5d50
	ld d,(hl)			;5d51
	dec de			;5d52
	ret			;5d53
orden_desliza:		; 0x86: a partir de aqui, notas deslizadas
	set 5,(ix+000h)		;5d54   ; pone: deslizando
	dec de			;5d58
	ret			;5d59
orden_no_desliza:		; 0x87
	res 5,(ix+000h)		;5d5a   ; quita: deslizando
	dec de			;5d5e
	ret			;5d5f
orden_periodos:		; 0x88: periodos sueltos
	set 3,(ix+000h)		;5d60   ; pone: periodos sueltos
	dec de			;5d64
	ret			;5d65
orden_notas:		; 0x89: notas de la tabla
	res 3,(ix+000h)		;5d66   ; quita: periodos sueltos
	dec de			;5d6a
	ret			;5d6b
orden_fin:		; 0x82: se acaba la voz
	call calla_voz		;5d6c
	xor a			;5d6f
	ld (ix+000h),a		;5d70   ; las marcas de la voz
	ld (0e002h),a		;5d73   ; deja sitio a los efectos
	pop hl			;5d76   ; no vuelve a quien llamo
	pop hl			;5d77
	call destapa_voces		;5d78
	ret			;5d7b
orden_fin_y_silbato:		; 0x8A: se acaba y pide el silbato
	call calla_voz		;5d7c
	xor a			;5d7f
	ld (ix+000h),a		;5d80   ; las marcas de la voz
	pop hl			;5d83
	pop hl			;5d84
	ld (0e002h),a		;5d85   ; quien manda en el sonido: 0 pasos, 1 efecto, 2 musica
	call destapa_voces		;5d88
	ld a,082h		;5d8b   ; el sonido 0x82
	ld (0e000h),a		;5d8d   ; el sonido pedido
	ret			;5d90
mezclador:		; C al registro 7 del PSG
	push de			;5d91
	ld a,007h		;5d92   ; el registro 7
	ld e,c			;5d94
	call escribe_psg		;5d95
	pop de			;5d98
	ret			;5d99
registro_del_canal:		; C, el registro que toca al canal de la voz
	ld a,(ix+001h)		;5d9a   ; el canal
	and 00fh		;5d9d
	ld c,a			;5d9f
	ld b,000h		;5da0
	add hl,bc			;5da2
	ld c,(hl)			;5da3   ; el registro del PSG
	ret			;5da4
calla_voz:		; Volumen cero
	ld hl,05c3eh		;5da5
	call registro_del_canal		;5da8
	ld a,c			;5dab
	ld e,000h		;5dac
escribe_si_suena:		; Al PSG, si no esta tapada
	bit 2,(ix+000h)		;5dae   ; tapada
	ret nz			;5db2   ; tapada: no escribe
escribe_psg:		; El registro A con E
	call 00093h		;5db3   ; BIOS WRTPSG - Writes data to PSG-register
	di			;5db6
	ret			;5db7
borra_voces:		; Las cuatro fichas a cero
	ld hl,0e004h		;5db8   ; 88 bytes
	ld de,0e005h		;5dbb
	ld bc,00057h		;5dbe   ; las cuatro
	ld (hl),000h		;5dc1
	ldir		;5dc3
calla_las_tres:		; Volumen cero en los tres canales
	ld b,003h		;5dc5
	ld a,008h		;5dc7   ; registros 8, 9 y 10
L_5DC9:
	ld e,000h		;5dc9   ; volumen 0
	push af			;5dcb
	call escribe_psg		;5dcc
	pop af			;5dcf
	inc a			;5dd0
	djnz L_5DC9		;5dd1   ; los tres
	ret			;5dd3
calla_las_tres_copia:		; La misma rutina otra vez, llamando a la BIOS; no la llama nadie
	ld b,003h		;5dd4   ; no se llega: lo de antes acaba en ret y no hay salto ni direccion que apunte aqui
	ld a,008h		;5dd6
L_5DD8:
	ld e,000h		;5dd8
	push af			;5dda
	call 00093h		;5ddb   ; BIOS WRTPSG - Writes data to PSG-register
	pop af			;5dde
	inc a			;5ddf
	djnz L_5DD8		;5de0
	ret			;5de2

; ----------------------------------------------------------------------
; DATOS notas: Los periodos de las notas: silencio y 72 semitonos
;   0x5de3..0x5e75  (146 bytes)
DATA_notas:
	defw 00000h,003ffh,003c7h,00390h,0035dh,0032dh	; 5de3
	defw 002ffh,002d4h,002abh,00285h,00261h,0023fh	; 5def
	defw 0021eh,00200h,001e3h,001c8h,001afh,00196h	; 5dfb
	defw 00180h,0016ah,00156h,00143h,00130h,0011fh	; 5e07
	defw 0010fh,00100h,000f2h,000e4h,000d7h,000cbh	; 5e13
	defw 000c0h,000b5h,000abh,000a1h,00098h,00090h	; 5e1f
	defw 00088h,00080h,00079h,00072h,0006ch,00066h	; 5e2b
	defw 00060h,0005bh,00055h,00051h,0004ch,00048h	; 5e37
	defw 00044h,00040h,0003ch,00039h,00036h,00033h	; 5e43
	defw 00030h,0002dh,0002bh,00028h,00026h,00024h	; 5e4f
	defw 00022h,00020h,0001eh,0001ch,0001bh,00019h	; 5e5b
	defw 00018h,00016h,00015h,00014h,00013h,00012h	; 5e67
	defw 00011h	; 5e73

; ======================================================================
; CODIGO 0x5e75..0x5ebc  (71 bytes)
; ======================================================================


multiplica:		; HL = H por E
	ld d,000h		;5e75
	ld l,d			;5e77
	ld b,008h		;5e78   ; ocho bits
L_5E7A:
	add hl,hl			;5e7a
	jr nc,L_5E7E		;5e7b
	add hl,de			;5e7d   ; este bit cuenta
L_5E7E:
	djnz L_5E7A		;5e7e
	ret			;5e80
divide:		; A = HL entre E
	ld b,008h		;5e81   ; ocho bits
L_5E83:
	adc hl,hl		;5e83
	ld a,h			;5e85
	jr c,L_5E8B		;5e86
	cp e			;5e88   ; cabe?
	jr c,L_5E8E		;5e89
L_5E8B:
	sub e			;5e8b   ; lo quita
	ld h,a			;5e8c
	or a			;5e8d
L_5E8E:
	djnz L_5E83		;5e8e
	ld a,l			;5e90
	rla			;5e91
	cpl			;5e92   ; los bits han salido al reves
	ret			;5e93
tapa_voces:		; Pone el bit 2 de las voces que diga 0xE001; no la llama nadie
	ld b,004h		;5e94
	ld de,00016h		;5e96
	ld hl,0e004h		;5e99   ; la primera voz
	ld a,(0e001h)		;5e9c   ; que voces estan tapadas
L_5E9F:
	rrca			;5e9f
	jr nc,L_5EA4		;5ea0
	set 2,(hl)		;5ea2
L_5EA4:
	add hl,de			;5ea4   ; la voz siguiente
	djnz L_5E9F		;5ea5
	ret			;5ea7
destapa_voces:		; Quita el bit 2 de las voces que diga 0xE001
	ld a,(0e001h)		;5ea8   ; que voces estan tapadas
	ld b,008h		;5eab   ; ocho, aunque solo hay cuatro
	ld hl,0e004h		;5ead   ; la primera voz
	ld de,00016h		;5eb0   ; una voz
L_5EB3:
	rrca			;5eb3
	jr nc,L_5EB8		;5eb4
	res 2,(hl)		;5eb6
L_5EB8:
	add hl,de			;5eb8   ; la voz siguiente
	djnz L_5EB3		;5eb9
	ret			;5ebb

; ----------------------------------------------------------------------
; DATOS cuantos_sonidos: Nueve, y el puntero al primero, por el que se llega a
;   las envolventes
;   0x5ebc..0x5ebf  (3 bytes)
DATA_cuantos_sonidos:
	defb 009h,0bfh,05eh	; 5ebc

; ----------------------------------------------------------------------
; DATOS musica_82: El silbato: tres voces
;   0x5ebf..0x5f32  (115 bytes)
DATA_musica_82:
	defb 0c3h,05eh,079h,062h,003h,0cah,05eh,0d8h,05eh,0e6h,05eh,080h,020h,000h,000h,000h	; 5ebf  .^yb..^.^.^. ...
	defb 001h,000h,0f4h,05eh,000h,016h,000h,000h,000h,080h,021h,000h,000h,000h,001h,000h	; 5ecf  ...^......!.....
	defb 00dh,05fh,000h,016h,000h,000h,000h,080h,023h,000h,000h,000h,001h,000h,026h,05fh	; 5edf  ._......#.....&_
	defb 000h,016h,000h,000h,000h,081h,00dh,080h,001h,084h,001h,088h,086h,000h,058h,000h	; 5eef  ..............X.
	defb 034h,004h,087h,084h,000h,000h,034h,044h,084h,002h,000h,034h,010h,082h,081h,00ch	; 5eff  4.....4D...4....
	defb 080h,001h,084h,001h,088h,086h,000h,071h,000h,048h,004h,087h,084h,000h,000h,048h	; 5f0f  .......q.H.....H
	defb 044h,084h,002h,000h,048h,010h,082h,081h,008h,080h,001h,083h,084h,001h,088h,000h	; 5f1f  D...H...........
	defb 01fh,006h,082h	; 5f2f

; ----------------------------------------------------------------------
; DATOS musica_81: El gol: tres voces
;   0x5f32..0x6027  (245 bytes)
DATA_musica_81:
	defb 036h,05fh,079h,062h,003h,03dh,05fh,04bh,05fh,059h,05fh,080h,020h,000h,000h,000h	; 5f32  6_yb.=_K_Y_. ...
	defb 001h,000h,067h,05fh,007h,016h,000h,000h,000h,080h,021h,000h,000h,000h,001h,000h	; 5f42  ..g_......!.....
	defb 08eh,05fh,000h,016h,000h,000h,000h,080h,023h,000h,000h,000h,001h,000h,0ffh,05fh	; 5f52  ._......#......_
	defb 000h,016h,000h,000h,000h,080h,001h,081h,009h,084h,001h,088h,086h,002h,040h,001h	; 5f62  ..............@.
	defb 060h,00ah,084h,005h,001h,060h,001h,090h,020h,001h,0c0h,001h,060h,020h,001h,060h	; 5f72  `....`.. ...` .`
	defb 001h,090h,020h,084h,007h,086h,001h,090h,001h,060h,03eh,082h,080h,001h,081h,00ah	; 5f82  .. ......`>.....
	defb 084h,001h,000h,00ah,088h,086h,000h,034h,000h,028h,004h,087h,084h,000h,000h,028h	; 5f92  .......4.(.....(
	defb 004h,086h,084h,002h,000h,028h,000h,020h,002h,088h,086h,084h,001h,000h,034h,000h	; 5fa2  .....(. ......4.
	defb 028h,004h,087h,084h,000h,000h,028h,006h,086h,084h,002h,000h,028h,000h,020h,010h	; 5fb2  (.....(.....(. .
	defb 087h,089h,000h,006h,084h,001h,088h,086h,000h,034h,000h,028h,004h,087h,084h,000h	; 5fc2  .........4.(....
	defb 000h,028h,006h,086h,084h,002h,000h,028h,000h,034h,00ch,089h,087h,000h,006h,088h	; 5fd2  .(.....(.4......
	defb 086h,084h,001h,000h,034h,000h,028h,004h,087h,084h,000h,000h,028h,00ch,086h,084h	; 5fe2  ....4.(.....(...
	defb 002h,000h,028h,000h,020h,010h,087h,089h,000h,016h,000h,022h,082h,080h,001h,081h	; 5ff2  ..(. ......"....
	defb 00ch,084h,001h,083h,088h,086h,000h,012h,000h,00dh,00ah,084h,000h,000h,00dh,000h	; 6002  ................
	defb 011h,020h,000h,011h,000h,00dh,020h,000h,00dh,000h,011h,020h,084h,007h,086h,000h	; 6012  . .... .... ....
	defb 011h,000h,00dh,03eh,082h	; 6022

; ----------------------------------------------------------------------
; DATOS musica_83: Los pasos
;   0x6027..0x604e  (39 bytes)
DATA_musica_83:
	defb 02bh,060h,079h,062h,001h,02eh,060h,080h,023h,000h,000h,000h,001h,000h,03ch,060h	; 6027  +`yb..`.#.....<`
	defb 000h,016h,000h,000h,000h,080h,001h,081h,00bh,083h,084h,008h,088h,000h,018h,001h	; 6037  ................
	defb 000h,010h,003h,089h,000h,006h,082h	; 6047

; ----------------------------------------------------------------------
; DATOS musica_84: El golpe a ras
;   0x604e..0x6078  (42 bytes)
DATA_musica_84:
	defb 052h,060h,079h,062h,001h,055h,060h,080h,023h,000h,000h,000h,001h,000h,063h,060h	; 604e  R`yb.U`.#.....c`
	defb 000h,016h,000h,000h,000h,080h,001h,081h,00dh,083h,084h,000h,088h,086h,000h,01fh	; 605e  ................
	defb 000h,00ah,002h,087h,084h,00ah,000h,00ah,00ch,082h	; 606e  ..........

; ----------------------------------------------------------------------
; DATOS musica_85: El balon por alto: dos voces
;   0x6078..0x60e7  (111 bytes)
DATA_musica_85:
	defb 07ch,060h,079h,062h,002h,081h,060h,08fh,060h,080h,021h,000h,000h,000h,001h,000h	; 6078  |`yb..`.`.!.....
	defb 09dh,060h,000h,016h,000h,000h,000h,080h,023h,000h,000h,000h,001h,000h,0bch,060h	; 6088  .`......#......`
	defb 000h,016h,000h,000h,000h,081h,00bh,080h,001h,084h,000h,000h,002h,086h,088h,001h	; 6098  ................
	defb 080h,001h,010h,019h,001h,010h,000h,0d0h,01ah,000h,0d0h,000h,090h,01bh,000h,090h	; 60a8  ................
	defb 001h,080h,01bh,082h,080h,001h,081h,00dh,083h,084h,000h,088h,086h,000h,01fh,000h	; 60b8  ................
	defb 018h,002h,087h,084h,006h,000h,018h,009h,089h,000h,062h,084h,002h,088h,000h,01fh	; 60c8  ..........b.....
	defb 008h,000h,000h,016h,081h,00ch,084h,009h,000h,01fh,016h,000h,000h,00ah,082h	; 60d8  ...............

; ----------------------------------------------------------------------
; DATOS musica_86: La salida al campo: tres voces
;   0x60e7..0x61a3  (188 bytes)
DATA_musica_86:
	defb 0ebh,060h,079h,062h,003h,0f2h,060h,000h,061h,00eh,061h,080h,020h,000h,000h,000h	; 60e7  .`yb..`.a.a. ...
	defb 001h,000h,01ch,061h,0f7h,016h,000h,000h,000h,080h,021h,000h,000h,000h,001h,000h	; 60f7  ...a......!.....
	defb 045h,061h,0f7h,016h,000h,000h,000h,080h,022h,000h,000h,000h,001h,000h,07ah,061h	; 6107  Ea......".....za
	defb 003h,016h,000h,000h,000h,081h,00ch,080h,004h,084h,003h,022h,002h,020h,002h,01bh	; 6117  ...........". ..
	defb 002h,020h,002h,022h,002h,024h,002h,084h,007h,027h,00ch,084h,003h,02eh,002h,02ch	; 6127  . .".$...'.....,
	defb 002h,027h,002h,02ch,002h,02eh,002h,030h,002h,084h,007h,033h,00ch,082h,081h,00bh	; 6137  .'.,...0...3....
	defb 080h,004h,084h,003h,027h,002h,024h,002h,020h,002h,027h,002h,024h,002h,020h,002h	; 6147  ....'.$. .'.$. .
	defb 026h,001h,027h,001h,023h,001h,024h,001h,01fh,001h,020h,001h,01bh,002h,018h,002h	; 6157  &.'.#.$... .....
	defb 014h,002h,01bh,002h,024h,002h,027h,002h,020h,002h,024h,002h,027h,002h,084h,007h	; 6167  ....$.'. .$.'...
	defb 02ch,00ch,082h,081h,00bh,080h,004h,084h,006h,00ch,002h,014h,002h,00fh,002h,00ch	; 6177  ,...............
	defb 002h,014h,002h,00fh,002h,084h,007h,014h,00ch,084h,003h,00ch,002h,014h,002h,00fh	; 6187  ................
	defb 002h,00fh,002h,018h,002h,014h,002h,084h,007h,014h,00ch,08ah	; 6197  ............

; ----------------------------------------------------------------------
; DATOS musica_87: El final: tres voces
;   0x61a3..0x6223  (128 bytes)
DATA_musica_87:
	defb 0a7h,061h,079h,062h,003h,0aeh,061h,0bch,061h,0cah,061h,080h,020h,000h,000h,000h	; 61a3  .ayb..a.a.a. ...
	defb 001h,000h,0d8h,061h,0f7h,016h,000h,000h,000h,080h,021h,000h,000h,000h,001h,000h	; 61b3  ...a......!.....
	defb 0f3h,061h,0f7h,016h,000h,000h,000h,080h,022h,000h,000h,000h,001h,000h,008h,062h	; 61c3  .a......"......b
	defb 003h,016h,000h,000h,000h,081h,00ch,080h,004h,084h,006h,029h,002h,029h,002h,028h	; 61d3  ...........).).(
	defb 002h,000h,002h,029h,002h,028h,002h,026h,002h,024h,006h,028h,004h,029h,004h,082h	; 61e3  ...).(.&.$.(.)..
	defb 081h,00ah,080h,004h,084h,003h,021h,004h,024h,004h,01dh,004h,021h,004h,021h,004h	; 61f3  ......!.$...!.!.
	defb 01dh,004h,021h,004h,082h,081h,00bh,080h,004h,084h,003h,00ch,004h,009h,004h,00ch	; 6203  ..!.............
	defb 002h,011h,004h,00ch,002h,000h,002h,011h,002h,000h,002h,011h,002h,00ch,004h,082h	; 6213  ................

; ----------------------------------------------------------------------
; DATOS musica_88: El portero lo para
;   0x6223..0x624c  (41 bytes)
DATA_musica_88:
	defb 027h,062h,079h,062h,001h,02ah,062h,080h,023h,000h,000h,000h,001h,000h,038h,062h	; 6223  'byb.*b.#.....8b
	defb 000h,016h,000h,000h,000h,080h,001h,081h,00dh,083h,084h,000h,088h,000h,018h,004h	; 6233  ................
	defb 000h,000h,004h,084h,009h,000h,01fh,012h,082h	; 6243  .........

; ----------------------------------------------------------------------
; DATOS musica_89: El saque de banda
;   0x624c..0x6279  (45 bytes)
DATA_musica_89:
	defb 050h,062h,079h,062h,001h,053h,062h,080h,023h,000h,000h,000h,001h,000h,061h,062h	; 624c  Pbyb.Sb.#.....ab
	defb 000h,016h,000h,000h,000h,081h,00ch,080h,001h,083h,088h,000h,00dh,001h,000h,008h	; 625c  ................
	defb 001h,000h,006h,001h,000h,007h,001h,084h,002h,000h,003h,006h,082h	; 626c  .............

; ----------------------------------------------------------------------
; DATOS tabla_envolventes: Donde empieza cada una de las diez
;   0x6279..0x628d  (20 bytes)
DATA_tabla_envolventes:
	defw 0628dh	; 6279  -> DATA_envolventes
	defw 06291h	; 627b
	defw 0629ah	; 627d
	defw 062a1h	; 627f
	defw 062b0h	; 6281
	defw 062b3h	; 6283
	defw 062c2h	; 6285
	defw 062e2h	; 6287
	defw 062e5h	; 6289
	defw 062f0h	; 628b

; ----------------------------------------------------------------------
; DATOS envolventes: Las diez envolventes, dos valores por byte
;   0x628d..0x62f9  (108 bytes)
DATA_envolventes:
	defb 0adh,0efh,0ffh,001h,0edh,0cbh,0a9h,087h,076h,054h,032h,021h,002h,0ffh,0feh,0dch	; 628d  ........vT2!....
	defb 0bah,098h,077h,001h,0deh,0ffh,0ffh,0eeh,0ddh,0cch,0bbh,0aah,099h,088h,077h,066h	; 629d  ..w...........wf
	defb 055h,044h,001h,0fch,0bch,000h,0ffh,0eeh,0ddh,0cch,0bbh,0aah,099h,088h,077h,066h	; 62ad  UD............wf
	defb 066h,054h,032h,021h,002h,0ffh,0ffh,0ffh,0eeh,0eeh,0ddh,0ddh,0cch,0cch,0bbh,0bbh	; 62bd  fT2!............
	defb 0aah,0aah,099h,099h,088h,088h,077h,077h,077h,066h,066h,066h,055h,055h,055h,044h	; 62cd  ......wwwfffUUUD
	defb 043h,033h,032h,022h,002h,0fdh,096h,002h,0ffh,0dah,0adh,0d9h,09ch,0c7h,079h,096h	; 62dd  C32"..........y.
	defb 068h,085h,002h,0feh,0dch,0bah,098h,076h,054h,032h,002h,0ffh	; 62ed  h......vT2..

; ----------------------------------------------------------------------
; DATOS resto_62F9: ld b,0 / call 0x0F61 / y un jp a medias: restos de otro
;   programa
;   0x62f9..0x6300  (7 bytes)
DATA_resto_62F9:
	defb 006h,000h,0cdh,061h,00fh,0c3h,016h	; 62f9

; ----------------------------------------------------------------------
; DATOS campo_centro: La raya del medio y el circulo: 4 filas de 28
;   0x6300..0x6370  (112 bytes)
DATA_campo_centro:
	defb 0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e6h,0e7h,0e8h,0e9h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h	; 6300  ."""""""""""....""""""""""".
	defb 0e4h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0eah,0e2h,0e2h,0ebh,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e5h	; 631c  ............................
	defb 0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0ech,022h,022h,0edh,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h	; 6338  ."""""""""""."".""""""""""".
	defb 0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0eeh,0efh,0f0h,0f1h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h	; 6354  ."""""""""""....""""""""""".

; ----------------------------------------------------------------------
; DATOS campo_abajo: Las 12 filas de abajo del campo
;   0x6370..0x64c0  (336 bytes)
DATA_campo_abajo:
	defb 0e4h,022h,022h,022h,022h,022h,0e1h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e3h,022h,022h,022h,022h,022h,0e5h	; 6370  ."""""................""""".
	defb 0e4h,022h,022h,022h,022h,022h,0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h,022h,022h,022h,022h,022h,0e5h	; 638c  ."""""."""""""""""""".""""".
	defb 0e4h,022h,022h,022h,022h,022h,0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h,022h,022h,022h,022h,022h,0e5h	; 63a8  ."""""."""""""""""""".""""".
	defb 0e4h,022h,022h,022h,022h,022h,0e4h,022h,0e1h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e3h,022h,0e5h,022h,022h,022h,022h,022h,0e5h	; 63c4  ."""""."............".""""".
	defb 0e4h,022h,022h,022h,022h,022h,0e4h,022h,0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h,022h,0e5h,022h,022h,022h,022h,022h,0e5h	; 63e0  ."""""."."""""""""".".""""".
	defb 0e4h,022h,022h,022h,022h,022h,0e4h,022h,0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h,022h,0e5h,022h,022h,022h,022h,022h,0e5h	; 63fc  ."""""."."""""""""".".""""".
	defb 0e4h,0e8h,0e9h,022h,022h,022h,0e4h,022h,0e4h,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0e5h,022h,0e5h,022h,022h,022h,0e6h,0e7h,0e5h	; 6418  ...""".".""""""""""."."""...
	defb 0e4h,0e2h,0ebh,0e2h,0e2h,0e2h,0f2h,0e2h,0f2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0e2h,0f3h,0e2h,0f3h,0e2h,0e2h,0e2h,0eah,0e2h,0e5h	; 6434  ............................
	defb 022h,022h,022h,022h,022h,022h,022h,022h,022h,0d5h,0f4h,022h,022h,022h,022h,022h,022h,0f5h,0d9h,022h,022h,022h,022h,022h,022h,022h,022h,022h	; 6450  """"""""".."""""".."""""""""
	defb 022h,022h,022h,022h,022h,022h,022h,022h,022h,0d5h,0f6h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f8h,0d9h,022h,022h,022h,022h,022h,022h,022h,022h,022h	; 646c  """"""""".........."""""""""
	defb 022h,022h,022h,022h,022h,022h,022h,022h,022h,0d5h,0f9h,0fah,0fah,0fah,0fah,0fah,0fah,0fbh,0d9h,022h,022h,022h,022h,022h,022h,022h,022h,022h	; 6488  """"""""".........."""""""""
	defb 022h,022h,022h,022h,022h,022h,022h,022h,022h,022h,0fch,0fdh,0fdh,0fdh,0fdh,0fdh,0fdh,0feh,022h,022h,022h,022h,022h,022h,022h,022h,022h,022h	; 64a4  """"""""""........""""""""""

; ----------------------------------------------------------------------
; DATOS dibujos_jugadores: 72 dibujos de 2 x 3 caracteres: 32 por equipo y 4
;   por portero
;   0x64c0..0x6670  (432 bytes)
DATA_dibujos_jugadores:
	defb 03bh,03ch,03dh,03eh,03fh,040h	; 64c0
	defb 03bh,03ch,03dh,03eh,03fh,040h	; 64c6
	defb 035h,036h,037h,038h,039h,03ah	; 64cc
	defb 035h,036h,037h,038h,039h,03ah	; 64d2
	defb 03bh,03ch,03dh,03eh,03fh,040h	; 64d8
	defb 03bh,03ch,03dh,03eh,03fh,040h	; 64de
	defb 06bh,06ch,06dh,06eh,06fh,070h	; 64e4
	defb 06bh,06ch,06dh,06eh,06fh,070h	; 64ea
	defb 041h,042h,043h,044h,045h,046h	; 64f0
	defb 047h,048h,049h,04ah,04bh,04ch	; 64f6
	defb 041h,042h,043h,044h,045h,046h	; 64fc
	defb 047h,048h,049h,04ah,04bh,04ch	; 6502
	defb 029h,02ah,02bh,02ch,02dh,02eh	; 6508
	defb 029h,02ah,02bh,02ch,02dh,02eh	; 650e
	defb 05fh,060h,061h,062h,063h,064h	; 6514
	defb 05fh,060h,061h,062h,063h,064h	; 651a
	defb 029h,02ah,02bh,02ch,02dh,02eh	; 6520
	defb 029h,02ah,02bh,02ch,02dh,02eh	; 6526
	defb 02fh,030h,031h,032h,033h,034h	; 652c
	defb 02fh,030h,031h,032h,033h,034h	; 6532
	defb 059h,05ah,05bh,05ch,05dh,05eh	; 6538
	defb 059h,05ah,05bh,05ch,05dh,05eh	; 653e
	defb 02fh,030h,031h,032h,033h,034h	; 6544
	defb 02fh,030h,031h,032h,033h,034h	; 654a
	defb 053h,054h,055h,056h,057h,058h	; 6550
	defb 04dh,04eh,04fh,050h,051h,052h	; 6556
	defb 053h,054h,055h,056h,057h,058h	; 655c
	defb 04dh,04eh,04fh,050h,051h,052h	; 6562
	defb 065h,066h,067h,068h,069h,06ah	; 6568
	defb 065h,066h,067h,068h,069h,06ah	; 656e
	defb 035h,036h,037h,038h,039h,03ah	; 6574
	defb 035h,036h,037h,038h,039h,03ah	; 657a
	defb 08fh,090h,091h,092h,093h,094h	; 6580
	defb 08fh,090h,091h,092h,093h,094h	; 6586
	defb 089h,08ah,08bh,08ch,08dh,08eh	; 658c
	defb 089h,08ah,08bh,08ch,08dh,08eh	; 6592
	defb 08fh,090h,091h,092h,093h,094h	; 6598
	defb 08fh,090h,091h,092h,093h,094h	; 659e
	defb 0bfh,0c0h,0c1h,0c2h,0c3h,0c4h	; 65a4
	defb 0bfh,0c0h,0c1h,0c2h,0c3h,0c4h	; 65aa
	defb 095h,096h,097h,098h,099h,09ah	; 65b0
	defb 09bh,09ch,09dh,09eh,09fh,0a0h	; 65b6
	defb 095h,096h,097h,098h,099h,09ah	; 65bc
	defb 09bh,09ch,09dh,09eh,09fh,0a0h	; 65c2
	defb 07dh,07eh,07fh,080h,081h,082h	; 65c8
	defb 07dh,07eh,07fh,080h,081h,082h	; 65ce
	defb 0b3h,0b4h,0b5h,0b6h,0b7h,0b8h	; 65d4
	defb 0b3h,0b4h,0b5h,0b6h,0b7h,0b8h	; 65da
	defb 07dh,07eh,07fh,080h,081h,082h	; 65e0
	defb 07dh,07eh,07fh,080h,081h,082h	; 65e6
	defb 083h,084h,085h,086h,087h,088h	; 65ec
	defb 083h,084h,085h,086h,087h,088h	; 65f2
	defb 0adh,0aeh,0afh,0b0h,0b1h,0b2h	; 65f8
	defb 0adh,0aeh,0afh,0b0h,0b1h,0b2h	; 65fe
	defb 083h,084h,085h,086h,087h,088h	; 6604
	defb 083h,084h,085h,086h,087h,088h	; 660a
	defb 0a7h,0a8h,0a9h,0aah,0abh,0ach	; 6610
	defb 0a1h,0a2h,0a3h,0a4h,0a5h,0a6h	; 6616
	defb 0a7h,0a8h,0a9h,0aah,0abh,0ach	; 661c
	defb 0a1h,0a2h,0a3h,0a4h,0a5h,0a6h	; 6622
	defb 0b9h,0bah,0bbh,0bch,0bdh,0beh	; 6628
	defb 0b9h,0bah,0bbh,0bch,0bdh,0beh	; 662e
	defb 089h,08ah,08bh,08ch,08dh,08eh	; 6634
	defb 089h,08ah,08bh,08ch,08dh,08eh	; 663a
	defb 077h,078h,079h,07ah,07bh,07ch	; 6640
	defb 071h,072h,073h,074h,075h,076h	; 6646
	defb 077h,078h,079h,07ah,07bh,07ch	; 664c
	defb 071h,072h,073h,074h,075h,076h	; 6652
	defb 0cbh,0cch,0cdh,0ceh,0cfh,0d0h	; 6658
	defb 0c5h,0c6h,0c7h,0c8h,0c9h,0cah	; 665e
	defb 0cbh,0cch,0cdh,0ceh,0cfh,0d0h	; 6664
	defb 0c5h,0c6h,0c7h,0c8h,0c9h,0cah	; 666a

; ----------------------------------------------------------------------
; DATOS resto_6670: 48 bytes de codigo para el VDP en los puertos 0xBE y 0xBF,
;   que son los del SG-1000 de Sega; en el MSX no los ejecuta nadie
;   0x6670..0x66a0  (48 bytes)
DATA_resto_6670:
	defb 016h,007h,018h,0c6h,078h,0f3h,0d3h,0bfh,079h,0f6h,080h,0d3h,0bfh,0fbh,0c9h,07dh	; 6670  ....x...y......}
	defb 0f3h,0d3h,0bfh,07ch,0e6h,03fh,0f6h,040h,0d3h,0bfh,0fbh,0c9h,07dh,0f3h,0d3h,0bfh	; 6680  ...|.?.@....}...
	defb 07ch,0e6h,03fh,0d3h,0bfh,0fbh,0c9h,0f5h,0cdh,07fh,00ch,0e3h,0e3h,0f1h,0d3h,0beh	; 6690  |.?.............

; ----------------------------------------------------------------------
; DATOS caracteres: Los 256 caracteres del partido
;   0x66a0..0x6ea0  (2048 bytes)
DATA_caracteres:
	defb 01ch,032h,071h,071h,071h,032h,01ch,0ffh	; 66a0  .2qqq2..
	defb 01eh,03eh,00eh,00eh,00eh,00eh,00eh,0ffh	; 66a8  .>......
	defb 03eh,043h,007h,00eh,01ch,038h,07fh,0ffh	; 66b0  >C...8..
	defb 03eh,047h,007h,00eh,007h,047h,03eh,0ffh	; 66b8  >G...G>.
	defb 006h,00eh,01eh,02eh,04eh,07fh,00eh,0ffh	; 66c0  ....N...
	defb 07eh,060h,07ch,006h,047h,046h,03ch,0ffh	; 66c8  ~`|.GF<.
	defb 03eh,071h,070h,07eh,071h,071h,03eh,0ffh	; 66d0  >qp~qq>.
	defb 07fh,003h,003h,007h,00eh,01ch,038h,0ffh	; 66d8  ......8.
	defb 03eh,071h,079h,03eh,04fh,047h,03eh,0ffh	; 66e0  >qy>OG>.
	defb 03eh,043h,043h,03fh,003h,043h,03eh,0ffh	; 66e8  >CC?.C>.
	defb 01ch,03eh,071h,071h,07fh,071h,071h,0ffh	; 66f0  .>qq.qq.
	defb 07eh,071h,071h,07eh,071h,071h,07eh,0ffh	; 66f8  ~qq~qq~.
	defb 01eh,039h,078h,078h,078h,039h,01eh,0ffh	; 6700  .9xxx9..
	defb 07ch,072h,071h,071h,071h,072h,07ch,0ffh	; 6708  |rqqqr|.
	defb 07fh,070h,070h,07eh,070h,070h,07fh,0ffh	; 6710  .pp~pp..
	defb 07fh,070h,070h,07eh,070h,070h,070h,0ffh	; 6718  .pp~ppp.
	defb 01eh,031h,070h,070h,077h,031h,01eh,0ffh	; 6720  .1ppw1..
	defb 071h,071h,071h,07fh,071h,071h,071h,0ffh	; 6728  qqq.qqq.
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,0ffh	; 6730  ........
	defb 007h,007h,007h,007h,007h,046h,03ch,0ffh	; 6738  .....F<.
	defb 062h,064h,068h,070h,068h,064h,062h,0ffh	; 6740  bdhphdb.
	defb 070h,070h,070h,070h,070h,070h,07eh,0ffh	; 6748  pppppp~.
	defb 061h,073h,07fh,06fh,065h,061h,061h,0ffh	; 6750  as.oeaa.
	defb 061h,071h,079h,05dh,04fh,047h,043h,0ffh	; 6758  aqy]OGC.
	defb 01ch,03ah,079h,079h,079h,03ah,01ch,0ffh	; 6760  .:yyy:..
	defb 07eh,071h,071h,071h,07eh,070h,070h,0ffh	; 6768  ~qqq~pp.
	defb 07eh,071h,071h,07eh,074h,072h,071h,0ffh	; 6770  ~qq~trq.
	defb 03eh,071h,078h,03eh,00fh,047h,03eh,0ffh	; 6778  >qx>.G>.
	defb 07fh,01ch,01ch,01ch,01ch,01ch,01ch,0ffh	; 6780  ........
	defb 071h,071h,071h,071h,071h,032h,01ch,0ffh	; 6788  qqqqq2..
	defb 071h,071h,071h,071h,032h,014h,008h,0ffh	; 6790  qqqq2...
	defb 000h,000h,000h,07fh,07fh,000h,000h,0ffh	; 6798  ........
	defb 061h,072h,03ch,01ch,01eh,027h,043h,0ffh	; 67a0  ar<..'C.
	defb 061h,071h,03ah,01ch,00ch,00ch,00ch,0ffh	; 67a8  aq:.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 67b0  ........
	defb 01bh,01bh,01bh,000h,000h,000h,000h,000h	; 67b8  ........
	defb 03ch,062h,0cdh,0d9h,0d9h,0cdh,062h,03ch	; 67c0  <b....b<
	defb 07ch,0fch,0e0h,0f8h,07ch,01ch,0fch,0f8h	; 67c8  |...|...
	defb 07ch,0fch,0c0h,0f8h,0f8h,0c0h,0fch,07ch	; 67d0  |......|
	defb 07ch,0fch,0c0h,0dch,0dch,0cch,0fch,07ch	; 67d8  |......|
	defb 038h,038h,07ch,05ch,05ch,0ceh,0beh,0beh	; 67e0  88|\\...
	defb 003h,007h,0f8h,0f9h,0fch,0e0h,0c0h,0c8h	; 67e8  ........
	defb 0e0h,0f0h,00fh,04fh,01fh,00fh,007h,027h	; 67f0  ...O...'
	defb 0c8h,0c8h,0f0h,0f0h,0f9h,0f9h,006h,006h	; 67f8  ........
	defb 047h,00fh,00fh,007h,007h,09fh,09fh,060h	; 6800  G......`
	defb 004h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6808  ........
	defb 060h,060h,060h,030h,0ffh,0ffh,0ffh,0ffh	; 6810  ```0....
	defb 0ffh,0ffh,0ffh,0ffh,007h,00fh,0f0h,0f2h	; 6818  ........
	defb 0ffh,0ffh,0ffh,0ffh,0c0h,0e0h,01fh,09fh	; 6820  ........
	defb 0f8h,0f0h,0e0h,0e4h,0e2h,0f0h,0f0h,0e0h	; 6828  ........
	defb 03fh,007h,003h,013h,013h,01fh,00fh,00fh	; 6830  ?.......
	defb 0e0h,0f9h,0f9h,006h,006h,006h,006h,00ch	; 6838  ........
	defb 09fh,09fh,060h,060h,020h,0ffh,0ffh,0ffh	; 6840  ..`` ...
	defb 0ffh,0ffh,0ffh,0ffh,003h,006h,005h,007h	; 6848  ........
	defb 0ffh,0ffh,0ffh,0ffh,0e0h,070h,0f0h,0f0h	; 6850  .....p..
	defb 003h,0f8h,0f0h,0f0h,0f8h,0fch,0f8h,0f8h	; 6858  ........
	defb 0e0h,003h,009h,009h,009h,00fh,007h,007h	; 6860  ........
	defb 0f8h,0fch,0fch,003h,003h,003h,007h,003h	; 6868  ........
	defb 087h,0cfh,030h,030h,020h,0ffh,0ffh,0ffh	; 6870  ..00 ...
	defb 003h,007h,007h,007h,003h,0e0h,0c0h,0c8h	; 6878  ........
	defb 0e0h,030h,0d0h,0f0h,0e0h,00fh,007h,007h	; 6880  .0......
	defb 0c8h,0f8h,0f0h,0f0h,0f8h,0f9h,006h,006h	; 6888  ........
	defb 00fh,01fh,00fh,00fh,08fh,09fh,09fh,060h	; 6890  .......`
	defb 002h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6898  ........
	defb 060h,060h,070h,060h,0ffh,0ffh,0ffh,0ffh	; 68a0  ``p`....
	defb 0ffh,01eh,03fh,0c0h,0c2h,0e0h,0e0h,0c8h	; 68a8  ..?.....
	defb 0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh,07fh	; 68b0  ........
	defb 0d0h,0dch,0c0h,0c0h,0c0h,0e0h,0f4h,0f2h	; 68b8  ........
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh	; 68c0  ........
	defb 0f2h,01dh,079h,041h,0ffh,0ffh,0ffh,0ffh	; 68c8  ..yA....
	defb 07fh,080h,080h,080h,0c0h,0ffh,0ffh,0ffh	; 68d0  ........
	defb 007h,00fh,0f0h,0f0h,0f8h,0f8h,0f2h,0f2h	; 68d8  ........
	defb 080h,0c0h,03fh,09fh,03fh,03fh,03fh,01fh	; 68e0  ..?.???.
	defb 0f3h,0f8h,0f0h,0f0h,0f8h,0feh,0feh,0feh	; 68e8  ........
	defb 09fh,03fh,03fh,03fh,03fh,07fh,07fh,07fh	; 68f0  .????...
	defb 001h,003h,003h,003h,001h,0ffh,0ffh,0ffh	; 68f8  ........
	defb 080h,0ffh,0ffh,0ffh,080h,0ffh,0ffh,0ffh	; 6900  ........
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0ffh,0ffh,0feh	; 6908  ........
	defb 0ffh,078h,0fch,003h,043h,007h,007h,013h	; 6910  .x..C...
	defb 0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; 6918  ........
	defb 00bh,03bh,003h,003h,003h,007h,02fh,04fh	; 6920  .;..../O
	defb 0feh,001h,001h,001h,003h,0ffh,0ffh,0ffh	; 6928  ........
	defb 04fh,0b8h,09eh,082h,0ffh,0ffh,0ffh,0ffh	; 6930  O.......
	defb 001h,003h,0fch,0f9h,0fch,0fch,0fch,0f8h	; 6938  ........
	defb 0e0h,0f0h,00fh,00fh,01fh,01fh,04fh,04fh	; 6940  ......OO
	defb 0f9h,0fch,0fch,0fch,0fch,0feh,0feh,0feh	; 6948  ........
	defb 0cfh,01fh,00fh,00fh,01fh,07fh,07fh,07fh	; 6950  ........
	defb 001h,0ffh,0ffh,0ffh,001h,0ffh,0ffh,0ffh	; 6958  ........
	defb 080h,0c0h,0c0h,0c0h,080h,0ffh,0ffh,0ffh	; 6960  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6968  ........
	defb 07ch,0feh,003h,051h,083h,001h,009h,009h	; 6970  |..Q....
	defb 0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6978  ........
	defb 031h,003h,001h,001h,021h,033h,033h,033h	; 6980  1...!333
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6988  ........
	defb 0ech,06eh,006h,006h,00ch,0ffh,0ffh,0ffh	; 6990  .n......
	defb 0ffh,0ffh,0ffh,0ffh,001h,001h,0feh,0ffh	; 6998  ........
	defb 0ffh,0ffh,0ffh,0f8h,0fch,003h,02bh,007h	; 69a0  ......+.
	defb 0feh,0feh,0feh,0feh,0ffh,0feh,0feh,0feh	; 69a8  ........
	defb 003h,043h,043h,031h,001h,003h,003h,013h	; 69b0  .CC1....
	defb 0ffh,0ffh,0ffh,0ffh,001h,001h,001h,0ffh	; 69b8  ........
	defb 033h,033h,033h,0dch,0d8h,080h,080h,0c0h	; 69c0  333.....
	defb 01fh,033h,02fh,03fh,01fh,080h,0ffh,020h	; 69c8  .3/?... 
	defb 0ffh,080h,080h,080h,0ffh,03fh,01fh,01fh	; 69d0  .....?..
	defb 020h,020h,0c0h,0c0h,0c2h,0e6h,0e6h,0feh	; 69d8    ......
	defb 03fh,07fh,03fh,03fh,07fh,07fh,07fh,07fh	; 69e0  ?.??....
	defb 00dh,00dh,001h,003h,001h,0ffh,0ffh,0ffh	; 69e8  ........
	defb 080h,080h,080h,080h,080h,0ffh,0ffh,0ffh	; 69f0  ........
	defb 0ffh,0ffh,0ffh,00fh,01ch,01fh,01fh,00fh	; 69f8  ........
	defb 0ffh,0ffh,0ffh,080h,0c0h,040h,0c0h,080h	; 6a00  .....@..
	defb 0c0h,080h,080h,0c0h,0e0h,0c0h,0c0h,0e4h	; 6a08  ........
	defb 01fh,00fh,04fh,04fh,04fh,03fh,03fh,03fh	; 6a10  ..OOO???
	defb 0e6h,0e6h,01bh,01bh,01bh,018h,01ch,018h	; 6a18  ........
	defb 07fh,07fh,080h,0ffh,0ffh,0ffh,0ffh,0ffh	; 6a20  ........
	defb 0ffh,0ffh,001h,001h,001h,0ffh,003h,007h	; 6a28  ........
	defb 0ffh,0f8h,0cch,0f4h,0fch,007h,0feh,0ffh	; 6a30  ........
	defb 007h,005h,005h,0feh,0fch,0fch,0feh,0fch	; 6a38  ........
	defb 0ffh,0fdh,0fdh,003h,001h,021h,073h,0f9h	; 6a40  .....!s.
	defb 003h,001h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6a48  ........
	defb 006h,08ch,0d8h,0d8h,0ffh,0ffh,0ffh,0ffh	; 6a50  ........
	defb 003h,007h,007h,007h,0fch,00fh,01fh,01fh	; 6a58  ........
	defb 0e0h,030h,0d0h,0f0h,01fh,0f8h,0fch,0fch	; 6a60  .0......
	defb 037h,067h,0f8h,0f0h,0f0h,0f9h,0f3h,00ch	; 6a68  7g......
	defb 0f6h,0f3h,00fh,007h,087h,0cfh,0e7h,018h	; 6a70  ........
	defb 00ch,00ch,01ch,00ch,0ffh,0ffh,0ffh,0ffh	; 6a78  ........
	defb 018h,018h,01ch,018h,0ffh,0ffh,0ffh,0ffh	; 6a80  ........
	defb 003h,007h,0f8h,0f9h,0fch,0e0h,0c0h,0c8h	; 6a88  ........
	defb 0e0h,0f0h,00fh,04fh,01fh,00fh,007h,027h	; 6a90  ...O...'
	defb 0c8h,0c8h,0f0h,0f0h,0f9h,0f9h,006h,006h	; 6a98  ........
	defb 047h,00fh,00fh,007h,007h,09fh,09fh,060h	; 6aa0  G......`
	defb 004h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6aa8  ........
	defb 060h,060h,060h,030h,0ffh,0ffh,0ffh,0ffh	; 6ab0  ```0....
	defb 0ffh,0ffh,0ffh,0ffh,007h,00fh,0f0h,0f2h	; 6ab8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0c0h,0e0h,01fh,09fh	; 6ac0  ........
	defb 0f8h,0f0h,0e0h,0e4h,0e2h,0f0h,0f0h,0e0h	; 6ac8  ........
	defb 03fh,007h,003h,013h,013h,01fh,00fh,00fh	; 6ad0  ?.......
	defb 0e0h,0f9h,0f9h,006h,006h,006h,006h,00ch	; 6ad8  ........
	defb 09fh,09fh,060h,060h,020h,0ffh,0ffh,0ffh	; 6ae0  ..`` ...
	defb 0ffh,0ffh,0ffh,0ffh,003h,006h,005h,007h	; 6ae8  ........
	defb 0ffh,0ffh,0ffh,0ffh,0e0h,070h,0f0h,0f0h	; 6af0  .....p..
	defb 003h,0f8h,0f0h,0f0h,0f8h,0fch,0f8h,0f8h	; 6af8  ........
	defb 0e0h,003h,009h,009h,009h,00fh,007h,007h	; 6b00  ........
	defb 0f8h,0fch,0fch,003h,003h,003h,007h,003h	; 6b08  ........
	defb 087h,0cfh,030h,030h,020h,0ffh,0ffh,0ffh	; 6b10  ..00 ...
	defb 003h,007h,007h,007h,003h,0e0h,0c0h,0c8h	; 6b18  ........
	defb 0e0h,030h,0d0h,0f0h,0e0h,00fh,007h,007h	; 6b20  .0......
	defb 0c8h,0f8h,0f0h,0f0h,0f8h,0f9h,006h,006h	; 6b28  ........
	defb 00fh,01fh,00fh,00fh,08fh,09fh,09fh,060h	; 6b30  .......`
	defb 002h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6b38  ........
	defb 060h,060h,070h,060h,0ffh,0ffh,0ffh,0ffh	; 6b40  ``p`....
	defb 0ffh,01eh,03fh,0c0h,0c2h,0e0h,0e0h,0c8h	; 6b48  ..?.....
	defb 0ffh,0ffh,0ffh,0ffh,07fh,0ffh,0ffh,07fh	; 6b50  ........
	defb 0d0h,0dch,0c0h,0c0h,0c0h,0e0h,0f4h,0f2h	; 6b58  ........
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh	; 6b60  ........
	defb 0f2h,01dh,079h,041h,0ffh,0ffh,0ffh,0ffh	; 6b68  ..yA....
	defb 07fh,080h,080h,080h,0c0h,0ffh,0ffh,0ffh	; 6b70  ........
	defb 007h,00fh,0f0h,0f0h,0f8h,0f8h,0f2h,0f2h	; 6b78  ........
	defb 080h,0c0h,03fh,09fh,03fh,03fh,03fh,01fh	; 6b80  ..?.???.
	defb 0f3h,0f8h,0f0h,0f0h,0f8h,0feh,0feh,0feh	; 6b88  ........
	defb 09fh,03fh,03fh,03fh,03fh,07fh,07fh,07fh	; 6b90  .????...
	defb 001h,003h,003h,003h,001h,0ffh,0ffh,0ffh	; 6b98  ........
	defb 080h,0ffh,0ffh,0ffh,080h,0ffh,0ffh,0ffh	; 6ba0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0feh,0ffh,0ffh,0feh	; 6ba8  ........
	defb 0ffh,078h,0fch,003h,043h,007h,007h,013h	; 6bb0  .x..C...
	defb 0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; 6bb8  ........
	defb 00bh,03bh,003h,003h,003h,007h,02fh,04fh	; 6bc0  .;..../O
	defb 0feh,001h,001h,001h,003h,0ffh,0ffh,0ffh	; 6bc8  ........
	defb 04fh,0b8h,09eh,082h,0ffh,0ffh,0ffh,0ffh	; 6bd0  O.......
	defb 001h,003h,0fch,0f9h,0fch,0fch,0fch,0f8h	; 6bd8  ........
	defb 0e0h,0f0h,00fh,00fh,01fh,01fh,04fh,04fh	; 6be0  ......OO
	defb 0f9h,0fch,0fch,0fch,0fch,0feh,0feh,0feh	; 6be8  ........
	defb 0cfh,01fh,00fh,00fh,01fh,07fh,07fh,07fh	; 6bf0  ........
	defb 001h,0ffh,0ffh,0ffh,001h,0ffh,0ffh,0ffh	; 6bf8  ........
	defb 080h,0c0h,0c0h,0c0h,080h,0ffh,0ffh,0ffh	; 6c00  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6c08  ........
	defb 07ch,0feh,003h,051h,083h,001h,009h,009h	; 6c10  |..Q....
	defb 0feh,0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6c18  ........
	defb 031h,003h,001h,001h,021h,033h,033h,033h	; 6c20  1...!333
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6c28  ........
	defb 0ech,06eh,006h,006h,00ch,0ffh,0ffh,0ffh	; 6c30  .n......
	defb 0ffh,0ffh,0ffh,0ffh,001h,001h,0feh,0ffh	; 6c38  ........
	defb 0ffh,0ffh,0ffh,0f8h,0fch,003h,02bh,007h	; 6c40  ......+.
	defb 0feh,0feh,0feh,0feh,0ffh,0feh,0feh,0feh	; 6c48  ........
	defb 003h,043h,043h,031h,001h,003h,003h,013h	; 6c50  .CC1....
	defb 0ffh,0ffh,0ffh,0ffh,001h,001h,001h,0ffh	; 6c58  ........
	defb 033h,033h,033h,0dch,0d8h,080h,080h,0c0h	; 6c60  333.....
	defb 01fh,033h,02fh,03fh,01fh,080h,0ffh,020h	; 6c68  .3/?... 
	defb 0ffh,080h,080h,080h,0ffh,03fh,01fh,01fh	; 6c70  .....?..
	defb 020h,020h,0c0h,0c0h,0c2h,0e6h,0e6h,0feh	; 6c78    ......
	defb 03fh,07fh,03fh,03fh,07fh,07fh,07fh,07fh	; 6c80  ?.??....
	defb 00dh,00dh,001h,003h,001h,0ffh,0ffh,0ffh	; 6c88  ........
	defb 080h,080h,080h,080h,080h,0ffh,0ffh,0ffh	; 6c90  ........
	defb 0ffh,0ffh,0ffh,00fh,01ch,01fh,01fh,00fh	; 6c98  ........
	defb 0ffh,0ffh,0ffh,080h,0c0h,040h,0c0h,080h	; 6ca0  .....@..
	defb 0c0h,080h,080h,0c0h,0e0h,0c0h,0c0h,0e4h	; 6ca8  ........
	defb 01fh,00fh,04fh,04fh,04fh,03fh,03fh,03fh	; 6cb0  ..OOO???
	defb 0e6h,0e6h,01bh,01bh,01bh,018h,01ch,018h	; 6cb8  ........
	defb 07fh,07fh,080h,0ffh,0ffh,0ffh,0ffh,0ffh	; 6cc0  ........
	defb 0ffh,0ffh,001h,0feh,0feh,0ffh,003h,007h	; 6cc8  ........
	defb 0ffh,0f8h,0fch,003h,053h,007h,0feh,0ffh	; 6cd0  ....S...
	defb 007h,005h,005h,0feh,0fch,0fch,0feh,0fch	; 6cd8  ........
	defb 0ffh,0fdh,0fdh,003h,001h,021h,073h,0f9h	; 6ce0  .....!s.
	defb 003h,0ffh,0ffh,001h,0ffh,0ffh,0ffh,0ffh	; 6ce8  ........
	defb 08eh,0d8h,0d8h,08ch,0ffh,0ffh,0ffh,0ffh	; 6cf0  ........
	defb 003h,007h,0f8h,0f9h,0fch,00fh,01fh,01fh	; 6cf8  ........
	defb 0e0h,0f0h,00fh,04fh,01fh,0f8h,0fch,0fch	; 6d00  ...O....
	defb 037h,067h,0f8h,0f0h,0f0h,0f9h,0f3h,00ch	; 6d08  7g......
	defb 0f6h,0f3h,00fh,007h,087h,0cfh,0e7h,018h	; 6d10  ........
	defb 00ch,00ch,00ch,018h,0ffh,0ffh,0ffh,0ffh	; 6d18  ........
	defb 018h,018h,018h,00ch,0ffh,0ffh,0ffh,0ffh	; 6d20  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 6d28  ........
	defb 000h,000h,007h,00ch,014h,037h,05ch,0d4h	; 6d30  .....7\.
	defb 000h,000h,0ffh,092h,092h,0ffh,092h,092h	; 6d38  ........
	defb 000h,000h,0e0h,0b0h,0a8h,0ech,0bah,0abh	; 6d40  ........
	defb 003h,003h,003h,003h,003h,003h,003h,003h	; 6d48  ........
	defb 0ffh,0ffh,0d4h,054h,05fh,054h,074h,057h	; 6d50  ...T_TtW
	defb 0ffh,0ffh,092h,092h,0ffh,092h,092h,0ffh	; 6d58  ........
	defb 0ffh,0ffh,0abh,0aah,0fah,0aah,0aeh,0eah	; 6d60  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 6d68  ........
	defb 0d4h,05ch,057h,074h,054h,0dfh,058h,050h	; 6d70  .\WtT.XP
	defb 092h,092h,0ffh,092h,092h,0ffh,000h,000h	; 6d78  ........
	defb 0abh,0bah,0eah,0aeh,0aah,0fbh,01ah,00ah	; 6d80  ........
	defb 003h,003h,003h,003h,003h,003h,0ffh,0ffh	; 6d88  ........
	defb 050h,060h,060h,040h,040h,080h,0ffh,0ffh	; 6d90  P``@@...
	defb 00ah,006h,006h,002h,002h,001h,0ffh,0ffh	; 6d98  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0ffh,0ffh	; 6da0  ........
	defb 000h,000h,000h,000h,000h,000h,003h,003h	; 6da8  ........
	defb 000h,000h,000h,000h,000h,000h,0ffh,0ffh	; 6db0  ........
	defb 000h,000h,000h,000h,000h,000h,0c0h,0c0h	; 6db8  ........
	defb 003h,003h,003h,003h,003h,003h,003h,003h	; 6dc0  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 6dc8  ........
	defb 000h,000h,000h,001h,003h,002h,004h,004h	; 6dd0  ........
	defb 00fh,030h,0c0h,080h,000h,000h,000h,000h	; 6dd8  .0......
	defb 0f0h,00ch,003h,001h,000h,000h,000h,000h	; 6de0  ........
	defb 000h,000h,000h,080h,0c0h,040h,020h,020h	; 6de8  .....@  
	defb 008h,008h,008h,010h,010h,010h,0ffh,0ffh	; 6df0  ........
	defb 010h,010h,010h,008h,008h,008h,0ffh,0ffh	; 6df8  ........
	defb 010h,010h,010h,010h,010h,008h,008h,008h	; 6e00  ........
	defb 008h,008h,008h,008h,008h,010h,010h,010h	; 6e08  ........
	defb 004h,004h,002h,003h,001h,000h,000h,000h	; 6e10  ........
	defb 000h,000h,000h,000h,080h,0c0h,030h,00fh	; 6e18  ......0.
	defb 000h,000h,000h,000h,001h,003h,00ch,0f0h	; 6e20  ........
	defb 020h,020h,040h,0c0h,080h,000h,000h,000h	; 6e28    @.....
	defb 003h,003h,003h,003h,003h,003h,0ffh,0ffh	; 6e30  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0ffh,0ffh	; 6e38  ........
	defb 000h,000h,080h,040h,040h,060h,060h,050h	; 6e40  ...@@``P
	defb 000h,000h,001h,002h,002h,006h,006h,00ah	; 6e48  ........
	defb 050h,058h,0dfh,055h,075h,057h,05dh,0d5h	; 6e50  PX.UuW].
	defb 000h,000h,0ffh,049h,049h,0ffh,049h,049h	; 6e58  ...II.II
	defb 00ah,01ah,0fbh,02ah,02eh,0eah,03ah,02bh	; 6e60  ...*..:+
	defb 057h,075h,055h,05fh,055h,0d5h,0ffh,0ffh	; 6e68  WuU_U...
	defb 0ffh,049h,049h,0ffh,049h,049h,0ffh,0ffh	; 6e70  .II.II..
	defb 0eah,02eh,02ah,0fah,02ah,02bh,0ffh,0ffh	; 6e78  ..*.*+..
	defb 0d5h,05dh,037h,015h,00dh,007h,000h,000h	; 6e80  .]7.....
	defb 049h,049h,0ffh,049h,049h,0ffh,000h,000h	; 6e88  II.II...
	defb 02bh,03ah,0ech,028h,030h,0e0h,000h,000h	; 6e90  +:.(0...
	defb 0ffh,018h,018h,0ffh,018h,018h,0ffh,0ffh	; 6e98  ........

; ----------------------------------------------------------------------
; DATOS colores_caracteres: Sus colores
;   0x6ea0..0x76a0  (2048 bytes)
DATA_colores_caracteres:
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6ea0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6ea8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6eb0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6eb8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6ec0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6ec8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6ed0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6ed8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6ee0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6ee8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6ef0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6ef8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f00  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f08  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f10  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f18  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f20  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f28  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f30  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f38  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f40  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f48  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f50  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f58  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f60  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f68  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f70  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f78  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f80  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f88  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f90  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6f98  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6fa0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6fa8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 6fb0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 6fb8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 6fc0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 6fc8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 6fd0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 6fd8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 6fe0  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c9h,0c9h,0c9h	; 6fe8  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c9h,0c9h,0c9h	; 6ff0  ........
	defb 0c9h,0c9h,0c4h,0c4h,0cbh,0cbh,01ch,01ch	; 6ff8  ........
	defb 0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,0cbh,01ch	; 7000  ........
	defb 01ch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; 7008  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 7010  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,0cbh,0cbh	; 7018  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,0cbh,0cbh	; 7020  ........
	defb 0cbh,0c9h,0c9h,0c9h,0c9h,0c9h,0c4h,0c4h	; 7028  ........
	defb 0cbh,0c9h,0c9h,0c9h,0c9h,0c9h,0c4h,0c4h	; 7030  ........
	defb 0c4h,0cbh,0cbh,01ch,01ch,01ch,01ch,01ch	; 7038  ........
	defb 0cbh,0cbh,01ch,01ch,01ch,0cch,0cch,0cch	; 7040  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,01ch,01ch	; 7048  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,01ch,01ch	; 7050  ........
	defb 01ch,0c9h,0c9h,0c9h,0c9h,0c9h,0c4h,0c4h	; 7058  ........
	defb 01ch,0c9h,0c9h,0c9h,0c9h,0c9h,0c4h,0c4h	; 7060  ........
	defb 0c4h,0cbh,0cbh,01ch,01ch,01ch,01ch,01ch	; 7068  ........
	defb 0c4h,0cbh,01ch,01ch,01ch,0cch,0cch,0cch	; 7070  ........
	defb 01ch,01ch,01ch,01ch,01ch,0c9h,0c9h,0c9h	; 7078  ........
	defb 01ch,01ch,01ch,01ch,01ch,0c9h,0c9h,0c9h	; 7080  ........
	defb 0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,01ch,01ch	; 7088  ........
	defb 0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,0cbh,01ch	; 7090  ........
	defb 01ch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; 7098  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 70a0  ........
	defb 0cch,01ch,01ch,0cbh,0cbh,0cbh,0c9h,0c9h	; 70a8  ........
	defb 0cch,0cch,0cch,0cch,0cbh,0cch,0cch,0c9h	; 70b0  ........
	defb 0c9h,0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,0cbh	; 70b8  ........
	defb 0c9h,0cch,0cch,0cch,0cch,0cch,0cch,0cbh	; 70c0  ........
	defb 0cbh,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 70c8  ........
	defb 0cbh,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 70d0  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c9h,0c9h,0c9h	; 70d8  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c9h,0c9h,0c9h	; 70e0  ........
	defb 0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 70e8  ........
	defb 0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 70f0  ........
	defb 01ch,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 70f8  ........
	defb 01ch,0cch,0cch,0cch,01ch,0cch,0cch,0cch	; 7100  ........
	defb 0cch,0cch,0cch,0cch,0cbh,0cch,0cch,0c9h	; 7108  ........
	defb 0cch,01ch,01ch,0cbh,0cbh,0cbh,0c9h,0c9h	; 7110  ........
	defb 0c9h,0cch,0cch,0cch,0cch,0cch,0cch,0cbh	; 7118  ........
	defb 0c9h,0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,0cbh	; 7120  ........
	defb 0cbh,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 7128  ........
	defb 0cbh,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 7130  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c9h,0c9h,0c9h	; 7138  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c9h,0c9h,0c9h	; 7140  ........
	defb 0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 7148  ........
	defb 0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 7150  ........
	defb 01ch,0cch,0cch,0cch,01ch,0cch,0cch,0cch	; 7158  ........
	defb 01ch,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 7160  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; 7168  ........
	defb 01ch,01ch,01bh,0cbh,0cbh,0c9h,0c9h,0c9h	; 7170  ........
	defb 0c9h,0c9h,0cch,0cch,0cch,0cch,0cch,0cch	; 7178  ........
	defb 0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 7180  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; 7188  ........
	defb 01ch,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 7190  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,0cbh,0cch	; 7198  ........
	defb 0cch,0cch,0cch,01ch,01ch,0cbh,0cbh,0cbh	; 71a0  ........
	defb 0c9h,0c9h,0c9h,0c9h,0cch,0c4h,0c4h,0c4h	; 71a8  ........
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0c4h,0c4h,0c4h	; 71b0  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,01ch,0cch	; 71b8  ........
	defb 0cbh,0cbh,0cbh,01ch,01ch,01ch,01ch,01ch	; 71c0  ........
	defb 01ch,01ch,01ch,01ch,01ch,0c9h,099h,0c9h	; 71c8  ........
	defb 0cch,01ch,01ch,01ch,0cch,0c9h,0c9h,0c9h	; 71d0  ........
	defb 0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 71d8  ........
	defb 0c9h,0c9h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 71e0  ........
	defb 01ch,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 71e8  ........
	defb 01ch,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 71f0  ........
	defb 0cch,0cch,0cch,01ch,01ch,01ch,01ch,01ch	; 71f8  ........
	defb 0cch,0cch,0cch,01ch,01ch,01ch,01ch,01ch	; 7200  ........
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0c4h,0c4h,0c4h	; 7208  ........
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0c4h,0c4h,0c4h	; 7210  ........
	defb 0cbh,0cbh,01ch,01ch,01ch,01ch,01ch,01ch	; 7218  ........
	defb 0cbh,0cbh,01ch,0cch,0cch,0cch,0cch,0cch	; 7220  ........
	defb 0cch,0cch,01ch,01ch,01ch,0cch,01ch,01ch	; 7228  ........
	defb 0cch,01ch,01ch,01ch,01ch,0cbh,01ch,01fh	; 7230  ........
	defb 01ch,01ch,01ch,0c4h,0c4h,0c4h,0cbh,0cbh	; 7238  ........
	defb 01fh,01ch,01ch,0c4h,0c4h,0c4h,0cbh,0cbh	; 7240  ........
	defb 01ch,01ch,0cch,0cch,0cch,0cch,0cch,0cch	; 7248  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 7250  ........
	defb 01ch,01ch,01ch,01ch,0cbh,01ch,01ch,01ch	; 7258  ........
	defb 01ch,01ch,01ch,01ch,0cbh,01ch,01ch,01ch	; 7260  ........
	defb 01ch,01ch,0c4h,0c4h,0c4h,0cbh,0cbh,01ch	; 7268  ........
	defb 01ch,01ch,0c4h,0c4h,0c4h,0cbh,0cbh,01ch	; 7270  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 7278  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 7280  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c7h,0c7h,0c7h	; 7288  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c7h,0c7h,0c7h	; 7290  ........
	defb 0c7h,0c7h,0c4h,0c4h,0cbh,0cbh,01ch,01ch	; 7298  ........
	defb 0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,0cbh,01ch	; 72a0  ........
	defb 01ch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; 72a8  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 72b0  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,0cbh,0cbh	; 72b8  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,0cbh,0cbh	; 72c0  ........
	defb 0cbh,0c7h,0c7h,0c7h,0c7h,0c7h,0c4h,0c4h	; 72c8  ........
	defb 0cbh,0c7h,0c7h,0c7h,0c7h,0c7h,0c4h,0c4h	; 72d0  ........
	defb 0c4h,0cbh,0cbh,01ch,01ch,01ch,01ch,01ch	; 72d8  ........
	defb 0cbh,0cbh,01ch,01ch,01ch,0cch,0cch,0cch	; 72e0  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,01ch,01ch	; 72e8  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,01ch,01ch	; 72f0  ........
	defb 01ch,0c7h,0c7h,0c7h,0c7h,0c7h,0c4h,0c4h	; 72f8  ........
	defb 01ch,0c7h,0c7h,0c7h,0c7h,0c7h,0c4h,0c4h	; 7300  ........
	defb 0c4h,0cbh,0cbh,01ch,01ch,01ch,01ch,01ch	; 7308  ........
	defb 0c4h,0cbh,01ch,01ch,01ch,0cch,0cch,0cch	; 7310  ........
	defb 01ch,01ch,01ch,01ch,01ch,0c7h,0c7h,0c7h	; 7318  ........
	defb 01ch,01ch,01ch,01ch,01ch,0c7h,0c7h,0c7h	; 7320  ........
	defb 0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,01ch,01ch	; 7328  ........
	defb 0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,0cbh,01ch	; 7330  ........
	defb 01ch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; 7338  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 7340  ........
	defb 0cch,01ch,01ch,0cbh,0cbh,0cbh,0c7h,0c7h	; 7348  ........
	defb 0cch,0cch,0cch,0cch,0cbh,0cch,0cch,0c7h	; 7350  ........
	defb 0c7h,0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,0cbh	; 7358  ........
	defb 0c7h,0cch,0cch,0cch,0cch,0cch,0cch,0cbh	; 7360  ........
	defb 0cbh,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 7368  ........
	defb 0cbh,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 7370  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c7h,0c7h,0c7h	; 7378  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c7h,0c7h,0c7h	; 7380  ........
	defb 0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 7388  ........
	defb 0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 7390  ........
	defb 01ch,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 7398  ........
	defb 01ch,0cch,0cch,0cch,01ch,0cch,0cch,0cch	; 73a0  ........
	defb 0cch,0cch,0cch,0cch,0cbh,0cch,0cch,0c7h	; 73a8  ........
	defb 0cch,01ch,01ch,0cbh,0cbh,0cbh,0c7h,0c7h	; 73b0  ........
	defb 0c7h,0cch,0cch,0cch,0cch,0cch,0cch,0cbh	; 73b8  ........
	defb 0c7h,0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,0cbh	; 73c0  ........
	defb 0cbh,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 73c8  ........
	defb 0cbh,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 73d0  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c7h,0c7h,0c7h	; 73d8  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,0c7h,0c7h,0c7h	; 73e0  ........
	defb 0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 73e8  ........
	defb 0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 73f0  ........
	defb 01ch,0cch,0cch,0cch,01ch,0cch,0cch,0cch	; 73f8  ........
	defb 01ch,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 7400  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; 7408  ........
	defb 01ch,01ch,01bh,0cbh,0cbh,0c7h,0c7h,0c7h	; 7410  ........
	defb 0c7h,0c7h,0cch,0cch,0cch,0cch,0cch,0cch	; 7418  ........
	defb 0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 7420  ........
	defb 0cch,0cch,0cch,0cch,0cch,0cch,0cch,0cch	; 7428  ........
	defb 01ch,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 7430  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,0cbh,0cch	; 7438  ........
	defb 0cch,0cch,0cch,01ch,01ch,0cbh,0cbh,0cbh	; 7440  ........
	defb 0c7h,0c7h,0c7h,0c7h,0cch,0c4h,0c4h,0c4h	; 7448  ........
	defb 0c7h,0c7h,0c7h,0c7h,0c7h,0c4h,0c4h,0c4h	; 7450  ........
	defb 0cch,0cch,0cch,0cch,01ch,01ch,01ch,0cch	; 7458  ........
	defb 0cbh,0cbh,0cbh,01ch,01ch,01ch,01ch,01ch	; 7460  ........
	defb 01ch,01ch,01ch,01ch,01ch,0c7h,077h,0c7h	; 7468  ......w.
	defb 0cch,01ch,01ch,01ch,0cch,0c7h,0c7h,0c7h	; 7470  ........
	defb 0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 7478  ........
	defb 0c7h,0c7h,0c4h,0c4h,0c4h,0cbh,0cbh,0cbh	; 7480  ........
	defb 01ch,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 7488  ........
	defb 01ch,01ch,01ch,01ch,01ch,0cch,0cch,0cch	; 7490  ........
	defb 0cch,0cch,0cch,01ch,01ch,01ch,01ch,01ch	; 7498  ........
	defb 0cch,0cch,0cch,01ch,01ch,01ch,01ch,01ch	; 74a0  ........
	defb 0c7h,0c7h,0c7h,0c7h,0c7h,0c4h,0c4h,0c4h	; 74a8  ........
	defb 0c7h,0c7h,0c7h,0c7h,0c7h,0c4h,0c4h,0c4h	; 74b0  ........
	defb 0cbh,0cbh,01ch,01ch,01ch,01ch,01ch,01ch	; 74b8  ........
	defb 0cbh,0cbh,01ch,0cch,0cch,0cch,0cch,0cch	; 74c0  ........
	defb 0cch,0cch,01ch,0cbh,0cbh,0cch,01ch,01ch	; 74c8  ........
	defb 0cch,01ch,01ch,0cbh,0cbh,0cbh,01ch,01fh	; 74d0  ........
	defb 01ch,01ch,01ch,0c4h,0c4h,0c4h,0cbh,0cbh	; 74d8  ........
	defb 01fh,01ch,01ch,0c4h,0c4h,0c4h,0cbh,0cbh	; 74e0  ........
	defb 01ch,0cch,0cch,01ch,0cch,0cch,0cch,0cch	; 74e8  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 74f0  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,01ch,01ch,01ch	; 74f8  ........
	defb 01ch,01ch,0cbh,0cbh,0cbh,01ch,01ch,01ch	; 7500  ........
	defb 01ch,01ch,0c4h,0c4h,0c4h,0cbh,0cbh,01ch	; 7508  ........
	defb 01ch,01ch,0c4h,0c4h,0c4h,0cbh,0cbh,01ch	; 7510  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 7518  ........
	defb 01ch,01ch,01ch,01ch,0cch,0cch,0cch,0cch	; 7520  ........
	defb 011h,011h,011h,011h,011h,011h,011h,011h	; 7528  ........
	defb 000h,000h,010h,010h,010h,010h,010h,010h	; 7530  ........
	defb 000h,000h,011h,010h,010h,011h,010h,010h	; 7538  ........
	defb 000h,000h,010h,010h,010h,010h,010h,010h	; 7540  ........
	defb 070h,070h,070h,070h,070h,070h,070h,070h	; 7548  pppppppp
	defb 077h,077h,010h,010h,010h,010h,010h,010h	; 7550  ww......
	defb 077h,077h,010h,010h,011h,010h,010h,011h	; 7558  ww......
	defb 077h,077h,010h,010h,010h,010h,010h,010h	; 7560  ww......
	defb 070h,070h,070h,070h,070h,070h,070h,070h	; 7568  pppppppp
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 7570  ........
	defb 010h,010h,011h,010h,010h,011h,000h,000h	; 7578  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 7580  ........
	defb 070h,070h,070h,070h,070h,070h,0ffh,0ffh	; 7588  pppppp..
	defb 010h,010h,010h,010h,010h,010h,0ffh,0ffh	; 7590  ........
	defb 010h,010h,010h,010h,010h,010h,0ffh,0ffh	; 7598  ........
	defb 070h,070h,070h,070h,070h,070h,0ffh,0ffh	; 75a0  pppppp..
	defb 000h,000h,000h,000h,000h,000h,0f0h,0f0h	; 75a8  ........
	defb 000h,000h,000h,000h,000h,000h,0ffh,0ffh	; 75b0  ........
	defb 000h,000h,000h,000h,000h,000h,0f0h,0f0h	; 75b8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 75c0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 75c8  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 75d0  ........
	defb 0f0h,0f0h,0f0h,0f0h,000h,000h,000h,000h	; 75d8  ........
	defb 0f0h,0f0h,0f0h,0f0h,000h,000h,000h,000h	; 75e0  ........
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h	; 75e8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0ffh,0ffh	; 75f0  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0ffh,0ffh	; 75f8  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7600  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7608  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h,000h	; 7610  ........
	defb 000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h	; 7618  ........
	defb 000h,000h,000h,000h,0f0h,0f0h,0f0h,0f0h	; 7620  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h,000h	; 7628  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0ffh,0ffh	; 7630  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0ffh,0ffh	; 7638  ........
	defb 000h,000h,010h,010h,010h,010h,010h,010h	; 7640  ........
	defb 000h,000h,010h,010h,010h,010h,010h,010h	; 7648  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 7650  ........
	defb 000h,000h,011h,010h,010h,011h,010h,010h	; 7658  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 7660  ........
	defb 010h,010h,010h,010h,010h,010h,077h,077h	; 7668  ......ww
	defb 011h,010h,010h,011h,010h,010h,077h,077h	; 7670  ......ww
	defb 010h,010h,010h,010h,010h,010h,077h,077h	; 7678  ......ww
	defb 010h,010h,010h,010h,010h,010h,000h,000h	; 7680  ........
	defb 010h,010h,011h,010h,010h,011h,000h,000h	; 7688  ........
	defb 010h,010h,010h,010h,010h,010h,000h,000h	; 7690  ........
	defb 011h,0f1h,0f1h,011h,0f1h,0f1h,011h,011h	; 7698  ........

; ----------------------------------------------------------------------
; DATOS sprites: 17 sprites de 16 x 16: balon en cinco tamanos, sombras y
;   flechas
;   0x76a0..0x78c0  (544 bytes)
DATA_sprites:
	defb 000h,000h,000h,000h,000h,001h,001h,003h,000h,000h,000h,000h,000h,000h,000h,000h	; 76a0  ................
	defb 000h,000h,000h,000h,000h,0c0h,020h,020h,0e0h,080h,000h,000h,000h,000h,000h,000h	; 76b0  ......  ........
	defb 000h,000h,000h,000h,000h,000h,002h,000h,003h,001h,000h,000h,000h,000h,000h,000h	; 76c0  ................
	defb 000h,000h,000h,000h,000h,000h,0c0h,0c0h,000h,040h,000h,000h,000h,000h,000h,000h	; 76d0  .........@......
	defb 000h,000h,000h,000h,000h,000h,001h,002h,002h,001h,000h,000h,000h,000h,000h,000h	; 76e0  ................
	defb 000h,000h,000h,000h,000h,080h,080h,060h,040h,0c0h,000h,000h,000h,000h,000h,000h	; 76f0  .......`@.......
	defb 000h,000h,000h,000h,000h,001h,002h,001h,001h,000h,000h,000h,000h,000h,000h,000h	; 7700  ................
	defb 000h,000h,000h,000h,000h,040h,060h,080h,0a0h,000h,000h,000h,000h,000h,000h,000h	; 7710  .....@`.........
	defb 000h,000h,000h,000h,001h,001h,001h,007h,00eh,003h,001h,001h,000h,000h,000h,000h	; 7720  ................
	defb 000h,000h,000h,000h,000h,020h,0e0h,030h,010h,020h,0e0h,000h,000h,000h,000h,000h	; 7730  ..... .0. ......
	defb 000h,000h,000h,000h,000h,006h,006h,008h,001h,004h,006h,000h,000h,000h,000h,000h	; 7740  ................
	defb 000h,000h,000h,000h,080h,0c0h,000h,0c0h,0e0h,0c0h,000h,080h,000h,000h,000h,000h	; 7750  ................
	defb 000h,000h,002h,00eh,00fh,007h,006h,00ch,03ch,03ch,006h,007h,007h,002h,000h,000h	; 7760  ........<<......
	defb 000h,000h,000h,070h,0f8h,0f0h,070h,038h,03ch,03ch,070h,0e0h,0e0h,000h,000h,000h	; 7770  ...p..p8<<p.....
	defb 000h,000h,001h,001h,010h,018h,039h,033h,003h,003h,019h,018h,008h,001h,000h,000h	; 7780  ......93........
	defb 000h,000h,0c0h,080h,000h,008h,08ch,0c4h,0c0h,0c0h,088h,018h,010h,0c0h,000h,000h	; 7790  ................
	defb 007h,00fh,00fh,01fh,078h,0f0h,0f0h,0f0h,0f8h,0ffh,03fh,01fh,01ch,018h,018h,004h	; 77a0  ....x.....?.....
	defb 0c0h,080h,0c0h,0fch,07ch,03eh,03eh,038h,070h,0f0h,0f0h,0f0h,078h,038h,010h,000h	; 77b0  ....|>>8p...x8..
	defb 000h,010h,030h,060h,007h,00fh,00fh,00fh,007h,000h,0c0h,060h,063h,027h,007h,003h	; 77c0  ..0`.......`c'..
	defb 000h,070h,038h,000h,080h,0c0h,0c0h,0c6h,08eh,00eh,00eh,00ch,084h,0c0h,0e0h,0c0h	; 77d0  .p8.............
	defb 000h,000h,000h,000h,000h,000h,000h,001h,003h,001h,000h,000h,000h,000h,000h,000h	; 77e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h	; 77f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,001h,003h,001h,000h,000h,000h,000h,000h,000h	; 7800  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,0c0h,000h,000h,000h,000h,000h,000h	; 7810  ................
	defb 000h,000h,000h,000h,000h,000h,003h,007h,007h,003h,000h,000h,000h,000h,000h,000h	; 7820  ................
	defb 000h,000h,000h,000h,000h,000h,0c0h,0e0h,0e0h,0c0h,000h,000h,000h,000h,000h,000h	; 7830  ................
	defb 000h,000h,000h,000h,001h,003h,007h,00fh,007h,003h,001h,000h,000h,000h,000h,000h	; 7840  ................
	defb 000h,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,000h,000h,000h,000h,000h,000h,000h	; 7850  ................
	defb 000h,000h,000h,000h,000h,000h,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h	; 7860  ................
	defb 000h,000h,000h,000h,080h,0c0h,0e0h,0f0h,0e0h,0c0h,080h,000h,000h,000h,000h,000h	; 7870  ................
	defb 000h,000h,000h,000h,000h,001h,003h,007h,001h,001h,001h,001h,000h,000h,000h,000h	; 7880  ................
	defb 000h,000h,000h,000h,080h,0c0h,0e0h,0f0h,0c0h,0c0h,0c0h,0c0h,000h,000h,000h,000h	; 7890  ................
	defb 000h,000h,000h,000h,003h,003h,003h,003h,00fh,007h,003h,001h,000h,000h,000h,000h	; 78a0  ................
	defb 000h,000h,000h,000h,080h,080h,080h,080h,0e0h,0c0h,080h,000h,000h,000h,000h,000h	; 78b0  ................

; ----------------------------------------------------------------------
; DATOS caracteres_titulo: Los 116 caracteres del titulo
;   0x78c0..0x7c60  (928 bytes)
DATA_caracteres_titulo:
	defb 01ch,032h,071h,071h,071h,032h,01ch,0ffh	; 78c0  .2qqq2..
	defb 01eh,03eh,00eh,00eh,00eh,00eh,00eh,0ffh	; 78c8  .>......
	defb 03eh,043h,007h,00eh,01ch,038h,07fh,0ffh	; 78d0  >C...8..
	defb 03eh,047h,007h,00eh,007h,047h,03eh,0ffh	; 78d8  >G...G>.
	defb 006h,00eh,01eh,02eh,04eh,07fh,00eh,0ffh	; 78e0  ....N...
	defb 07eh,060h,07ch,006h,047h,046h,03ch,0ffh	; 78e8  ~`|.GF<.
	defb 03eh,071h,070h,07eh,071h,071h,03eh,0ffh	; 78f0  >qp~qq>.
	defb 07fh,003h,003h,007h,00eh,01ch,038h,0ffh	; 78f8  ......8.
	defb 03eh,071h,079h,03eh,04fh,047h,03eh,0ffh	; 7900  >qy>OG>.
	defb 03eh,043h,043h,03fh,003h,043h,03eh,0ffh	; 7908  >CC?.C>.
	defb 01ch,03eh,071h,071h,07fh,071h,071h,0ffh	; 7910  .>qq.qq.
	defb 07eh,071h,071h,07eh,071h,071h,07eh,0ffh	; 7918  ~qq~qq~.
	defb 01eh,039h,078h,078h,078h,039h,01eh,0ffh	; 7920  .9xxx9..
	defb 07ch,072h,071h,071h,071h,072h,07ch,0ffh	; 7928  |rqqqr|.
	defb 07fh,070h,070h,07eh,070h,070h,07fh,0ffh	; 7930  .pp~pp..
	defb 07fh,070h,070h,07eh,070h,070h,070h,0ffh	; 7938  .pp~ppp.
	defb 01eh,031h,070h,070h,077h,031h,01eh,0ffh	; 7940  .1ppw1..
	defb 071h,071h,071h,07fh,071h,071h,071h,0ffh	; 7948  qqq.qqq.
	defb 01ch,01ch,01ch,01ch,01ch,01ch,01ch,0ffh	; 7950  ........
	defb 007h,007h,007h,007h,007h,046h,03ch,0ffh	; 7958  .....F<.
	defb 062h,064h,068h,070h,068h,064h,062h,0ffh	; 7960  bdhphdb.
	defb 070h,070h,070h,070h,070h,070h,07eh,0ffh	; 7968  pppppp~.
	defb 061h,073h,07fh,06fh,065h,061h,061h,0ffh	; 7970  as.oeaa.
	defb 061h,071h,079h,05dh,04fh,047h,043h,0ffh	; 7978  aqy]OGC.
	defb 01ch,03ah,079h,079h,079h,03ah,01ch,0ffh	; 7980  .:yyy:..
	defb 07eh,071h,071h,071h,07eh,070h,070h,0ffh	; 7988  ~qqq~pp.
	defb 07eh,071h,071h,07eh,074h,072h,071h,0ffh	; 7990  ~qq~trq.
	defb 03eh,071h,078h,03eh,00fh,047h,03eh,0ffh	; 7998  >qx>.G>.
	defb 07fh,01ch,01ch,01ch,01ch,01ch,01ch,0ffh	; 79a0  ........
	defb 071h,071h,071h,071h,071h,032h,01ch,0ffh	; 79a8  qqqqq2..
	defb 071h,071h,071h,071h,032h,014h,008h,0ffh	; 79b0  qqqq2...
	defb 061h,061h,061h,06dh,07fh,073h,061h,0ffh	; 79b8  aaam.sa.
	defb 061h,072h,03ch,01ch,01eh,027h,043h,0ffh	; 79c0  ar<..'C.
	defb 061h,071h,03ah,01ch,00ch,00ch,00ch,0ffh	; 79c8  aq:.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 79d0  ........
	defb 01bh,01bh,01bh,000h,000h,000h,000h,000h	; 79d8  ........
	defb 03ch,062h,0cdh,0d9h,0d9h,0cdh,062h,03ch	; 79e0  <b....b<
	defb 07ch,0fch,0e0h,0f8h,07ch,01ch,0fch,0f8h	; 79e8  |...|...
	defb 07ch,0fch,0c0h,0f8h,0f8h,0c0h,0fch,07ch	; 79f0  |......|
	defb 07ch,0fch,0c0h,0dch,0dch,0cch,0fch,07ch	; 79f8  |......|
	defb 038h,038h,07ch,05ch,05ch,0ceh,0beh,0beh	; 7a00  88|\\...
	defb 00fh,01fh,038h,030h,030h,030h,030h,030h	; 7a08  ..800000
	defb 0e1h,0f1h,039h,019h,019h,001h,001h,001h	; 7a10  ..9.....
	defb 080h,080h,080h,080h,080h,080h,0ffh,0ffh	; 7a18  ........
	defb 0c1h,0c1h,0c3h,0c3h,0c3h,0c7h,0c6h,0c6h	; 7a20  ........
	defb 0f0h,0f0h,0b8h,018h,018h,01ch,00ch,00ch	; 7a28  ........
	defb 060h,060h,070h,070h,078h,078h,06ch,06ch	; 7a30  ``ppxxll
	defb 019h,019h,039h,039h,079h,079h,0d9h,0d9h	; 7a38  ..99yy..
	defb 0feh,0ffh,083h,081h,081h,081h,081h,083h	; 7a40  ........
	defb 03fh,03fh,08ch,08ch,08ch,08ch,08ch,08ch	; 7a48  ??......
	defb 01fh,03fh,070h,060h,060h,060h,060h,060h	; 7a50  .?p`````
	defb 0c3h,0e3h,073h,033h,033h,033h,033h,033h	; 7a58  ..s33333
	defb 003h,083h,0c3h,0e3h,073h,03bh,01fh,00fh	; 7a60  ....s;..
	defb 030h,030h,030h,038h,01fh,00fh,0ffh,0ffh	; 7a68  0008....
	defb 001h,019h,019h,039h,0f1h,0e1h,0ffh,0ffh	; 7a70  ...9....
	defb 080h,080h,080h,080h,080h,080h,0ffh,0ffh	; 7a78  ........
	defb 0ceh,0cfh,0cfh,0dch,0d8h,0d8h,0ffh,0ffh	; 7a80  ........
	defb 00eh,0feh,0feh,007h,003h,003h,0ffh,0ffh	; 7a88  ........
	defb 067h,067h,063h,063h,060h,060h,0ffh,0ffh	; 7a90  ggcc``..
	defb 099h,099h,019h,019h,019h,019h,0ffh,0ffh	; 7a98  ........
	defb 0ffh,0feh,080h,080h,080h,080h,0ffh,0ffh	; 7aa0  ........
	defb 00ch,00ch,00ch,00ch,03fh,03fh,0ffh,0ffh	; 7aa8  ....??..
	defb 060h,060h,060h,070h,03fh,01fh,0ffh,0ffh	; 7ab0  ```p?...
	defb 033h,033h,033h,073h,0e3h,0c3h,0ffh,0ffh	; 7ab8  333s....
	defb 007h,003h,003h,003h,003h,003h,0ffh,0ffh	; 7ac0  ........
	defb 0ffh,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7ac8  ........
	defb 0ffh,0ffh,0ffh,0ffh,00fh,008h,00bh,00fh	; 7ad0  ........
	defb 0fbh,00bh,00bh,0f3h,003h,073h,0fbh,00bh	; 7ad8  .....s..
	defb 0ffh,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 7ae0  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,00eh,072h,042h	; 7ae8  ......rB
	defb 0efh,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 7af0  .///////
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,001h,001h	; 7af8  ........
	defb 0ffh,0ffh,0ffh,001h,00eh,070h,080h,0ffh	; 7b00  .....p..
	defb 0bfh,0bch,0bch,0bch,03ch,03ch,03ch,03ch	; 7b08  ....<<<<
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,001h,006h,004h	; 7b10  ........
	defb 0feh,002h,002h,006h,038h,0c0h,0ffh,0ffh	; 7b18  ....8...
	defb 0ffh,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7b20  ........
	defb 0ffh,0ffh,0ffh,0ffh,01fh,010h,010h,01fh	; 7b28  ........
	defb 0fbh,00bh,00bh,0fbh,003h,003h,003h,083h	; 7b30  ........
	defb 0ffh,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 7b38  ........
	defb 0ffh,0ffh,0ffh,0ffh,078h,04ch,058h,070h	; 7b40  ....xLXp
	defb 0c0h,060h,020h,020h,020h,020h,020h,040h	; 7b48  .`     @
	defb 0f0h,0f0h,0f0h,0f0h,070h,01fh,0ffh,007h	; 7b50  ....p...
	defb 0ffh,0ffh,0ffh,0ffh,0fch,01ch,0f0h,0c0h	; 7b58  ........
	defb 00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh	; 7b60  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 7b68  ........
	defb 042h,042h,04ch,070h,040h,0ffh,0ffh,0ffh	; 7b70  BBLp@...
	defb 02fh,02fh,02fh,02fh,02fh,02fh,02fh,02fh	; 7b78  ////////
	defb 001h,001h,001h,001h,001h,0ffh,0ffh,0ffh	; 7b80  ........
	defb 01ch,07fh,0feh,0f0h,0c0h,0ffh,0ffh,0ffh	; 7b88  ........
	defb 03ch,0bch,0bch,0bch,0bch,0bch,0bch,0bch	; 7b90  <.......
	defb 004h,005h,007h,007h,007h,0ffh,0ffh,0ffh	; 7b98  ........
	defb 070h,0feh,0fah,0c2h,002h,002h,002h,002h	; 7ba0  p.......
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 7ba8  ........
	defb 01ch,0ffh,003h,00ch,010h,013h,01fh,01ch	; 7bb0  ........
	defb 083h,083h,083h,003h,0fbh,0cbh,00bh,00bh	; 7bb8  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 7bc0  ........
	defb 001h,002h,001h,040h,060h,070h,078h,05ch	; 7bc8  ...@`px\
	defb 080h,0ffh,0ffh,080h,040h,020h,020h,020h	; 7bd0  ....@   
	defb 03fh,05ch,060h,070h,070h,030h,013h,00ch	; 7bd8  ?\`pp0..
	defb 0ffh,0ffh,003h,00ch,030h,0c0h,0ffh,0ffh	; 7be0  ....0...
	defb 033h,0c3h,003h,003h,001h,0ffh,0ffh,0ffh	; 7be8  3.......
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c3h,04ch,030h	; 7bf0  ......L0
	defb 0ffh,003h,00ch,030h,0c0h,0ffh,0ffh,0ffh	; 7bf8  ...0....
	defb 0cfh,00fh,00fh,00fh,007h,003h,001h,0ffh	; 7c00  ........
	defb 0ffh,0ffh,0ffh,0ffh,003h,00ch,030h,0c0h	; 7c08  ......0.
	defb 003h,00ch,030h,0c0h,0ffh,0ffh,0ffh,0ffh	; 7c10  ..0.....
	defb 03ch,03ch,03ch,03ch,01ch,00ch,004h,003h	; 7c18  <<<<....
	defb 0ffh,0ffh,0ffh,003h,00ch,030h,0c0h,0ffh	; 7c20  .....0..
	defb 00ch,030h,0c0h,0ffh,0ffh,0ffh,0ffh,0ffh	; 7c28  .0......
	defb 0f0h,0f0h,0f0h,0f0h,070h,030h,013h,00ch	; 7c30  ....p0..
	defb 0ffh,0ffh,003h,00ch,030h,0c0h,0ffh,0ffh	; 7c38  ....0...
	defb 033h,0c3h,003h,003h,001h,0ffh,0ffh,0ffh	; 7c40  3.......
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c3h,04ch,030h	; 7c48  ......L0
	defb 04eh,047h,040h,040h,0c0h,0ffh,0ffh,0ffh	; 7c50  NG@@....
	defb 040h,080h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7c58  @.......

; ----------------------------------------------------------------------
; DATOS colores_titulo: Sus colores
;   0x7c60..0x8000  (928 bytes)
DATA_colores_titulo:
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7c60  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7c68  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7c70  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7c78  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7c80  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7c88  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7c90  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7c98  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7ca0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7ca8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7cb0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7cb8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7cc0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7cc8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7cd0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7cd8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7ce0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7ce8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7cf0  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7cf8  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d00  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d08  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d10  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d18  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d20  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d28  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d30  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d38  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d40  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d48  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d50  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d58  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d60  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d68  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7d70  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,011h	; 7d78  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 7d80  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 7d88  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 7d90  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 7d98  ........
	defb 0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h,0f1h	; 7da0  ........
	defb 071h,071h,071h,071h,071h,071h,071h,091h	; 7da8  qqqqqqq.
	defb 071h,071h,071h,071h,071h,071h,071h,091h	; 7db0  qqqqqqq.
	defb 071h,071h,071h,071h,071h,071h,077h,099h	; 7db8  qqqqqqw.
	defb 071h,071h,071h,071h,071h,071h,071h,091h	; 7dc0  qqqqqqq.
	defb 071h,071h,071h,071h,071h,071h,071h,091h	; 7dc8  qqqqqqq.
	defb 071h,071h,071h,071h,071h,071h,071h,091h	; 7dd0  qqqqqqq.
	defb 071h,071h,071h,071h,071h,071h,071h,091h	; 7dd8  qqqqqqq.
	defb 071h,077h,071h,071h,071h,071h,071h,091h	; 7de0  qwqqqqq.
	defb 071h,071h,071h,071h,071h,071h,071h,091h	; 7de8  qqqqqqq.
	defb 071h,071h,071h,071h,071h,071h,071h,091h	; 7df0  qqqqqqq.
	defb 071h,071h,071h,071h,071h,071h,071h,091h	; 7df8  qqqqqqq.
	defb 071h,071h,071h,071h,071h,071h,071h,091h	; 7e00  qqqqqqq.
	defb 091h,091h,091h,091h,091h,091h,011h,011h	; 7e08  ........
	defb 091h,091h,091h,091h,091h,091h,011h,011h	; 7e10  ........
	defb 091h,091h,091h,091h,091h,091h,011h,011h	; 7e18  ........
	defb 091h,091h,091h,091h,091h,091h,011h,011h	; 7e20  ........
	defb 091h,091h,091h,091h,091h,091h,011h,011h	; 7e28  ........
	defb 091h,091h,091h,091h,091h,091h,011h,011h	; 7e30  ........
	defb 091h,091h,091h,091h,091h,091h,011h,011h	; 7e38  ........
	defb 099h,091h,091h,091h,091h,091h,011h,011h	; 7e40  ........
	defb 091h,091h,091h,091h,091h,091h,011h,011h	; 7e48  ........
	defb 091h,091h,091h,091h,091h,091h,011h,011h	; 7e50  ........
	defb 091h,091h,091h,091h,091h,091h,011h,011h	; 7e58  ........
	defb 091h,091h,091h,091h,091h,091h,011h,011h	; 7e60  ........
	defb 033h,031h,031h,031h,031h,031h,031h,031h	; 7e68  31111111
	defb 033h,011h,011h,011h,031h,031h,031h,031h	; 7e70  3...1111
	defb 031h,031h,031h,031h,031h,031h,031h,031h	; 7e78  11111111
	defb 033h,031h,031h,031h,031h,031h,031h,031h	; 7e80  31111111
	defb 033h,011h,011h,011h,011h,031h,031h,031h	; 7e88  3....111
	defb 031h,031h,031h,031h,031h,031h,031h,031h	; 7e90  11111111
	defb 033h,011h,011h,011h,011h,011h,031h,031h	; 7e98  3.....11
	defb 033h,011h,011h,031h,031h,031h,031h,011h	; 7ea0  3..1111.
	defb 031h,031h,031h,031h,031h,031h,031h,031h	; 7ea8  11111111
	defb 033h,011h,011h,011h,011h,031h,031h,031h	; 7eb0  3....111
	defb 031h,031h,031h,031h,031h,031h,011h,011h	; 7eb8  111111..
	defb 033h,031h,031h,031h,031h,031h,031h,031h	; 7ec0  31111111
	defb 033h,011h,011h,011h,031h,031h,031h,031h	; 7ec8  3...1111
	defb 031h,031h,031h,031h,031h,031h,031h,031h	; 7ed0  11111111
	defb 033h,031h,031h,031h,031h,031h,031h,031h	; 7ed8  31111111
	defb 033h,011h,011h,011h,031h,031h,031h,031h	; 7ee0  3...1111
	defb 031h,031h,031h,031h,031h,031h,031h,031h	; 7ee8  11111111
	defb 021h,021h,021h,021h,021h,021h,011h,021h	; 7ef0  !!!!!!.!
	defb 011h,011h,011h,011h,021h,021h,021h,021h	; 7ef8  ....!!!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h	; 7f00  !!!!!!!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h	; 7f08  !!!!!!!!
	defb 021h,021h,021h,021h,021h,011h,011h,011h	; 7f10  !!!!!...
	defb 021h,021h,021h,021h,021h,021h,021h,021h	; 7f18  !!!!!!!!
	defb 021h,021h,021h,021h,021h,011h,011h,011h	; 7f20  !!!!!...
	defb 021h,021h,021h,021h,021h,011h,011h,011h	; 7f28  !!!!!...
	defb 021h,021h,021h,021h,021h,021h,021h,021h	; 7f30  !!!!!!!!
	defb 021h,021h,021h,021h,021h,011h,011h,011h	; 7f38  !!!!!...
	defb 021h,021h,021h,021h,021h,021h,021h,021h	; 7f40  !!!!!!!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h	; 7f48  !!!!!!!!
	defb 021h,011h,021h,021h,021h,021h,021h,021h	; 7f50  !.!!!!!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h	; 7f58  !!!!!!!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h	; 7f60  !!!!!!!!
	defb 021h,021h,021h,021h,021h,021h,021h,021h	; 7f68  !!!!!!!!
	defb 021h,011h,011h,021h,021h,021h,021h,021h	; 7f70  !..!!!!!
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7f78  ........
	defb 011h,011h,0c1h,0c1h,0c1h,0c1h,011h,011h	; 7f80  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,011h,011h,011h	; 7f88  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7f90  ........
	defb 011h,0c1h,0c1h,0c1h,0c1h,011h,011h,011h	; 7f98  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,011h	; 7fa0  ........
	defb 011h,011h,011h,011h,0c1h,0c1h,0c1h,0c1h	; 7fa8  ........
	defb 0c1h,0c1h,0c1h,0c1h,011h,011h,011h,011h	; 7fb0  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7fb8  ........
	defb 011h,011h,011h,0c1h,0c1h,0c1h,0c1h,011h	; 7fc0  ........
	defb 0c1h,0c1h,0c1h,011h,011h,011h,011h,011h	; 7fc8  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7fd0  ........
	defb 011h,011h,0c1h,0c1h,0c1h,0c1h,011h,011h	; 7fd8  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,011h,011h,011h	; 7fe0  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 7fe8  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,011h,011h,011h	; 7ff0  ........
	defb 0c1h,0c1h,011h,011h,011h,011h,011h,011h	; 7ff8  ........
