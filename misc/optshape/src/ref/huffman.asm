; Iterative Huffman reference. One sequence serves both goals. The
; walk is cvu_get_huffman_iterative: shift the buffer, refill when
; bit == 8 (the shift is then discarded), then test the low bit.
; Left leaf is ls <= current < rs. Right leaf is current >= bs.
; The input function is inlined as a load from the stream; the C
; source keeps the function pointer.
;
; The node bytes are copied once onto a page-aligned table so a
; lookup is ld hl,table / ld l,offset. The stream pointer is a
; memory word (hf_ip), loaded only at a refill, so the walk needs
; no push/pop of HL around a lookup: any alignment, any length.
; The symbol count is the full 16-bit n. The output pointer is a
; memory word stepped at each emit. (Keeping the stream in HL cost
; a push/pop pair at every descend and emit: 241534 T on z80 smallc
; against 207085 T for the memory-pointer form, at 188 bytes.)
; z80 and gbz80 shift with srl. 8080 and 8085 rotate with rrca; only
; bit 0 is tested, and the buffer is replaced at the next refill.
;
; spth's Coleco IY walker was slower and larger. 8080 and 8085 have
; no IY form.

    INCLUDE "prologue.inc"

    IF __CPU_GBZ80__
    ld a, c
    ld (hf_n), a
    ld a, b
    ld (hf_n+1), a
    ELSE
    ld (hf_n), bc
    ENDIF
    pop de
    IF __CPU_GBZ80__
    ld a, e
    ld (hf_dst), a
    ld a, d
    ld (hf_dst+1), a
    ELSE
    ld (hf_dst), de
    ENDIF
    ld de, hf_nodes
    ; The 32 node bytes and root/ls/bs/rs are contiguous in the
    ; source. The size body copies all 36 in the loop already
    ; started (bss puts the four parameters immediately after
    ; hf_nodes). The speed body keeps a 32-byte loop plus a
    ; direct parameter copy: four more loop trips cost more
    ; ticks than ldir or four stores, and that body is the score.
IF OPT_SPEED
    ld b, 32
ELSE
    ld b, 36
ENDIF
hf_copy:
IF __CPU_GBZ80__
    ld a, (hl+)
    ld (de), a
    inc de
ELSE
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
ENDIF
    dec b
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr nz, hf_copy
    ELSE
    jp nz, hf_copy
    ENDIF
IF OPT_SPEED
IF __CPU_Z80__
    ; root, ls, bs, rs are four contiguous bytes in bss (see the
    ; layout at the end): one ldir replaces four load/store
    ; pairs, smaller and a few ticks faster.
    ld de, hf_root
    ld bc, 4
    ldir
ELSE
    ld a, (hl)
    ld (hf_root), a
    inc hl
    ld a, (hl)
    ld (hf_ls), a
    inc hl
    ld a, (hl)
    ld (hf_bs), a
    inc hl
    ld a, (hl)
    ld (hf_rs), a
    inc hl
ENDIF
ENDIF
    IF __CPU_GBZ80__
    ld a, l
    ld (hf_ip), a
    ld a, h
    ld (hf_ip+1), a
    ELSE
    ld (hf_ip), hl
    ENDIF
    ld b, 8
    ld c, 0

hf_sym:
    IF __CPU_GBZ80__
    ld a, (hf_n)
    ld l, a
    ld a, (hf_n+1)
    ld h, a
    ELSE
    ld hl, (hf_n)
    ENDIF
    ld a, h
    or l
    IF __CPU_GBZ80__
    jp z, hf_stop
    ELSE
    jp z, hf_stop
    ENDIF
    dec hl
    IF __CPU_GBZ80__
    ld a, l
    ld (hf_n), a
    ld a, h
    ld (hf_n+1), a
    ELSE
    ld (hf_n), hl
    ENDIF
    ld a, (hf_root)
    ld d, a
hf_walk:
    ld a, b
    cp 8
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr nz, hf_shift
    ELSE
    jp nz, hf_shift
    ENDIF
    IF __CPU_GBZ80__
    ld a, (hf_ip)
    ld l, a
    ld a, (hf_ip+1)
    ld h, a
    ELSE
    ld hl, (hf_ip)
    ENDIF
    ld a, (hl)
    ld c, a
    inc hl
    IF __CPU_GBZ80__
    ld a, l
    ld (hf_ip), a
    ld a, h
    ld (hf_ip+1), a
    ELSE
    ld (hf_ip), hl
    ENDIF
    ld b, 0
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr hf_bit
    ELSE
    jp hf_bit
    ENDIF
hf_shift:
IF __CPU_Z80 + __CPU_GBZ80__
    srl c
ELSE
    ld a, c
    rrca
    ld c, a
ENDIF
hf_bit:
    inc b
    ld a, c
    and 1
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr nz, hf_right
    ELSE
    jp nz, hf_right
    ENDIF
    ld a, (hf_ls)
    ld e, a
    ld a, d
    cp e
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr c, hf_left_in
    ELSE
    jp c, hf_left_in
    ENDIF
    ld a, (hf_rs)
    ld e, a
    ld a, d
    cp e
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr nc, hf_left_in
    ELSE
    jp nc, hf_left_in
    ENDIF
    ld e, 0
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr hf_emit
    ELSE
    jp hf_emit
    ENDIF
hf_left_in:
    ld e, 0
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr hf_down
    ELSE
    jp hf_down
    ENDIF
hf_right:
    ld a, (hf_bs)
    ld e, a
    ld a, d
    cp e
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr c, hf_right_in
    ELSE
    jp c, hf_right_in
    ENDIF
    ld e, 1
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr hf_emit
    ELSE
    jp hf_emit
    ENDIF
hf_right_in:
    ld e, 1
hf_down:
    ld a, d
    add a, a
    add a, e
    ld hl, hf_nodes
    ld l, a
    ld d, (hl)
    IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
    jr hf_walk
    ELSE
    jp hf_walk
    ENDIF
hf_emit:
    ld a, d
    add a, a
    add a, e
    ld hl, hf_nodes
    ld l, a
    ld a, (hl)
    ld e, a
    IF __CPU_GBZ80__
    ld a, (hf_dst)
    ld l, a
    ld a, (hf_dst+1)
    ld h, a
    ELSE
    ld hl, (hf_dst)
    ENDIF
    ld (hl), e
    inc hl
    IF __CPU_GBZ80__
    ld a, l
    ld (hf_dst), a
    ld a, h
    ld (hf_dst+1), a
    ELSE
    ld (hf_dst), hl
    ENDIF
    ; The walk back to hf_sym is more than 127 bytes on gbz80, so that
    ; CPU keeps jp. On z80 the size body is dense enough that jr
    ; reaches; its ticks are not the score. The speed body keeps jp
    ; (taken jp is 10 T, taken jr is 12 T).
    IF __CPU_Z80__ & (1 - OPT_SPEED)
    jr hf_sym
    ELSE
    jp hf_sym
    ENDIF

hf_stop:
hf_done:
    INCLUDE "epilogue.inc"

    ; bss already used its one section-alignment ALIGN for the bench
    ; buffers. A second ALIGN at asmpc 0 is "ALIGN redefined". This
    ; empty section absorbs the linker's page pad so it is not appended
    ; to code_compiler (that would inflate __code_compiler_size).
    SECTION bss_pad
    defb 0
    SECTION bss_hf
    ALIGN 256
hf_nodes:
    defs 32
    ; Immediately after the nodes so the size body's 36-byte copy
    ; lands root/ls/bs/rs without a second loop. Lookups only use
    ; offsets 0..31, so these four bytes stay off the node page.
hf_root:
    defb 0
hf_ls:
    defb 0
hf_bs:
    defb 0
hf_rs:
    defb 0
hf_n:
    defw 0
hf_dst:
    defw 0
hf_ip:
    defw 0
