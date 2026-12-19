; 32 binary32 divisions. Left floats are src[0..127], right floats
; are src[128..255]. The harness forces exponent 127, so the divisor
; is not zero. m32_fsdiv_callee is the body of l_f32_div and of
; ___fsdiv_callee: DEHL = divisor (L = byte 0), the dividend sits under
; the return address, and the callee drops those four bytes. The
; routine is section code_fp_math32, not part of the kernel size.
; z80, 8080 and 8085 use one sequence for both goals. sm83 keeps that
; absolute-pointer walk for speed and a shorter stack walk for size.
; 8080 and 8085 link their own math32 product and use this same call.

    ; prologue0: the loop runs a fixed 32 iterations and never
    ; reads n, so the entry loads no count.
    INCLUDE "prologue0.inc"

    EXTERN m32_fsdiv_callee

IF __CPU_GBZ80__
IF OPT_SPEED
    pop de
    ld a, e
    ld (fd_dst), a
    ld a, d
    ld (fd_dst+1), a
    ld a, l
    ld (fd_left), a
    ld a, h
    ld (fd_left+1), a
    ld de, 128
    add hl, de
    ld a, l
    ld (fd_right), a
    ld a, h
    ld (fd_right+1), a
    ld a, 32
    ld (fd_count), a
fd_loop:
    ld a, (fd_left)
    ld l, a
    ld a, (fd_left+1)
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
    ld (fd_left), a
    ld a, h
    ld (fd_left+1), a
    push bc
    push de
    ld a, (fd_right)
    ld l, a
    ld a, (fd_right+1)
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
    ld (fd_right), a
    ld a, h
    ld (fd_right+1), a
    ld l, c
    ld h, b
    call m32_fsdiv_callee
    ld c, l
    ld b, h
    ld a, (fd_dst)
    ld l, a
    ld a, (fd_dst+1)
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
    ld (fd_dst), a
    ld a, h
    ld (fd_dst+1), a
    ld hl, fd_count
    dec (hl)
    jp nz, fd_loop
ELSE
    ; Same frame as fadd.asm. DEHL from the callee is bytes L, H, E, D.
    pop bc
    ld a, 32
    push af
    ld de, 128
    push hl
    add hl, de
    ld e, l
    ld d, h
    pop hl
fd_sz:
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
    call m32_fsdiv_callee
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
    jr nz, fd_sz
    pop af
ENDIF
ELSE
    pop de
    ld (fd_dst), de
    ld (fd_left), hl
    ld de, 128
    add hl, de
    ld (fd_right), hl
    ld a, 32
    ld (fd_count), a
fd_loop:
    ld hl, (fd_left)
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld (fd_left), hl
    push bc
    push de
    ld hl, (fd_right)
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld (fd_right), hl
    ld l, c
    ld h, b
    call m32_fsdiv_callee
    ld c, l
    ld b, h
    ld hl, (fd_dst)
    ld (hl), c
    inc hl
    ld (hl), b
    inc hl
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
    ld (fd_dst), hl
    ld hl, fd_count
    dec (hl)
    jp nz, fd_loop
ENDIF

    INCLUDE "epilogue.inc"

    SECTION bss
fd_left:
    defs 2
fd_right:
    defs 2
fd_dst:
    defs 2
fd_count:
    defb 0
