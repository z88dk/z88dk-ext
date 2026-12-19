; lib-memcpy reference.
;
; Size, every ABI: a tail jump to _memcpy in code_lib. The kernel
; entry stack (or registers for sdcccall(1)) is already _memcpy's
; argument shape on all three ABIs, so three bytes is the shortest
; correct sequence there is. The copy body is code_lib, so it is
; not kernel bytes.
;
; Speed, z80: ldir. n = 0 is skipped, because ldir of length 0
; copies 65536 bytes. sdcccall(1) keeps the tail jump for speed
; too: the incoming registers are already _memcpy's convention,
; and inlining ldir behind the shared prologue is larger and, at
; n = 247, slower.
;
; Speed, 8080 and 8085 (smallc and zsdcc ABI shapes behind the
; shared prologue): the count is halved first, so the shift carry
; is the odd byte; one leading byte when n is odd, then one stack
; pair per trip. The caller's SP is saved with ld (nn), sp and
; restored. Any n, any alignment. A straight line of pairs is
; not this reference.
;
; Speed, gbz80: the size body is the three-byte tail jump, so the
; speed kernel budget is 67 bytes and a second copy of the four-byte
; group does not fit. The count is shifted down by two. Each trip
; copies four bytes. dec c / dec b is the trip count, because
; dec bc does not set flags; a zero low byte skips the inc b so a
; multiple of 1024 does not gain an extra page. The two leftover
; bits are copied after the groups. n = 0 copies nothing. Any
; alignment. The remainder rides in AF across the group loop.

IF OPT_SPEED | ABI_SDCC1

IF ABI_SDCC1
    SECTION code_compiler
    PUBLIC _kernel
    EXTERN _memcpy
_kernel:
    jp _memcpy
ELSE

    INCLUDE "prologue.inc"

IF __CPU_GBZ80__
    pop de
    ld a, c
    and 3
    push af
    srl b
    rr c
    srl b
    rr c
    ld a, b
    or c
    jr z, mc_gb_peel
    ld a, c
    or a
    jr z, mc_gb_quad
    inc b
mc_gb_quad:
    ld a, (hl+)
    ld (de), a
    inc de
    ld a, (hl+)
    ld (de), a
    inc de
    ld a, (hl+)
    ld (de), a
    inc de
    ld a, (hl+)
    ld (de), a
    inc de
    dec c
    jr nz, mc_gb_quad
    dec b
    jr nz, mc_gb_quad
mc_gb_peel:
    pop af
    jr z, mc_gb_done
    ld b, a
mc_gb_pb:
    ld a, (hl+)
    ld (de), a
    inc de
    dec b
    jr nz, mc_gb_pb
mc_gb_done:
ELSE
    pop de
IF __CPU_Z80
    ld a, b
    or c
    jp z, mc_z80_done
    ldir
mc_z80_done:
ELSE
    or a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
    jp nc, mc_even
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
mc_even:
    ld a, b
    or c
    jp z, mc_speed_done
    ld (mc_spsave), sp
    ld sp, hl
IF __CPU_8085__
mc85_pair:
    pop hl
    ld (de), hl
    inc de
    inc de
    dec bc
    ld a, b
    or c
    jp nz, mc85_pair
ELSE
mc80_pair:
    pop hl
    ld a, l
    ld (de), a
    inc de
    ld a, h
    ld (de), a
    inc de
    dec bc
    ld a, b
    or c
    jp nz, mc80_pair
ENDIF
    ld hl, (mc_spsave)
    ld sp, hl
mc_speed_done:
ENDIF
ENDIF

    INCLUDE "epilogue.inc"

IF !__CPU_Z80
    SECTION bss
mc_spsave:
    defw 0
ENDIF

ENDIF

ELSE

    SECTION code_compiler
    PUBLIC _kernel
    EXTERN _memcpy
_kernel:
    jp _memcpy

ENDIF
