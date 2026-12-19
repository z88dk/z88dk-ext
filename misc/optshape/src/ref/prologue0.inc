; Entry variant for bodies that never read n (lib-strlen speed
; scans to the planted NUL, and the float tasks run a fixed 32
; iterations). On exit: HL = src and the destination pointer is
; one stack slot above the return address, as in prologue.inc,
; but n is not loaded at all. sdcccall(1) keeps the stacked
; length in place for the epilogue to pop.

    SECTION code_compiler
    PUBLIC _kernel

IF ABI_SMALLC
IF __CPU_GBZ80__
_kernel:
    ld hl, sp+2
    inc hl
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl+)
    ld h, (hl)
    ld l, a
    push hl
    ld h, d
    ld l, e
ELSE
IF __CPU_8085__
_kernel:
    ld de, sp+4
    ld hl, (de)
    push hl
    ld de, sp+8
    ld hl, (de)
    ex (sp), hl
ELSE
_kernel:
    ld hl, 2
    add hl, sp
    inc hl
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    push hl
    ex de, hl
ENDIF
ENDIF
ENDIF

IF ABI_ZSDCC
IF __CPU_GBZ80__
_kernel:
    ld hl, sp+2
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl+)
    push de
    ld d, (hl)
    ld e, a
    ld h, d
    ld l, e
ELSE
_kernel:
    ld hl, 2
    add hl, sp
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl)
    inc hl
    push de
    ld d, (hl)
    ld e, a
    ex de, hl
ENDIF
ENDIF

IF ABI_SDCC1
_kernel:
    push hl
    push de
    pop hl
ENDIF
