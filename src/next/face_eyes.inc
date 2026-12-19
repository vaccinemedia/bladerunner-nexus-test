; face_eyes.inc — red eye flash on the Next's painted faces: the eye band's
; own palette entries switch to their glowing colours.
; Included inline by core/game.asm.

trigger_eye_blink:
    ld a, 10
    ld (blink_timer), a
    ld hl, eye_flash
    jr set_eye_pal

restore_eye_attr:
    ld hl, eye_norm
set_eye_pal:
    nextreg NR_PAL_CTRL, PAL_L2
    nextreg NR_PAL_INDEX, FACE_EYE_BASE
    ld b, 256 - FACE_EYE_BASE
.entry:
    ld a, (hl)
    inc hl
    nextreg NR_PAL_VALUE9, a
    ld a, (hl)
    inc hl
    nextreg NR_PAL_VALUE9, a
    djnz .entry
    ret
