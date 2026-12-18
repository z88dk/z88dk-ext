; switch-op reference. See op8.inc. The speed table is in this
; section, after the return.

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
