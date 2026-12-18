; Insertion-sort reference. The size body is the short sequence and
; sets the speed budget. The speed body is the key table under
; OPT_SPEED. Both follow the
; stdcbench shape: 20 sprites of 4 bytes, Coleco signed Y, stable
; insertion sort, then the inner update (i % 20, +30 when i % 8 == 0,
; then +1, clamp to [-32, 207]) run n times.
;
; The sprite table and the index list live in BSS, as the C globals
; do, so they are not part of the kernel-byte score. Y is stored at
; stride 4. The compare uses (stored + 32): that unsigned order is
; the signed Coleco order, and an equal key stops the shift.
;
; % 20 is a running counter, % 8 is AND 7 of the low byte of i, which
; is i % 8 for every uint16 i. i and n are full 16-bit counts. jp is
; used on z80, 8080 and 8085 (jr and djnz are not 8080 or 8085
; instructions; a taken jp is also cheaper than a taken jr on z80).
; On gbz80 a taken jp costs more than a taken jr, so the hot
; is_while / is_place / is_sfor jumps are jr there.
;
; The Coleco Y key (stored byte + 32) is inlined at both sort sites
; of the size body. BC is free inside is_sort, so the key lives in C
; and the shift index j in B for the whole inner loop. so_i and
; so_temp stay in memory, touched once per insertion. A subroutine
; for the key cost a call and a return at every compare: inlining it
; and keeping key/j in BC measured 1845717 T on z80 smallc against
; 2278026 T for the memory-variable subroutine form, at 305 kernel
; bytes. That body is the size reference. It sets the speed budget.
;
; Speed (OPT_SPEED): the same outer update, with the key kept in a
; 20-byte table. Before the n loop, is_keys[i] = sprite[i].y + 32.
; After each Y store the new key is written (DE still holds i * 4
; from the sprite address). Both probes load the key byte. C and B
; stay the inserted key and the shift index. Rebuilding the table on
; every sort is slower than the inline body. Measured speed at
; n = 247: 1699002 T / 333 bytes on z80 smallc and zsdcc, 1714849 T /
; 336 bytes on 8080, 1682834 T / 331 bytes on 8085, 1698955 T / 327
; bytes on sdcc1. The marginal cost, (ticks(247) - ticks(225)) / 22,
; is 6639.64 / 6702.14 / 6581.36 on z80 / 8080 / 8085.

    INCLUDE "prologue.inc"

    ld (is_n), bc
    ld de, is_sprites
    ld b, 80
is_copy:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec b
    jp nz, is_copy
    ld hl, is_list
    ld b, 20
    ld c, 0
is_id:
    ld (hl), c
    inc hl
    inc c
    dec b
    jp nz, is_id
    xor a
    ld (is_i), a
    ld (is_i+1), a
    ld (is_m), a

IF OPT_SPEED
    ; One fill. A table rebuilt inside every is_sort measured slower
    ; than the inlined size body (2016779 T on z80 smallc).
    ld hl, is_sprites
    ld de, is_keys
    ld b, 20
is_keyfill:
    ld a, (hl)
    add a, 32
    ld (de), a
    inc de
    ld a, l
    add a, 4
    ld l, a
    jp nc, is_keyfill_nc
    inc h
is_keyfill_nc:
    dec b
    jp nz, is_keyfill
ENDIF

is_outer:
    ld a, (is_i)
    ld hl, is_n
    cp (hl)
    jp nz, is_go
    ld a, (is_i+1)
    inc hl
    cp (hl)
    jp z, is_done
is_go:
    ld a, (is_m)
    add a, a
    add a, a
    ld e, a
    ld d, 0
    ld hl, is_sprites
    add hl, de
    ld c, (hl)
    ld b, 0
    ld a, c
    cp 224
    jp c, is_wide
    ld b, 0xFF
is_wide:
    ld a, (is_i)
    and 7
    jp nz, is_no30
    ld a, c
    add a, 30
    ld c, a
    ld a, b
    adc a, 0
    ld b, a
is_no30:
    inc bc
    ld a, b
    add a, a
    jp c, is_neg
    ld a, c
    sub 208
    ld a, b
    sbc a, 0
    jp c, is_store
    ld bc, 207
    jp is_store
is_neg:
    ld a, c
    sub 0xE0
    ld a, b
    sbc a, 0xFF
    jp nc, is_store
    ld bc, 0xFFE0
is_store:
    ld a, c
    ld (hl), a
IF OPT_SPEED
    ; DE is still i * 4 and D is 0. Two rotates make the key index.
    ld a, e
    rrca
    rrca
    ld e, a
    ld a, c
    add a, 32
    ld hl, is_keys
    add hl, de
    ld (hl), a
ENDIF
    ld a, (is_m)
    inc a
    cp 20
    jp c, is_m_ok
    xor a
is_m_ok:
    ld (is_m), a
    call is_sort
    ld hl, is_i
    inc (hl)
    jp nz, is_outer
    inc hl
    inc (hl)
    jp is_outer

is_done:
    pop de
    ld hl, is_list
    ld b, 20
is_out_list:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec b
    jp nz, is_out_list
    ld hl, is_sprites
    ld b, 20
is_out_y:
    ld a, (hl)
    ld (de), a
    inc de
    ld a, l
    add a, 4
    ld l, a
    jp nc, is_out_y_nc
    inc h
is_out_y_nc:
    dec b
    jp nz, is_out_y

    INCLUDE "epilogue.inc"

is_sort:
    ld a, 1
    ld (so_i), a
is_sfor:
    ld a, (so_i)
    cp 20
    ret nc
    ld e, a
    ld d, 0
    ld hl, is_list
    add hl, de
    ld a, (hl)
    ld (so_temp), a
    push hl
IF OPT_SPEED
    ld e, a
    ld d, 0
    ld hl, is_keys
    add hl, de
    ld c, (hl)
ELSE
    add a, a
    add a, a
    ld e, a
    ld d, 0
    ld hl, is_sprites
    add hl, de
    ld a, (hl)
    add a, 32
    ld c, a
ENDIF
    pop hl
    ld a, (so_i)
    ld b, a
is_while:
    ld a, b
    or a
IF __CPU_GBZ80__
    jr z, is_place
ELSE
    jp z, is_place
ENDIF
    dec hl
    ld a, (hl)
    push hl
IF OPT_SPEED
    ld e, a
    ld d, 0
    ld hl, is_keys
    add hl, de
    ld a, (hl)
    ld e, a
    ld a, c
    cp e
ELSE
    add a, a
    add a, a
    ld e, a
    ld d, 0
    ld hl, is_sprites
    add hl, de
    ld a, (hl)
    add a, 32
    ld e, a
    ld a, c
    cp e
ENDIF
    pop hl
IF __CPU_GBZ80__
    jr nc, is_back
ELSE
    jp nc, is_back
ENDIF
    ld a, (hl)
    inc hl
    ld (hl), a
    dec hl
    dec b
IF __CPU_GBZ80__
    jr is_while
ELSE
    jp is_while
ENDIF
is_back:
    inc hl
is_place:
    ld a, (so_temp)
    ld (hl), a
    ld a, (so_i)
    inc a
    ld (so_i), a
IF __CPU_GBZ80__
    jr is_sfor
ELSE
    jp is_sfor
ENDIF

    SECTION bss
is_sprites:
    defs 80
is_list:
    defs 20
is_n:
    defw 0
is_i:
    defw 0
is_m:
    defb 0
so_i:
    defb 0
so_temp:
    defb 0
IF OPT_SPEED
is_keys:
    defs 20
ENDIF
