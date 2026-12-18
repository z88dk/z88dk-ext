; Eight-way opcode. E is the accumulator. D holds the original
; byte for the arm that adds it. The same arms are the switch
; reference and the devirtualised indirect-call reference.
;
; One sequence for both goals: a compare chain. A jump-table
; dispatch was measured on every CPU and ABI in this slice and
; lost on both ticks and bytes (z80 smallc 38372 T / 120 bytes
; against this body's 31905 T / 117 bytes; the table needs a
; push/pop and a word load per byte), so the table is not the
; reference on any row here. The chain is general: any n, any
; buffer address.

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
