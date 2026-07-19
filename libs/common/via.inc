.ifndef VIA_INC
VIA_INC = 1

.scope VIA
	; Hardware registers and constants
	PORTB = $6000
	PORTA = $6001
	DDRB = $6002 ; Data Direction Register B
	DDRA = $6003 ; Data Direction Register A
	
	; Timer
	T1CL = $6004 ; Timer 1 Counter Low
	T1CH = $6005 ; Timer 1 Counter High
	.scope TIMER_CMD
		OUT_PB7 = %10000000
		LOOP = %01000000
	.endscope
	
	; VIA Control
	ACR = $600B ; Auxiliary Control Register
	IFR = $600D ; Interrupt Flag Register
	IER = $600E ; Interrupt Enable Register

	; Interrupts
	.scope IER_CMD
		SET = %10000000
		TIMER1 = %01000000
		TIMER2 = %00100000
		CB1 = %00010000
		CB2 = %00001000
		SR = %00000100 ; shift register
		CA1 = %00000010
		CA2 = %00000001
	.endscope
	.scope IFR_FLAG
		ANY = %10000000
		TIMER1 = %01000000
		TIMER2 = %00100000
		CB1 = %00010000
		CB2 = %00001000
		SR = %00000100 ; shift register
		CA1 = %00000010
		CA2 = %00000001
	.endscope

.endscope

.endif ; VIA_INC
