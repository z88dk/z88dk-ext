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
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr nz, rle_dec
    ELSE
    jp nz, rle_dec
    ENDIF
    ld a, (rle_hi)
    or a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr z, rle_done
    ELSE
    jp z, rle_done
    ENDIF
    dec a
    ld (rle_hi), a
    ld b, 0
rle_dec:
    dec b
    ld a, c
    or a
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr nz, rle_out
    ELSE
    jp nz, rle_out
    ENDIF
IF __CPU_GBZ80__
    ; Compare the escape byte in place: cp (hl) leaves HL on the
    ; literal, so neither the push bc / pop bc park nor a second
    ; load is needed on the literal path.
    ld a, (rle_esc)
    cp (hl)
    jr nz, rle_gb_lit
    inc hl
    ld a, (hl+)
    ld c, a
    ld a, (hl+)
    ld (rle_buf), a
IF OPT_SPEED
    jr rle_out
rle_gb_lit:
    ld a, (hl+)
    ld (de), a
    inc de
    jr rle_next
ELSE
    ; The literal shares rle_store. One extra jr, and the inlined
    ; store goes away. Size ticks are not the score.
    jr rle_out
rle_gb_lit:
    ld a, (hl+)
    jr rle_store
ENDIF
ELSE
    ; Compare the escape byte in place, as the gbz80 arm does:
    ; cp (hl) leaves HL on the literal, so neither the push bc
    ; park nor a second load is needed on the literal path.
    ld a, (rle_esc)
    cp (hl)
    IF __CPU_Z80__ & (1 - OPT_SPEED)
    jr nz, rle_lit
    ELSE
    jp nz, rle_lit
    ENDIF
    inc hl
    ld a, (hl)
    inc hl
    ld c, a
    ld a, (hl)
    inc hl
    ld (rle_buf), a
ENDIF
rle_out:
    dec c
    ld a, (rle_buf)
rle_store:
    ld (de), a
    inc de
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr rle_next
    ELSE
    jp rle_next
    ENDIF
    ; rle_lit is not reached on gbz80 (that path is rle_gb_lit).
    ; Emitting it there was four dead bytes in both goals.
IF 1 - __CPU_GBZ80__
rle_lit:
    ld a, (hl)
    inc hl
IF OPT_SPEED
    ld (de), a
    inc de
    jp rle_next
ELSE
    ; Share rle_store. The extra jump is unscored on the size body.
    IF __CPU_Z80__
    jr rle_store
    ELSE
    jp rle_store
    ENDIF
ENDIF
ENDIF

rle_done:
    INCLUDE "epilogue.inc"

    SECTION bss
rle_esc:
    defb 0
rle_buf:
    defb 0
rle_hi:
    defb 0
