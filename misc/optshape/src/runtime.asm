; Runtime the compilers call and the example supplies itself, so a
; link does not need a z88dk clib. The contracts match the z88dk
; helpers those compilers already emit. None of this is the kernel
; section, so it is not the kernel-byte score.
;
; _strlen: scan to a zero. smallc and zsdcc take the pointer at sp+2
; and return the length in HL. sdcccall(1) takes it in HL and returns
; the length in DE, which is what sdcc's own call site reads back.
;
; gbz80 has no EX (SP),HL. The installed z80asm library does not export
; __z80asm__ex_sp_hl either. EXSPHL is the open-coded swap: after
; PUSH AF / PUSH DE the word being exchanged sits at SP+4 (this is not
; a called helper, so there is no extra return address).

MACRO EXSPHL
    IF __CPU_GBZ80__
        push af
        push de
        ld d, h
        ld e, l
        ld hl, sp+4
        ld a, (hl)
        ld (hl), e
        ld e, a
        inc hl
        ld a, (hl)
        ld (hl), d
        ld h, a
        ld l, e
        pop de
        pop af
    ELSE
        ex (sp), hl
    ENDIF
ENDM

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
IF __CPU_GBZ80__
    ld hl, sp+2
ELSE
    ld hl, 2
    add hl, sp
ENDIF
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ld de, 0
strlen_loop:
IF __CPU_GBZ80__
    ld a, (hl+)
    or a
    jr z, strlen_done
    inc de
    jr strlen_loop
ELSE
    ld a, (hl)
    or a
    jp z, strlen_done
    inc hl
    inc de
    jp strlen_loop
ENDIF
strlen_done:
    ; sm83 zsdcc reads the length from DE. smallc, and zsdcc on the
    ; other CPUs, read it from HL.
    IF __CPU_GBZ80__
        IF ABI_ZSDCC
            ; Length is already in DE.
        ELSE
            ld h, d
            ld l, e
        ENDIF
    ELSE
        ex de, hl
    ENDIF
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
    EXSPHL
    jp (hl)

; sccz80 -O3: HL is the byte offset from SP. Push the word at that
; address and the word two bytes above it, then return. 8080 only.
    PUBLIC l_g2intspsp
l_g2intspsp:
    add hl, sp
    ld c, l
    ld b, h
    inc hl
    inc hl
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    EXSPHL
    push hl
    ld l, c
    ld h, b
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    EXSPHL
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

    ; 80cc on 8080 lowers `n >> 1` to this call. DE is the value and
    ; HL is the count. The shift is logical. ret m is an 8080 return.
    PUBLIC l_asr_u
l_asr_u:
    ex de, hl
l_asr_u_1:
    dec e
    ; ret m catches the 0 -> 255 wrap. gbz80 has no sign condition.
    ; bit 7 is set exactly when the count has wrapped.
IF __CPU_GBZ80__
    bit 7, e
    ret nz
ELSE
    ret m
ENDIF
    ld a, h
    and a
    rra
    ld h, a
    ld a, l
    rra
    ld l, a
    jp l_asr_u_1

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

IF __CPU_GBZ80__
    ; Integer helpers the gb builds actually call. Kept off the other
    ; CPUs so those images stay the same bytes. Not inside the float
    ; guard: isort and const-div need them on every preset.
    SECTION code_l_sccz80
    PUBLIC l_or
l_or:
    ; HL = HL | DE. sccz80 const-div builds the little-endian word.
    ld a, l
    or e
    ld l, a
    ld a, h
    or d
    ld h, a
    ret

    PUBLIC l_mod_u
l_mod_u:
    ; HL = DE % HL. l_div_u leaves the remainder in DE.
    call l_div_u
    ld l, e
    ld h, d
    ret

    SECTION code_l_sdcc
    PUBLIC ___sdcc_call_hl
    PUBLIC __divuint
    PUBLIC __moduint

    defc ___sdcc_call_hl = l_jphl

    ; Stack, caller cleans: sp+2 dividend, sp+4 divisor.
    ; Quotient comes back in DE. Same contract as the gb library.
__divuint:
    ld hl, sp+2
    ld a, (hl+)
    ld c, a
    ld a, (hl+)
    ld b, a
    ld a, (hl+)
    ld e, a
    ld a, (hl)
    ld d, a
    ld l, e
    ld h, d
    ld e, c
    ld d, b
    call l_div_u
    ld e, l
    ld d, h
    ret

__moduint:
    ld hl, sp+2
    ld a, (hl+)
    ld c, a
    ld a, (hl+)
    ld b, a
    ld a, (hl+)
    ld e, a
    ld a, (hl)
    ld d, a
    ld l, e
    ld h, d
    ld e, c
    ld d, b
    call l_div_u
    ret
ENDIF

IF TASK_FADD + TASK_FDIV
    ; Float kernels. These stay out of code_compiler. math32 itself is
    ; linked from the CPU's math32 library, not copied here.
    SECTION code_l_sccz80

    PUBLIC l_glong
    PUBLIC l_glonghlp
    PUBLIC l_glong2sp
    PUBLIC l_plong
    PUBLIC l_80cc_load32
    PUBLIC l_80cc_store32

; Fetch long DEHL from (HL). D is the high byte.
l_glonghlp:
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
l_glong:
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ex de, hl
    ret

; Fetch long from HL and leave it on the stack in place of this call.
l_glong2sp:
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    EXSPHL
    push de
    jp (hl)

; Store DEHL at (BC), low byte first.
l_plong:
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
    ret

; 80cc --opt-code-size. HL = slot offset from the caller's SP, plus 2.
l_80cc_load32:
    add hl, sp
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    ld h, b
    ld l, c
    ret

; DE = high word, BC = low word.
l_80cc_store32:
    add hl, sp
    ld (hl), c
    inc hl
    ld (hl), b
    inc hl
    ld (hl), e
    inc hl
    ld (hl), d
    ret

IF __CPU_GBZ80__
    ; math32_gbz80 calls l_neg_dehl. inc de is legal here. 8080 and
    ; 8085 math32 do not call it, and their assemblers reject inc de,
    ; so this copy stays on gbz80. The z80 copy below is unchanged.
    PUBLIC l_neg_dehl
l_neg_dehl:
    ld a, l
    cpl
    ld l, a
    ld a, h
    cpl
    ld h, a
    ld a, e
    cpl
    ld e, a
    ld a, d
    cpl
    ld d, a
    inc l
    ret nz
    inc h
    ret nz
    inc de
    ret

    ; sccz80 and 80cc call l_f32_add / l_f32_div, which the gbz80
    ; math32 product does not export. Both are the callee: DEHL is
    ; the right operand (L = byte 0) and the left operand is under
    ; the return address.
IF TASK_FADD
    PUBLIC l_f32_add
    EXTERN m32_fsadd_callee
    defc l_f32_add = m32_fsadd_callee
    ; zsdcc pushes both floats and cleans them itself (add sp,8).
    ; Left is the 4 bytes under the return, right is the next 4,
    ; little-endian. The result zsdcc stores is E, D, L, H as bytes
    ; 0..3, not math32's L, H, E, D.
    PUBLIC ___fsadd
___fsadd:
    ld hl, sp+2
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    push de
    push bc
    ld hl, sp+10
    ld a, (hl+)
    ld c, a
    ld a, (hl+)
    ld b, a
    ld a, (hl+)
    ld e, a
    ld a, (hl)
    ld d, a
    ld l, c
    ld h, b
    call m32_fsadd_callee
    ld c, l
    ld b, h
    ld l, e
    ld h, d
    ld e, c
    ld d, b
    ret
ENDIF
IF TASK_FDIV
    PUBLIC l_f32_div
    EXTERN m32_fsdiv_callee
    defc l_f32_div = m32_fsdiv_callee
    PUBLIC ___fsdiv
___fsdiv:
    ld hl, sp+2
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    push de
    push bc
    ld hl, sp+10
    ld a, (hl+)
    ld c, a
    ld a, (hl+)
    ld b, a
    ld a, (hl+)
    ld e, a
    ld a, (hl)
    ld d, a
    ld l, c
    ld h, b
    call m32_fsdiv_callee
    ld c, l
    ld b, h
    ld l, e
    ld h, d
    ld e, c
    ld d, b
    ret
ENDIF
ENDIF

IF __CPU_Z80
    ; z80 m32_fsadd_callee negates a mantissa with this helper.
    ; inc de is not an 8080 instruction; 8080 and 8085 math32 do not call it.
    PUBLIC l_neg_dehl
l_neg_dehl:
    ld a, l
    cpl
    ld l, a
    ld a, h
    cpl
    ld h, a
    ld a, e
    cpl
    ld e, a
    ld a, d
    cpl
    ld d, a
    inc l
    ret nz
    inc h
    ret nz
    inc de
    ret

    ; Upstream sdcc 4.6 sdcccall(1) returns a float with DE = the low
    ; word (E = byte 0) and HL = the high word (H = byte 3). The right
    ; operand is pushed in memory order and the callee drops it.
    ; math32 wants D = byte 3 and the left operand under the return.
    ; zsdcc calls ___fsadd_callee / ___fsdiv_callee instead, which the
    ; math32 library already provides, so those names are not defined here.
    SECTION code_l_sdcc
    ; zsdcc -SO2/--opt-code-size copies a float through IX. The library
    ; was built for the IX frame, which is what zsdcc emits here.
    PUBLIC ____sdcc_4_push_hlix
    PUBLIC ____sdcc_4_copy_srcd_hlix_dst_deix
    PUBLIC ____sdcc_4_ldi_save_bc
    PUBLIC ____sdcc_4_copy_src_mhl_dst_deix_0

____sdcc_4_push_hlix:
    pop af
    push af
    push af
    push af
    push de
    push ix
    pop de
    add hl, de
    ex de, hl
    ld hl, 4
    add hl, sp
    ex de, hl
    ldi
    ldi
    ldi
    ld a, (hl)
    ld (de), a
    inc bc
    inc bc
    inc bc
    pop de
    ret

____sdcc_4_copy_srcd_hlix_dst_deix:
    push ix
    EXSPHL
    add hl, de
    ex de, hl
    pop hl
    add hl, de
    ldi
    ldi
    ldi
    ld a, (hl)
    ld (de), a
    ret

____sdcc_4_copy_src_mhl_dst_deix_0:
    ldi
    ldi
    ldi
    ld a, (hl)
    ld (de), a
    inc bc
    inc bc
    inc bc
    ret

    defc ____sdcc_4_ldi_save_bc = ____sdcc_4_copy_src_mhl_dst_deix_0

    PUBLIC ___fsadd
    PUBLIC ___fsdiv
    PUBLIC ___addsf3
    PUBLIC ___divsf3
    PUBLIC __fadd
    PUBLIC __fdiv
    PUBLIC __tmp32
    EXTERN m32_fsadd_callee
    EXTERN m32_fsdiv_callee

; llvm-z80 names the same sdcccall(1) soft-float entry ___addsf3.
    defc ___addsf3 = ___fsadd
    defc ___divsf3 = ___fsdiv

___fsadd:
    xor a
    jp fs_sdcc_op
___fsdiv:
    ld a, 1
fs_sdcc_op:
    ld (fs_op), a
    ld a, e
    ld (fs_left), a
    ld a, d
    ld (fs_left+1), a
    ld a, l
    ld (fs_left+2), a
    ld a, h
    ld (fs_left+3), a
    pop hl
    ld (fs_ret), hl
    pop hl
    pop de
    ld (fs_rhl), hl
    ld (fs_rde), de
    ld hl, (fs_ret)
    push hl
    ld hl, (fs_left+2)
    push hl
    ld hl, (fs_left)
    push hl
    ld de, (fs_rde)
    ld hl, (fs_rhl)
    ld a, (fs_op)
    or a
    jp z, fs_sdcc_add
    call m32_fsdiv_callee
    jp fs_sdcc_ret
fs_sdcc_add:
    call m32_fsadd_callee
fs_sdcc_ret:
    push hl
    ex de, hl
    pop de
    ret

; uc80: DEHL is the left binary32 (L = byte 0, D = byte 3) and __tmp32
; is the right one, little-endian. math32 wants the right in DEHL and
; the left under the return address, which it drops. The result is
; the same DEHL order uc80 stores.
__fadd:
    ld (fs_left), hl
    ld (fs_left+2), de
    ld hl, (fs_left+2)
    push hl
    ld hl, (fs_left)
    push hl
    ld hl, (__tmp32+2)
    ld d, h
    ld e, l
    ld hl, (__tmp32)
    call m32_fsadd_callee
    ret

__fdiv:
    ld (fs_left), hl
    ld (fs_left+2), de
    ld hl, (fs_left+2)
    push hl
    ld hl, (fs_left)
    push hl
    ld hl, (__tmp32+2)
    ld d, h
    ld e, l
    ld hl, (__tmp32)
    call m32_fsdiv_callee
    ret

    SECTION bss
fs_left:
    defs 4
fs_rde:
    defs 2
fs_rhl:
    defs 2
fs_ret:
    defs 2
fs_op:
    defb 0
__tmp32:
    defs 4
ENDIF
ENDIF

; memcpy for the three ABIs. The body is code_lib, so a call is not
; kernel bytes. z80 uses ldir. 8080, 8085 and gbz80 walk a byte at
; a time (gbz80 with the native sp-relative loads and jr).
; n = 0 copies nothing.

    SECTION code_lib

IF ABI_SMALLC
    PUBLIC _memcpy
    PUBLIC _memcpy_callee
    defc _memcpy_callee = _memcpy
_memcpy:
IF __CPU_GBZ80__
    ld hl, sp+2
ELSE
    ld hl, 2
    add hl, sp
ENDIF
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
IF __CPU_GBZ80__
    push de
    ld d, h
    ld e, l
    pop hl
ELSE
    ex de, hl
ENDIF
    jp ref_rt_memcpy
ENDIF

IF ABI_ZSDCC
    PUBLIC _memcpy
    PUBLIC _memcpy_callee
    defc _memcpy_callee = _memcpy
_memcpy:
    ; Caller pushed n, src, dst and pops them. ref_rt_memcpy wants
    ; HL = src, DE = dst, BC = n. Swapping here copies the complement
    ; backwards and the destination checksum never changes.
IF __CPU_GBZ80__
    ld hl, sp+6
ELSE
    ld hl, 6
    add hl, sp
ENDIF
    ld c, (hl)
    inc hl
    ld b, (hl)
IF __CPU_GBZ80__
    ld hl, sp+2
ELSE
    ld hl, 2
    add hl, sp
ENDIF
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    jp ref_rt_memcpy
ENDIF

IF ABI_SDCC1
    PUBLIC _memcpy
    PUBLIC _memcpy_callee
    defc _memcpy_callee = _memcpy
_memcpy:
    ; HL = dst, DE = src, n is stacked, callee pops n.
    ex de, hl
    pop af
    pop bc
    push af
    jp ref_rt_memcpy
ENDIF

; HL = src, DE = dst, BC = n. HL returns the original dst.
ref_rt_memcpy:
    push de
    ld a, b
    or c
IF __CPU_GBZ80__
    jr z, ref_rt_memcpy_done
ELSE
    jp z, ref_rt_memcpy_done
ENDIF
IF __CPU_Z80
    ldir
ELSE
ref_rt_memcpy_byte:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec bc
    ld a, b
    or c
IF __CPU_GBZ80__
    jr nz, ref_rt_memcpy_byte
ELSE
    jp nz, ref_rt_memcpy_byte
ENDIF
ENDIF
ref_rt_memcpy_done:
    pop hl
    ret

; sccz80 switch helper. The table is the return address: pairs of
; code address, case value, ended by a zero address. jp so the same
; routine assembles for the 8080.
    SECTION code_l_sccz80
    PUBLIC l_case
    PUBLIC ___divuint

l_case:
    ex de, hl
    pop hl
l_case_loop:
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld a, b
    or c
    jp z, l_case_go
    ld a, (hl)
    inc hl
    cp e
    ld a, (hl)
    inc hl
    jp nz, l_case_loop
    cp d
    jp nz, l_case_loop
    ld h, b
    ld l, c
l_case_go:
    jp (hl)

; sdcc unsigned divide. HL = dividend, DE = divisor, quotient in DE.
___divuint:
    call l_divu_16_16x16
    ex de, hl
    ret

; zsdcc callee. Stack is divisor, dividend, return. Quotient in HL.
    PUBLIC __divuint_callee
__divuint_callee:
    pop af
    pop hl
    pop de
    push af
    jp l_divu_16_16x16

; llvm-z80 and uc80 helpers. z80 only: the multiply uses srl/sla and
; the indirect call uses IY. Nothing on 8080 or 8085 references them.
IF __CPU_Z80
    PUBLIC ___udivhi3
    PUBLIC ___mulhi3
    PUBLIC __call_iy
    PUBLIC __callhl
    PUBLIC __div16
    PUBLIC __div16b
    PUBLIC __mod16b
    PUBLIC __divrem

; llvm-z80 compiler-rt: HL = dividend, DE = divisor, quotient in DE.
    defc ___udivhi3 = ___divuint

; llvm-z80 compiler-rt: DE = (HL * DE) mod 65536. BC is preserved.
___mulhi3:
    push bc
    ld b, h
    ld c, l
    ld hl, 0
    ld a, 16
mul16_lp:
    srl d
    rr e
    jp nc, mul16_no
    add hl, bc
mul16_no:
    sla c
    rl b
    dec a
    jp nz, mul16_lp
    ex de, hl
    pop bc
    ret

; Address in IY. JP leaves the return address for the callee.
__call_iy:
    jp (iy)

; Address in HL. Same tail-call shape.
__callhl:
    jp (hl)

; uc80: HL = DE / HL, remainder in DE. BC is preserved.
__div16:
    push bc
    call l_div_u
    ld (__divrem), de
    pop bc
    ret

; uc80: HL = DE / L, with H = 0 on entry. Remainder in DE.
__div16b:
    ld h, 0
    jp __div16

; uc80: HL = DE % L.
__mod16b:
    call __div16b
    ex de, hl
    ret

    SECTION bss
__divrem:
    defs 2
ENDIF
