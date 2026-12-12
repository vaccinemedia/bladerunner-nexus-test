; face_eyes.inc — red eye flash on the block portrait.
; Included inline by core/game.asm.

; ===============================================================
; Eye blink effect — briefly set eye attrs to red
; ===============================================================
trigger_eye_blink:
    ld a, 10
    ld (blink_timer), a
    ; Determine eye positions from portrait seed
    ld hl, (current_subj)
    ld de, SUBJ_PORTRAIT + 1
    add hl, de
    ld a, (hl)          ; port_seed_hi
    and 1
    jr z, .teb_normal
    ; Wide eyes: cols 1 and 6
    ld a, ATTR_PUPIL_BLINK
    ld d, PORTRAIT_ROW + 3
    ld b, PORTRAIT_COL + 1
    ld e, 1
    call set_row_attrs
    ld a, ATTR_PUPIL_BLINK
    ld d, PORTRAIT_ROW + 3
    ld b, PORTRAIT_COL + 6
    ld e, 1
    jp set_row_attrs
.teb_normal:
    ; Normal eyes: cols 2 and 5
    ld a, ATTR_PUPIL_BLINK
    ld d, PORTRAIT_ROW + 3
    ld b, PORTRAIT_COL + 2
    ld e, 1
    call set_row_attrs
    ld a, ATTR_PUPIL_BLINK
    ld d, PORTRAIT_ROW + 3
    ld b, PORTRAIT_COL + 5
    ld e, 1
    jp set_row_attrs

; Restore eye attrs to normal black
restore_eye_attr:
    ld hl, (current_subj)
    ld de, SUBJ_PORTRAIT + 1
    add hl, de
    ld a, (hl)
    and 1
    jr z, .rea_normal
    ld a, (eye_attr)
    ld d, PORTRAIT_ROW + 3
    ld b, PORTRAIT_COL + 1
    ld e, 1
    call set_row_attrs
    ld a, (eye_attr)
    ld d, PORTRAIT_ROW + 3
    ld b, PORTRAIT_COL + 6
    ld e, 1
    jp set_row_attrs
.rea_normal:
    ld a, (eye_attr)
    ld d, PORTRAIT_ROW + 3
    ld b, PORTRAIT_COL + 2
    ld e, 1
    call set_row_attrs
    ld a, (eye_attr)
    ld d, PORTRAIT_ROW + 3
    ld b, PORTRAIT_COL + 5
    ld e, 1
    jp set_row_attrs

