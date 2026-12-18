; indirect-call reference. The C calls through a table of eight
; functions. This file is that call devirtualised: the switch-op
; compare chain for both goals (see op8.inc). A real call, or a
; memory accumulator, is slower and is not the reference.

    INCLUDE "prologue.inc"
    INCLUDE "op8.inc"
    INCLUDE "epilogue.inc"
