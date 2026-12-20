; closing.asm — the Next's closing screens: the verdict, game over, new high
; score and high score table sit on a console like the game's
; (tools/next_ui.py), their paper made see-through. On the verdict the
; subject's face is shown beside the result, and drains to grey if they were
; retired. Driven from clear_screen_attrs, so the shared code is unaware.

FADE_FRAMES     EQU 8                  ; frames per step; 8 steps to grey

; A = attribute a screen is being cleared to: on a closing screen, returns
; it with see-through paper
closing_paper:
    ld b, a
    call closing_shapes
    ld a, b
    ret nc
    and %11000111
    ret

; After the screen is cleared: on a closing screen, draws its console
closing_console:
    call closing_shapes
    ret nc
    push hl
    call ui_colours
    pop hl
    call ui_draw
    ld a, PF_ON_CLOSING
    ld (pf_screen), a
    ld a, (game_state)
    cp ST_VERDICT
    jp nz, layer2_game
    ld hl, ui_banner_right
    ld a, (verdict_correct)
    or a
    jr nz, .banner
    ld hl, ui_banner_wrong
.banner:
    call ui_draw
    call pf_palette                    ; the fade out left the face's colours black
    ld a, 1
    ld bc, VERDICT_FACE_X << 8 | VERDICT_FACE_Y
    call pf_draw_at
    ld a, (player_verdict)
    cp TYPE_ANDROID
    ld a, 0
    jr nz, .kept
    inc a
.kept:
    ld (fade_t), a
    jp layer2_game

; Carry set on a closing screen, with HL = its console's shapes
closing_shapes:
    ld a, (game_state)
    ld hl, ui_verdict
    cp ST_VERDICT
    jr z, .yes
    ld hl, ui_gameover
    cp ST_GAMEOVER
    jr z, .yes
    cp ST_HISCORE
    jr nz, .no
    ld hl, ui_hiscores
    ld a, (hiscore_entry_mode)
    or a
    jr z, .yes
    ld hl, ui_new_high
.yes:
    scf
    ret
.no:
    or a
    ret

; Every frame: on the verdict, a retired subject's face drains to grey
fade_tick:
    ld a, (fade_t)
    or a
    ret z
    ld a, (game_state)
    cp ST_VERDICT
    jr nz, .stop
    ld hl, fade_t
    inc (hl)
    ld a, (hl)
    and FADE_FRAMES - 1
    ret nz
    ld a, (hl)
    rrca
    rrca
    rrca
    and 31
    cp 9
    jr c, face_fade
.stop:
    xor a
    ld (fade_t), a
    ret

; A = step, 1-8: loads the face's colours that many eighths of the way to grey
face_fade:
    ld (.s), a
    nextreg NR_CPU_SPEED, 3
    call face_pal_map
    nextreg NR_PAL_CTRL, PAL_L2
    nextreg NR_PAL_INDEX, UI_COLOURS
    ld b, 256 - UI_COLOURS
.entry:
    push bc
    ld d, (hl)
    inc hl
    ld e, (hl)
    inc hl
    push hl
    ld a, d
    rlca
    rlca
    rlca
    and 7
    ld (.r), a
    ld a, d
    rrca
    rrca
    and 7
    ld (.g), a
    ld a, d
    and 3
    add a, a
    ld c, a
    ld a, e
    and 1
    or c
    ld (.b), a
    ld hl, .r
    ld a, (hl)
    inc hl
    add a, (hl)
    inc hl
    add a, (hl)
    ld hl, vhs_third
    add a, l
    ld l, a
    adc a, h
    sub l
    ld h, a
    ld a, (hl)
    ld (.grey), a
    ld a, (.r)
    call .mix
    rrca
    rrca
    rrca
    ld e, a
    ld a, (.g)
    call .mix
    add a, a
    add a, a
    or e
    ld e, a
    ld a, (.b)
    call .mix
    ld d, a
    srl a
    or e
    nextreg NR_PAL_VALUE9, a
    ld a, d
    and 1
    nextreg NR_PAL_VALUE9, a
    pop hl
    pop bc
    djnz .entry
    nextreg NR_CPU_SPEED, 0
    jp page_home
; A = one channel, 0-7: moves it .s eighths of the way to .grey
.mix:
    ld c, a
    ld a, (.grey)
    sub c
    ld d, a
    ld a, (.s)
    ld b, a
    xor a
.times:
    add a, d
    djnz .times
    sra a
    sra a
    sra a
    add a, c
    ret
.s:     DB 0
.r:     DB 0
.g:     DB 0
.b:     DB 0
.grey:  DB 0

; Maps the selected face's palette in at #C000: HL = its colour UI_COLOURS
face_pal_map:
    ld a, (pf_face)
    ld c, a
    rrca
    rrca
    rrca
    rrca
    and 15
    add a, PAL_PAGE
    nextreg NR_MMU6, a
    ld a, c
    and 15
    add a, a
    add a, #C0
    ld h, a
    ld l, UI_COLOURS * 2
    ret

fade_t:     DB 0                       ; frames since the verdict, 0 = no fade

    INCLUDE "ui_closing.inc"
