; Return from a reference kernel. The destination push has already
; been popped by the task. sdcccall(1) still has to drop the stacked n.

IF ABI_SDCC1
    pop hl
    pop af
    jp (hl)
ELSE
    ret
ENDIF
