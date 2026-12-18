; indirect-call reference. The C calls through a table of eight
; functions. This file is that call devirtualised: a compare chain
; for size and a jump table for speed. A real call, or a memory
; accumulator, is slower and is not the reference.

    INCLUDE "prologue.inc"
    INCLUDE "op8.inc"
    INCLUDE "epilogue.inc"

IF OPT_SPEED
op_tab:
    defw op0
    defw op1
    defw op2
    defw op3
    defw op4
    defw op5
    defw op6
    defw op7
ENDIF
