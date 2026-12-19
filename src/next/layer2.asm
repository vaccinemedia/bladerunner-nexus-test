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
    ld hl, l2_title
    ld a, L2_BANK
    jr layer2_show

; HL = scroll X and clip window (x1, x2, y1, y2): shows that part of the
; game's Layer 2 screen, which holds the subject's faces
layer2_game:
    ld a, L2_GAME_BANK
layer2_show:
    nextreg NR_L2_BANK, a
    ld a, (hl)
    inc hl
    nextreg NR_L2_SCROLLX, a
    nextreg NR_L2_SCROLLY, 0
    nextreg NR_CLIP_CTRL, CLIP_RESET_L2
    ld b, 4
.clip:
    ld a, (hl)
    inc hl
    nextreg NR_CLIP_L2, a
    djnz .clip
    ld a, 2
    jr layer2_set

l2_title:
    DB 0, 0, 255, 0, 191

layer2_off:
    xor a
layer2_set:
    ld bc, PORT_LAYER2
    out (c), a
    ret
