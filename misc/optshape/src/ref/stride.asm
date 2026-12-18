; stride-store reference.
;
; stride = (src[0] & 7) + 1. Store 0 at dst, dst+stride, ... while
; the index stays below n. One sequence for both goals. The end
; pointer is dst+n, so the walk is general for any n and any
; alignment. A zero stride cannot happen: the mask-or-one is at least 1.

    INCLUDE "prologue.inc"

    pop de
    ld a, (hl)
    and 7
    inc a
    push af
    ld h, d
    ld l, e
    add hl, bc
    pop af
    ld c, a
st_loop:
    ld a, e
    sub l
    ld a, d
    sbc a, h
    jp nc, st_done
    xor a
    ld (de), a
    ld a, e
    add a, c
    ld e, a
    ld a, d
    adc a, 0
    ld d, a
    jp st_loop
st_done:

    INCLUDE "epilogue.inc"
