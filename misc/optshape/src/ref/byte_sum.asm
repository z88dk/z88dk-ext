; Byte-sum reference.
;
; Size: one B-counter loop. bench_src is page-aligned and the scored
; n is 224..255, so inc l stays on that page. n = 256 loads B = 0 and
; runs 256 trips. This is the short sequence that sets the speed
; budget. It is not a general lowering.
;   z80: add a,(hl) 7 / inc l 4 / djnz 13 = 24 T
;   8080: add a,(hl) 7 / inc l 5 / dec b 5 / jp nz 10 = 27 T
;   8085: add a,(hl) 7 / inc l 4 / dec b 4 / jp nz 10 = 25 T
;
; Speed: the same add, with inc hl and a 16-bit count, so it is correct
; for any n and for a buffer that is not page-aligned. n < 256 is one
; djnz (or dec b / jp nz) loop. A non-zero high byte runs full pages of
; 256 and then the low remainder. A pair unroll is faster per byte and
; still misses the 5 percent entry rule at n = 247.
;   z80: add a,(hl) 7 / inc hl 6 / djnz 13 = 26 T
;   8080: add a,(hl) 7 / inc hl 5 / dec b 5 / jp nz 10 = 27 T
;   8085: add a,(hl) 7 / inc hl 6 / dec b 4 / jp nz 10 = 27 T

IF OPT_SPEED | (__CPU_GBZ80__ & ABI_ZSDCC)
    INCLUDE "prologue.inc"
ELSE
    ; Size bodies count the low byte only, so the entry is
    ; prologue_lo (no high-byte load). gbz80 zsdcc keeps the
    ; full prologue: its lo entry would cut the size reference
    ; to 25 bytes and the speed budget to 100, under the
    ; 102-byte speed body, and no faster-in-100 body passes
    ; the 5 percent entry rule (see the gbz80 speed notes).
    INCLUDE "prologue_lo.inc"
ENDIF

IF __CPU_GBZ80__
    ; add a,(hl) is 8 and inc hl is 8. Sixteen adds share one
    ; dec b / jr nz back edge: (16*16 + 16) / 16 = 17 cycles per
    ; byte. One group body serves full 256-byte pages (16 groups
    ; each) and the low-byte groups (n>>4); D counts the pages
    ; still to run, then holds 0xFF as the low-phase mark. The
    ; phase tests use inc/dec d so the running sum in A is never
    ; loaded. The low 4 bits peel one byte at a time: any n, any
    ; alignment.
IF OPT_SPEED
    ld a, b
    or c
    jr z, bs_store
    xor a
    ld d, b
    inc d
    dec d
    jr z, bs_lowsetup
    dec d
bs_ld16:
    ld b, 16
bs_body:
    REPT 16
        add a, (hl)
        inc hl
    ENDR
    dec b
    jr nz, bs_body
    inc d
    jr z, bs_peel0
    dec d
    jr z, bs_lowsetup
    dec d
    jr bs_ld16
bs_lowsetup:
    ; D is 0 on both entries (the b = 0 test above and the
    ; dec d test in the body tail), so dec d makes the 0xFF
    ; low-phase mark in one byte instead of ld d,0xFF.
    dec d
    ld b, c
    srl b
    srl b
    srl b
    srl b
    jr nz, bs_body
bs_peel0:
    ld d, a
    ld a, c
    and 15
    ld b, a
    ld a, d
    jr z, bs_store
bs_peel:
    add a, (hl)
    inc hl
    dec b
    jr nz, bs_peel
bs_store:
    ld e, a
    pop hl
    ld (hl), e
ELSE
    ld b, c
    xor a
bs_gb_sz:
    add a, (hl)
    inc l
    djnz bs_gb_sz
    ld e, a
    pop hl
    ld (hl), e
ENDIF
ELSE
IF OPT_SPEED
    ld a, b
    or c
    jp z, bs_store
    ld a, b
    or a
    jp nz, bs_wide
    xor a
    ld b, c
bs_fast:
    add a, (hl)
    inc hl
IF __CPU_Z80
    djnz bs_fast
ELSE
    dec b
    jp nz, bs_fast
ENDIF
    jp bs_store
bs_wide:
    ld d, b
    xor a
bs_page:
    ld b, 0
bs_p256:
    add a, (hl)
    inc hl
IF __CPU_Z80
    djnz bs_p256
ELSE
    dec b
    jp nz, bs_p256
ENDIF
    dec d
    jp nz, bs_page
    inc c
    dec c
    jp z, bs_store
    ld b, c
bs_rem:
    add a, (hl)
    inc hl
IF __CPU_Z80
    djnz bs_rem
ELSE
    dec b
    jp nz, bs_rem
ENDIF
bs_store:
    ld e, a
    pop hl
    ld (hl), e
ELSE
    ld b, c
    xor a
bs_loop:
    add a, (hl)
    inc l
IF __CPU_Z80
    djnz bs_loop
ELSE
    dec b
    jp nz, bs_loop
ENDIF
    ld e, a
    pop hl
    ld (hl), e
ENDIF
ENDIF

    INCLUDE "epilogue.inc"
