.setcpu "65C02"
.include "../libs/lcd/lcd.inc"
.include "../libs/common/cpu.inc"

.segment "RODATA"
my_string: .asciiz "Hello there!"

.segment "MAIN"
RESET:
	; set stack pointer
	CPU_INIT

	; inititalize lcd
	LCD_INIT lcd_config_default

	; print string
	LCD_PRINT my_string

	; halt
	stp

.segment "RESETVEC"
.word $0000 ; NMI vector
.word RESET ; RESET vector
.word $0000 ; IRQ vector
