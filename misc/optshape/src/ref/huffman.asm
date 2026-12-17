; Iterative Huffman reference. One sequence serves both goals. The
; walk is cvu_get_huffman_iterative: shift the buffer, refill when
; bit == 8 (the shift is then discarded), then test the low bit.
; Left leaf is ls <= current < rs. Right leaf is current >= bs.
; The input function is inlined as a load from the stream; the C
; source keeps the function pointer.
;
; The node bytes are copied once onto a page-aligned table so a
; lookup is ld hl,table / ld l,offset. The stream itself is a full
; pointer: inc hl, any alignment, any length. The symbol count is
; the full 16-bit n. Output is inc de through a saved pointer.
; z80 shifts with srl. 8080 and 8085 rotate with rrca; only bit 0 is
; tested, and the buffer is replaced at the next refill.
;
; spth's Coleco IY walker was slower and larger. 8080 and 8085 have
; no IY form.

    INCLUDE "prologue.inc"

    ld (hf_n), bc
    pop de
    ld (hf_dst), de
    ld de, hf_nodes
    ld b, 32
hf_copy:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec b
    jp nz, hf_copy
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
    ld b, 8
    ld c, 0

hf_sym:
    push hl
    ld hl, (hf_n)
    ld a, h
    or l
    jp z, hf_stop
    dec hl
    ld (hf_n), hl
    pop hl
    ld a, (hf_root)
    ld d, a
hf_walk:
    ld a, b
    cp 8
    jp nz, hf_shift
    ld a, (hl)
    ld c, a
    inc hl
    ld b, 0
    jp hf_bit
hf_shift:
IF __CPU_Z80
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
    jp nz, hf_right
    ld a, (hf_ls)
    ld e, a
    ld a, d
    cp e
    jp c, hf_left_in
    ld a, (hf_rs)
    ld e, a
    ld a, d
    cp e
    jp nc, hf_left_in
    ld e, 0
    jp hf_emit
hf_left_in:
    ld e, 0
    jp hf_down
hf_right:
    ld a, (hf_bs)
    ld e, a
    ld a, d
    cp e
    jp c, hf_right_in
    ld e, 1
    jp hf_emit
hf_right_in:
    ld e, 1
hf_down:
    ld a, d
    add a, a
    add a, e
    push hl
    ld hl, hf_nodes
    ld l, a
    ld d, (hl)
    pop hl
    jp hf_walk
hf_emit:
    ld a, d
    add a, a
    add a, e
    push hl
    ld hl, hf_nodes
    ld l, a
    ld a, (hl)
    pop hl
    push bc
    push hl
    ld c, a
    ld hl, (hf_dst)
    ld (hl), c
    inc hl
    ld (hf_dst), hl
    pop hl
    pop bc
    jp hf_sym

hf_stop:
    pop hl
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
hf_n:
    defw 0
hf_dst:
    defw 0
hf_root:
    defb 0
hf_ls:
    defb 0
hf_bs:
    defb 0
hf_rs:
    defb 0
