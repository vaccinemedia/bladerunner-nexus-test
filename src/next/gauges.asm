; gauges.asm — the Next's Voight-Kampff gauges. The ordinary screen's gauge
; cells are see-through, and each bar is drawn on Layer 2 behind them:
; green to red along its length (tools/next_ui.py), with a bright needle at
; its tip, easing towards each new reading over about half a second. Red
; flickers while either bar reaches it.

GAUGE_X         EQU GAUGE_BAR_COL * 8
GAUGE_PX        EQU GAUGE_BAR_W * 8
GAUGE_RED_PX    EQU 12 * 8             ; where red starts, as on the 128K
    ASSERT (PUPIL_ROW & 1) == 0 && FLUSH_ROW == PUPIL_ROW + 1
    ASSERT GAUGE_X + GAUGE_PX == 256

; A = reading in cells, D = PUPIL_ROW or FLUSH_ROW: where that bar heads.
; Shows both bars, empty, the first time.
gauge_set:
    cp GAUGE_BAR_W + 1
    jr c, .clamped
    ld a, GAUGE_BAR_W
.clamped:
    add a, a
    add a, a
    add a, a
    ld hl, gauge_target
    bit 0, d
    jr z, .store
    inc hl
.store:
    ld (hl), a
    ld a, (gauge_live)
    or a
    jr nz, .cells
    inc a
    ld (gauge_live), a
    push de
    xor a
    ld (gauge_shown), a
    ld (gauge_shown + 1), a
    ld d, PUPIL_ROW * 8
    call gauge_draw
    xor a
    ld d, FLUSH_ROW * 8
    call gauge_draw
    pop de
.cells:
    ld b, GAUGE_BAR_COL
    ld e, GAUGE_BAR_W
    ld a, ATTR_GAUGE_BG
    jp set_row_attrs

; Every frame: moves each bar a quarter of the way to its reading
gauge_tick:
    ld a, (gauge_live)
    or a
    ret z
    ld hl, gauge_shown
    ld d, PUPIL_ROW * 8
    call .ease
    ld hl, gauge_shown + 1
    ld d, FLUSH_ROW * 8
    call .ease
    jr gauge_flicker
; HL = the bar's shown width, 2 bytes on its reading; D = its cell's top line
.ease:
    inc hl
    inc hl
    ld a, (hl)
    dec hl
    dec hl
    sub (hl)
    ret z
    jr c, .fall
    call .step
    add a, (hl)
    jr .moved
.fall:
    neg
    call .step
    ld e, a
    ld a, (hl)
    sub e
.moved:
    ld (hl), a
    jr gauge_draw
; A = distance: a quarter of it, at least 1
.step:
    srl a
    srl a
    ret nz
    inc a
    ret

gauge_flicker:
    ld a, (subtle_state)
    or a
    jr z, .not_washed
    ld a, (subtle_kind)
    cp GK_VHS_WASH
    ret z
.not_washed:
    ld a, (gauge_shown)
    ld hl, gauge_shown + 1
    cp (hl)
    jr nc, .widest
    ld a, (hl)
.widest:
    cp GAUGE_RED_PX + 1
    ld a, UI_RED_HI
    jr c, .colour
    ld hl, gauge_frame
    inc (hl)
    ld a, (hl)
    and 15
    ld hl, gauge_flick
    add a, l
    ld l, a
    adc a, h
    sub l
    ld h, a
    ld a, (hl)
.colour:
    ld hl, gauge_red
    cp (hl)
    ret z
    ld (hl), a
    nextreg NR_PAL_CTRL, PAL_L2
    nextreg NR_PAL_INDEX, UI_GAUGE_RED
    nextreg NR_PAL_VALUE9, a
    nextreg NR_PAL_VALUE9, 0
    ret

; A = filled width in pixels, D = the gauge cell's top line. The bar is the
; middle six lines; the cell's top and bottom lines stay the console's.
gauge_draw:
    ld (.fill), a
    nextreg NR_CPU_SPEED, 3
    ld bc, PORT_NEXTREG
    ld a, NR_MMU7
    out (c), a
    inc b
    in a, (c)
    ld (.mmu), a
    ld a, d
    inc a
    ld (.y), a
    ld b, 6
.line:
    push bc
    ld a, (.y)
    ld e, GAUGE_X
    call l2_row
    ld hl, ui_gauge_row
    ld a, (.fill)
    or a
    jr z, .track
    ld c, a
    ld b, 0
    ldir
    cp 2
    jr c, .track
    dec e
    dec e
    ld a, UI_NEEDLE
    ld (de), a
    inc e
    ld (de), a
    inc e
.track:
    ld a, (.fill)
    sub GAUGE_PX
    jr z, .done_line
    neg
    ld b, a
    ld a, UI_TRACK
.empty:
    ld (de), a
    inc e
    djnz .empty
.done_line:
    ld hl, .y
    inc (hl)
    pop bc
    djnz .line
    ld a, (.mmu)
    nextreg NR_MMU7, a
    nextreg NR_CPU_SPEED, 0
    ret
.fill:  DB 0
.y:     DB 0
.mmu:   DB 0

gauge_live:   DB 0                     ; bars on show; layer2_off clears it
gauge_shown:  DB 0, 0                  ; pupil, flush: widths drawn, in pixels
gauge_target: DB 0, 0                  ; and the widths they are heading for
gauge_frame:  DB 0
gauge_red:    DB UI_RED_HI             ; colour last set for UI_GAUGE_RED
gauge_flick:
    DB UI_RED_HI, UI_RED_HI, UI_RED_LO, UI_RED_HI, UI_RED_HI, UI_RED_HI, UI_RED_HI, UI_RED_LO
    DB UI_RED_LO, UI_RED_HI, UI_RED_HI, UI_RED_HI, UI_RED_HI, UI_RED_HI, UI_RED_LO, UI_RED_HI

    INCLUDE "ui_gauge.inc"
