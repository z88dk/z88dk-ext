; stride-store reference.
;
; stride = (src[0] & 7) + 1. Store 0 at dst, dst+stride, ... while
; the index stays below n. The end pointer is dst+n, so the walk
; is general for any n and any alignment. A zero stride cannot
; happen: the mask-or-one is at least 1.
;
; Size: the general end-pointer loop alone (49 bytes on z80
; smallc). It is the shortest correct sequence here.
;
; Speed: stride 1 is the walk the general loop spends its
; end-pointer compare and its sixteen-bit stride add on, so it
; gets its own counted loop (inc hl, dec bc, with n recovered as
; end - dst once at entry). Every other stride takes the general
; loop unchanged. The dispatch is one compare on a value already
; in a register; the fast path is never slower than the general
; loop by more than that compare, once.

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
IF OPT_SPEED
    dec a
    jp z, st_fast
ENDIF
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
IF OPT_SPEED
    jp st_after_fast
st_fast:
    ex de, hl
    ld a, e
    sub l
    ld c, a
    ld a, d
    sbc a, h
    ld b, a
    ld a, b
    or c
    jp z, st_after_fast
st_fast_loop:
    xor a
    ld (hl), a
    inc hl
    dec bc
    ld a, b
    or c
    jp nz, st_fast_loop
st_after_fast:
ENDIF

    INCLUDE "epilogue.inc"
