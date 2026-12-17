; Byte-sum reference. One B-counter loop serves both goals: it is the
; shortest correct loop found and, inside the scored length domain,
; also the fastest loop that keeps the 5 percent entry rule (see the
; rejected pair and quad B-counter loops in REPORT.md).
;
; Loop, ticks model (measured slopes at seed 0x1357):
;   add a,(hl) 7 / inc hl 6 / djnz 13 taken = 26 T per byte on z80
;   8080: 27 T per byte, 8085: 27 T per byte (dec b / jp nz close)
; The last trip is cheaper (djnz not taken). A holds the wrapping sum
; for the whole loop; no per-trip save is needed because the B counter
; test (djnz, or dec b / jp nz) does not touch A.
;
; Length domain: B is loaded from the low byte of n, so the loop runs
; 1..256 trips (n = 256 loads B = 0 and djnz / dec b wrap to 256
; trips). n = 0 is outside the scored domain (the proposal range is
; 64..256 and this harness produces 224..255) and is not handled.
; A guarded variant was measured at the same kernel bytes on z80 and
; larger on 8080/8085, so neither goal pays for the guard.
;
; Seed 0x1357 gives n = 247. Effective payload is 26 * 247 = 6422 T
; on z80 and 27 * 247 = 6669 T on 8080 and 8085 (the script
; LOOP_COST, absorbing the cheaper last trip). Measured ticks,
; remainder (measured minus effective payload), kernel bytes, both
; seeds pass:
;   z80 smallc and zsdcc: 6727, remainder 305 (4.5%), 33 bytes
;   8080 smallc:          6975, remainder 306 (4.4%), 35 bytes
;   8085 smallc:          6979, remainder 310 (4.4%), 35 bytes
;   z80 sdcc1:            6654, remainder 232 (3.5%), 22 bytes
; Speed and size use this same sequence, so both rows read the same.

    INCLUDE "prologue.inc"

    ld b, c
    xor a
bs_loop:
    add a, (hl)
    inc hl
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
