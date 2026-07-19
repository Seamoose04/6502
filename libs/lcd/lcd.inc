.ifndef LCD_INC
LCD_INC = 1

.include "../common/via.inc"

; LCD Constants
.scope LCD
	.scope CMD
		CLEAR = %00000001
		HOME = %00000010
		ENTRY_MODE = %00000100
		DISPLAY_MODE = %00001000
		CURSOR_SHIFT = %00010000
		FUNCTION_SET = %00100000
		CGRAM_SET = %01000000
		DDRAM_SET = %10000000
	.endscope
	.scope ENTRY_MODE
		SHIFT_CURSOR = %00000000
		SHIFT_DISPLAY = %00000001
		DECREMENT = %00000000
		INCREMENT = %00000010
	.endscope
	.scope DISPLAY_MODE
		CURSOR_NOBLINK = %00000000
		CURSOR_BLINK = %00000001
		CURSOR_OFF = %00000000
		CURSOR_ON = %00000010
		DISPLAY_OFF = %00000000
		DISPLAY_ON = %00000100
	.endscope
	.scope FUNCTION_SET
		FONT5x7 = %00000000
		FONT5x10 = %00000100
		ONE_LINE = %00000000
		TWO_LINE = %00001000
		BITS_4 = %00000000
		BITS_8 = %00010000
	.endscope
	E = %01000000
	RW = %00100000
	RS = %00010000
	MODE_4_BIT = %00000010
	MODE_8_BIT = %00000011
	STATUS_BUSY = %00001000
.endscope ; LCD

.macro LCD_PULSE_NIBBLE ; (A: cmd), assumes LCD::E clear on entry
	sta VIA::PORTB
	ora #LCD::E ; E on
	sta VIA::PORTB
	eor #LCD::E ; E off
	sta VIA::PORTB
.endmacro

.macro LCD_READ_NIBBLE ; () -> A: nibble
	; Ask for data
	lda #LCD::RW
	sta VIA::PORTB
	lda #(LCD::RW | LCD::E)
	sta VIA::PORTB
	
	; Retrieve data
	lda VIA::PORTB
	pha ; Save it for later
	
	; Stop asking for data
	lda #LCD::RW
	sta VIA::PORTB

	pla ; Get data back
.endmacro

.macro LCD_INIT config
	pha
	lda #<config ; low byte
	sta lcd_cfg_ptr
	lda #>config ; high byte
	sta lcd_cfg_ptr + 1

	jsr lcd_init
	pla
.endmacro

.macro LCD_PRINT str
	pha
	lda #<str
	sta lcd_str_ptr
	lda #>str
	sta lcd_str_ptr+1
	jsr print_string
	pla
.endmacro

; imports
.ifndef LCD_S
.import lcd_init
.import lcd_instruction
.import print_char
.import print_string
.import lcd_config_default
.import lcd_config_cursor_blink
.importzp lcd_cfg_ptr
.importzp lcd_str_ptr
.endif ; LCD_S

.endif ; LCD_INC
