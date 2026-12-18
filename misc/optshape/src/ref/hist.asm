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
; the source pointer across that add.

    INCLUDE "prologue.inc"

IF __CPU_GBZ80__
    pop de
IF OPT_SPEED
    ld a, b
    or c
    jr z, hist_gb_done
hist_gb:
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
    jr nz, hist_gb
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
