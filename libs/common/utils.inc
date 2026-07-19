.ifndef UTILS_INC
UTILS_INC = 1

.scope MASK
	LOW_NIBBLE = %00001111
	HIGH_NIBBLE = %11110000
.endscope

.macro NIBBLE_HIGH_TO_LOW ; modifies A
	lsr
	lsr
	lsr
	lsr
.endmacro

.endif ; UTILS_INC
