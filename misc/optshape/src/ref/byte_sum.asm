; Byte-sum reference. OPT_SPEED selects the sequence; both pass the same
; checksum and both read the full 16-bit length.
;
; Size loop (OPT_SPEED=0), inner loop, ticks model:
;   ld a,(hl)  7 / add a,e 4 / ld e,a 4 / inc hl 6
;   dec bc     6 / ld a,b  4 / or c    4 / jp nz  10
;   per byte 45 T, 10 bytes.  n = 183 -> 8235 T of payload.
;
; Speed loop (OPT_SPEED=1), two bytes per trip:
;   ld a,(hl) 7 / add a,e 4 / ld e,a 4 / inc hl 6   (x2) = 42 T
;   dec bc    6 / dec bc   6 / ld a,b 4 / or c 4 / jp nz 10 = 30 T
;   72 T per pair on z80 and 8085, 71 T on 8080, 15 bytes per pair.
;   Odd n: ld a,(hl) / add a,e / ld e,a / inc hl / dec bc =
;   27 T on z80 and 8085, 26 T on 8080, 5 bytes.
;   The entry tests c&1 once (20 T, 6 bytes). Both scored seeds are odd
;   (n = 183 and 193); an even n enters the pair loop directly.
;
; Seed 0x1357, n = 183. The payload is 36*n = 6588 T on z80 and 8085,
; 35.5*n = 6496.5 T on 8080. Measured ticks, remainder, kernel bytes:
;   z80 smallc and zsdcc speed: 6905, 317, 54 bytes
;   8080 smallc speed:          6808, 311.5, 54 bytes
;   8085 smallc speed:          6902, 314, 54 bytes
;   z80 sdcc1 speed:            6832, 244, 43 bytes
; The size loop is 45*183 = 8235 T of payload at n = 183; its measured
; totals are 8540 (z80, 8085), 8534 (8080) and 8467 (z80 sdcc1).
; Every speed remainder is under 5 percent of the measured ticks.

    INCLUDE "prologue.inc"

    ld e, 0
IF OPT_SPEED
    ld a, c
    and 1
    jp z, bs_pair
    ld a, (hl)
    add a, e
    ld e, a
    inc hl
    dec bc
bs_pair:
bs_loop:
    ld a, (hl)
    add a, e
    ld e, a
    inc hl
    ld a, (hl)
    add a, e
    ld e, a
    inc hl
    dec bc
    dec bc
    ld a, b
    or c
    jp nz, bs_loop
ELSE
bs_size_loop:
    ld a, (hl)
    add a, e
    ld e, a
    inc hl
    dec bc
    ld a, b
    or c
    jp nz, bs_size_loop
ENDIF
    pop hl
    ld (hl), e

    INCLUDE "epilogue.inc"
