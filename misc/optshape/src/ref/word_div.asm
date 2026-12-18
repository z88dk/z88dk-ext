; word-div reference.
;
; acc starts at 1. Each byte is added, then the sum is divided by
; (byte & 15) + 1, which is 1..16 and is not a constant. The two
; result bytes are the checksum.
;
; The divider is the same sixteen restoring steps as const-div, with
; the divisor in C. It lives in code_lib. Speed keeps one sequence.
; The sdcccall(1) size body is a separate shorter loop: the shared
; prologue plus two jp instructions is larger than llvm-z80 -Oz.

IF OPT_SPEED | !ABI_SDCC1

    INCLUDE "prologue.inc"

    ld de, 1
wd_loop:
    ld a, b
    or c
    jp z, wd_store
    ld a, (hl)
    inc hl
    push hl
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
    pop hl
    dec bc
    jp wd_loop
wd_store:
    pop hl
    ld (hl), e
    inc hl
    ld (hl), d

    INCLUDE "epilogue.inc"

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
    ld a, (de)
    push de
    ld e, a
    ld d, 0
    and 15
    push bc
    inc a
    ld c, a
    add hl, de
    call ref_divc
    pop bc
    pop de
    inc de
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

    SECTION code_lib

; HL = HL / C. C is 1..16. DE is preserved.
ref_divc:
    xor a
    ld b, 16
ref_divc_bit:
    add hl, hl
    rla
    cp c
    jp c, ref_divc_keep
    sub c
    inc l
ref_divc_keep:
IF __CPU_Z80
    djnz ref_divc_bit
ELSE
    dec b
    jp nz, ref_divc_bit
ENDIF
    ret
