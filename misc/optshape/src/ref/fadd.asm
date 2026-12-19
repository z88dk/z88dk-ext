; 32 binary32 additions. Left floats are src[0..127], right floats are
; src[128..255]. The harness has already forced every value positive
; with exponent 127, so the payload bytes are runtime and the add is
; a normal plus a normal.
;
; Calls m32_fsadd_callee, the body of l_f32_add and of ___fsadd_callee:
; DEHL = right (L = byte 0), the left operand sits under the return
; address, and the callee drops those four bytes. That library code is
; section code_fp_math32, so it is not part of __code_compiler_size.
; z80, 8080 and 8085 use one sequence for both goals. sm83 keeps that
; absolute-pointer walk for speed and a shorter stack walk for size.
; 8080 and 8085 use their own math32 product and the same call.

    ; prologue0: the loop runs a fixed 32 iterations and never
    ; reads n, so the entry loads no count.
    INCLUDE "prologue0.inc"

    EXTERN m32_fsadd_callee

IF __CPU_GBZ80__
IF OPT_SPEED
    pop de
    ld a, e
    ld (fa_dst), a
    ld a, d
    ld (fa_dst+1), a
    ld a, l
    ld (fa_left), a
    ld a, h
    ld (fa_left+1), a
    ld de, 128
    add hl, de
    ld a, l
    ld (fa_right), a
    ld a, h
    ld (fa_right+1), a
    ld a, 32
    ld (fa_count), a
fa_loop:
    ld a, (fa_left)
    ld l, a
    ld a, (fa_left+1)
    ld h, a
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld a, l
    ld (fa_left), a
    ld a, h
    ld (fa_left+1), a
    push bc
    push de
    ld a, (fa_right)
    ld l, a
    ld a, (fa_right+1)
    ld h, a
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, l
    ld (fa_right), a
    ld a, h
    ld (fa_right+1), a
    ld l, c
    ld h, b
    call m32_fsadd_callee
    ld c, l
    ld b, h
    ld a, (fa_dst)
    ld l, a
    ld a, (fa_dst+1)
    ld h, a
    ld (hl), c
    inc hl
    ld (hl), b
    inc hl
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
    ld a, l
    ld (fa_dst), a
    ld a, h
    ld (fa_dst+1), a
    ld hl, fa_count
    dec (hl)
    jp nz, fa_loop
ELSE
    ; HL = src. Prologue pushed dst. The count word sits under the
    ; three pointers and above the return address:
    ;   sp+0 right, sp+2 dst, sp+4 count, during the park, and
    ;   sp+0 float-lo, sp+4 advanced left, sp+6 right, sp+8 dst
    ;   once the left operand has been pushed.
    pop bc
    ld a, 32
    push af
    ld de, 128
    push hl
    add hl, de
    ld e, l
    ld d, h
    pop hl
fa_sz:
    push bc
    push de
    ld a, (hl+)
    ld e, a
    ld a, (hl+)
    ld d, a
    ld a, (hl+)
    ld c, a
    ld a, (hl+)
    ld b, a
    push hl
    push bc
    push de
    ld hl, sp+6
    ld a, (hl+)
    ld h, (hl)
    ld l, a
    ld a, (hl+)
    ld c, a
    ld a, (hl+)
    ld b, a
    ld a, (hl+)
    ld e, a
    ld a, (hl+)
    ld d, a
    push hl
    ld l, c
    ld h, b
    pop bc
    ld a, c
    push hl
    ld hl, sp+8
    ld (hl), a
    inc hl
    ld a, b
    ld (hl), a
    pop hl
    call m32_fsadd_callee
    ld c, l
    ld b, h
    ld hl, sp+4
    ld a, (hl+)
    ld h, (hl)
    ld l, a
    ld a, c
    ld (hl+), a
    ld a, b
    ld (hl+), a
    ld a, e
    ld (hl+), a
    ld a, d
    ld (hl+), a
    push hl
    ld hl, sp+6
    pop bc
    ld (hl), c
    inc hl
    ld (hl), b
    pop hl
    pop de
    pop bc
    pop af
    dec a
    push af
    jr nz, fa_sz
    pop af
ENDIF
ELSE
    pop de
    ld (fa_dst), de
    ld (fa_left), hl
    ld de, 128
    add hl, de
    ld (fa_right), hl
    ld a, 32
    ld (fa_count), a
fa_loop:
    ld hl, (fa_left)
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld (fa_left), hl
    push bc
    push de
    ld hl, (fa_right)
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld (fa_right), hl
    ld l, c
    ld h, b
    call m32_fsadd_callee
    ld c, l
    ld b, h
    ld hl, (fa_dst)
    ld (hl), c
    inc hl
    ld (hl), b
    inc hl
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
    ld (fa_dst), hl
    ld hl, fa_count
    dec (hl)
    jp nz, fa_loop
ENDIF

    INCLUDE "epilogue.inc"

    SECTION bss
fa_left:
    defs 2
fa_right:
    defs 2
fa_dst:
    defs 2
fa_count:
    defb 0
