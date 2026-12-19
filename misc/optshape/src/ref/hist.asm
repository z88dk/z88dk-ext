; hist-rmw reference.
;
; The payload is inc (hl) at dst + (src[i] & 15). A load/add/store of
; the bin is legal and slower, so it is not the reference.
;
; Size: dst is page-aligned and the scored n fits in B. H is the page
; and L is the bin. This loop sets the budget. It is not general.
;
; Speed: DE keeps the destination base. The bin address is base plus
; the masked byte, for any n and any alignment. One push/pop holds
; the source pointer across that add. On gbz80 a zero high byte
; counts down in B alone (the wide path keeps the 16-bit count);
; both paths step the bin address with ld h,0 / add hl,de, so the
; fast path is general for any alignment too.

IF OPT_SPEED
    INCLUDE "prologue.inc"
ELSE
    ; The size loop counts the low byte in B (ld b,c below), so
    ; its entry is prologue_lo: no high-byte load.
    INCLUDE "prologue_lo.inc"
ENDIF

IF __CPU_GBZ80__
    pop de
IF OPT_SPEED
    ld a, b
    or c
    jr z, hist_gb_done
    ld a, b
    or a
    jr nz, hist_gb_wide
    ld b, c
hist_gb_fast:
    ld a, (hl+)
    and 15
    push hl
    ld l, a
    ld h, 0
    add hl, de
    inc (hl)
    pop hl
    djnz hist_gb_fast
    jr hist_gb_done
hist_gb_wide:
    ld a, (hl+)
    and 15
    push hl
    ld l, a
    ld h, 0
    add hl, de
    inc (hl)
    pop hl
    dec bc
    ld a, b
    or c
    jr nz, hist_gb_wide
hist_gb_done:
ELSE
    ld b, c
hist_gb_sz:
    ld a, (hl)
    inc hl
    and 15
    push hl
    ld l, a
    ld h, d
    inc (hl)
    pop hl
    djnz hist_gb_sz
ENDIF
ELSE
    pop de
IF OPT_SPEED
    ld a, b
    or c
    jp z, hist_done
hist_loop:
    ld a, (hl)
    inc hl
    and 15
    push hl
    ld l, a
    ld h, 0
    add hl, de
    inc (hl)
    pop hl
    dec bc
    ld a, b
    or c
    jp nz, hist_loop
hist_done:
ELSE
    ld b, c
hist_sz:
    ld a, (hl)
    inc hl
    and 15
    push hl
    ld l, a
    ld h, d
    inc (hl)
    pop hl
IF __CPU_Z80
    djnz hist_sz
ELSE
    dec b
    jp nz, hist_sz
ENDIF
ENDIF
ENDIF

    INCLUDE "epilogue.inc"
