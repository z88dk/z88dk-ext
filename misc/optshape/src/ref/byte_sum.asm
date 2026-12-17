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

    INCLUDE "epilogue.inc"
