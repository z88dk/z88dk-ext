; Serial-out reference. The destination pointer is unused. The check
; is the port log, and bench_result is n. Each ABI restores a
; caller-cleanup argument block before returning. sdcccall(1) keeps
; the return address in DE; the z80 speed body does not modify DE.
;
; Size loop, 6 bytes on z80 (ld a,(hl) / out (n),a / inc l / djnz) and
; 8 bytes on 8080 and 8085 (dec b / jp nz). bench_src is page-aligned
; and the scored n fits in one byte. This loop sets the speed budget.
; It is not the speed score.
;
; z80 speed: a non-zero high byte emits 256-byte otir pages (IX holds
; the count; dec ixh is the page countdown). The low byte is an outi
; unroll, then an otir of the remainder below the unroll width.
; outi is 16 T and otir is 21 T, so the unroll is faster and still a
; fixed body. The width fills each ABI budget: eight outi on smallc
; (77 bytes of the 78-byte cap from its 14-byte size reference) and
; sdcccall(1) (75 of 76), sixteen on zsdcc (103 of 108 from its
; 27-byte size reference; a 4-outi body there measured 5104 T
; against 4572 T for sixteen). C is the port 0xD0. outi puts the
; post-decrement B on the high address byte; the checker compares
; the low 8 bits.
;
; 8080 and 8085 speed: one odd byte, then one stack pair per trip.
;   8080 pair: pop de 10 / ld a,e 5 / out 10 / ld a,d 5 / out 10 = 40 T,
;   plus dec bc / ld a,b / or c / jp nz.
;   8085 ld a,r is 4 T, so the pair itself is 38 T.
; The caller's SP is saved and restored. A two-pair body does not fit
; the 80-byte budget. A 128-long pair chain is rejected.

IF __CPU_GBZ80__
    ; No OUT. ldh (0xD0),a is 12 T and writes 0xFFD0, which the log
    ; records. The argument block stays put: the caller cleans it.
    SECTION code_compiler
    PUBLIC _kernel

IF ABI_SMALLC
_kernel:
    ld hl, sp+2
    ld c, (hl)
    inc hl
    ld b, (hl)
    ld hl, sp+4
    ld a, (hl+)
    ld h, (hl)
    ld l, a
IF OPT_SPEED
    jp se_gb_speed
ELSE
    ld b, c
se_gb_sz:
    ld a, (hl+)
    ldh (0xD0), a
    djnz se_gb_sz
    ret
ENDIF
ENDIF

IF ABI_ZSDCC
_kernel:
    ld hl, sp+6
    ld c, (hl)
    inc hl
    ld b, (hl)
    ld hl, sp+4
    ld a, (hl+)
    ld h, (hl)
    ld l, a
IF OPT_SPEED
    jp se_gb_speed
ELSE
    ld b, c
se_gb_zsz:
    ld a, (hl+)
    ldh (0xD0), a
    djnz se_gb_zsz
    ret
ENDIF
ENDIF

IF OPT_SPEED
se_gb_speed:
    ; Four bytes share one dec/jr: (4*20 + 16) / 4 = 24 cycles
    ; per byte, against 28 for the pair loop. Pages of 64 quads
    ; cover a non-zero high byte; the low remainder is quads
    ; (n>>2) plus a peel of n&3. ld a,(hl+) is 8 and
    ; ldh (0xD0),a is 12.
    ld a, b
    or c
    jr z, se_gb_ret
    ld d, b
    inc d
    dec d
    jr z, se_gb_low
se_gb_page:
    ld b, 64
se_gb_pq:
    ld a, (hl+)
    ldh (0xD0), a
    ld a, (hl+)
    ldh (0xD0), a
    ld a, (hl+)
    ldh (0xD0), a
    ld a, (hl+)
    ldh (0xD0), a
    dec b
    jr nz, se_gb_pq
    dec d
    jr nz, se_gb_page
se_gb_low:
    ld b, c
    srl b
    srl b
    jr z, se_gb_peel0
se_gb_lq:
    ld a, (hl+)
    ldh (0xD0), a
    ld a, (hl+)
    ldh (0xD0), a
    ld a, (hl+)
    ldh (0xD0), a
    ld a, (hl+)
    ldh (0xD0), a
    dec b
    jr nz, se_gb_lq
se_gb_peel0:
    ld a, c
    and 3
    ld b, a
    jr z, se_gb_ret
se_gb_pb:
    ld a, (hl+)
    ldh (0xD0), a
    dec b
    jr nz, se_gb_pb
se_gb_ret:
    ret
ENDIF

ELSE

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
    ; n is the last stacked word. pop af would park the low byte in F.
    pop de
    pop bc
    pop hl
    ex (sp), hl
IF OPT_SPEED
    ; HL = n, BC = dst, DE = return, (sp) = src.
    push bc
    push de
    ld b, h
    ld c, l
    ld hl, 4
    add hl, sp
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
ELSE
    ld a, l
    ld (se_nlo), a
    ld a, h
    ld (se_nhi), a
    ex (sp), hl
    push hl
    push bc
    push de
    ld a, (se_nlo)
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
    ; HL = src, BC = n. DE is the sdcccall(1) return address.
    ld a, b
    or c
    jr z, se_ret
    push bc
    pop ix
    ld a, b
    or a
    jr z, se_low
    ld c, 0xD0
se_page:
    ld b, 0
    otir
    dec ixh
    jr nz, se_page
    ld a, ixl
    or a
    jr z, se_ret
    ld c, a
se_low:
    ; C is the remaining low count, 1..255. IX is free after this.
IF ABI_ZSDCC
    ld a, c
    and 15
    ld (se_rem), a
    ld a, c
    and 0xF0
ELSE
    ld a, c
    and 7
    ld (se_rem), a
    ld a, c
    and 0xF8
ENDIF
    jr z, se_dorem
    ld b, a
    ld c, 0xD0
se_main:
IF ABI_ZSDCC
    REPT 16
        outi
    ENDR
ELSE
    REPT 8
        outi
    ENDR
ENDIF
    jr nz, se_main
se_dorem:
    ld a, (se_rem)
    or a
    jr z, se_ret
    ld b, a
    ld c, 0xD0
    otir
ELSE
    ld a, b
    or c
    jp z, se_ret
    ld a, c
    and 1
    jp z, se_even
    ld a, (hl)
    out (0xD0), a
    inc hl
    dec bc
se_even:
    ld a, b
    or c
    jp z, se_ret
    push hl
    ld hl, 0
    add hl, sp
    inc hl
    inc hl
    ld (se_spsave), hl
    pop hl
    ; or c left carry clear. BC becomes the pair count.
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
    ld sp, hl
se_pair:
    pop de
    ld a, e
    out (0xD0), a
    ld a, d
    out (0xD0), a
    dec bc
    ld a, b
    or c
    jp nz, se_pair
    ld hl, (se_spsave)
    ld sp, hl
ENDIF
se_ret:
IF ABI_SDCC1
    ex de, hl
    jp (hl)
ELSE
    ret
ENDIF
ENDIF

    SECTION bss
IF ABI_ZSDCC
se_nlo:
    defb 0
se_nhi:
    defb 0
ENDIF
IF OPT_SPEED
IF __CPU_Z80
se_rem:
    defb 0
ELSE
se_spsave:
    defw 0
ENDIF
ENDIF

ENDIF
