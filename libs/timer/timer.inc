.ifndef TIMER_INC
TIMER_INC = 1

.scope TIMER
	MAX_TASKS = 16 ; max concurrent timer tasks
	; flags
	.scope FLAG
		ACTIVE = %00000001
		LOOP = %00000010
		REGISTERED = %10000000
	.endscope
.endscope

.macro TIMER_REGISTER_LOOP callback, interval ; () -> A: task_id
	phx
	phy
	
	; set callback
	ldx #<callback
	ldy #>callback

	; set interval
	lda #<interval
	sta timer_interval_ptr
	lda #>interval
	sta timer_interval_ptr + 1

	; set flags
	lda #(TIMER::FLAG::ACTIVE | TIMER::FLAG::LOOP)
	jsr timer_register

	ply
	plx
.endmacro

.macro TIMER_REGISTER_ONCE callback, interval
	phx
	phy
	
	; set callback
	ldx #<callback
	ldy #>callback

	; set interval
	lda #<interval
	sta timer_interval_ptr
	lda #>interval
	sta timer_interval_ptr + 1

	; set flags
	lda #(TIMER::FLAG::ACTIVE)
	jsr timer_register

	ply
	plx
.endmacro

; imports
.ifndef TIMER_S
.import timer_init
.import timer_update
.import timer_register
.import timer_unregister
.import timer_irq

.importzp timer_cb_ptr
.importzp timer_interval_ptr
.importzp timer_ticks
.endif ; TIMER_S

.endif ; TIMER_INC
