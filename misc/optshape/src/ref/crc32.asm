; crc32 reference.
;
; Reflected CRC-32, polynomial 0xEDB88320, init 0xFFFFFFFF. No table.
; The init is a constant the way word-div's acc = 1 is; every source
; byte still comes from the runtime page, so the state is not folded.
; n = 0 stores 0xFFFFFFFF and does not enter the byte loop.
;
; The state is a register pair for the whole kernel. On z80 it is
; DE:HL (D is bits 31-24, L is bits 7-0) and the source is IX, so BC
; can stay the count. On 8080, 8085 and sm83 it is BC:DE (B is bits
; 31-24, E is bits 7-0) so HL can stay the source. 8080 and 8085 have
; no CB shifts: each step is or a / rra through A. sra hl is
; arithmetic and rl de shifts the wrong way, so neither is the CRC
; step. sm83 uses CB srl / rr. The count cannot share BC with the
; state there, and ex (sp),hl is not a cheap sm83 op, so the count
; lives in the stack slot under the source pointer.
;
; Size: one step and an 8-trip counter. Speed: the same step eight
; times, still inside the kernel. The outer edge is jp on z80 because
; eight steps do not fit in jr. A taken conditional skip of the XOR
; is the fast path; a branchless mask pays the XOR on every bit.

MACRO crc_step_z80 lab
    srl d
    rr e
    rr h
    rr l
    jr nc, lab
    ld a, l
    xor 0x20
    ld l, a
    ld a, h
    xor 0x83
    ld h, a
    ld a, e
    xor 0xB8
    ld e, a
    ld a, d
    xor 0xED
    ld d, a
lab:
ENDM

MACRO crc_step_bcde lab
    ld a, b
    or a
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
    ld a, d
    rra
    ld d, a
    ld a, e
    rra
    ld e, a
    jp nc, lab
    ld a, e
    xor 0x20
    ld e, a
    ld a, d
    xor 0x83
    ld d, a
    ld a, c
    xor 0xB8
    ld c, a
    ld a, b
    xor 0xED
    ld b, a
lab:
ENDM

MACRO crc_step_sm83 lab
    srl b
    rr c
    rr d
    rr e
    jr nc, lab
    ld a, e
    xor 0x20
    ld e, a
    ld a, d
    xor 0x83
    ld d, a
    ld a, c
    xor 0xB8
    ld c, a
    ld a, b
    xor 0xED
    ld b, a
lab:
ENDM

IF __CPU_Z80__

    INCLUDE "prologue.inc"

IF OPT_SPEED
    push hl
    pop ix
    ld hl, 0xFFFF
    ld d, h
    ld e, l
    ld a, b
    or c
    jp z, crc_store
crc_loop:
    ld a, (ix+0)
    inc ix
    xor l
    ld l, a
    crc_step_z80 crc_s0
    crc_step_z80 crc_s1
    crc_step_z80 crc_s2
    crc_step_z80 crc_s3
    crc_step_z80 crc_s4
    crc_step_z80 crc_s5
    crc_step_z80 crc_s6
    crc_step_z80 crc_s7
    dec bc
    ld a, b
    or c
    jp nz, crc_loop
crc_store:
    pop bc
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    inc bc
    ld a, e
    ld (bc), a
    inc bc
    ld a, d
    ld (bc), a

    INCLUDE "epilogue.inc"
ELSE
    push hl
    pop ix
    ld hl, 0xFFFF
    ld d, h
    ld e, l
crc_loop:
    ld a, b
    or c
    jr z, crc_store
    ld a, (ix+0)
    inc ix
    xor l
    ld l, a
    push bc
    ld b, 8
crc_bit:
    crc_step_z80 crc_nox
    djnz crc_bit
    pop bc
    dec bc
    jr crc_loop
crc_store:
    pop bc
    ld a, l
    ld (bc), a
    inc bc
    ld a, h
    ld (bc), a
    inc bc
    ld a, e
    ld (bc), a
    inc bc
    ld a, d
    ld (bc), a

    INCLUDE "epilogue.inc"
ENDIF

ELSE

IF __CPU_GBZ80__

    INCLUDE "prologue.inc"

    ; Count under the return path. CRC takes BC:DE, source stays HL.
    push bc
    ld bc, 0xFFFF
    ld d, b
    ld e, c
    push hl
    ld hl, sp+2
    ld a, (hl+)
    or (hl)
    pop hl
    jp z, crc_store
crc_loop:
    ld a, (hl+)
    xor e
    ld e, a
IF OPT_SPEED
    crc_step_sm83 crc_s0
    crc_step_sm83 crc_s1
    crc_step_sm83 crc_s2
    crc_step_sm83 crc_s3
    crc_step_sm83 crc_s4
    crc_step_sm83 crc_s5
    crc_step_sm83 crc_s6
    crc_step_sm83 crc_s7
ELSE
    ld a, 8
crc_bit:
    push af
    crc_step_sm83 crc_nox
    pop af
    dec a
    jr nz, crc_bit
ENDIF
    push hl
    ld hl, sp+2
    ld a, (hl)
    sub 1
    ld (hl+), a
    ld a, (hl)
    sbc a, 0
    ld (hl), a
    dec hl
    or (hl)
    pop hl
    jp nz, crc_loop
crc_store:
    add sp, 2
    pop hl
    ld a, e
    ld (hl+), a
    ld a, d
    ld (hl+), a
    ld a, c
    ld (hl+), a
    ld a, b
    ld (hl), a

    INCLUDE "epilogue.inc"

ELSE

    INCLUDE "prologue.inc"

    ; 8080 and 8085. ex (sp),hl parks the source and exposes the count.
    push bc
    ld bc, 0xFFFF
    ld d, b
    ld e, c
crc_loop:
    ex (sp), hl
    ld a, h
    or l
    jp z, crc_store
    dec hl
    ex (sp), hl
IF __CPU_8085__
    ld a, (hl+)
ELSE
    ld a, (hl)
    inc hl
ENDIF
    xor e
    ld e, a
IF OPT_SPEED
    crc_step_bcde crc_s0
    crc_step_bcde crc_s1
    crc_step_bcde crc_s2
    crc_step_bcde crc_s3
    crc_step_bcde crc_s4
    crc_step_bcde crc_s5
    crc_step_bcde crc_s6
    crc_step_bcde crc_s7
ELSE
    ld a, 8
crc_bit:
    push af
    crc_step_bcde crc_nox
    pop af
    dec a
    jp nz, crc_bit
ENDIF
    jp crc_loop
crc_store:
    pop hl
    pop hl
    ld a, e
    ld (hl), a
    inc hl
    ld a, d
    ld (hl), a
    inc hl
    ld a, c
    ld (hl), a
    inc hl
    ld a, b
    ld (hl), a

    INCLUDE "epilogue.inc"

ENDIF
ENDIF
