; RLE reference. One sequence serves both goals. The body is
; cvu_get_rle: if left != 0, emit the buffered byte; otherwise read
; a literal, or an escape plus a count plus a value. The escape byte
; is src[0], loaded at run time. The input function is inlined; the
; C source keeps the function pointer.
;
; spth's Coleco IY routine is three indirect input calls and
; dec (iy+3). Translated and called n times on this stream (seed
; 0x1357, n = 247, both seeds match): 103257 T / 176 bytes smallc and
; zsdcc, 103210 T / 170 bytes sdcc1. The walker is 76 bytes and the
; input helper is 10. This file is 30434 T / 75 bytes on z80 smallc
; and zsdcc, 32130 / 75 on 8080, 29236 / 70 on 8085, 30387 / 69 on
; sdcc1. 8080 and 8085 have no IY form. The IY kernel is slower and
; larger, so this sequence stays the reference for both goals.

    INCLUDE "prologue.inc"

    ld a, (hl)
    ld (rle_esc), a
    inc l
    ld a, c
    ld b, a
    ld c, 0
    pop de

rle_loop:
    ld a, b
    or a
    jp z, rle_done
    dec b
    ld a, c
    or a
    jp nz, rle_out
    ld a, (hl)
    inc l
    push bc
    ld b, a
    ld a, (rle_esc)
    cp b
    ld a, b
    pop bc
    jp nz, rle_lit
    ld a, (hl)
    inc l
    ld c, a
    ld a, (hl)
    inc l
    ld (rle_buf), a
rle_out:
    dec c
    ld a, (rle_buf)
    ld (de), a
    inc e
    jp rle_loop
rle_lit:
    ld (de), a
    inc e
    jp rle_loop

rle_done:
    INCLUDE "epilogue.inc"

    SECTION bss
rle_esc:
    defb 0
rle_buf:
    defb 0
