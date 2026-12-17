; Serial-out reference. The destination pointer is unused: the check
; is the port log and bench_result is n. Each ABI entry loads src
; into HL and n into BC. The size loop stays inline in each entry
; (a jump to a shared size block would cost more kernel bytes than
; the loop saves); the speed block is shared.
;
; Size loop, one OUT per trip with B as the counter:
;   ld a,(hl) 7 / out (n),a 11 / inc hl 6 / djnz 13 taken = 37 T per
;   byte on z80 (measured slope 37 T on 8080 and 8085 as well, with
;   dec b / jp nz closing the loop there).
; Speed loop:
;   z80: otir. Measured slope 21 T per byte. B is the counter and C
;   is the port low byte (0xD0). ticks reports a 16-bit port: otir
;   puts the post-decrement B on the high byte, and immediate
;   out (n), a puts A there. The checker compares the low byte with
;   0xD0, in order.
;   8080 and 8085: four immediate OUTs per trip with B as the trip
;   counter (dec b / jp nz close), after a remainder loop of n mod 4
;   bytes and a 16-bit shift of BC right by two (high byte first, so
;   n = 256 becomes 64 quads). Measured slope 103 T per quad on 8080,
;   106 T per quad on 8085.
;
; The proposal's z80 row names out (c), a. A single out (c),a is
; 12 T here against 11 T for out (n),a, so the non-block forms use
; the immediate port. otir is the block form of the register port
; and beats both. I/O tasks are exempt from the 5 percent entry
; rule.
;
; Length domain: the B counters are the low byte of n (256 loads 0
; and runs 256 trips). The speed blocks guard n = 0 and a zero trip
; count; the size loops rely on the scored domain (proposal
; 64..256, this harness 224..255).
;
; Seed 0x1357 gives n = 247, both seeds pass. Measured ticks and
; kernel bytes, speed then size:
;   z80 smallc and zsdcc: 5450 / 29 bytes (otir 21 * 247 = 5187,
;     remainder 263), 9367 / 23 bytes (37 * 247 = 9139, remainder 228)
;   z80 sdcc1:            5364 / 18 bytes, 9281 / 12 bytes
;   8080 smallc:          6831 / 77 bytes, 9370 / 25 bytes
;   8085 smallc:          6995 / 77 bytes, 9372 / 25 bytes

    SECTION code_compiler
    PUBLIC _kernel

IF ABI_SMALLC
_kernel:
    ; n at sp+2, src at sp+4. Caller pops.
    ld hl, 2
    add hl, sp
    ld c, (hl)
    inc hl
    ld b, (hl)
    ld hl, 4
    add hl, sp
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
IF OPT_SPEED
    jp se_speed
ELSE
    ld b, c
se_loop_smallc:
    ld a, (hl)
    out (0xD0), a
    inc hl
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
    ; dst at sp+2, src at sp+4, n at sp+6. Caller pops.
    ld hl, 6
    add hl, sp
    ld c, (hl)
    inc hl
    ld b, (hl)
    ld hl, 4
    add hl, sp
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
IF OPT_SPEED
    jp se_speed
ELSE
    ld b, c
se_loop_zsdcc:
    ld a, (hl)
    out (0xD0), a
    inc hl
IF __CPU_Z80
    djnz se_loop_zsdcc
ELSE
    dec b
    jp nz, se_loop_zsdcc
ENDIF
    ret
ENDIF
ENDIF

IF ABI_SDCC1
_kernel:
    ; HL = dst, DE = src, n is stacked. Callee pops n.
    ; DE holds the return address across the loops.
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
    inc hl
IF __CPU_Z80
    djnz se_loop_sdcc1
ELSE
    dec b
    jp nz, se_loop_sdcc1
ENDIF
    ex de, hl
    jp (hl)
ENDIF
ENDIF

IF OPT_SPEED
se_speed:
IF __CPU_Z80
    ld a, b
    or c
    jp z, se_done
    ld b, c
    ld c, 0xD0
    otir
ELSE
    ld a, b
    or c
    jp z, se_done
se_remtest:
    ld a, c
    and 3
    or a
    jp z, se_qsetup
    ld a, (hl)
    out (0xD0), a
    inc hl
    dec bc
    jp se_remtest
se_qsetup:
    ; Logical BC >>= 2. Same correction as screen-copy: the old chain
    ; reloaded the original B and produced 192 quads at n = 256.
    or a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
    or a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
    ld b, c
    ld a, b
    or a
    jp z, se_done
se_quad_loop:
    ld a, (hl)
    out (0xD0), a
    inc hl
    ld a, (hl)
    out (0xD0), a
    inc hl
    ld a, (hl)
    out (0xD0), a
    inc hl
    ld a, (hl)
    out (0xD0), a
    inc hl
    dec b
    jp nz, se_quad_loop
ENDIF
se_done:
IF ABI_SDCC1
    ex de, hl
    jp (hl)
ELSE
    ret
ENDIF
ENDIF
