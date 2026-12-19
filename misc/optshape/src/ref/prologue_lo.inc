; Entry variant for size bodies that need only the low byte of n.
; On exit: HL = src, C = n & 255, and the destination pointer is
; one stack slot above the return address, as in prologue.inc.
; The high byte of n is not loaded (the size loops count down
; the low byte on the scored page, and the speed bodies and the
; wide-count tasks keep the full prologue.inc). sdcccall(1)
; loads C from the stacked length; DE is not set on that path
; (the caller data is in HL/DE on entry and the size bodies
; pop the saved destination themselves), unlike prologue.inc.

    SECTION code_compiler
    PUBLIC _kernel

IF ABI_SMALLC
IF __CPU_GBZ80__
_kernel:
    ld hl, sp+2
    ld c, (hl)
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
    ld de, sp+2
    ld a, (de)
    ld c, a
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
    ld c, (hl)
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
    inc hl
    ld c, (hl)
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
    inc hl
    ld c, (hl)
    ex de, hl
ENDIF
ENDIF

IF ABI_SDCC1
_kernel:
    push hl
    ld hl, 4
    add hl, sp
    ld c, (hl)
    ex de, hl
ENDIF
