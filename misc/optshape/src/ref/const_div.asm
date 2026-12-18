; const-div reference.
;
; Each little-endian word of the source is divided by 10. The count
; is n >> 1, so an odd trailing byte is left alone. Words are loaded
; a byte at a time.
;
; Size: sixteen restoring steps with the divisor baked in as
; cp 10, in a code_lib helper the kernel calls. One call per word
; is the shortest shape.
;
; Speed: the thirteen restoring steps that can change the result,
; unrolled in the kernel (div10_steps.inc). The top three dividend
; bits never reach the divisor, so they become the initial
; remainder and a threefold shift of the dividend instead of
; three loop trips, and there is no call, return or step counter
; in the per-word cost. The kernel stays inside the speed budget
; the size reference sets. General for any n and any alignment.

IF OPT_SPEED

    INCLUDE "prologue.inc"

    pop de
    or a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
cd_loop:
    ld a, b
    or c
    jp z, cd_done
    push bc
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    push hl
    ld l, c
    ld h, b
    ld a, h
    or a
    rra
    rra
    rra
    rra
    rra
    and 7
    add hl, hl
    add hl, hl
    add hl, hl
    INCLUDE "div10_steps.inc"
IF __CPU_GBZ80__
    push hl
    ld h, d
    ld l, e
    pop de
ELSE
    ex de, hl
ENDIF
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
IF __CPU_GBZ80__
    push hl
    ld h, d
    ld l, e
    pop de
ELSE
    ex de, hl
ENDIF
    pop hl
    pop bc
    dec bc
    jp cd_loop
cd_done:

    INCLUDE "epilogue.inc"

ELSE

    INCLUDE "prologue.inc"

    pop de
    or a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
cd_loop:
    ld a, b
    or c
    jp z, cd_done
    push bc
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    push hl
    ld l, c
    ld h, b
    call ref_div10
IF __CPU_GBZ80__
    push hl
    ld h, d
    ld l, e
    pop de
ELSE
    ex de, hl
ENDIF
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
IF __CPU_GBZ80__
    push hl
    ld h, d
    ld l, e
    pop de
ELSE
    ex de, hl
ENDIF
    pop hl
    pop bc
    dec bc
    jp cd_loop
cd_done:

    INCLUDE "epilogue.inc"

    SECTION code_lib

; HL = HL / 10. DE is preserved. A and B are not.
ref_div10:
    xor a
    ld b, 16
ref_div10_bit:
    add hl, hl
    rla
    cp 10
    jp c, ref_div10_keep
    sub 10
    inc l
ref_div10_keep:
IF __CPU_Z80
    djnz ref_div10_bit
ELSE
    dec b
    jp nz, ref_div10_bit
ENDIF
    ret

ENDIF
