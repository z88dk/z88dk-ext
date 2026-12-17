; Speed reference for lib-strlen: the scan is inline.
; Library tasks are exempt from the 5 percent entry rule. The call is
; not used; code_lib still provides _strlen for the size reference and
; for compiler kernels that emit the call.
;
; Per non-zero byte on z80 (the failing trip is the final or a / jp z):
;   ld a,(hl) 7 / or a 4 / jp z, 10 / inc hl 6 / inc de 6 / jp 10
;   = 43 T. The zero trip is ld a,(hl) / or a / jp z = 21 T.
; Seed 0x1357, n = 151, so the scan sees 150 non-zero bytes.
;   150*43 + 21 = 6471
; Measured ticks, remainder after that, kernel bytes:
;   z80 smallc and zsdcc: 6792, remainder 321, 41 bytes
;   8080 smallc:          6485 ticks, 41 bytes
;   8085 smallc:          6345 ticks, 41 bytes
;   z80 sdcccall(1):      6719 ticks, 30 bytes
; The remainder is the entry and the two stores.

    INCLUDE "prologue.inc"

    ld de, 0
st_loop:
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
