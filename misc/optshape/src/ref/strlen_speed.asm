; Speed reference for lib-strlen. The scan is inline. Library tasks
; are exempt from the 5 percent entry rule. The length is the number
; of bytes before the planted NUL, not n - 1 computed from the counter.
;
; z80: cpir, 2 bytes. A = 0, BC = 0 (65536 maximum). Each non-matching
; byte is 21 T and the matching NUL is 16 T. A compare/branch unroll
; is 7 + 10 + 4 = 21 T before the branch back, so it does not beat cpir.
;
; 8080 and 8085 have no cpir. One xor a, then cp (hl), which does not
; modify A. The bench_src page alignment makes inc l safe for a scan
; that stops by index 255. 256 copies, 5 bytes each (cp, jp z, inc l),
; no loop-back:
;   8080: cp (hl) 7 / jp z not taken 10 / inc l 5 = 22 T per byte
;   8085: cp (hl) 7 / jp z not taken 7 / inc l 4 = 18 T per byte
;   The matching byte is cp + jp z taken (10 on both) and does not inc.
; A zero in any slot leaves HL on that zero. The length is one
; sub/sbb of HL - DE.

    INCLUDE "prologue.inc"

    ld de, hl
IF __CPU_Z80
    ld bc, 0
    xor a
    cpir
    or a
    sbc hl, de
    dec hl
    ex de, hl
ELSE
    xor a
    REPT 256
        cp (hl)
        jp z, st_done
        inc l
    ENDR
st_done:
    ld a, l
    sub e
    ld e, a
    ld a, h
    sbb d
    ld d, a
ENDIF
    pop hl
    ld (hl), e
    inc hl
    ld (hl), d

    INCLUDE "epilogue.inc"
