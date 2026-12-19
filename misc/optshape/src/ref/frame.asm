; frame-array reference.
;
; A 16-byte array lives in the frame this kernel allocates. It does
; not escape: no helper is called with its address. The fill stores
; 0..15 with a loop, so the bytes are emitted code. acc is DE, a
; 16-bit unsigned sum. The checksum reads acc low, acc high, loc[15]
; and loc[0].
;
; After the prologue the stack is dst, then the return. The legacy
; body below pushes the source and the count, then drops SP by 16
; for the frame:
;   sp+0  loc[0]
;   sp+15 loc[15]
;   sp+16 n
;   sp+18 src
;   sp+20 dst
; On z80 both goals keep the source, the count and the sum in the
; primary registers and use EXX only to form loc[k] from SP, so
; nothing is pushed in the byte loop. An IX form (the frame in IX,
; the runtime index added in HL) measured 44122 T on z80 smallc
; against this body's 31671 T, so it is not the speed body. Every
; other CPU walks the same slots from SP. sm83 uses ld hl,sp+d,
; which reaches the whole 16-byte array. 8080 and 8085 have no
; index registers.

MACRO frame_load_ptr
IF __CPU_GBZ80__ | __CPU_8085__
    ld c, (hl+)
    ld b, (hl+)
    ld a, (hl+)
    ld h, (hl)
    ld l, a
    ld de, 0
ELSE
    ld c, (hl)
    inc hl
    ld b, (hl)
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    ex de, hl
    ld de, 0
ENDIF
ENDM

MACRO frame_sp_loop
fa_loop:
    ld a, b
    or c
IF __CPU_Z80__ | __CPU_GBZ80__
    jr z, fa_store
ELSE
    jp z, fa_store
ENDIF
IF __CPU_GBZ80__ | __CPU_8085__
    ld a, (hl+)
ELSE
    ld a, (hl)
    inc hl
ENDIF
    and 15
    push hl
    push bc
    ld c, a
    ld b, 0
IF __CPU_GBZ80__
    ld hl, sp+4
ELSE
    ld hl, 4
    add hl, sp
ENDIF
    add hl, bc
    ld a, (hl)
    inc (hl)
    add a, e
    ld e, a
    ld a, d
    adc a, 0
    ld d, a
    pop bc
    pop hl
    dec bc
IF __CPU_GBZ80__
    jr fa_loop
ELSE
IF __CPU_Z80__
    jr fa_loop
ELSE
    jp fa_loop
ENDIF
ENDIF
ENDM

; Every non-z80 body, for both goals, pushes the source and the
; count, drops SP by 16 for the frame, and drops 20 bytes at the
; store. One expansion per image.
MACRO frame_legacy
    push hl
    push bc
IF __CPU_GBZ80__
    add sp, -16
    ld hl, sp+0
ELSE
    ld hl, -16
    add hl, sp
    ld sp, hl
ENDIF
    xor a
    ld b, 16
fa_fill:
    ld (hl), a
    inc hl
    inc a
IF __CPU_Z80__
    djnz fa_fill
ELSE
IF __CPU_GBZ80__
    dec b
    jr nz, fa_fill
ELSE
    dec b
    jp nz, fa_fill
ENDIF
ENDIF

    frame_load_ptr
    frame_sp_loop

fa_store:
IF __CPU_GBZ80__
    ld hl, sp+15
    ld c, (hl)
    ld hl, sp+0
    ld b, (hl)
    add sp, 20
    pop hl
    ld a, e
    ld (hl+), a
    ld a, d
    ld (hl+), a
    ld a, c
    ld (hl+), a
    ld a, b
    ld (hl), a
ELSE
    ld hl, 15
    add hl, sp
    ld c, (hl)
    ld hl, 0
    add hl, sp
    ld b, (hl)
    ld hl, 20
    add hl, sp
    ld sp, hl
    pop hl
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
    ld (hl), c
    inc hl
    ld (hl), b
ENDIF
ENDM

    INCLUDE "prologue.inc"

IF __CPU_Z80__
    ; n stays in BC. The fill uses A, so the count is not reloaded.
    push hl
    ld hl, -16
    add hl, sp
    ld sp, hl
    xor a
fa_zfill:
    ld (hl), a
    inc hl
    inc a
    cp 16
    jr nz, fa_zfill
    ld e, (hl)
    inc hl
    ld d, (hl)
    ex de, hl
    ld de, 0
fa_zloop:
    ld a, b
    or c
    jr z, fa_zstore
    ld a, (hl)
    inc hl
    and 15
    exx
    ld l, a
    ld h, 0
    add hl, sp
    ld a, (hl)
    inc (hl)
    exx
    add a, e
    ld e, a
    ld a, d
    adc a, 0
    ld d, a
    dec bc
    jr fa_zloop
fa_zstore:
    ; pop bc loads the low byte into C. loc[0] is that byte.
    ; loc[1] lands in B and is replaced with loc[15].
    pop bc
    ld hl, 13
    add hl, sp
    ld b, (hl)
    ld hl, 16
    add hl, sp
    ld sp, hl
    pop hl
    ld (hl), e
    inc hl
    ld (hl), d
    inc hl
    ld (hl), b
    inc hl
    ld (hl), c
ELSE
    frame_legacy
ENDIF

    INCLUDE "epilogue.inc"
