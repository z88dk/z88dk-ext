; Screen-copy reference.
; z80 speed and size: ldir. ticks charges 21 T per byte, including the
; last byte (not 16). 2 bytes of opcode.
; 8080 and 8085 have no ldir, so they use the byte loop. The 8085
; row is that same loop. Its measured ticks are higher than 8080.
; Both goals share the sequence: it is the short form and the fast form.
;
; Seed 0x1357, n = 151. z80 ldir cost is 21*151 = 3171.
; Measured ticks, remainder after that loop cost, kernel bytes:
;   z80 smallc and zsdcc: 3457, remainder 286, 27 bytes
;   z80 sdcccall(1):      3384, remainder 213, 16 bytes
; 8080 and 8085 measured totals (this loop, no separate T claim):
;   8080 smallc: 7533 ticks, 35 bytes
;   8085 smallc: 7841 ticks, 35 bytes
; Screen-copy is an I/O task. The 5 percent entry rule is for compute.

    INCLUDE "prologue.inc"

    pop de
IF __CPU_Z80
    ; hl = src, de = dst, bc = n
    ldir
ELSE
sc_loop:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec bc
    ld a, b
    or c
    jp nz, sc_loop
ENDIF

    INCLUDE "epilogue.inc"
