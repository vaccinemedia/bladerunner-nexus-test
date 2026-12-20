; gauge_bar.inc — the 128K's gauge bars, in attribute cells. Included inline
; by core/game.asm.

; Filled portion uses colored attrs, empty portion uses dark
draw_gauge_bar:
    ; Clamp value to bar width
    cp GAUGE_BAR_W + 1
    jr c, .dgb_clamped
    ld a, GAUGE_BAR_W
.dgb_clamped:
    ld c, a              ; C = filled width (0-GAUGE_BAR_W)
    ; Draw filled portion
    ld a, c
    or a
    jr z, .dgb_empty_only
    ld b, GAUGE_BAR_COL
    ld e, c
    ; Choose color: green 0-5, yellow 6-11, red 12+
    ld a, c
    cp 12
    jr nc, .dgb_red
    cp 6
    jr nc, .dgb_yellow
    ld a, ATTR_GAUGE_LO
    jr .dgb_fill
.dgb_yellow:
    ld a, ATTR_GAUGE_MID
    jr .dgb_fill
.dgb_red:
    ld a, ATTR_GAUGE_HI
.dgb_fill:
    call set_row_attrs

.dgb_empty_only:
    ; Draw empty portion
    ld a, GAUGE_BAR_W
    sub c
    or a
    ret z
    ld e, a
    ld a, GAUGE_BAR_COL
    add a, c
    ld b, a
    ld a, ATTR_GAUGE_BG
    jp set_row_attrs
