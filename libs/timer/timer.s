.setcpu "65C02"

TIMER_S = 1
.include "timer.inc"
.include "../common/via.inc"

; Public
.export timer_init
.export timer_update
.export timer_register
.export timer_unregister
.export timer_irq

.segment "ZEROPAGE"
timer_cb_ptr: .res 2
timer_interval_ptr: .res 2
timer_ticks: .res 2
timer_elapsed: .res 2
.exportzp timer_cb_ptr
.exportzp timer_interval_ptr
.exportzp timer_ticks

.segment "BSS"
timer_data_start:
timer_cb_lo: .res TIMER::MAX_TASKS ; callback address low bytes
timer_cb_hi: .res TIMER::MAX_TASKS ; callback address high bytes
timer_interval: .res TIMER::MAX_TASKS * 2 ; 2-byte intervals (max 10 min)
timer_last: .res TIMER::MAX_TASKS * 2 ; 2-byte last-fired ticks
timer_flags: .res TIMER::MAX_TASKS ; bit 0 = active, bit 1 = repeat, bit 2 = registered
timer_data_end:

.segment "MAIN"
.proc timer_init
	pha
	phx

	; fill with $00
	lda #$00
	sta timer_ticks
	sta timer_ticks + 1
	ldx #(timer_data_end - timer_data_start - 1)
@loop:
	sta timer_data_start, x
	dex
	bpl @loop ; do 0, stop if past 0

	; start hardware
	lda #VIA::TIMER_CMD::LOOP
	sta VIA::ACR
	; trigger every 10 ms
	lda #$0e
	sta VIA::T1CL
	lda #$27
	sta VIA::T1CH
	; enable interrupts
	lda #(VIA::IER_CMD::SET | VIA::IER_CMD::TIMER1)
	sta VIA::IER

	plx
	pla
	rts
.endproc

.proc timer_update
	pha
	phx
	phy
	
	ldx #(TIMER::MAX_TASKS - 1)
@loop:
	; check if active
	lda timer_flags, x
	bit #TIMER::FLAG::ACTIVE
	beq @next

	; y tracks 2-byte offsets
	txa
	asl
	tay ; y is now x * 2

	; get elapsed time
	sec
	lda timer_ticks
	sbc timer_last, y
	sta timer_elapsed
	lda timer_ticks + 1
	sbc timer_last + 1, y
	sta timer_elapsed + 1

	; check elapsed >= interval
	sec
	lda timer_elapsed
	sbc timer_interval, y
	lda timer_elapsed + 1
	sbc timer_interval + 1, y
	bcc @next ; not ready
	
	; timer complete
	lda timer_cb_lo, x
	sta timer_cb_ptr
	lda timer_cb_hi, x
	sta timer_cb_ptr + 1
	jsr @call_cb

	; is this timer looped?
	lda timer_flags, x
	bit #TIMER::FLAG::LOOP
	beq @once ; one-shot
	; looping, store current time as last-fired
	lda timer_ticks
	sta timer_last, y
	lda timer_ticks + 1
	sta timer_last + 1, y
	bra @next

@once:
	; deactivate
	eor #TIMER::FLAG::ACTIVE
	sta timer_flags, x

@next:
	dex
	bpl @loop

	ply
	plx
	pla
	rts
@call_cb:
	jmp (timer_cb_ptr)
.endproc

; Note: timer callbacks MUST preserve X, Y
.proc timer_register ; modifies X, Y. (A: timer_flags, X: cb_lo, Y: cb_hi, <timer_interval_ptr>: interval) -> A: task_id
	pha ; preserve flags for later

	; save cb_ptr for later
	txa
	sta timer_cb_ptr
	tya
	sta timer_cb_ptr + 1

	ldx #(TIMER::MAX_TASKS - 1)
@loop:
	; check if already registered
	lda timer_flags, x
	bmi @next

	; y tracks 2-byte offsets
	txa
	asl
	tay ; y is now x * 2

	; set callback address
	lda timer_cb_ptr
	sta timer_cb_lo, x
	lda timer_cb_ptr + 1
	sta timer_cb_hi, x

	; set timer interval
	lda timer_interval_ptr
	sta timer_interval, y
	lda timer_interval_ptr + 1
	sta timer_interval + 1, y

	; set flags
	pla ; flags from earlier
	ora #TIMER::FLAG::REGISTERED
	sta timer_flags, x

	; is active flag set?
	bit #TIMER::FLAG::ACTIVE
	beq @end ; active flag is clear

	; set timer_last
	lda timer_ticks
	sta timer_last, y
	lda timer_ticks + 1
	sta timer_last + 1, y
	bra @end
	
@next:
	dex
	bpl @loop

	; all were already registered
	pla
	ldx #$ff

@end:
	txa
	rts
.endproc

.proc timer_unregister ; modifies A. (A: task_id)
	; is the id valid?
	cmp #TIMER::MAX_TASKS
	bcs @end

	; unregister (and deactivate)
	phy
	tay
	lda #$00
	sta timer_flags, y
	ply

@end:
	rts
.endproc

.proc timer_irq ; modifies A.
	; check if its us
	lda VIA::IFR
	and #VIA::IFR_FLAG::TIMER1
	beq @end

	; clear irq
	bit VIA::T1CL

	; inc ticks
	inc timer_ticks
	bne @end
	inc timer_ticks + 1
@end:
	rts
.endproc

