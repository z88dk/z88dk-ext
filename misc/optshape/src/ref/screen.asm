; Screen-copy reference. The z80 row uses ldir for both goals: 21 T per
; byte including the last byte, and 2 bytes of opcode. That is already the
; shortest and fastest documented z80 copy, so OPT_SPEED does not change it.
;
; 8080 and 8085 have no ldir. The size loop is the 10-byte byte copy:
;   ld a,(hl) 7 / ld (de),a 7 / inc hl 6 / inc de 6
;   dec bc    6 / ld a,b 4 / or c 4 / jp nz 10 = 45 T (8080: 48 T).
; The speed loop handles two bytes per trip:
;   (ld a,(hl) / ld (de),a / inc hl / inc de) x2 = 52 T
;   dec bc / dec bc / ld a,b / or c / jp nz = 30 T (8080: 29 T)
;   82 T per pair on z80/8085, 81 T on 8080, 25 bytes per pair.
;   An odd n first copies one byte (30 T, 6 bytes) and tests c&1 once.
;
; Screen-copy is an I/O task, so the 5 percent entry rule does not apply.
; Seed 0x1357, n = 183. Measured ticks and kernel bytes, both seeds pass:
;   z80 smallc/zsdcc: ldir 21*183 = 3843, measured 4129 (remainder 286),
;     27 bytes for both goals.
;   z80 sdcc1: 4056 ticks, 16 bytes for both goals.
;   8080 smallc: speed 7343 ticks, 51 bytes; size 9069 ticks, 35 bytes.
;   8085 smallc: speed 7803 ticks, 51 bytes; size 9441 ticks, 35 bytes.

    INCLUDE "prologue.inc"

    pop de
IF __CPU_Z80
    ; hl = src, de = dst, bc = n
    ldir
ELSE
IF OPT_SPEED
    ld a, c
    and 1
    jp z, sc_pair
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec bc
sc_pair:
sc_loop:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec bc
    dec bc
    ld a, b
    or c
    jp nz, sc_loop
ELSE
sc_size_loop:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec bc
    ld a, b
    or c
    jp nz, sc_size_loop
ENDIF
ENDIF

    INCLUDE "epilogue.inc"
