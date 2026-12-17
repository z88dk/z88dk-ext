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
    ld hl, (_bench_seed)
    ld a, l
    and 0x1F
    add a, 224
    ld c, a
    ld b, 0
    ld (_bench_n), bc
    ld hl, (_bench_seed)
    ld de, bench_src
    ld bc, 256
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
    ld hl, bench_src
    ld de, bench_dst
    ld bc, 256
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
IF TASK_SCREEN
    ld hl, 0
    ld de, bench_dst
    ld bc, (_bench_n)
sum_screen:
    ld a, (de)
    add a, l
    ld l, a
    ld a, h
    adc a, 0
    ld h, a
    add hl, hl
    jp nc, sum_screen_nc
    inc hl
sum_screen_nc:
    inc de
    dec bc
    ld a, b
    or c
    jp nz, sum_screen
    ld (_bench_result), hl
    ret
ENDIF
IF TASK_SERIAL
    ld hl, (_bench_n)
    ld (_bench_result), hl
    ret
ENDIF

    SECTION bss
    ; Page-align the buffers so a one-byte pointer walk can use inc l
    ; / inc e inside 256 bytes without crossing a page. n is at most 256.
    ALIGN 256
bench_src:
    defs 256
bench_dst:
    defs 256
