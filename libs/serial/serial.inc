.ifndef SERIAL_INC
SERIAL_INC = 1

.scope SERIAL
	; defines
	; NOTE: 256 MAX for ring-buffers
	TX_RING_SIZE = 128 ; transmit ring-buffer length
	RX_RING_SIZE = 128 ; receive ring-buffer length

	; registers
	DATA_R = $5000
	STAT_R = $5001
	CMD_R = $5002
	CTRL_R = $5003

	.scope STATUS
		P_ERR = %00000001 ; parity error
		F_ERR = %00000010 ; framing error
		O_ERR = %00000100 ; overrun error
		RX_RDY = %00001000 ; rx ready
		TX_RDY = %00010000 ; tx ready

		; modem
		DCD = %00100000 ; Data Carrier Detect
		DSR = %01000000 ; Data Set Ready

		IRQ = %10000000
	.endscope

	.scope CMD
		DTR = %00000001 ; DTR pin
		IRQ_D = %00000010 ; IRQ disable
		.scope T_INTERRUPT ; Transmit interrupt
			RTS_H = %00000000 ; RTS_High, IRQ_Disabled
			RTS_L_IRQ = %00000100 ; RTS_Low IRQ_Enabled (might be broken)
			RTS_L = %00001000 ; RTS_Low, IRQ_Disabled
			RTS_MASK = %11110111 ; RTS_MASK bits
		.endscope
		ECHO = %00010000 ; echo mode
		PARITY_E = %00100000 ; parity enable
		.scope PARITY_MODE
			ODD = %00000000
			EVEN = %01000000
			MARK = %10000000
			SPACE = %11000000
		.endscope
	.endscope

	.scope CTRL
		BAUD_19200 = %00001111
		CLK_EXTERNAL = %00000000
		CLK_BAUD = %00010000
		WORD_8 = %00000000
		WORD_7 = %00100000
		WORD_6 = %01000000
		WORD_5 = %01100000
		STOP_1 = %00000000
		STOP_2 = %10000000
	.endscope
.endscope

; macros
.macro SERIAL_INIT ctrl, cmd
	pha
	phx

	lda #ctrl
	ldx #cmd
	jsr serial_init

	plx
	pla
.endmacro

.macro SERIAL_INIT_DEFAULTS
	SERIAL_INIT (SERIAL::CTRL::BAUD_19200 | SERIAL::CTRL::CLK_BAUD | SERIAL::CTRL::WORD_8 | SERIAL::CTRL::STOP_1), (SERIAL::CMD::DTR | SERIAL::CMD::T_INTERRUPT::RTS_L)
.endmacro

; imports
.ifndef SERIAL_S
	.import serial_init
.endif ; SERIAl_S

.endif ; SERIAL_INC
