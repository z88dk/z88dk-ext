; Speed reference for lib-strlen: the scan is inline. This file is
; assembled for the speed goal only; strlen_size.asm is the call
; reference. Library tasks are exempt from the 5 percent entry rule.
; code_lib still provides _strlen for the size reference and for
; compiler kernels that emit the call.
;
; z80: cpir scans for the zero byte. A = 0, BC = 0 (a 65536 maximum
; scan, so the length is not capped by the counter width), HL = src.
; cpir stops with HL one past the zero. The length is HL - src - 1
; (sbc hl,de after ld de,hl saved the start, then dec hl). Measured
; slope 21 T per scanned byte.
;
; 8080 and 8085 have no cpir and no block compare. The scan keeps
; the start pointer in DE and HL walks to the zero, so no per-byte
; counter increment is needed; the length is the pointer difference
; (8-bit sub / sbb, which those CPUs have, computed once at the end).
; Four scanned bytes per trip share one jp back:
;   measured slope 114 T per quad on 8080, 106 T per quad on 8085.
; A zero in any slot of the quad leaves DE counting exactly the
; non-zero bytes before it (HL points at the zero).
;
; Seed 0x1357 gives n = 247, so the scan sees 246 non-zero bytes.
; Measured ticks and kernel bytes, both seeds pass:
;   z80 smallc and zsdcc: 5544, 41 bytes (cpir scan about
;     5182 T, remainder about 362)
;   z80 sdcc1:            5471, 30 bytes
;   8080 smallc:          7369, 63 bytes (61 full quads at the
;     114 T slope plus the shared zero trip, remainder about 342)
;   8085 smallc:          6881, 63 bytes (106 T quad slope)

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
st_loop:
    ld a, (hl)
    or a
    jp z, st_done
    inc hl
    ld a, (hl)
    or a
    jp z, st_done
    inc hl
    ld a, (hl)
    or a
    jp z, st_done
    inc hl
    ld a, (hl)
    or a
    jp z, st_done
    inc hl
    jp st_loop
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
