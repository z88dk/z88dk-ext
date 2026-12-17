; Shared entry for a reference kernel.
; On exit: HL = src, BC = n, and the destination pointer is one stack
; slot above the return address. The caller-cleanup ABIs leave their
; argument block alone. sdcccall(1) still has the stacked length under
; the return address, and the epilogue pops it.
;
;   smallc (sccz80, 80cc): push dst, src, n; caller pops
;   zsdcc:                 push n, src, dst; caller pops
;   sdcccall(1):           HL = dst, DE = src, push n; callee pops n

    SECTION code_compiler
    PUBLIC _kernel

IF ABI_SMALLC
_kernel:
    ld hl, 6
    add hl, sp
    ld e, (hl)
    inc hl
    ld d, (hl)
    push de
    ld hl, 6
    add hl, sp
    ld e, (hl)
    inc hl
    ld d, (hl)
    ld hl, 4
    add hl, sp
    ld c, (hl)
    inc hl
    ld b, (hl)
    ex de, hl
ENDIF

IF ABI_ZSDCC
_kernel:
    ld hl, 2
    add hl, sp
    ld e, (hl)
    inc hl
    ld d, (hl)
    push de
    ld hl, 6
    add hl, sp
    ld e, (hl)
    inc hl
    ld d, (hl)
    ld hl, 8
    add hl, sp
    ld c, (hl)
    inc hl
    ld b, (hl)
    ex de, hl
ENDIF

IF ABI_SDCC1
_kernel:
    push hl
    push de
    ld hl, 6
    add hl, sp
    ld c, (hl)
    inc hl
    ld b, (hl)
    pop hl
ENDIF
