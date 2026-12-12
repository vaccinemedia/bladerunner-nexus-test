; face_eyes.inc — red eye flash on the photofit interrogation face.
; Included inline by core/game.asm.

; ===============================================================
; Eye blink effect — briefly set eye attrs to red
; ===============================================================
trigger_eye_blink:
    ld a, 10
    ld (blink_timer), a
    ld a, (pf_eye_attr)
    or INK_RED
    jr set_eye_attr

; Restore eye attrs to normal black
restore_eye_attr:
    ld a, (pf_eye_attr)
; Both eyes span four cells of one row of the photofit face
set_eye_attr:
    ld d, PF_EYE_ROW
    ld b, PF_EYE_COL
    ld e, 4
    jp set_row_attrs

