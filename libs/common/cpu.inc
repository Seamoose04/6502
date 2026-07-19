.ifndef CPU_INC
CPU_INC = 1

.macro CPU_INIT ; modifies X.
	; Set stack pointer to $ff
	ldx #$ff
	txs
.endmacro

.endif ; CPU_INC
