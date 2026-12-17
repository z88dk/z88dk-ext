; Speed reference for lib-strlen: the scan is inline. This file is only
; assembled for the speed goal; strlen_size.asm is the call reference.
; Library tasks are exempt from the 5 percent entry rule. code_lib still
; provides _strlen for the size reference and for compiler kernels that
; emit the call.
;
; Per non-zero byte in the original single scan (z80):
;   ld a,(hl) 7 / or a 4 / jp z 10 / inc hl 6 / inc de 6 / jp 10 = 43 T.
; The speed scan takes two bytes per trip:
;   (ld a,(hl) / or a / jp z / inc hl / inc de) x2 = 66 T, plus jp = 76 T
;   for two non-zero bytes (38 T per byte). The zero trip is
;   ld a,(hl) / or a / jp z = 21 T and is shared by both exit paths:
;   a zero in either slot of the pair leaves DE counting exactly the
;   non-zero bytes before it.
; Seed 0x1357, n = 183, so the scan sees 182 non-zero bytes (even).
;   91*76 + 21 = 6937 T of scan.
; Measured ticks, remainder after the scan, and kernel bytes (both seeds
; pass), seed 0x1357:
;   z80 smallc and zsdcc: 7258, 321, 48 bytes
;   8080 smallc:          6887, remainder under the 6937 T scan, 48 bytes
;   8085 smallc:          6715, 48 bytes
;   z80 sdcc1:            7185, 37 bytes
; The size reference calls _strlen: 8255 ticks / 22 bytes on z80 smallc,
; 7886 / 22 on 8080, 7715 / 22 on 8085, 8122 / 20 on z80 sdcc1.

    INCLUDE "prologue.inc"

    ld de, 0
st_loop:
    ld a, (hl)
    or a
    jp z, st_done
    inc hl
    inc de
    ld a, (hl)
    or a
    jp z, st_done
    inc hl
    inc de
    jp st_loop
st_done:
    pop hl
    ld (hl), e
    inc hl
    ld (hl), d

    INCLUDE "epilogue.inc"
