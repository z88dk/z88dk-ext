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
; is i % 8 for every uint16 i. i and n are full 16-bit counts. Jumps
; go through the IJ* macros below: jr on gbz80 (flat 8 cycles,
; taken or not, against jp at 12-16) and in the z80 size body
; (one byte less per jump, ticks unscored there), jp in the z80
; speed body (taken jp 10 T beats taken jr 12 T on the hot
; back-edges) and always on 8080 and 8085, which have no jr.
;
; The Coleco Y key (stored byte + 32) is computed once, in is_key,
; and both size-body sort sites call it. BC is free inside is_sort,
; so the key lives in C and the shift index j in B for the whole
; inner loop. so_i and so_temp stay in memory, touched once per
; insertion. The call costs ticks the size score does not use. A
; memory-resident key measured 2278026 T against 1845717 T for the
; inlined register form on z80 smallc; the speed body does not use
; this routine. The size body sets the speed budget.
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

; Jump choice for this file. gbz80 takes jr everywhere in range
; (a flat 8 cycles against jp at 12-16, and one byte less). The
; z80 size body also takes jr: its ticks are not the score, and
; every converted jump is a byte. The z80 speed body keeps jp,
; whose taken form (10 T) beats taken jr (12 T) on the hot
; back-edges. 8080 and 8085 have no jr and always take jp.
    MACRO IJZ lab
IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
        jr z, lab
    ELSE
        jp z, lab
    ENDIF
    ENDM

    MACRO IJNZ lab
IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
        jr nz, lab
    ELSE
        jp nz, lab
    ENDIF
    ENDM

    MACRO IJC lab
IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
        jr c, lab
    ELSE
        jp c, lab
    ENDIF
    ENDM

    MACRO IJNC lab
IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
        jr nc, lab
    ELSE
        jp nc, lab
    ENDIF
    ENDM

    MACRO IJMP lab
IF __CPU_GBZ80__ | (__CPU_Z80__ & (1 - OPT_SPEED))
        jr lab
    ELSE
        jp lab
    ENDIF
    ENDM


    ld (is_n), bc
    ld de, is_sprites
    ld b, 80
is_copy:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec b
    IJNZ is_copy
    ld hl, is_list
    ld b, 20
    ld c, 0
is_id:
    ld (hl), c
    inc hl
    inc c
    dec b
    IJNZ is_id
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
IF __CPU_8080__
    inc hl
    inc hl
    inc hl
    inc hl
ELSE
    ld a, l
    add a, 4
    ld l, a
    IJNC is_keyfill_nc
    inc h
is_keyfill_nc:
ENDIF
    dec b
    IJNZ is_keyfill
ENDIF

is_outer:
    ld a, (is_i)
    ld hl, is_n
    cp (hl)
    IJNZ is_go
    ld a, (is_i+1)
    inc hl
    cp (hl)
    IJZ is_done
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
    IJC is_wide
    ld b, 0xFF
is_wide:
    ld a, (is_i)
    and 7
    IJNZ is_no30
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
    IJC is_neg
    ld a, c
    sub 208
    ld a, b
    sbc a, 0
    IJC is_store
    ld bc, 207
    IJMP is_store
is_neg:
    ld a, c
    sub 0xE0
    ld a, b
    sbc a, 0xFF
    IJNC is_store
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
    IJC is_m_ok
    xor a
is_m_ok:
    ld (is_m), a
    call is_sort
    ld hl, is_i
    inc (hl)
    IJNZ is_outer
    inc hl
    inc (hl)
    IJMP is_outer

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
    IJNZ is_out_list
    ld hl, is_sprites
    ld b, 20
is_out_y:
    ld a, (hl)
    ld (de), a
    inc de
IF __CPU_8080__ | (1 - OPT_SPEED)
    ; Four inc hl steps the sprite pointer by 4 in 4 bytes,
    ; against 8 for the add/jp carry form below. On 8080 it is
    ; also fewer ticks (5 T against 7+5+10), so both bodies use
    ; it there; on the other CPUs it costs a few ticks more per
    ; sprite (inc hl is 6 T on z80 and 8085, 8 T on gbz80), so
    ; the speed bodies keep the add form and only the size
    ; bodies (whose ticks are not the score) take inc hl.
    inc hl
    inc hl
    inc hl
    inc hl
ELSE
    ld a, l
    add a, 4
    ld l, a
    IJNC is_out_y_nc
    inc h
is_out_y_nc:
ENDIF
    dec b
    IJNZ is_out_y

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
    call is_key
    ld c, a
ENDIF
    pop hl
    ld a, (so_i)
    ld b, a
is_while:
    ld a, b
    or a
    IJZ is_place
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
    call is_key
    ld e, a
    ld a, c
    cp e
ENDIF
    pop hl
    IJNC is_back
    ld a, (hl)
    inc hl
    ld (hl), a
    dec hl
    dec b
    IJMP is_while
is_back:
    inc hl
is_place:
    ld a, (so_temp)
    ld (hl), a
    ld a, (so_i)
    inc a
    ld (so_i), a
    IJMP is_sfor

    ; Size only. A is a sprite index; A comes back as stored Y + 32.
    ; DE and HL are scratch. BC is not touched (C is the inserted
    ; key at the second call).
IF 1 - OPT_SPEED
is_key:
    add a, a
    add a, a
    ld e, a
    ld d, 0
    ld hl, is_sprites
    add hl, de
    ld a, (hl)
    add a, 32
    ret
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
