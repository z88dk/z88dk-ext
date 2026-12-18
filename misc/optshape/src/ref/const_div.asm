; const-div reference.
;
; Each little-endian word of the source is divided by 10. The count
; is n >> 1, so an odd trailing byte is left alone. Words are loaded
; a byte at a time.
;
; The divider is sixteen restoring steps with the divisor baked in
; as cp 10. It lives in code_lib, so the kernel bytes are the loop
; and the call. One sequence is both goals: a generic helper call is
; the same size and many times slower, and inlining the sixteen steps
; does not fit in front of that once the call is the size reference.
; The routine is general for any n and any alignment.

    INCLUDE "prologue.inc"

    pop de
    or a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
cd_loop:
    ld a, b
    or c
    jp z, cd_done
    push bc
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    push hl
    ld l, c
    ld h, b
    call ref_div10
    ex de, hl
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
    ex de, hl
    pop hl
    pop bc
    dec bc
    jp cd_loop
cd_done:

    INCLUDE "epilogue.inc"

    SECTION code_lib

; HL = HL / 10. DE is preserved. A and B are not.
ref_div10:
    xor a
    ld b, 16
ref_div10_bit:
    add hl, hl
    rla
    cp 10
    jp c, ref_div10_keep
    sub 10
    inc l
ref_div10_keep:
IF __CPU_Z80
    djnz ref_div10_bit
ELSE
    dec b
    jp nz, ref_div10_bit
ENDIF
    ret
