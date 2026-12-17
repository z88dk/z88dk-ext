; Iterative Huffman reference. One sequence serves both goals. The
; walk is cvu_get_huffman_iterative: shift the buffer, refill when
; bit == 8 (the shift is then discarded), then test the low bit.
; Left leaf is ls <= current < rs. Right leaf is current >= bs.
; The input function is inlined as a load from the stream; the C
; source keeps the function pointer.
;
; Registers across the n symbols: H = source page, L = stream index,
; B = bit count, C = buffer, D = current node. Root, ls, bs and rs
; are loaded once from src[32..35]. The stream starts at src[36].
; z80 shifts with srl. 8080 and 8085 rotate with rrca; only bit 0 is
; tested, and the buffer is replaced at the next refill, so the
; rotated-in bit is never tested.
;
; spth's Coleco IY walker (srl, cp (iy+d), jp (hl) for the input
; function) is the human bar. Translated and called n times on this
; page (seed 0x1357, n = 247, both seeds match): 290597 T / 205 bytes
; smallc and zsdcc, 290550 T / 199 bytes sdcc1. The walker is 89 bytes
; and the input helper is 10. This file is 225901 T / 188 bytes on
; z80 smallc and zsdcc, 242104 / 189 on 8080, 227306 / 184 on 8085,
; 225854 / 182 on sdcc1. 8080 and 8085 have no IY form. The IY kernel
; is slower and larger, so this sequence stays the reference for both
; goals. README.md has the same numbers.

    INCLUDE "prologue.inc"

    ld a, c
    ld (hf_n), a
    ld a, h
    ld (hf_pg), a
    pop de
    ld a, d
    ld (hf_dh), a
    ld a, e
    ld (hf_dl), a
    ld a, (hf_pg)
    ld h, a
    ld l, 32
    ld a, (hl)
    ld (hf_root), a
    inc l
    ld a, (hl)
    ld (hf_ls), a
    inc l
    ld a, (hl)
    ld (hf_bs), a
    inc l
    ld a, (hl)
    ld (hf_rs), a
    inc l
    ld b, 8
    ld c, 0

hf_sym:
    ld a, (hf_n)
    or a
    jp z, hf_done
    dec a
    ld (hf_n), a
    ld a, (hf_root)
    ld d, a
hf_walk:
    ld a, b
    cp 8
    jp nz, hf_shift
    ld a, (hl)
    ld c, a
    inc l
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
    push hl
    ld a, d
    add a, a
    add a, e
    ld l, a
    ld d, (hl)
    pop hl
    jp hf_walk
hf_emit:
    push hl
    ld a, d
    add a, a
    add a, e
    ld l, a
    ld a, (hl)
    pop hl
    push bc
    push hl
    ld c, a
    ld a, (hf_dh)
    ld d, a
    ld a, (hf_dl)
    ld e, a
    ld a, c
    ld (de), a
    inc e
    ld a, e
    ld (hf_dl), a
    pop hl
    pop bc
    jp hf_sym

hf_done:
    INCLUDE "epilogue.inc"

    SECTION bss
hf_n:
    defb 0
hf_pg:
    defb 0
hf_root:
    defb 0
hf_ls:
    defb 0
hf_bs:
    defb 0
hf_rs:
    defb 0
hf_dh:
    defb 0
hf_dl:
    defb 0
