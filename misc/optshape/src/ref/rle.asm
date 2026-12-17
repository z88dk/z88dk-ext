; RLE reference. One sequence serves both goals. The body is
; cvu_get_rle: if left != 0, emit the buffered byte; otherwise read
; a literal, or an escape plus a count plus a value. The escape byte
; is src[0], loaded at run time. The input function is inlined; the
; C source keeps the function pointer.
;
; Pointers step with inc hl and inc de, so the stream and the output
; may cross a page. The output count is the full 16-bit n. A low byte
; of 0 with a non-zero high byte runs 256 trips and then the next page.
;
; spth's Coleco IY routine is three indirect input calls and
; dec (iy+3). It was slower and larger than this sequence, and 8080
; and 8085 have no IY form.

    INCLUDE "prologue.inc"

    ld a, (hl)
    ld (rle_esc), a
    inc hl
    ld a, b
    ld (rle_hi), a
    ld b, c
    ld c, 0
    pop de

rle_next:
    ld a, b
    or a
    jp nz, rle_dec
    ld a, (rle_hi)
    or a
    jp z, rle_done
    dec a
    ld (rle_hi), a
    ld b, 0
rle_dec:
    dec b
    ld a, c
    or a
    jp nz, rle_out
    ld a, (hl)
    inc hl
    push bc
    ld b, a
    ld a, (rle_esc)
    cp b
    ld a, b
    pop bc
    jp nz, rle_lit
    ld a, (hl)
    inc hl
    ld c, a
    ld a, (hl)
    inc hl
    ld (rle_buf), a
rle_out:
    dec c
    ld a, (rle_buf)
    ld (de), a
    inc de
    jp rle_next
rle_lit:
    ld (de), a
    inc de
    jp rle_next

rle_done:
    INCLUDE "epilogue.inc"

    SECTION bss
rle_esc:
    defb 0
rle_buf:
    defb 0
rle_hi:
    defb 0
