; Size reference for lib-strlen. The kernel object is the call and
; the stores. _strlen stays in code_lib, so its bytes are not part of
; the kernel-byte score.
;
; smallc: 80cc's minsize preset calls l_gint6sp and then stores the
; length with a long BC shuffle (28 bytes on z80 and 8080, 27 on
; 8085). The sequence below is that call with a direct store, 22
; bytes, on every CPU. l_gint6sp reads sp+8 at the call, which is src
; after the destination has been pushed.
;
; zsdcc: the size preset calls ___sdcc_enter_ix and then _strlen.
; The helper is outside code_compiler. The reference is that sequence,
; so the helper call is not a smaller kernel than the compiler wrote.
;
; sdcccall(1): strlen's pointer arrives in HL and the length comes
; back in DE. The compiler's size preset is larger than this call.
;
; Seed 0x1357, n = 247 (scan length 246). Measured ticks / kernel
; bytes for this call reference: 11007 / 22 on z80 smallc,
; 10510 / 22 on 8080, 10275 / 22 on 8085, 11061 / 28 on z80 zsdcc,
; 10874 / 20 on z80 sdcc1.

    EXTERN _strlen

IF ABI_ZSDCC
    EXTERN ___sdcc_enter_ix
    SECTION code_compiler
    PUBLIC _kernel
_kernel:
    call ___sdcc_enter_ix
    ld l, (ix+6)
    ld h, (ix+7)
    push hl
    call _strlen
    pop af
    ld c, (ix+4)
    ld b, (ix+5)
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    pop ix
    ret
ENDIF

IF ABI_SDCC1
    INCLUDE "prologue.inc"
    call _strlen
    pop hl
    ld (hl), e
    inc hl
    ld (hl), d
    pop hl
    pop af
    jp (hl)
ENDIF

IF ABI_SMALLC
    EXTERN l_gint6sp
    SECTION code_compiler
    PUBLIC _kernel
_kernel:
    ld hl, 6
    add hl, sp
    ld e, (hl)
    inc hl
    ld d, (hl)
    push de
    call l_gint6sp
    push hl
    call _strlen
    pop af
    ex de, hl
    pop hl
    ld (hl), e
    inc hl
    ld (hl), d
    ret
ENDIF
