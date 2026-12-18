; lib-memcpy reference.
;
; Size, zsdcc: pop the destination and call the byte copy in code_lib.
; Size, smallc: the 17-byte sccz80 -O3 call of _memcpy. A 3-byte
; jp _memcpy would pull the 8080 speed budget under the pair-copy body.
; The copy body is code_lib, so it is not kernel bytes.
;
; Speed, z80: ldir. n = 0 is skipped, because ldir of length 0
; copies 65536 bytes.
;
; Speed, 8080 and 8085: one odd byte, then one stack pair per
; trip. The caller's SP is saved with ld (nn), sp and restored.
; Two pairs per trip is the screen-copy body and does not fit this
; budget: the size reference is a call, so the allowance is smaller.
; Any n, any alignment. A straight line of ldi is not this reference.
;
; sdcccall(1) enters with HL = dst, DE = src and n stacked, which is
; already _memcpy's convention. A tail jump is 3 bytes. Inlining ldir
; behind the shared prologue is larger and, at n = 247, slower.

IF ABI_SDCC1
    SECTION code_compiler
    PUBLIC _kernel
    EXTERN _memcpy
_kernel:
    jp _memcpy
ELSE

; smallc size is the 17-byte sccz80 -O3 call. A 3-byte jp _memcpy
; would pull the 8080 speed budget under the pair-copy body.
IF OPT_SPEED | !ABI_SMALLC

    INCLUDE "prologue.inc"

    pop de
IF OPT_SPEED
IF __CPU_Z80
    ld a, b
    or c
    jp z, mc_z80_done
    ldir
mc_z80_done:
ELSE
    ld a, c
    and 1
    jp z, mc_even
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec bc
mc_even:
    ld a, b
    or c
    jp z, mc_speed_done
    ld (mc_spsave), sp
    or a
    ld a, b
    rra
    ld b, a
    ld a, c
    rra
    ld c, a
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
ELSE
    call ref_memcpy_slow
ENDIF

    INCLUDE "epilogue.inc"

IF OPT_SPEED
IF __CPU_Z80
ELSE
    SECTION bss
mc_spsave:
    defw 0
ENDIF
ELSE
    SECTION code_lib
; HL = src, DE = dst, BC = n.
ref_memcpy_slow:
    ld a, b
    or c
    ret z
ref_memcpy_byte:
    ld a, (hl)
    ld (de), a
    inc hl
    inc de
    dec bc
    ld a, b
    or c
    jp nz, ref_memcpy_byte
    ret
ENDIF

ELSE

    SECTION code_compiler
    PUBLIC _kernel
    EXTERN _memcpy
    EXTERN l_g2intspsp
    EXTERN l_gint6sp
_kernel:
    ld hl, 6
    call l_g2intspsp
    call l_gint6sp
    push hl
    call _memcpy
    pop bc
    pop bc
    pop bc
    ret

ENDIF
ENDIF
