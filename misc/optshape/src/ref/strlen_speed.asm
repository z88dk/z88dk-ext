; Speed reference for lib-strlen. The scan is inline. Library tasks
; are exempt from the 5 percent entry rule. The length is the number
; of bytes before the planted NUL, not n - 1 computed from the counter.
;
; z80: cpir, 2 bytes. A = 0, BC = 0 (65536 maximum). Each non-matching
; byte is 21 T and the matching NUL is 16 T. A compare/branch unroll
; does not beat that, and cpir has no page-alignment assumption.
;
; 8080 and 8085 have no cpir. Ten compares per trip, each
; cp (hl) / jp z / inc hl, then jp back. The matching compare does
; not increment. Ten is the widest unroll inside the budget on
; both CPUs (8080: 83 of 88 bytes from its 22-byte size reference;
; 8085: 75 of 79 from its 15-byte reference; twelve compares are
; 93 and 85 bytes). The entry is prologue0 (no load of n, which
; this scan never reads). A 256-long straight chain does not fit
; either, and inc l would wrap a page.
;   8080 continuing byte: cp (hl) 7 / jp z 10 / inc hl 5 = 22 T,
;   plus one jp per ten bytes.
;   8085: cp (hl) 7 / jp z 7 / inc hl 6 = 20 T, plus that jp.

IF __CPU_GBZ80__
    ; n is not an argument of the scan. Skip the shared prologue so
    ; the entry does not load it. ticks prices a conditional jr
    ; at a flat 8 on gbz80, taken or not, so unrolling the compare
    ; cannot cut the per-byte cost: ld a,(hl+) / or a / jr nz is
    ; the whole loop either way.
    SECTION code_compiler
    PUBLIC _kernel
_kernel:
    ld hl, sp+4
    ld a, (hl+)
    ld h, (hl)
    ld l, a
    ld d, h
    ld e, l
st_gb:
    ld a, (hl+)
    or a
    jr nz, st_gb
    dec hl
    ld a, l
    sub e
    ld l, a
    ld a, h
    sbc d
    ld h, a
    ld d, h
    ld e, l
IF ABI_SMALLC
    ld hl, sp+6
ELSE
    ld hl, sp+2
ENDIF
    ld a, (hl+)
    ld h, (hl)
    ld l, a
    ld (hl), e
    inc hl
    ld (hl), d
    ret
ELSE
    ; prologue0: this body scans to the planted NUL and never
    ; reads n, so the entry loads no count (the full prologue
    ; loaded both bytes of n into BC for nothing).
    INCLUDE "prologue0.inc"

    ld d, h
    ld e, l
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
st_loop:
    REPT 10
        cp (hl)
        jp z, st_done
        inc hl
    ENDR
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
ENDIF
