; stride-store reference.
;
; stride = (src[0] & 7) + 1. Store 0 at dst, dst+stride, ... while
; the index stays below n. The end pointer is dst+n, so the walk
; is general for any n and any alignment. A zero stride cannot
; happen: the mask-or-one is at least 1.
;
; Size: the general end-pointer loop alone (43 bytes on z80
; smallc; the two loop jumps are jr). It is the shortest correct
; sequence here. The stride
; rides in BC (B = 0) and advances the cursor with one add hl,bc
; between two ex de,hl swaps on z80, 8080 and 8085; the push af
; park the entry once kept for the stride was dead on every CPU
; (add hl,bc does not touch A) and is gone.
;
; Speed: stride 1 is the walk the general loop spends its
; end-pointer compare and its sixteen-bit stride add on, so it
; gets its own counted loop (inc hl, dec bc, with n recovered as
; end - dst once at entry). Every other stride takes the general
; loop unchanged. The dispatch is one compare on a value already
; in a register; the fast path is never slower than the general
; loop by more than that compare, once.

    INCLUDE "prologue.inc"

    pop de
    ld a, (hl)
    and 7
    inc a
    ; A survives ld h,d / ld l,e / add hl,bc on every CPU here, so
    ; the stride needs no push af park (that park cost 2 bytes).
    ld h, d
    ld l, e
    add hl, bc
    ld c, a
IF __CPU_GBZ80__
ELSE
    ; BC becomes the stride (B = 0, stride < 256), so the cursor
    ; advance below is ex de,hl / add hl,bc / ex de,hl (3 bytes)
    ; instead of the two byte adds (7 bytes). The stride-1 fast
    ; path overwrites BC with the remaining count, as before.
    ld b, 0
ENDIF
IF OPT_SPEED
    dec a
IF __CPU_GBZ80__
    jr z, st_fast
ELSE
    jp z, st_fast
ENDIF
ENDIF
st_loop:
    ld a, e
    sub l
    ld a, d
    sbc a, h
    ; z80 size uses jr (ticks unscored). z80 speed keeps jp so the
    ; taken back-edge stays 10 T against jr at 12 T.
IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr nc, st_done
ELSE
    jp nc, st_done
ENDIF
    xor a
    ld (de), a
IF __CPU_GBZ80__
    ld a, e
    add a, c
    ld e, a
    ld a, d
    adc a, 0
    ld d, a
ELSE
    ex de, hl
    add hl, bc
    ex de, hl
ENDIF
IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr st_loop
ELSE
    jp st_loop
ENDIF
st_done:
IF OPT_SPEED
IF __CPU_GBZ80__
    jr st_after_fast
ELSE
    jp st_after_fast
ENDIF
st_fast:
IF __CPU_GBZ80__
    push hl
    ld h, d
    ld l, e
    pop de
ELSE
    ex de, hl
ENDIF
    ld a, e
    sub l
    ld c, a
    ld a, d
    sbc a, h
    ld b, a
    ld a, b
    or c
IF __CPU_GBZ80__
    jr z, st_after_fast
ELSE
    jp z, st_after_fast
ENDIF
st_fast_loop:
    xor a
    ld (hl), a
    inc hl
    dec bc
    ld a, b
    or c
IF __CPU_GBZ80__
    jr nz, st_fast_loop
ELSE
    jp nz, st_fast_loop
ENDIF
st_after_fast:
ENDIF

    INCLUDE "epilogue.inc"
