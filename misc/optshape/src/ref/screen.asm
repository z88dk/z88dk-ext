; Screen-copy reference.
;
; z80 size: ldir. 2 bytes, 21 T on every byte but the last (16 T).
; That is the shortest documented copy. A single ldi / jp loop is
; 16 + 10 = 26 T and loses to ldir.
;
; z80 speed: 256 ldi instructions, entered by add ix,bc / jp (ix).
; ldi is 2 bytes and 16 T, and it copies even when BC underflows, so
; the chain does not stop early. Skip = (256 - low byte of n) mod 256,
; times 2. n = 256 has a low byte of 0 and runs all 256. n = 0 is the
; same pattern and is outside the 1..256 domain. The harness does not
; read IX after the call.
;
; 8080 and 8085 have no ldir. Size is one byte per trip, 8 bytes of
; loop, B counter, inc l / inc e (page-aligned buffers):
;   8080: ld a,(hl) 7 / ld (de),a 7 / inc l 5 / inc e 5 / dec b 5 / jp 10
;         = 39 T
;   8085: the same with inc r = 4 and dec b = 4, jp nz taken = 10, = 36 T
;
; 8080 and 8085 speed: one odd byte if n is odd, then 128 pair copies
; and no loop-back. n = 0 copies nothing. n = 256 is 128 pairs.
;   8085: pop hl 10 / ld (de),hl 10 / inc de 6 / inc de 6 = 32 T, 4 bytes.
;         16 T per byte. jp (hl) enters the chain. DE stays the dest.
;   8080: pop bc 10 / ld (hl),c 7 / inc hl 5 / ld (hl),b 7 / inc hl 5
;         = 34 T, 5 bytes, 17 T per byte. jp (hl) is the only computed
;         jump and the chain needs HL as the destination, so the entry
;         patches the address of one jp. The caller's SP is saved in
;         this section, not in BSS, and restored before the epilogue.
;
; Screen-copy is an I/O task. The 5 percent entry rule does not apply.

    INCLUDE "prologue.inc"

    pop de
IF __CPU_Z80
IF OPT_SPEED
    xor a
    sub c
    ld c, a
    ld b, 0
    ld ix, sc_chain
    add ix, bc
    add ix, bc
    jp (ix)
sc_chain:
    REPT 256
        ldi
    ENDR
ELSE
    ldir
ENDIF
ELSE
IF OPT_SPEED
    ld a, c
    and 1
    jp z, sc_even
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec bc
sc_even:
    push hl
    ld hl, 0
    add hl, sp
    inc hl
    inc hl
    ld (sc_spsave), hl
    pop hl
IF __CPU_8085__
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
    add hl, hl
    add hl, hl
    ld bc, sc85_chain
    add hl, bc
    jp (hl)
sc85_chain:
    REPT 128
        pop hl
        ld (de), hl
        inc de
        inc de
    ENDR
    ld hl, (sc_spsave)
    ld sp, hl
ELSE
    ld (sc_src), hl
    ex de, hl
    ld (sc_dst), hl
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
    add hl, hl
    add hl, bc
    ld bc, sc80_chain
    add hl, bc
    ld (sc_go + 1), hl
    ld hl, (sc_src)
    ld sp, hl
    ld hl, (sc_dst)
    jp sc_go
sc_go:
    jp 0
sc80_chain:
    REPT 128
        pop bc
        ld (hl), c
        inc hl
        ld (hl), b
        inc hl
    ENDR
    ld hl, (sc_spsave)
    ld sp, hl
ENDIF
ELSE
    ld b, c
sc_size:
    ld a, (hl)
    ld (de), a
    inc l
    inc e
    dec b
    jp nz, sc_size
ENDIF
ENDIF

    INCLUDE "epilogue.inc"

IF OPT_SPEED
IF __CPU_Z80
ELSE
sc_spsave:
    defw 0
IF __CPU_8085__
ELSE
sc_src:
    defw 0
sc_dst:
    defw 0
ENDIF
ENDIF
ENDIF
