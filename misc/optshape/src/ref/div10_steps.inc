; Thirteen unrolled restoring steps for unsigned divide by 10.
; Entry: HL = dividend << 3, A = dividend >> 13 (the remainder
; after the top three bits, which never reaches 10). Exit: HL =
; the quotient, DE preserved. The top three steps of the 16-step
; loop would only shift in zero quotient bits, so they are the
; initialisation here. Verified against dividend / 10 for every
; 16-bit dividend.
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s1
ELSE
    jr c, d10_s1
ENDIF
    sub 10
    inc l
d10_s1:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s2
ELSE
    jr c, d10_s2
ENDIF
    sub 10
    inc l
d10_s2:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s3
ELSE
    jr c, d10_s3
ENDIF
    sub 10
    inc l
d10_s3:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s4
ELSE
    jr c, d10_s4
ENDIF
    sub 10
    inc l
d10_s4:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s5
ELSE
    jr c, d10_s5
ENDIF
    sub 10
    inc l
d10_s5:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s6
ELSE
    jr c, d10_s6
ENDIF
    sub 10
    inc l
d10_s6:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s7
ELSE
    jr c, d10_s7
ENDIF
    sub 10
    inc l
d10_s7:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s8
ELSE
    jr c, d10_s8
ENDIF
    sub 10
    inc l
d10_s8:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s9
ELSE
    jr c, d10_s9
ENDIF
    sub 10
    inc l
d10_s9:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s10
ELSE
    jr c, d10_s10
ENDIF
    sub 10
    inc l
d10_s10:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s11
ELSE
    jr c, d10_s11
ENDIF
    sub 10
    inc l
d10_s11:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s12
ELSE
    jr c, d10_s12
ENDIF
    sub 10
    inc l
d10_s12:
    add hl, hl
    rla
    cp 10
IF __CPU_8080__ + __CPU_8085__
    jp c, d10_s13
ELSE
    jr c, d10_s13
ENDIF
    sub 10
    inc l
d10_s13:
