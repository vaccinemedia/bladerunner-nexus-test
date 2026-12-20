; ui.asm — the Next's full-colour console, drawn on the game's Layer 2
; screen behind the level intro and interrogation (tools/next_ui.py).

; HL = shape list from ui_data.inc: draws it on the game's Layer 2 screen
ui_draw:
    nextreg NR_CPU_SPEED, 3            ; 28 MHz while drawing
    push hl
    pop ix
.shape:
    ld a, (ix + 0)
    or a
    jr z, .done
    ld c, 0                            ; row within the shape
.row:
    ld a, (ix + 0)
    cp UI_RAMP
    ld a, (ix + 5)
    jr nz, .colour
    ld b, (ix + 6)                     ; ramp: one shade up every B rows
    ld d, 0
    ld a, c
.div:
    sub b
    jr c, .shade
    inc d
    jr .div
.shade:
    ld a, (ix + 7)
    or a
    ld a, d
    jr z, .no_scan
    add a, a                           ; scanlines: shades come in pairs,
    bit 0, c                           ; odd rows take the darker one
    jr z, .no_scan
    inc a
.no_scan:
    add a, (ix + 5)
.colour:
    push bc
    push af
    ld a, (ix + 2)
    add a, c
    ld e, (ix + 1)
    call l2_row
    pop af
    ld b, (ix + 3)                     ; width, 0 = 256
.fill:
    ld (de), a
    inc e
    djnz .fill
    pop bc
    inc c
    ld a, c
    cp (ix + 4)
    jr nz, .row
    ld a, (ix + 0)
    ld de, 6
    cp UI_RAMP
    jr nz, .next
    ld e, 8
.next:
    add ix, de
    jr .shape
.done:
    nextreg NR_CPU_SPEED, 0
    jp page_home

; Loads the console's Layer 2 colours
ui_colours:
    ld a, UI_RED_HI
    ld (gauge_red), a
    nextreg NR_PAL_CTRL, PAL_L2
    nextreg NR_PAL_INDEX, 0
    ld hl, ui_l2_pal
    ld b, UI_COLOURS
; HL = B colours to load, dimmed if a fade is under way (fade.asm)
pal_load9:
    ld a, (hl)
    inc hl
    ld e, (hl)
    inc hl
    call fade_scale
    nextreg NR_PAL_VALUE9, a
    ld a, e
    nextreg NR_PAL_VALUE9, a
    djnz pal_load9
    ret

; HL = 32 colours for the ordinary screen: ink, bright ink, paper, bright paper
ula_colours:
    ld (ula_src), hl
    nextreg NR_PAL_CTRL, PAL_ULA
    nextreg NR_PAL_INDEX, 0
    ld b, 32
.pal:
    ld a, (hl)
    inc hl
    ld e, a
    call fade_scale
    nextreg NR_PAL_VALUE8, a
    djnz .pal
    ret

; The Spectrum's own colours, black see-through, for the glitch screens
ula_classic:
    DB SEE_THROUGH, #02, #a0, #a2, #14, #16, #b4, #b6
    DB SEE_THROUGH, #03, #e0, #e7, #1c, #1f, #fc, #ff
    DB SEE_THROUGH, #02, #a0, #a2, #14, #16, #b4, #b6
    DB SEE_THROUGH, #03, #e0, #e7, #1c, #1f, #fc, #ff

    INCLUDE "ui_data.inc"
