; Sixteen unrolled restoring steps for unsigned HL = HL / C.
; Entry: HL = dividend, C = divisor (1..16), A = 0 (the caller
; clears the remainder, as ref_divc does). Exit: HL = quotient.
; DE and BC are preserved. This is the ref_divc loop with the
; counter and the call removed; the step sequence is unchanged.
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s1
ELSE
    jr c, wd_s1
ENDIF
    sub c
    inc l
wd_s1:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s2
ELSE
    jr c, wd_s2
ENDIF
    sub c
    inc l
wd_s2:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s3
ELSE
    jr c, wd_s3
ENDIF
    sub c
    inc l
wd_s3:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s4
ELSE
    jr c, wd_s4
ENDIF
    sub c
    inc l
wd_s4:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s5
ELSE
    jr c, wd_s5
ENDIF
    sub c
    inc l
wd_s5:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s6
ELSE
    jr c, wd_s6
ENDIF
    sub c
    inc l
wd_s6:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s7
ELSE
    jr c, wd_s7
ENDIF
    sub c
    inc l
wd_s7:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s8
ELSE
    jr c, wd_s8
ENDIF
    sub c
    inc l
wd_s8:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s9
ELSE
    jr c, wd_s9
ENDIF
    sub c
    inc l
wd_s9:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s10
ELSE
    jr c, wd_s10
ENDIF
    sub c
    inc l
wd_s10:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s11
ELSE
    jr c, wd_s11
ENDIF
    sub c
    inc l
wd_s11:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s12
ELSE
    jr c, wd_s12
ENDIF
    sub c
    inc l
wd_s12:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s13
ELSE
    jr c, wd_s13
ENDIF
    sub c
    inc l
wd_s13:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s14
ELSE
    jr c, wd_s14
ENDIF
    sub c
    inc l
wd_s14:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s15
ELSE
    jr c, wd_s15
ENDIF
    sub c
    inc l
wd_s15:
    add hl, hl
    rla
    cp c
IF __CPU_8080__ + __CPU_8085__
    jp c, wd_s16
ELSE
    jr c, wd_s16
ENDIF
    sub c
    inc l
wd_s16:
