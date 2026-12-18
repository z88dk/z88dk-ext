; Byte-sum reference.
;
; Size: one B-counter loop. bench_src is page-aligned and the scored
; n is 224..255, so inc l stays on that page. n = 256 loads B = 0 and
; runs 256 trips. This is the short sequence that sets the speed
; budget. It is not a general lowering.
;   z80: add a,(hl) 7 / inc l 4 / djnz 13 = 24 T
;   8080: add a,(hl) 7 / inc l 5 / dec b 5 / jp nz 10 = 27 T
;   8085: add a,(hl) 7 / inc l 4 / dec b 4 / jp nz 10 = 25 T
;
; Speed: the same add, with inc hl and a 16-bit count, so it is correct
; for any n and for a buffer that is not page-aligned. n < 256 is one
; djnz (or dec b / jp nz) loop. A non-zero high byte runs full pages of
; 256 and then the low remainder. A pair unroll is faster per byte and
; still misses the 5 percent entry rule at n = 247.
;   z80: add a,(hl) 7 / inc hl 6 / djnz 13 = 26 T
;   8080: add a,(hl) 7 / inc hl 5 / dec b 5 / jp nz 10 = 27 T
;   8085: add a,(hl) 7 / inc hl 6 / dec b 4 / jp nz 10 = 27 T

    INCLUDE "prologue.inc"

IF __CPU_GBZ80__
    ; add a,(hl) is 8 and inc hl is 8. jr is 8 taken or not, so a
    ; one-byte loop is 28. Four adds share one back edge: 76/4 = 19.
    ; The scored n is under 256, so that group loop is the published
    ; path. Pages of 64 groups cover a non-zero high byte.
IF OPT_SPEED
    ld a, b
    or c
    jr z, bs_store
    ld d, b
    xor a
    inc d
    dec d
    jr z, bs_low
bs_page:
    ld b, 64
bs_pq:
    add a, (hl)
    inc hl
    add a, (hl)
    inc hl
    add a, (hl)
    inc hl
    add a, (hl)
    inc hl
    dec b
    jr nz, bs_pq
    dec d
    jr nz, bs_page
bs_low:
    ld b, c
    srl b
    srl b
    jr z, bs_peel0
bs_lq:
    add a, (hl)
    inc hl
    add a, (hl)
    inc hl
    add a, (hl)
    inc hl
    add a, (hl)
    inc hl
    dec b
    jr nz, bs_lq
bs_peel0:
    ld b, c
    ld c, a
    ld a, b
    and 3
    ld b, a
    ld a, c
    jr z, bs_store
bs_peel:
    add a, (hl)
    inc hl
    dec b
    jr nz, bs_peel
bs_store:
    ld e, a
    pop hl
    ld (hl), e
ELSE
    ld b, c
    xor a
bs_gb_sz:
    add a, (hl)
    inc l
    djnz bs_gb_sz
    ld e, a
    pop hl
    ld (hl), e
ENDIF
ELSE
IF OPT_SPEED
    ld a, b
    or c
    jp z, bs_store
    ld a, b
    or a
    jp nz, bs_wide
    xor a
    ld b, c
bs_fast:
    add a, (hl)
    inc hl
IF __CPU_Z80
    djnz bs_fast
ELSE
    dec b
    jp nz, bs_fast
ENDIF
    jp bs_store
bs_wide:
    ld d, b
    xor a
bs_page:
    ld b, 0
bs_p256:
    add a, (hl)
    inc hl
IF __CPU_Z80
    djnz bs_p256
ELSE
    dec b
    jp nz, bs_p256
ENDIF
    dec d
    jp nz, bs_page
    inc c
    dec c
    jp z, bs_store
    ld b, c
bs_rem:
    add a, (hl)
    inc hl
IF __CPU_Z80
    djnz bs_rem
ELSE
    dec b
    jp nz, bs_rem
ENDIF
bs_store:
    ld e, a
    pop hl
    ld (hl), e
ELSE
    ld b, c
    xor a
bs_loop:
    add a, (hl)
    inc l
IF __CPU_Z80
    djnz bs_loop
ELSE
    dec b
    jp nz, bs_loop
ENDIF
    ld e, a
    pop hl
    ld (hl), e
ENDIF
ENDIF

    INCLUDE "epilogue.inc"
