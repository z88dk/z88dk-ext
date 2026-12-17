; Speed and size reference for byte-sum.
; The short loop is also the fast one on 8080, 8085 and z80, so both
; goals use this sequence.
;
; Inner loop, ticks model (measured on z88dk-ticks for 8080, 8085, z80):
;   ld a,(hl)  7
;   add a,e    4
;   ld e,a     4
;   inc hl     6
;   dec bc     6
;   ld a,b     4
;   or c       4
;   jp nz      10
;   per byte   45 T, 12 bytes
; The taken and untaken jp nz are both 10 in this ticks model, so the
; last trip costs 45 as well. Entry and exit sit outside this loop.
; Seed 0x1357 gives n = 151, so the loop is 45*151 = 6795.
; Measured ticks, remainder (ticks - 6795), kernel bytes:
;   z80 smallc and zsdcc: 7100, remainder 305, 38 bytes
;   8080 smallc:          7094, remainder 299, 38 bytes
;   8085 smallc:          7100, remainder 305, 38 bytes
;   z80 sdcccall(1):      7027, remainder 232, 27 bytes
; Each remainder is under 5 percent of the measured ticks.

    INCLUDE "prologue.inc"

    ld e, 0
bs_loop:
    ld a, (hl)
    add a, e
    ld e, a
    inc hl
    dec bc
    ld a, b
    or c
    jp nz, bs_loop
    pop hl
    ld (hl), e

    INCLUDE "epilogue.inc"
