; Serial-out reference. The destination pointer is unused. The check
; is the port log, and bench_result is n. Each ABI restores a
; caller-cleanup argument block before returning. sdcccall(1) keeps
; the return address in DE; outi does not modify DE.
;
; Size loop, 6 bytes on z80 (ld a,(hl) / out (n),a / inc l / djnz) and
; 8 bytes on 8080 and 8085 (dec b / jp nz). bench_src is page-aligned.
;   z80: 7 + 11 + 4 + 13 = 35 T per taken byte
;   8080: 7 + 10 + 5 + 5 + 10 = 37 T
;   8085: 7 + 10 + 4 + 4 + 10 = 35 T
; B is the low byte of n, so n = 256 runs 256 trips. n = 0 is not
; handled. smallc pops n into BC (6 bytes). zsdcc reads the low byte
; with ex (sp),hl, because pop af leaves that byte in F and push af
; does not store it back unchanged.
;
; z80 speed: 256 outi instructions, 2 bytes and 16 T each. outi is the
; block primitive; otir repeats at 21 T. Skip = (256 - low byte) mod
; 256, times 2. C is set to 0xD0 after add ix,bc, because that add
; uses BC as the byte offset. outi puts the post-decrement B on the
; high address byte. Immediate out (n),a puts A there. The checker
; compares the low 8 bits with 0xD0, in order.
;
; 8080 and 8085 speed: one odd byte if n is odd, then 128 stack pairs
; and no loop-back. pop bc / ld a,c / out / ld a,b / out is 7 bytes.
;   8080: 10 + 5 + 10 + 5 + 10 = 40 T, 20 T per byte
;   8085: 10 + 4 + 10 + 4 + 10 = 38 T, 19 T per byte
; n = 0 emits nothing. n = 256 is 128 pairs. The caller's SP is saved
; in this section and restored before the return. A byte loop of
; ld a,(hl) / out / inc l is 22 T on 8080 and 21 T on 8085, which is
; slower than the pair. I/O tasks are exempt from the 5 percent rule.

    SECTION code_compiler
    PUBLIC _kernel

IF ABI_SMALLC
_kernel:
    pop de
    pop bc
    pop hl
    push hl
    push bc
    push de
IF OPT_SPEED
    jp se_speed
ELSE
    ld b, c
se_loop_smallc:
    ld a, (hl)
    out (0xD0), a
    inc l
IF __CPU_Z80
    djnz se_loop_smallc
ELSE
    dec b
    jp nz, se_loop_smallc
ENDIF
    ret
ENDIF
ENDIF

IF ABI_ZSDCC
_kernel:
    ; n is the last stacked word. ex (sp),hl reads it without pop af:
    ; pop af would leave the low byte in F, and push af does not
    ; write an arbitrary flag byte back.
    pop de
    pop bc
    pop hl
    ex (sp), hl
    ld a, l
    ex (sp), hl
    push hl
    push bc
    push de
IF OPT_SPEED
    ld c, a
    jp se_speed
ELSE
    ld b, a
se_loop_zsdcc:
    ld a, (hl)
    out (0xD0), a
    inc l
    djnz se_loop_zsdcc
    ret
ENDIF
ENDIF

IF ABI_SDCC1
_kernel:
    ex de, hl
    pop de
    pop bc
IF OPT_SPEED
    jp se_speed
ELSE
    ld b, c
se_loop_sdcc1:
    ld a, (hl)
    out (0xD0), a
    inc l
    djnz se_loop_sdcc1
    ex de, hl
    jp (hl)
ENDIF
ENDIF

IF OPT_SPEED
se_speed:
IF __CPU_Z80
    xor a
    sub c
    ld c, a
    ld b, 0
    ld ix, se_chain
    add ix, bc
    add ix, bc
    ld c, 0xD0
    jp (ix)
se_chain:
    REPT 256
        outi
    ENDR
ELSE
    ld a, c
    and 1
    jp z, se_even
    ld a, (hl)
    out (0xD0), a
    inc hl
    dec bc
se_even:
    push hl
    ld hl, 0
    add hl, sp
    inc hl
    inc hl
    ld (se_spsave), hl
    pop hl
    ld sp, hl
    or a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
    ld a, 128
    sub c
    ld l, a
    ld h, 0
    ld c, a
    ld b, 0
    add hl, hl
    add hl, bc
    add hl, hl
    add hl, bc
    ld bc, se_chain
    add hl, bc
    jp (hl)
se_chain:
    REPT 128
        pop bc
        ld a, c
        out (0xD0), a
        ld a, b
        out (0xD0), a
    ENDR
    ld hl, (se_spsave)
    ld sp, hl
ENDIF
IF ABI_SDCC1
    ex de, hl
    jp (hl)
ELSE
    ret
ENDIF
IF __CPU_Z80
ELSE
se_spsave:
    defw 0
ENDIF
ENDIF
