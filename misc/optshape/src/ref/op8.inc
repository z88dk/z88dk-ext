; Eight-way opcode. E is the accumulator. D holds the original
; byte for the arm that adds it. The same arms are the switch
; reference and the devirtualised indirect-call reference.
;
; One sequence for both goals: a compare chain. A jump-table
; dispatch was measured on every CPU and ABI in this slice and
; lost on both ticks and bytes (z80 smallc 38372 T / 120 bytes
; against this body's compare chain), because the table costs a
; push/pop and a word load per byte, so the table is not the
; reference on any row here. The chain is general: any n, any
; buffer address.
;
; z80 jumps are jr where the target is in range: a not-taken
; jr cc is 7 T against jp cc at 10 T, and this chain is mostly
; not-taken branches (the arm jumps and the back-edge are the
; taken exceptions, at 12 T against jp's 10 T). Measured on
; z80 smallc, the jr chain is smaller and faster than the jp
; chain it replaced. 8080 and 8085 have no jr.

    ld e, 0
    ld a, b
    or c
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr z, op_store
    ELSE
    jp z, op_store
    ENDIF
op_loop:
IF __CPU_GBZ80__
    ld a, (hl+)
ELSE
    ld a, (hl)
    inc hl
ENDIF
    ld d, a
    and 7
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr z, op0
    ELSE
    jp z, op0
    ENDIF
    dec a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr z, op1
    ELSE
    jp z, op1
    ENDIF
    dec a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr z, op2
    ELSE
    jp z, op2
    ENDIF
    dec a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr z, op3
    ELSE
    jp z, op3
    ENDIF
    dec a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr z, op4
    ELSE
    jp z, op4
    ENDIF
    dec a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr z, op5
    ELSE
    jp z, op5
    ENDIF
    dec a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr z, op6
    ELSE
    jp z, op6
    ENDIF
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr op7
    ELSE
    jp op7
    ENDIF
op0:
    inc e
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr op_next
    ELSE
    jp op_next
    ENDIF
op1:
    ld a, d
    add a, e
    ld e, a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr op_next
    ELSE
    jp op_next
    ENDIF
op2:
    ld a, e
    xor 0x5A
    ld e, a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr op_next
    ELSE
    jp op_next
    ENDIF
op3:
    ld a, e
    add a, a
    ld e, a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr op_next
    ELSE
    jp op_next
    ENDIF
op4:
    ld a, e
    sub 7
    ld e, a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr op_next
    ELSE
    jp op_next
    ENDIF
op5:
    ld a, e
    or 1
    ld e, a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr op_next
    ELSE
    jp op_next
    ENDIF
op6:
    ld a, e
    and 0xF0
    ld e, a
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr op_next
    ELSE
    jp op_next
    ENDIF
op7:
    ld a, e
    add a, 3
    ld e, a
op_next:
    dec bc
    ld a, b
    or c
    IF __CPU_GBZ80__ + __CPU_Z80__
    jr nz, op_loop
    ELSE
    jp nz, op_loop
    ENDIF
op_store:
    pop hl
    ld (hl), e
