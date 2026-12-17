; 32 binary32 additions. Left floats are src[0..127], right floats are
; src[128..255]. The harness has already forced every value positive
; with exponent 127, so the payload bytes are runtime and the add is
; a normal plus a normal.
;
; One sequence is both goals. It calls m32_fsadd_callee, which is the
; body of l_f32_add and of ___fsadd_callee: DEHL = right, the left
; operand sits under the return address, and the callee drops it.
; That library code is section code_fp_math32, so it is not part of
; __code_compiler_size. z80 needs l_neg_dehl from runtime.asm.
; 8080 and 8085 use their own math32 product and the same call.

    INCLUDE "prologue.inc"

    EXTERN m32_fsadd_callee

    pop de
    ld (fa_dst), de
    ld (fa_left), hl
    ld de, 128
    add hl, de
    ld (fa_right), hl
    ld a, 32
    ld (fa_count), a
fa_loop:
    ld hl, (fa_left)
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld (fa_left), hl
    push bc
    push de
    ld hl, (fa_right)
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld (fa_right), hl
    ld l, c
    ld h, b
    call m32_fsadd_callee
    ld c, l
    ld b, h
    ld hl, (fa_dst)
    ld (hl), c
    inc hl
    ld (hl), b
    inc hl
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
    ld (fa_dst), hl
    ld hl, fa_count
    dec (hl)
    jp nz, fa_loop

    INCLUDE "epilogue.inc"

    SECTION bss
fa_left:
    defs 2
fa_right:
    defs 2
fa_dst:
    defs 2
fa_count:
    defb 0
