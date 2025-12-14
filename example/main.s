.setcpu "65C02"
.segment "MAIN"

RESET:
	; code goes here

.segment "RESETVEC"
.word $0000 ; NMI vector
.word RESET ; RESET vector
.word $0000 ; IRQ vector
