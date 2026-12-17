; Serial-out reference. The destination pointer is unused: the check is the
; port log and bench_result is n. Each ABI loads src into HL and n into BC.
;
; Size loop (OPT_SPEED=0), 11 bytes, 48 T per byte on z80:
;   ld a,(hl) 7 / out (n),a 11 / inc hl 6 / dec bc 6
;   ld a,b 4 / or c 4 / jp nz 10.
; Speed loop (OPT_SPEED=1), two OUTs per trip:
;   (ld a,(hl) / out (n),a / inc hl) x2 = 48 T
;   dec bc / dec bc / ld a,b / or c / jp nz = 30 T
;   78 T per pair, with a 28 T leading byte for odd n (n = 183, 193).
;
; The proposal's z80 row names out (c), a. That is 12 T here; __sfr __at
; lowers to out (n), a at 11 T, so both goals use the immediate form. 8080
; and 8085 have only the immediate form. I/O tasks are exempt from the 5
; percent entry rule. Seed 0x1357, n = 183. Both seeds pass.
; Measured ticks and kernel bytes, speed then size:
;   z80 smallc and zsdcc: 7388 / 45 bytes, 9013 / 26 bytes
;   z80 sdcc1:            7302 / 34 bytes, 8927 / 15 bytes
;   8080 smallc:          6928 / 45 bytes, 8644 / 26 bytes
;   8085 smallc:          7202 / 45 bytes, 8830 / 26 bytes
; The z80 size loop is 48*183 = 8784 T of payload; measured 9013 leaves a
; 229 T remainder (call, entry, exit).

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
se_loop:
    ld a, (hl)
    out (0xD0), a
    inc hl
    dec bc
    ld a, b
    or c
    jp nz, se_loop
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
se_loop:
    ld a, (hl)
    out (0xD0), a
    inc hl
    dec bc
    ld a, b
    or c
    jp nz, se_loop
    ret
ENDIF
ENDIF

IF ABI_SDCC1
_kernel:
    ; HL = dst, DE = src, n is stacked. Callee pops n.
    ; DE holds the return address across the loop.
    ex de, hl
    pop de
    pop bc
IF OPT_SPEED
    jp se_speed
ELSE
se_loop:
    ld a, (hl)
    out (0xD0), a
    inc hl
    dec bc
    ld a, b
    or c
    jp nz, se_loop
    ex de, hl
    jp (hl)
ENDIF
ENDIF

IF OPT_SPEED
se_speed:
    ld a, c
    and 1
    jp z, se_pair
    ld a, (hl)
    out (0xD0), a
    inc hl
    dec bc
se_pair:
se_pair_loop:
    ld a, (hl)
    out (0xD0), a
    inc hl
    ld a, (hl)
    out (0xD0), a
    inc hl
    dec bc
    dec bc
    ld a, b
    or c
    jp nz, se_pair_loop
IF ABI_SDCC1
    ex de, hl
    jp (hl)
ELSE
    ret
ENDIF
ENDIF
