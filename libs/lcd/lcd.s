.setcpu "65C02"

LCD_S = 1
.include "lcd.inc"
.include "../common/utils.inc"

; Public
.export lcd_init
.export lcd_instruction
.export print_char
.export print_string
.export lcd_config_default
.export lcd_config_cursor_blink

.segment "ZEROPAGE"
lcd_cfg_ptr: .res 2
.exportzp lcd_cfg_ptr
lcd_str_ptr: .res 2
.exportzp lcd_str_ptr

.segment "RODATA"
lcd_config_default:
	.byte LCD::CMD::FUNCTION_SET | LCD::FUNCTION_SET::BITS_4 | LCD::FUNCTION_SET::TWO_LINE | LCD::FUNCTION_SET::FONT5x7
	.byte LCD::CMD::DISPLAY_MODE | LCD::DISPLAY_MODE::DISPLAY_ON | LCD::DISPLAY_MODE::CURSOR_OFF | LCD::DISPLAY_MODE::CURSOR_NOBLINK
	.byte LCD::CMD::CLEAR
	.byte LCD::CMD::ENTRY_MODE | LCD::ENTRY_MODE::INCREMENT | LCD::ENTRY_MODE::SHIFT_CURSOR
	.byte $00

lcd_config_cursor_blink:
	.byte LCD::CMD::FUNCTION_SET | LCD::FUNCTION_SET::BITS_4 | LCD::FUNCTION_SET::TWO_LINE | LCD::FUNCTION_SET::FONT5x7
	.byte LCD::CMD::DISPLAY_MODE | LCD::DISPLAY_MODE::DISPLAY_ON | LCD::DISPLAY_MODE::CURSOR_ON | LCD::DISPLAY_MODE::CURSOR_BLINK
	.byte LCD::CMD::CLEAR
	.byte LCD::CMD::ENTRY_MODE | LCD::ENTRY_MODE::INCREMENT | LCD::ENTRY_MODE::SHIFT_CURSOR
	.byte $00

.segment "MAIN"
.proc lcd_8_bit
	pha
	
	lda #LCD::MODE_8_BIT
	LCD_PULSE_NIBBLE
	LCD_PULSE_NIBBLE
	LCD_PULSE_NIBBLE

	pla
	rts
.endproc

.proc lcd_4_bit
	pha
	
	; set 8 bit
	jsr lcd_8_bit

	; set 4 bit
	lda #LCD::MODE_4_BIT
	LCD_PULSE_NIBBLE
	
	pla
	rts
.endproc

.proc lcd_wait
	pha

	lda #%11110000 ; lcd->input
	sta VIA::DDRB
	
	; wait for lcd to not be busy
@lcd_busy:
	LCD_READ_NIBBLE
	pha ; put to stack (we care about this nibble)
	LCD_READ_NIBBLE
	pla ; overwrite new nibble (we dont care about new one)
	and #LCD::STATUS_BUSY
	bne @lcd_busy

	; lcd no longer busy
	lda #LCD::RW
	sta VIA::PORTB
	lda #%11111111 ; lcd->output
	sta VIA::DDRB

	pla
	rts
.endproc

.proc lcd_instruction ; modifies A. (A: cmd)
	pha
	jsr lcd_wait

	; high nibble
	NIBBLE_HIGH_TO_LOW
	LCD_PULSE_NIBBLE

	; low nibble
	pla
	and #MASK::LOW_NIBBLE
	LCD_PULSE_NIBBLE

	rts
.endproc

.proc print_char ; modifies A. (A: cmd)
	pha
	jsr lcd_wait

	; high nibble
	NIBBLE_HIGH_TO_LOW
	ora #LCD::RS
	LCD_PULSE_NIBBLE
	
	; low nibble
	pla
	and #MASK::LOW_NIBBLE
	ora #LCD::RS
	LCD_PULSE_NIBBLE
	
	rts
.endproc

.proc print_string ; (lcd_str_ptr: str)
	pha
	phy
	
	ldy #$00
@loop:
	lda (lcd_str_ptr), y
	beq @done ; string is null-terminate ($00)
	jsr print_char
	iny
	bra @loop
@done:
	ply
	pla
	rts
.endproc

.proc lcd_init ; (lcd_cfg_ptr: config)
	pha
	phy
	
	; initialize ddrb
	lda #%11111111
	sta VIA::DDRB

	; set 4-bit mode
	jsr lcd_4_bit
	ldy #$00
@loop:
	lda (lcd_cfg_ptr), y
	beq @done ; config is null-terminated ($00)
	jsr lcd_instruction
	iny
	bra @loop
@done:
	ply
	pla
	rts
.endproc
