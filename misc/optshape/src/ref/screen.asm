; Screen-copy reference.
;
; z80, both goals: ldir. 21 T on every byte but the last (16 T). A
; single ldi / jp is 26 T and loses. A chain of 256 ldi is 16 T per
; byte and is not the speed reference: it is a straight-line chain
; proportional to n, entered by a computed jump, and it only covers
; n <= 256. ldir is general for any n except 0, which is skipped.
;
; 8080 and 8085 size: one byte per trip, B counter, inc l / inc e, on
; the page-aligned scored buffers. That short loop sets the speed
; budget. It is not the speed score.
;   8080: ld a,(hl) 7 / ld (de),a 7 / inc l 5 / inc e 5 / dec b 5 / jp 10
;   8085: inc r = 4 and dec b = 4, so 36 T.
;
; 8080 and 8085 speed: one odd byte, then pairs popped from the stack,
; two pairs per trip. The pair count is a full 16-bit value, so any n
; works, including values above 512. inc de / inc hl, any alignment.
; The caller's SP is saved and restored. No computed jump and no chain
; proportional to n. A four-pair body does not fit the budget
; max(4 * size_bytes, size_bytes + 64).
;   8085 pair: pop hl 10 / ld (de),hl 10 / inc de 6 / inc de 6 = 32 T.
;   8080 pair: pop de 10 / ld (hl),e 7 / inc hl 5 / ld (hl),d 7 / inc hl 5
;         = 34 T.

IF OPT_SPEED | __CPU_Z80__ | __CPU_8085__
    INCLUDE "prologue.inc"
ELSE
    ; The 8080 and gbz80 size loops count the low byte in B
    ; (ld b,c below), so their entry is prologue_lo. 8085 keeps
    ; the full prologue even for size: the lo entry would cut
    ; its size reference to 23 bytes and the speed budget to
    ; 92, under the 96-byte speed body, with no 4 bytes of
    ; slack found in that body (the remainder byte rides in
    ; memory because SP is the source pointer in the pair
    ; loop, so push af tricks corrupt the stream). z80 keeps
    ; the full prologue because ldir needs the whole count.
    INCLUDE "prologue_lo.inc"
ENDIF

IF __CPU_GBZ80__
    pop de
    ; (hl+) is 8, ld (de),a is 8, inc de is 8. Eight of those
    ; share one dec/jr: (8*24 + 16) / 8 = 26 per byte. One group
    ; body serves full 256-byte pages (32 groups each) and the
    ; low-byte groups (n>>3). The page count and the low byte
    ; ride on the stack (push bc); the low phase parks an 0xFF
    ; marker in B there instead, popped at the phase exit. DE
    ; is the destination pointer here, so D is not free for the
    ; count. The low 3 bits peel one byte at a time. Size keeps
    ; one byte per trip on the scored page. n = 0 copies nothing.
IF OPT_SPEED
    ld a, b
    or c
    jr z, sc_gb_done
    ld a, b
    or a
    jr z, sc_gb_lowsetup
    dec b
    push bc
sc_gb_ld32:
    ld b, 32
sc_gb_body:
    REPT 8
        ld a, (hl+)
        ld (de), a
        inc de
    ENDR
    dec b
    jr nz, sc_gb_body
    pop bc
    inc b
    jr z, sc_gb_peel0
    dec b
    jr z, sc_gb_lowsetup
    dec b
    push bc
    jr sc_gb_ld32
sc_gb_lowsetup:
    ; B is 0 on both entries (the b = 0 test above and the
    ; dec b test in the body tail), so dec b makes the 0xFF
    ; marker in one byte instead of ld b,0xFF.
    dec b
    push bc
    ld b, c
    srl b
    srl b
    srl b
    jr nz, sc_gb_body
sc_gb_peel0_pop:
    pop bc
sc_gb_peel0:
    ld a, c
    and 7
    ld b, a
    jr z, sc_gb_done
sc_gb_pb:
    ld a, (hl+)
    ld (de), a
    inc de
    dec b
    jr nz, sc_gb_pb
sc_gb_done:
ELSE
    ld b, c
sc_gb_sz:
    ld a, (hl+)
    ld (de), a
    inc de
    djnz sc_gb_sz
ENDIF
ELSE
    pop de
IF __CPU_Z80
    ld a, b
    or c
    jr z, sc_z80_done
    ldir
sc_z80_done:
ELSE
IF OPT_SPEED
    ; HL = src, DE = dst, BC = n. n = 0 stores nothing.
    ld a, c
    and 1
    jp z, sc_even
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec bc
sc_even:
    ld a, b
    or c
    jp z, sc_speed_done
    push hl
    ld hl, 0
    add hl, sp
    inc hl
    inc hl
    ld (sc_spsave), hl
    pop hl
    ; add hl, sp above may set carry. Clear it before the logical shift.
    or a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
IF __CPU_8085__
    ; HL = src, DE = dst. ld (de),hl is the 8085 pair store.
    ld sp, hl
    ld a, c
    and 1
    ld (sc_rem), a
    ; and cleared carry, so this shift is logical.
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
    ld a, b
    or c
    jp z, sc85_onechk
sc85_two:
    pop hl
    ld (de), hl
    inc de
    inc de
    pop hl
    ld (de), hl
    inc de
    inc de
    dec bc
    ld a, b
    or c
    jp nz, sc85_two
sc85_onechk:
    ld a, (sc_rem)
    or a
    jp z, sc_restore
    pop hl
    ld (de), hl
    inc de
    inc de
ELSE
    ; 8080 has no ld (de),hl and no ld sp,de. SP = src, HL = dst.
    ex de, hl
    ld (sc_hold), hl
    ex de, hl
    ld sp, hl
    ld hl, (sc_hold)
    ld a, c
    and 1
    ld (sc_rem), a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
    ld a, b
    or c
    jp z, sc80_onechk
sc80_two:
    pop de
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
    pop de
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
    dec bc
    ld a, b
    or c
    jp nz, sc80_two
sc80_onechk:
    ld a, (sc_rem)
    or a
    jp z, sc_restore
    pop de
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
ENDIF
sc_restore:
    ld hl, (sc_spsave)
    ld sp, hl
sc_speed_done:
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
ENDIF

    INCLUDE "epilogue.inc"

IF OPT_SPEED
IF __CPU_Z80
ELSE
    SECTION bss
sc_spsave:
    defw 0
sc_rem:
    defb 0
IF __CPU_8085__
ELSE
sc_hold:
    defw 0
ENDIF
ENDIF
ENDIF
