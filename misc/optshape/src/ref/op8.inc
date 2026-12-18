; Eight-way opcode. E is the accumulator. D holds the original
; byte for the arm that adds it. The same arms are the switch
; reference and the devirtualised indirect-call reference.
;
; Speed: a jump table. The table sits after the return so it is not
; executed, and it stays in code_compiler so its bytes count.
; Size: a compare chain. It is shorter than the table plus the
; dispatch, and it is still general.

IF OPT_SPEED
    ld e, 0
    ld a, b
    or c
    jp z, op_store
op_loop:
    ld a, (hl)
    inc hl
    ld d, a
    and 7
    add a, a
    push hl
    ld hl, op_tab
    add a, l
    ld l, a
    jp nc, op_in
    inc h
op_in:
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    ld a, d
    jp (hl)
op0:
    inc e
    jp op_next
op1:
    add a, e
    ld e, a
    jp op_next
op2:
    ld a, e
    xor 0x5A
    ld e, a
    jp op_next
op3:
    ld a, e
    add a, a
    ld e, a
    jp op_next
op4:
    ld a, e
    sub 7
    ld e, a
    jp op_next
op5:
    ld a, e
    or 1
    ld e, a
    jp op_next
op6:
    ld a, e
    and 0xF0
    ld e, a
    jp op_next
op7:
    ld a, e
    add a, 3
    ld e, a
op_next:
    pop hl
    dec bc
    ld a, b
    or c
    jp nz, op_loop
op_store:
    pop hl
    ld (hl), e
ELSE
    ld e, 0
    ld a, b
    or c
    jp z, op_store
op_loop:
    ld a, (hl)
    inc hl
    ld d, a
    and 7
    jp z, op0
    dec a
    jp z, op1
    dec a
    jp z, op2
    dec a
    jp z, op3
    dec a
    jp z, op4
    dec a
    jp z, op5
    dec a
    jp z, op6
    jp op7
op0:
    inc e
    jp op_next
op1:
    ld a, d
    add a, e
    ld e, a
    jp op_next
op2:
    ld a, e
    xor 0x5A
    ld e, a
    jp op_next
op3:
    ld a, e
    add a, a
    ld e, a
    jp op_next
op4:
    ld a, e
    sub 7
    ld e, a
    jp op_next
op5:
    ld a, e
    or 1
    ld e, a
    jp op_next
op6:
    ld a, e
    and 0xF0
    ld e, a
    jp op_next
op7:
    ld a, e
    add a, 3
    ld e, a
op_next:
    dec bc
    ld a, b
    or c
    jp nz, op_loop
op_store:
    pop hl
    ld (hl), e
ENDIF
