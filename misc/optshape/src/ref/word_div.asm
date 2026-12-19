; word-div reference.
;
; acc starts at 1. Each byte is added, then the sum is divided by
; (byte & 15) + 1, which is 1..16 and is not a constant. The two
; result bytes are the checksum.
;
; Speed: sixteen restoring steps unrolled in the kernel
; (divc_steps.inc), divisor in C. The steps preserve DE (the
; source pointer across the divide) and touch no step counter,
; so the loop needs no call and only the count push/pop the
; divisor in C forces. The kernel stays inside the speed budget
; the size reference sets. On gbz80 the source pointer lives in
; DE and the accumulator in HL for the whole loop, so no
; ex de,hl swap trick is needed around the steps; the steps
; preserve DE there too. The size body uses the same layout.
;
; Size: the same sixteen steps as a code_lib helper (ref_divc)
; behind a call. The sdcccall(1) size body is a separate shorter
; loop around the same helper, because the shared prologue plus
; two jp instructions was larger than llvm-z80 -Oz. The z80 size
; body jumps with jr (both targets are in range); its ticks are
; not the score, so the cheaper taken jr forms are right there.

IF OPT_SPEED

    INCLUDE "prologue.inc"

IF __CPU_GBZ80__
    ld d, h
    ld e, l
    ld hl, 1
    ld a, b
    or c
    jp z, wd_store
wd_loop:
    ld a, (de)
    inc de
    push bc
    ld c, a
    add a, l
    ld l, a
    ld a, h
    adc a, 0
    ld h, a
    ld a, c
    and 15
    inc a
    ld c, a
    xor a
    INCLUDE "divc_steps.inc"
    pop bc
    dec bc
    ld a, b
    or c
    jp nz, wd_loop
wd_store:
    pop de
    ld a, l
    ld (de), a
    inc de
    ld a, h
    ld (de), a

    INCLUDE "epilogue.inc"
ELSE
    ld de, 1
wd_loop:
    ld a, b
    or c
    jp z, wd_store
    ld a, (hl)
    inc hl
    push bc
    ld c, a
    add a, e
    ld e, a
    ld a, d
    adc a, 0
    ld d, a
    ld a, c
    and 15
    inc a
    ld c, a
    ex de, hl
    xor a
    INCLUDE "divc_steps.inc"
    ex de, hl
    pop bc
    dec bc
    jp wd_loop
wd_store:
    pop hl
    ld (hl), e
    inc hl
    ld (hl), d

    INCLUDE "epilogue.inc"
ENDIF

ELSE

IF !ABI_SDCC1

    INCLUDE "prologue.inc"

IF __CPU_GBZ80__
    ld d, h
    ld e, l
    ld hl, 1
wd_loop:
    ld a, b
    or c
    jr z, wd_store
    ; ref_divc preserves DE, so the source stays there. The
    ; zero-extended byte is added through BC (B = 0) instead of
    ; a stack slot plus add hl,de.
    ld a, (de)
    inc de
    push bc
    ld c, a
    ld b, 0
    add hl, bc
    ld a, c
    and 15
    inc a
    ld c, a
    call ref_divc
    pop bc
    dec bc
    jr wd_loop
wd_store:
    pop de
    ld a, l
    ld (de), a
    inc de
    ld a, h
    ld (de), a

    INCLUDE "epilogue.inc"
ELSE
    ld de, 1
wd_loop:
    ld a, b
    or c
IF __CPU_Z80__
    jr z, wd_store
ELSE
    jp z, wd_store
ENDIF
    ; ref_divc preserves DE. ex de,hl around the call parks
    ; the source there and brings it back, so the push hl /
    ; pop hl pair is not needed.
    ld a, (hl)
    inc hl
    push bc
    ld c, a
    add a, e
    ld e, a
    ld a, d
    adc a, 0
    ld d, a
    ld a, c
    and 15
    inc a
    ld c, a
    ex de, hl
    call ref_divc
    ex de, hl
    pop bc
    dec bc
IF __CPU_Z80__
    jr wd_loop
ELSE
    jp wd_loop
ENDIF
wd_store:
    pop hl
    ld (hl), e
    inc hl
    ld (hl), d

    INCLUDE "epilogue.inc"
ENDIF

ELSE

; sdcccall(1) size. HL = dst, DE = src, n is stacked. acc stays in HL.
; ref_divc wants the divisor in C and preserves DE.
    SECTION code_compiler
    PUBLIC _kernel
_kernel:
    push hl
    ld hl, 4
    add hl, sp
    ld c, (hl)
    inc hl
    ld b, (hl)
    ld hl, 1
wd_sz_loop:
    ld a, c
    or b
    jr z, wd_sz_store
    ; ref_divc preserves DE. Add the byte through BC so the
    ; source pointer in DE is not spilled.
    ld a, (de)
    inc de
    push bc
    ld c, a
    ld b, 0
    add hl, bc
    ld a, c
    and 15
    inc a
    ld c, a
    call ref_divc
    pop bc
    dec bc
    jr wd_sz_loop
wd_sz_store:
    ld a, l
    pop de
    ld (de), a
    inc de
    ld a, h
    ld (de), a
    pop hl
    pop af
    jp (hl)

ENDIF

ENDIF
    SECTION code_lib

; HL = HL / C. C is 1..16. DE is preserved.
ref_divc:
    xor a
    ld b, 16
ref_divc_bit:
    add hl, hl
    rla
    cp c
IF __CPU_GBZ80__
    jr c, ref_divc_keep
ELSE
    jp c, ref_divc_keep
ENDIF
    sub c
    inc l
ref_divc_keep:
IF __CPU_Z80
    djnz ref_divc_bit
ELSE
    dec b
IF __CPU_GBZ80__
    jr nz, ref_divc_bit
ELSE
    jp nz, ref_divc_bit
ENDIF
ENDIF
    ret
