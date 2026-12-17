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
