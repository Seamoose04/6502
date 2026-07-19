.setcpu "65C02"
.include "../libs/timer/timer.inc"
.include "../libs/common/cpu.inc"
.include "../libs/common/via.inc"

.segment "MAIN"
.proc blink_cb
	lda VIA::PORTA
	eor #%00000001
	sta VIA::PORTA
	rts
.endproc

RESET:
	CPU_INIT ; set stack pointer

	lda #%00000001
	sta VIA::DDRA
	sta VIA::PORTA

	jsr timer_init
	TIMER_REGISTER_LOOP blink_cb, 50

	cli ; enable interrupts

LOOP:
	jsr timer_update
	bra LOOP

IRQ:
	pha
	jsr timer_irq
	pla
	rti

.segment "RESETVEC"
.word $0000 ; NMI vector
.word RESET ; RESET vector
.word IRQ ; IRQ vector
