; 32 binary32 divisions. Left floats are src[0..127], right floats
; are src[128..255]. The harness forces exponent 127, so the divisor
; is not zero. One sequence is both goals. m32_fsdiv_callee is the
; body of l_f32_div and of ___fsdiv_callee: DEHL = divisor, the
; dividend sits under the return address, and the callee drops it.
; The routine is section code_fp_math32, not part of the kernel size.
; 8080 and 8085 link their own math32 product and use this same call.

    INCLUDE "prologue.inc"

    EXTERN m32_fsdiv_callee

    pop de
    ld (fd_dst), de
    ld (fd_left), hl
    ld de, 128
    add hl, de
    ld (fd_right), hl
    ld a, 32
    ld (fd_count), a
fd_loop:
    ld hl, (fd_left)
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld (fd_left), hl
    push bc
    push de
    ld hl, (fd_right)
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld (fd_right), hl
    ld l, c
    ld h, b
    call m32_fsdiv_callee
    ld c, l
    ld b, h
    ld hl, (fd_dst)
    ld (hl), c
    inc hl
    ld (hl), b
    inc hl
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
    ld (fd_dst), hl
    ld hl, fd_count
    dec (hl)
    jp nz, fd_loop

    INCLUDE "epilogue.inc"

    SECTION bss
fd_left:
    defs 2
fd_right:
    defs 2
fd_dst:
    defs 2
fd_count:
    defb 0
