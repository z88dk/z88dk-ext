; optshape harness. Assembly, so the C compiler never sees the fill,
; the markers, or the checksum. ORG 0. z88dk-ticks loads the image at 0.
;
; bench_seed starts at 0. The runner patches the linked word. It does
; not recompile. bench_prepare reads that word, fills bench_src, and
; writes n. The timed region is only the kernel call: from the entry of
; bench_begin to the entry of bench_end.

    SECTION code
    ORG 0

    jp start

    PUBLIC _bench_seed
    PUBLIC _bench_result
    PUBLIC _bench_n
    PUBLIC _bench_phase
    PUBLIC bench_src
    PUBLIC bench_dst
    PUBLIC bench_begin
    PUBLIC bench_end
    PUBLIC bench_done

_bench_seed:
    defw 0
_bench_result:
    defw 0
_bench_n:
    defw 0
_bench_phase:
    defb 0

    EXTERN _kernel

start:
    ld sp, 0xFF00
    call bench_prepare
    call bench_begin
IF ABI_SMALLC
    ld hl, bench_dst
    push hl
    ld hl, bench_src
    push hl
    ld hl, (_bench_n)
    push hl
    call _kernel
ENDIF
IF ABI_ZSDCC
    ld hl, (_bench_n)
    push hl
    ld hl, bench_src
    push hl
    ld hl, bench_dst
    push hl
    call _kernel
ENDIF
IF ABI_SDCC1
    ld hl, (_bench_n)
    push hl
    ld hl, bench_dst
    ld de, bench_src
    call _kernel
ENDIF
    call bench_end
    call bench_checksum
    call bench_done
bench_stop:
    jp bench_stop

; Markers live in this file, not in the kernel translation unit, and
; each one stores a different phase so two empty functions cannot share
; an address.
bench_begin:
    ld a, 1
    ld (_bench_phase), a
    ret
bench_end:
    ld a, 2
    ld (_bench_phase), a
    ret
bench_done:
    ld a, 3
    ld (_bench_phase), a
    ret

; n = 224 + (seed & 0x1F), so both scored seeds land in 224..255.
; The base was raised from 64 to 96 in the first review, and from 96
; to 224 in the second, as the byte-sum loops got faster: the proposal
; says to raise n until the 5 percent entry rule holds. The scored
; seeds give n = 247 (0x1357) and n = 225 (0xACE1), inside the
; proposal range 64..256 and inside the 256-byte buffers.
; Then 256 bytes of s = s * 33 + 1, low byte stored. For lib-strlen,
; every byte before the last is forced non-zero and that last byte is 0.
; Destination bytes start as the complement of the source. A prefill of
; 0xFF is not enough: seed 0x1357 stores 0xFF at source index 39, so a
; kernel that skips 0xFF stores matches both seeds. The complement
; differs from the source at every index, including 0 and 0xFF.
bench_prepare:
IF SWEEP
    ; The runner patched _bench_seed and _bench_n. n is not derived
    ; from the seed, so one image can be re-run at several lengths.
ELSE
    ld hl, (_bench_seed)
    ld a, l
    and 0x1F
    add a, 224
    ld c, a
    ld b, 0
    ld (_bench_n), bc
ENDIF
    ld hl, (_bench_seed)
    ld de, bench_src
IF SWEEP
    ld bc, 2048
ELSE
    ld bc, 256
ENDIF
prep_fill:
    push bc
    push de
    ld d, h
    ld e, l
    add hl, hl
    add hl, hl
    add hl, hl
    add hl, hl
    add hl, hl
    add hl, de
    inc hl
    pop de
    ld a, l
    ld (de), a
    inc de
    pop bc
    dec bc
    ld a, b
    or c
    jp nz, prep_fill
IF TASK_HUFFMAN
    ; Patch the runtime tree. Symbol bytes and the bitstream stay the
    ; LCG fill. 0xFF ends the index/value table.
    jp hf_prep_go
hf_tab:
    defb 0, 1, 1, 2
    defb 2, 3, 3, 4
    defb 4, 5, 5, 6
    defb 6, 7, 7, 8
    defb 8, 12, 9, 13
    defb 10, 14, 11, 15
    defb 12, 9, 13, 10
    defb 14, 11, 15, 12
    defb 17, 12
    defb 19, 13
    defb 21, 14
    defb 23, 15
    defb 28, 12
    defb 30, 13
    defb 32, 0
    defb 33, 8
    defb 34, 12
    defb 35, 14
    defb 0xFF
hf_prep_go:
    ld hl, hf_tab
hf_prep:
    ld a, (hl)
    inc hl
    cp 0xFF
    jp z, hf_prep_done
    ld e, a
    ld a, (hl)
    inc hl
    push hl
    ld d, 0
    ld hl, bench_src
    add hl, de
    ld (hl), a
    pop hl
    jp hf_prep
hf_prep_done:
ENDIF
IF TASK_RLE
    ; Copy the LCG page to dst, encode the stream back into src, then
    ; the complement below replaces the scratch. Escape is 0x5A. A run
    ; of 4 is emitted whenever the output count is a multiple of 16 and
    ; four outputs still fit. A source byte equal to the escape is
    ; stored xor 1 so the literal path can still carry it.
    ld hl, bench_src
    ld de, bench_dst
IF SWEEP
    ld bc, 2048
ELSE
    ld bc, 256
ENDIF
rle_copy:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec bc
    ld a, b
    or c
    jp nz, rle_copy
    ld hl, bench_dst
    ld de, bench_src
    ld a, 0x5A
    ld (de), a
    inc de
IF SWEEP
    ld (rle_scratch), hl
    ld hl, 0
    ld (rle_prod), hl
rle_enc:
    ; Stop when produced >= n. BC = produced, HL = n.
    ld bc, (rle_prod)
    ld hl, (_bench_n)
    ld a, b
    cp h
    jp c, rle_more
    jp nz, rle_enc_done
    ld a, c
    cp l
    jp c, rle_more
    jp rle_enc_done
rle_more:
    push hl
    ld hl, (rle_scratch)
    ld a, (hl)
    inc hl
    ld (rle_scratch), hl
    pop hl
    cp 0x5A
    jp nz, rle_vok
    xor 1
rle_vok:
    ld (rle_val), a
    ld a, c
    and 15
    jp nz, rle_lit
    ; Run only when produced + 4 <= n.
    ld a, c
    add a, 4
    ld c, a
    ld a, b
    adc a, 0
    ld b, a
    ld a, h
    cp b
    jp c, rle_lit
    jp nz, rle_run
    ld a, l
    cp c
    jp c, rle_lit
rle_run:
    ld a, 0x5A
    ld (de), a
    inc de
    ld a, 4
    ld (de), a
    inc de
    ld a, (rle_val)
    ld (de), a
    inc de
    ld hl, (rle_prod)
    ld a, l
    add a, 4
    ld l, a
    ld a, h
    adc a, 0
    ld h, a
    ld (rle_prod), hl
    jp rle_enc
rle_lit:
    ld a, (rle_val)
    ld (de), a
    inc de
    ld hl, (rle_prod)
    inc hl
    ld (rle_prod), hl
    jp rle_enc
rle_enc_done:
ELSE
    ld c, 0
rle_enc:
    ld a, (_bench_n)
    cp c
    jp z, rle_enc_done
    jp c, rle_enc_done
    ld a, (hl)
    inc hl
    cp 0x5A
    jp nz, rle_vok
    xor 1
rle_vok:
    ld b, a
    ld a, c
    and 15
    jp nz, rle_lit
    ld a, c
    add a, 4
    push bc
    ld b, a
    ld a, (_bench_n)
    cp b
    pop bc
    jp c, rle_lit
    ld a, 0x5A
    ld (de), a
    inc de
    ld a, 4
    ld (de), a
    inc de
    ld a, b
    ld (de), a
    inc de
    ld a, c
    add a, 4
    ld c, a
    jp rle_enc
rle_lit:
    ld a, b
    ld (de), a
    inc de
    inc c
    jp rle_enc
rle_enc_done:
ENDIF
ENDIF
IF TASK_FADD + TASK_FDIV
    ; Force each of the 64 floats positive with exponent 127. Byte 0
    ; and byte 1 stay the LCG mantissa. The compiler still loads the
    ; values from this page, so it cannot fold them.
    ld hl, bench_src
    ld b, 64
f32_enc:
    inc hl
    inc hl
    ld a, (hl)
    and 0x7F
    or 0x80
    ld (hl), a
    inc hl
    ld (hl), 0x3F
    inc hl
    dec b
    jp nz, f32_enc
ENDIF
    ld hl, bench_src
    ld de, bench_dst
IF SWEEP
    ld bc, 2048
ELSE
    ld bc, 256
ENDIF
prep_dst:
    ld a, (hl)
    cpl
    ld (de), a
    inc hl
    inc de
    dec bc
    ld a, b
    or c
    jp nz, prep_dst
IF TASK_STRLEN
    ld hl, bench_src
    ld bc, (_bench_n)
    dec bc
    ld a, b
    or c
    jp z, prep_zplant
prep_zloop:
    ld a, (hl)
    or a
    jp nz, prep_zkeep
    ld (hl), 1
prep_zkeep:
    inc hl
    dec bc
    ld a, b
    or c
    jp nz, prep_zloop
prep_zplant:
    ld (hl), 0
ENDIF
    ret

bench_checksum:
IF TASK_BYTE_SUM
    ld a, (bench_dst)
    ld l, a
    ld h, 0
    ld (_bench_result), hl
    ret
ENDIF
IF TASK_STRLEN
    ld hl, (bench_dst)
    ld (_bench_result), hl
    ret
ENDIF
IF TASK_SCREEN + TASK_HUFFMAN + TASK_RLE
    ld bc, (_bench_n)
    jp sum_fold
ENDIF
IF TASK_ISORT
    ld bc, 40
    jp sum_fold
ENDIF
IF TASK_FADD + TASK_FDIV
    ld bc, 128
    jp sum_fold
ENDIF
IF TASK_HIST
    ld bc, 16
    jp sum_fold
ENDIF
IF TASK_SWITCH + TASK_INDIRECT
    ld a, (bench_dst)
    ld l, a
    ld h, 0
    ld (_bench_result), hl
    ret
ENDIF
IF TASK_CONSTDIV
    ld hl, (_bench_n)
    ld a, l
    and 0xFE
    ld c, a
    ld b, h
    jp sum_fold
ENDIF
IF TASK_WORDDIV
    ld bc, 2
    jp sum_fold
ENDIF
IF TASK_STRIDE + TASK_MEMCPY
    ld bc, (_bench_n)
    jp sum_fold
ENDIF
IF TASK_SCREEN + TASK_HUFFMAN + TASK_RLE + TASK_ISORT + TASK_FADD + TASK_FDIV + TASK_HIST + TASK_CONSTDIV + TASK_WORDDIV + TASK_STRIDE + TASK_MEMCPY
sum_fold:
    ld hl, 0
    ld a, b
    or c
    jp z, sum_fold_store
    ld de, bench_dst
sum_fold_loop:
    ld a, (de)
    add a, l
    ld l, a
    ld a, h
    adc a, 0
    ld h, a
    add hl, hl
    jp nc, sum_fold_nc
    inc hl
sum_fold_nc:
    inc de
    dec bc
    ld a, b
    or c
    jp nz, sum_fold_loop
sum_fold_store:
    ld (_bench_result), hl
    ret
ENDIF
IF TASK_SERIAL
    ld hl, (_bench_n)
    ld (_bench_result), hl
    ret
ENDIF

    SECTION bss
IF SWEEP
    ; ALIGN has to be the first byte of this section. That sets the
    ; section alignment, so the linker places bss on a page. The defb
    ; then puts both buffers at offset 1. Scratch for the 16-bit
    ; encoder follows the buffers; ahead of ALIGN it would keep the
    ; section from taking that alignment.
    ALIGN 256
    defb 0
bench_src:
    defs 2048
bench_dst:
    defs 2048
rle_prod:
    defw 0
rle_scratch:
    defw 0
rle_val:
    defb 0
ELSE
    ; Page-align the scored buffers. Size references for the short
    ; loops still use inc l / inc e inside this page. Speed references
    ; do not. n for the scored seeds is 224..255.
    ALIGN 256
bench_src:
    defs 256
bench_dst:
    defs 256
ENDIF
