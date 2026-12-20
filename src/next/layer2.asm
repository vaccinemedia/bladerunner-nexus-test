; layer2.asm — the Next's 256-colour Layer 2 screen, behind the ULA screen.
; ULA black is made see-through at start-up, so text and gauges drawn on the
; ULA screen sit on top of whatever Layer 2 shows; with Layer 2 off, the
; black fallback colour shows through instead.

layer2_init:
    nextreg NR_L2_BANK, L2_BANK
    nextreg NR_LAYERS, LAYERS_SUL
    nextreg NR_PAL_CTRL, PAL_ULA
    ld a, 0                          ; ink, bright ink, paper, bright paper black
    call .see_through
    ld a, 8
    call .see_through
    ld a, 16
    call .see_through
    ld a, 24
.see_through:
    nextreg NR_PAL_INDEX, a
    nextreg NR_PAL_VALUE8, SEE_THROUGH
    ret

; Shows the title picture (banks 8-10, loaded by the NEX loader)
layer2_title:
    nextreg NR_PAL_CTRL, PAL_L2
    nextreg NR_PAL_INDEX, 0
    ld hl, title_l2_pal
    ld b, 0
.pal:
    ld a, (hl)
    inc hl
    nextreg NR_PAL_VALUE9, a
    ld a, (hl)
    inc hl
    nextreg NR_PAL_VALUE9, a
    djnz .pal
    ld a, L2_BANK
    jr layer2_show

; Shows the game's Layer 2 screen: the console and the subject's face
layer2_game:
    ld a, L2_GAME_BANK
layer2_show:
    nextreg NR_L2_BANK, a
    nextreg NR_L2_SCROLLX, 0
    nextreg NR_L2_SCROLLY, 0
    nextreg NR_CLIP_CTRL, CLIP_RESET_L2
    nextreg NR_CLIP_L2, 0
    nextreg NR_CLIP_L2, 255
    nextreg NR_CLIP_L2, 0
    nextreg NR_CLIP_L2, 191
    ld a, 2
    jr layer2_set

; A = row, E = column of the game's Layer 2 screen: maps its 8K page at
; #E000 and returns its address in DE
l2_row:
    ld d, a
    rlca
    rlca
    rlca
    and 7
    add a, L2_GAME_BANK * 2
    nextreg NR_MMU7, a
    ld a, d
    and 31
    or #E0
    ld d, a
    ret

layer2_off:
    call vhs_stop
    xor a
    ld (gauge_live), a
layer2_set:
    ld bc, PORT_LAYER2
    out (c), a
    ret
