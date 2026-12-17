; Byte-sum reference. One B-counter loop serves both goals. It is the
; shortest correct loop found and, inside the scored length domain,
; the fastest loop that keeps the 5 percent entry rule.
;
; Loop, ticks model. bench_src is page-aligned, and n is 1..256, so
; inc l stays on that page (the last inc may wrap, and the loop stops
; before another read). 6 bytes on z80, 8 bytes on 8080 and 8085:
;   add a,(hl) 7 / inc l 4 / djnz 13 taken = 24 T per byte on z80
;   8080: add a,(hl) 7 / inc l 5 / dec b 5 / jp nz 10 = 27 T
;   8085: add a,(hl) 7 / inc l 4 / dec b 4 / jp nz 10 taken = 25 T
; The last trip is cheaper (djnz not taken is 8; jp nz not taken is
; 10 on 8080 and 7 on 8085). A holds the wrapping sum for the whole
; loop; the counter test does not touch A.
;
; Length domain: B is loaded from the low byte of n, so the loop runs
; 1..256 trips (n = 256 loads B = 0 and the counter wraps to 256).
; n = 0 is the same bit pattern in C and is not handled. The proposal
; range is 64..256 and this harness produces 224..255.
;
; Pair and quad loops are faster per byte and still miss 5 percent at
; n = 247. See REPORT.md.

    INCLUDE "prologue.inc"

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

    INCLUDE "epilogue.inc"
