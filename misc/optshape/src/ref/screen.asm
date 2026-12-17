; Screen-copy reference. The z80 row uses ldir for both goals: 21 T per
; byte including the last byte, and 2 bytes of opcode. That is already
; the shortest and fastest documented z80 copy, so OPT_SPEED does not
; change it.
;
; 8080 and 8085 have no ldir and no djnz.
;
; Size loop (OPT_SPEED=0), one byte per trip with B as the counter:
;   ld a,(hl) 7 / ld (de),a 7 / inc hl / inc de / dec b / jp nz
;   measured slope 39 T per byte on 8080, 40 T on 8085.
; Speed loop (OPT_SPEED=1), four bytes per trip with B as the trip
; counter (dec b / jp nz close):
;   measured slope 111 T per quad on 8080, 118 T per quad on 8085.
;   A leading remainder of n mod 4 bytes is copied first by a short
;   test loop, then BC is shifted right by two (high byte first, so
;   n = 256, BC = 0x0100, becomes 64 quads). The low byte becomes the
;   quad counter. A zero quad count (n < 4 after the remainder)
;   exits through the guard.
;
; Length domain: the counters are the low byte of n (256 loads 0 and
; runs 256 trips). n = 0 is outside the scored domain (proposal
; 64..256, this harness 224..255) for the size loop; the speed loop
; guard handles n < 4 and n = 0 after the remainder test.
;
; Screen-copy is an I/O task, so the 5 percent entry rule does not
; apply. Seed 0x1357 gives n = 247, both seeds pass. Measured ticks
; and kernel bytes, speed then size:
;   z80 smallc and zsdcc: ldir 5473 (21 * 247 = 5187, remainder 286),
;     27 bytes for both goals; z80 sdcc1: 5400, 16 bytes, both goals
;   8080 smallc: speed 7355 / 78 bytes, size 9923 / 34 bytes
;   8085 smallc: speed 7773 / 78 bytes, size 10175 / 34 bytes

    INCLUDE "prologue.inc"

    pop de
IF __CPU_Z80
    ; hl = src, de = dst, bc = n
    ldir
ELSE
IF OPT_SPEED
sc_remtest:
    ld a, c
    and 3
    or a
    jp z, sc_qsetup
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec bc
    jp sc_remtest
sc_qsetup:
    ; Logical BC >>= 2. Shift the high byte first and clear carry
    ; before the second pass so bit 0 of C does not enter B.
    or a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
    or a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
    ld b, c
    ld a, b
    or a
    jp z, sc_done
sc_loop:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec b
    jp nz, sc_loop
sc_done:
ELSE
    ld b, c
sc_size_loop:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec b
    jp nz, sc_size_loop
ENDIF
ENDIF

    INCLUDE "epilogue.inc"
