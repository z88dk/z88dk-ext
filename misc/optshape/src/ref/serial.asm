; Serial-out reference. The destination pointer is unused: the
; check is the port log, and bench_result is n. Each ABI loads src
; into HL and n into BC and leaves the destination alone.
;
; Loop, 11 bytes. On z80 each byte is 48 T, and the untaken last
; jp nz is also 10:
;   ld a,(hl) 7 / out (n),a 11 / inc hl 6 / dec bc 6
;   ld a,b 4 / or c 4 / jp nz 10
; The proposal's z80 row names out (c), a. That instruction is 12 T
; here, and __sfr __at lowers to out (n), a, so the reference uses
; the immediate form on z80 as well. 8080 and 8085 use the same
; instructions. Their ticks model does not charge 48 T for this
; loop; the measured total is the record.
; Both goals share this loop. It is the short form and the fast form.
;
; Seed 0x1357, n = 151. z80 loop cost is 48*151 = 7248.
; Measured ticks, remainder, kernel bytes:
;   z80 smallc and zsdcc: 7477, remainder 229, 26 bytes
;   z80 sdcccall(1):      7391, remainder 143, 15 bytes
;   8080 smallc:          7172 ticks, 26 bytes
;   8085 smallc:          7326 ticks, 26 bytes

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

IF ABI_SDCC1
_kernel:
    ; HL = dst, DE = src, n is stacked. Callee pops n.
    ; DE holds the return address across the loop.
    ex de, hl
    pop de
    pop bc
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
