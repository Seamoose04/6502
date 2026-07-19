.setcpu "65C02"

SERIAL_S = 1
.include "serial.inc"
.include "../common/via.inc"

; Public
.export serial_init

.segment "ZEROPAGE"
tx_head: .res 1
tx_tail: .res 1
rx_head: .res 1
rx_tail: .res 1
serial_cmd_shadow: .res 1

.segment "BSS"
; ring buffers
tx_buffer: .res SERIAL::TX_RING_SIZE
rx_buffer: .res SERIAL::RX_RING_SIZE

.segment "MAIN"
.proc serial_init ; modifies A, X. (A: ctrl_settings, X: cmd_settings)
	pha ; save ctrl for later
	
	; zero out ring-buffer offsets
	lda #$00
	sta tx_head
	sta tx_tail
	sta rx_head
	sta rx_tail

	; set cmd_settings
	txa
	sta SERIAL::CMD_R
	sta serial_cmd_shadow
	
	; set ctrl_settings
	pla ; get ctrl back
	sta SERIAL::CTRL_R

	; enable interrupts
	lda #(VIA::IER_CMD::SET | VIA::IER_CMD::CB1)
	sta VIA::IER

	rts
.endproc

.proc serial_irq ; modifies A, Y.
	; is it us?
	lda VIA::IFR
	and #VIA::IFR_FLAG::CB1
	beq @end
	
	; clear interrupt
	lda VIA::PORTB

	; add byte to rx_buffer
	lda SERIAL::DATA_R
	ldy rx_head
	sta rx_buffer, y
	inc rx_head

	; check if too full
	sec
	lda rx_head
	sbc rx_tail
	sbc #(SERIAL::RX_RING_SIZE - 4) ; 4 cushion bytes
	bcc @end ; not too full

	; too full
	lda serial_cmd_shadow
	and #SERIAL::CMD::T_INTERRUPT::RTS_MASK
	sta SERIAL::CMD_R
@end:
	rts
.endproc

.proc serial_update
	pha

	; is there any data?
	lda tx_head
	cmp tx_tail
	beq @end ; already caught up
	
	; is tx ready?
	lda SERIAL::STAT_R
	and #SERIAL::STATUS::TX_RDY
	beq @end ; not ready

	; send
	phy
	ldy tx_tail
	lda tx_buffer, y
	ply
	sta SERIAL::DATA_R
	inc tx_tail
	cmp #SERIAL::TX_RING_SIZE
	bne @end

	; loop
	sec
	lda tx_tail
	sbc #SERIAL::TX_RING_SIZE
	sta tx_tail

@end:
	pla
	rts
.endproc

.proc serial_read ; () -> A: data, X: is_valid
	; is there any data?
	lda tx_head
	cmp tx_tail
	beq @invalid ; already caught up

	; retrieve
	ldx rx_tail
	lda rx_buffer, x
	inc rx_tail
	cmp #SERIAL::RX_RING_SIZE
	bne @continue
	
	; loop
	pha
	sec
	lda rx_tail
	sbc #SERIAL::RX_RING_SIZE
	sta rx_tail
	pla

	; are we still full?
@continue:
	

	; valid data
	ldx #$ff
	bra @end
@invalid:
	ldx #$00
@end:
	rts
.endproc
