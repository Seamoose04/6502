.setcpu "65C02"
.segment "MAIN"

RESET:
	lda #$ff
	sta $6002

	lda #$50
	sta $6000
	
LOOP:
	ror
	sta $6000
	
	jmp LOOP

.segment "RESETVEC"
.word $0000 ; NMI vector
.word RESET ; RESET vector
.word $0000 ; IRQ vector
