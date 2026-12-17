; Runtime the compilers call and the example supplies itself, so a
; link does not need a z88dk clib. The contracts match the z88dk
; helpers those compilers already emit. None of this is the kernel
; section, so it is not the kernel-byte score.
;
; _strlen: scan to a zero. smallc and zsdcc take the pointer at sp+2
; and return the length in HL. sdcccall(1) takes it in HL and returns
; the length in DE, which is what sdcc's own call site reads back.

    SECTION code_lib
    PUBLIC _strlen

IF ABI_SDCC1
_strlen:
    ld de, 0
strlen_loop:
    ld a, (hl)
    or a
    jp z, strlen_done
    inc hl
    inc de
    jp strlen_loop
strlen_done:
    ret
ELSE
_strlen:
    ld hl, 2
    add hl, sp
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ld de, 0
strlen_loop:
    ld a, (hl)
    or a
    jp z, strlen_done
    inc hl
    inc de
    jp strlen_loop
strlen_done:
    ex de, hl
    ret
ENDIF

    SECTION code_l_sccz80

    PUBLIC l_gint
    PUBLIC l_gint1
    PUBLIC l_gint2
    PUBLIC l_gint3
    PUBLIC l_gint4sp
    PUBLIC l_gint6sp
    PUBLIC l_gint7sp
    PUBLIC l_gint8sp
    PUBLIC l_gintsp
    PUBLIC l_gintsp_gint
    PUBLIC l_gintspsp
    PUBLIC l_pint
    PUBLIC l_pint_pop
    PUBLIC l_pint_pop_pint

l_gint3:
    inc hl
l_gint2:
    inc hl
l_gint1:
    inc hl
l_gint:
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ret

l_gint4sp:
    ld hl, 6
    add hl, sp
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ret

l_gint6sp:
    ld hl, 8
    add hl, sp
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ret

l_gint7sp:
    ld hl, 9
    add hl, sp
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ret

l_gint8sp:
    ld hl, 10
    add hl, sp
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ret

; sccz80 -O3 calls l_gintsp. The z80 library uses ld a,(hl+). This
; copy uses inc hl so the same helper links on 8080 and 8085.
l_gintsp:
    add hl, sp
    inc hl
    inc hl

l_gintsp_gint:
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ret

l_gintspsp:
    add hl, sp
    inc hl
    inc hl
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ex (sp), hl
    jp (hl)

l_pint_pop:
    pop bc
    pop de
    push bc

l_pint_pop_pint:
    ld a, l
    ld (de), a
    inc de
    ld a, h
    ld (de), a
    ret

    defc l_pint = l_pint_pop_pint

IF __CPU_Z80
    SECTION code_l_sdcc
    PUBLIC ___sdcc_enter_ix

___sdcc_enter_ix:
    ex (sp), ix
    push ix
    ld ix, 2
    add ix, sp
    ret
ENDIF

    ; Helpers the new tasks' compilers emit. None of this is
    ; code_compiler, so it is not the kernel-byte score. The contracts
    ; match the z88dk copies. l_div_u is the sccz80 unsigned divide
    ; (HL = DE / HL, DE = DE % HL). l_divu_16_16x8 and l_divu_16_16x16
    ; take the dividend in HL and the divisor in DE.

    SECTION code_l_sccz80

    PUBLIC l_div_u
    PUBLIC l_divu_16_16x8
    PUBLIC l_divu_16_16x16
    PUBLIC l_jphl
    PUBLIC l_lt
    PUBLIC l_ne
    PUBLIC l_uge
    PUBLIC l_gint2sp
    PUBLIC l_gint3sp
    PUBLIC l_gint5sp

l_divu_16_16x8:
l_divu_16_16x16:
    ex de, hl

l_div_u:
    ld a, h
    or a
    jp nz, div_16
    ld a, l
    or a
    jp z, div_16
    ld c, l
    ld b, h
    push bc
    ex de, hl
    xor a
    ld b, 16
div_8_loop:
    add hl, hl
    rla
    jp c, div_8_sub
    cp e
    jp c, div_8_next
div_8_sub:
    sub e
    inc l
div_8_next:
    dec b
    jp nz, div_8_loop
    ld e, a
    ld d, 0
    or a
    pop bc
    ret

div_16:
    ld c, l
    ld b, h
    ld hl, 0
    xor a
    ld a, 17
    push af
div16_shift:
    ld a, e
    rla
    ld e, a
    ld a, d
    rla
    ld d, a
    jp c, div16_was1
    pop af
    dec a
    jp z, div16_done
    push af
    xor a
    jp div16_rem
div16_was1:
    pop af
    dec a
    jp z, div16_done
    push af
    scf
div16_rem:
    ld a, l
    rla
    ld l, a
    ld a, h
    rla
    ld h, a
    ld a, l
    sub c
    ld l, a
    ld a, h
    sbc a, b
    ld h, a
    jp nc, div16_keep
    ld a, l
    add a, c
    ld l, a
    ld a, h
    adc a, b
    ld h, a
    xor a
    jp div16_shift
div16_keep:
    scf
    jp div16_shift
div16_done:
    ex de, hl
    ret

l_jphl:
    jp (hl)

l_lt:
    ; DE < HL, signed. Carry set and HL = 1 when true, else HL = 0.
    ld a, h
    add a, 0x80
    ld b, a
    ld a, d
    add a, 0x80
    cp b
    jp nz, l_compare_result
    ld a, e
    cp l

l_compare_result:
    ld hl, 0
    ret nc
    inc hl
    ret

l_ne:
    ; DE != HL. Carry set and HL = 1 when true, else HL = 0.
    ld a, l
    sub e
    ld l, a
    ld a, h
    sbc a, d
    ld h, a
    or l
    ld hl, 1
    scf
    ret nz
    xor a
    dec l
    ret

l_uge:
    ; DE >= HL, unsigned. Carry set and HL = 1 when true, else HL = 0.
    ld a, d
    cp h
    ccf
    jp nz, l_compare_result
    ld a, e
    cp l
    ccf
    jp l_compare_result

l_gint2sp:
    ld hl, 4
    jp l_gint_sp_load

l_gint3sp:
    ld hl, 5
    jp l_gint_sp_load

l_gint5sp:
    ld hl, 7

l_gint_sp_load:
    add hl, sp
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ret

IF __CPU_8085__
    PUBLIC l_lt_hlbc
    PUBLIC l_uge_hlbc
    PUBLIC l_ne_hlbc

l_lt_hlbc:
    ; Carry set when BC < HL, signed.
    sub hl, bc
    jp k, l_cmp_false
    jp z, l_cmp_false
    jp l_cmp_true

l_uge_hlbc:
    ; Carry set when BC >= HL, unsigned.
    sub hl, bc
    jp c, l_cmp_true
    jp z, l_cmp_true
    jp l_cmp_false

l_ne_hlbc:
    ; Carry set when BC != HL.
    sub hl, bc
    scf
    ld hl, 1
    ret nz
    ccf
    dec l
    ret

l_cmp_true:
    scf
    ld hl, 1
    ret

l_cmp_false:
    xor a
    ld l, a
    ld h, a
    ret
ENDIF

IF __CPU_Z80
    SECTION code_l_sdcc
    PUBLIC ___sdcc_call_hl
    PUBLIC __moduint_callee
    PUBLIC ___moduint

    defc ___sdcc_call_hl = l_jphl

___moduint:
    jp l_divu_16_16x16

__moduint_callee:
    pop af
    pop hl
    pop de
    push af
    call l_divu_16_16x16
    ex de, hl
    ret
ENDIF
