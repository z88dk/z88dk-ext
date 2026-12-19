; Size reference for lib-strlen. The kernel object is the call and the
; stores. _strlen stays in code_lib, so its bytes are not the score.
;
; smallc 8085: LDSI + LHLX + SHLX, 15 bytes. The destination is
; loaded and parked on the stack before the call, so the length
; pair stores straight through (de) after it; the old body saved
; the length on the stack and swapped pairs to reach the same
; store in 16 bytes. (Loading the destination after the call
; does not work: the ld de,sp+n form clobbers HL, the length.)
; The budget this sets is 79 bytes. The
; other smallc CPUs keep l_gint6sp and a direct store, 22 bytes.
; l_gint6sp reads sp+8, which is src after the destination has
; been pushed.
;
; zsdcc: pop the caller-cleanup block and push it back, then call.
; 17 bytes. The destination rides in BC across the call: the
; vendored _strlen in src/runtime.asm touches only HL, DE and A,
; so BC survives (the old body saved and restored BC around the
; call for 2 more bytes). The previous IX frame was 28 bytes and
; is not required by the ABI for this call.
;
; sdcccall(1): strlen's pointer arrives in HL and the length comes
; back in DE. n is not an argument of strlen; the epilogue still
; pops it. 12 bytes.

    EXTERN _strlen

IF ABI_ZSDCC
    SECTION code_compiler
    PUBLIC _kernel
_kernel:
    pop de
    pop bc
    pop hl
    push hl
    push bc
    push de
    push hl
    call _strlen
    pop af
IF __CPU_GBZ80__
    ; The gb zsdcc helper leaves the length in DE.
    ld a, e
    ld (bc), a
    inc bc
    ld a, d
    ld (bc), a
ELSE
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
ENDIF
    ret
ENDIF

IF ABI_SDCC1
    SECTION code_compiler
    PUBLIC _kernel
_kernel:
    push hl
    ex de, hl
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
IF __CPU_GBZ80__
    SECTION code_compiler
    PUBLIC _kernel
    EXTERN _strlen
_kernel:
    ld hl, sp+4
    ld a, (hl+)
    ld h, (hl)
    ld l, a
    push hl
    call _strlen
    pop af
    ld d, h
    ld e, l
    ld hl, sp+6
    ld a, (hl+)
    ld h, (hl)
    ld l, a
    ld (hl), e
    inc hl
    ld (hl), d
    ret
ELSE
IF __CPU_8085__
    SECTION code_compiler
    PUBLIC _kernel
_kernel:
    ld de, sp+6
    ld hl, (de)
    push hl
    ld de, sp+6
    ld hl, (de)
    push hl
    call _strlen
    pop af
    pop de
    ld (de), hl
    ret
ELSE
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
ENDIF
ENDIF
