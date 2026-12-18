; Size reference for lib-strlen. The kernel object is the call and the
; stores. _strlen stays in code_lib, so its bytes are not the score.
;
; smallc 8085: LDSI + LHLX + SHLX, 16 bytes. The other smallc CPUs
; keep l_gint6sp and a direct store, 22 bytes. l_gint6sp reads sp+8,
; which is src after the destination has been pushed.
;
; zsdcc: pop the caller-cleanup block and push it back, then call.
; 19 bytes. The previous IX frame was 28 bytes and is not required
; by the ABI for this call.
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
    push bc
    push hl
    call _strlen
    pop af
    pop bc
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
    ld de, sp+4
    ld hl, (de)
    push hl
    call _strlen
    pop de
    push hl
    ld de, sp+8
    ld hl, (de)
    pop de
    ex de, hl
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
