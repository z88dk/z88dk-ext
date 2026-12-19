; Shared entry for a reference kernel.
; On exit: HL = src, BC = n, and the destination pointer is one stack
; slot above the return address. The caller-cleanup ABIs leave their
; argument block alone. sdcccall(1) still has the stacked length under
; the return address, and the epilogue pops it.
;
;   smallc (sccz80, 80cc): push dst, src, n; caller pops
;   zsdcc:                 push n, src, dst; caller pops
;   sdcccall(1):           HL = dst, DE = src, push n; callee pops n
;
; smallc and zsdcc walk the argument block once (18 bytes). The
; previous three-walk entry was 23 bytes. 8085 smallc uses LDSI / LHLX
; (13 bytes): ld de,sp+* is 2 bytes / 10 T, ld hl,(de) is 1 byte / 10 T.

    SECTION code_compiler
    PUBLIC _kernel

IF ABI_SMALLC
IF __CPU_GBZ80__
_kernel:
    ; ld hl,sp+n is native. ex de,hl would be a 4-byte one-way move.
    ld hl, sp+2
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl+)
    ld h, (hl)
    ld l, a
    push hl
    ld h, d
    ld l, e
ELSE
IF __CPU_8085__
_kernel:
    ld de, sp+2
    ld hl, (de)
    ld b, h
    ld c, l
    ld de, sp+4
    ld hl, (de)
    push hl
    ld de, sp+8
    ld hl, (de)
    ex (sp), hl
ELSE
_kernel:
    ld hl, 2
    add hl, sp
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a
    push hl
    ex de, hl
ENDIF
ENDIF
ENDIF

IF ABI_ZSDCC
IF __CPU_GBZ80__
_kernel:
    ld hl, sp+2
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl+)
    push de
    ld d, (hl)
    ld e, a
    inc hl
    ld c, (hl)
    inc hl
    ld b, (hl)
    ld h, d
    ld l, e
ELSE
_kernel:
    ld hl, 2
    add hl, sp
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl)
    inc hl
    push de
    ld d, (hl)
    ld e, a
    inc hl
    ld c, (hl)
    inc hl
    ld b, (hl)
    ex de, hl
ENDIF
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
