; fade.asm — the Next's fades between screens. On the way from the title to
; the game, from the level intro to the interrogation and from the
; interrogation to the verdict, clear_screen_attrs first dims the old
; screen's colours to black; the interrogation then brightens in. The routines
; that load colours (ula_colours, ui_colours, pf_palette, title_colours) pass
; each through fade_scale, so a screen drawn mid-fade comes up dimmed too.
; Glitch screens and the BASIC crash still cut.

FADE_STEP_FRAMES EQU 2                 ; per eighth: ~0.3s each way

; From, to (game states), and 1 if the new screen then brightens in
fade_pairs:
    DB ST_TITLE, ST_INTRO, 0
    DB ST_HISCORE, ST_INTRO, 0
    DB ST_LEVEL_INTRO, ST_INTERROGATION, 1
    DB ST_INTERROGATION, ST_VERDICT, 0
    DB #FF

; Called by clear_screen_attrs before anything is cleared: fades the old
; screen out if this is one of fade_pairs
fade_check:
    ld a, (game_state)
    ld b, a
    ld hl, fade_shown
    ld c, (hl)
    ld (hl), a
    ld hl, fade_pairs
.find:
    ld a, (hl)
    inc hl
    cp #FF
    ret z
    cp c
    ld a, (hl)
    inc hl
    ld d, (hl)
    inc hl
    jr nz, .find
    cp b
    jr nz, .find
    ld a, d
    ld (.in), a
    xor a
    ld (fade_in_t), a
    ld a, 7
.out:
    ld (fade_level), a
    call fade_reload
    ld b, FADE_STEP_FRAMES
.wait:
    push bc
    call wait_frame
    pop bc
    djnz .wait
    ld a, (fade_level)
    sub 1
    jr nc, .out
    ld a, (.in)
    or a
    ld a, 8
    jr z, .level
    ld a, FADE_STEP_FRAMES
    ld (fade_in_t), a
    xor a
.level:
    ld (fade_level), a
    ret
.in:    DB 0

; Every frame: brightens the new screen an eighth at a time
fade_in_tick:
    ld a, (fade_in_t)
    or a
    ret z
    dec a
    ld (fade_in_t), a
    ret nz
    ld a, FADE_STEP_FRAMES
    ld (fade_in_t), a
    ld hl, fade_level
    inc (hl)
    ld a, (hl)
    cp 8
    jr c, fade_reload
    xor a
    ld (fade_in_t), a
; Reloads the ordinary screen's and Layer 2's colours at fade_level
fade_reload:
    nextreg NR_CPU_SPEED, 3
    ld hl, (ula_src)
    call ula_colours
    ld a, (fade_l2)
    or a
    jr nz, .game
    call title_colours
    jr .done
.game:
    call ui_colours
    call pf_palette
.done:
    nextreg NR_CPU_SPEED, 0
    ret

; A = colour RRRGGGBB, E bit 0 = its low blue bit: returns both dimmed to
; fade_level eighths. See-through stays see-through. Keeps B, HL.
fade_scale:
    push hl
    push bc
    ld d, a
    ld a, (fade_level)
    cp 8
    jr nc, .same
    ld b, a
    ld a, d
    cp SEE_THROUGH
    jr z, .same
    ld a, b
    add a, a
    add a, a
    add a, a
    ld c, a                            ; this level's row of fade_mul
    ld a, d
    rlca
    rlca
    rlca
    and 7
    call .mul
    rrca
    rrca
    rrca
    ld b, a
    ld a, d
    rrca
    rrca
    and 7
    call .mul
    add a, a
    add a, a
    or b
    ld b, a
    ld a, e
    and 1
    ld e, a
    ld a, d
    and 3
    add a, a
    or e
    call .mul
    ld e, a
    srl a
    or b
    ld d, a
    ld a, e
    and 1
    ld e, a
.same:
    ld a, d
    pop bc
    pop hl
    ret
; A = channel 0-7: A * level / 8, rounded
.mul:
    add a, c
    ld hl, fade_mul
    add a, l
    ld l, a
    adc a, h
    sub l
    ld h, a
    ld a, (hl)
    ret

fade_mul:
    DB 0, 0, 0, 0, 0, 0, 0, 0
    DB 0, 0, 0, 0, 1, 1, 1, 1
    DB 0, 0, 1, 1, 1, 1, 2, 2
    DB 0, 0, 1, 1, 2, 2, 2, 3
    DB 0, 1, 1, 2, 2, 3, 3, 4
    DB 0, 1, 1, 2, 3, 3, 4, 4
    DB 0, 1, 2, 2, 3, 4, 5, 5
    DB 0, 1, 2, 3, 4, 4, 5, 6

fade_level: DB 8                       ; eighths of full brightness
fade_in_t:  DB 0                       ; frames to the next step in, 0 = none
fade_shown: DB #FF                     ; game state when the screen was last cleared
fade_l2:    DB 0                       ; Layer 2's colours: 0 = title, else game
ula_src:    DW ui_ula_pal              ; the ordinary screen's colours, as loaded
