; main_loop.asm — the frame loop and game-state dispatch, shared by every
; version. Each version's nexus.asm has its own Entry, which falls into this.

MainLoop:
    call wait_frame
    INCLUDE "frame_hook.inc"
    ; Jump-table dispatch on game_state (0..9). Saves ~34 bytes vs
    ; the CP/JP chain and keeps the pre-AKM code below #93F8.
    ld a, (game_state)
    cp 11
    jr nc, MainLoop
    add a, a
    ld e, a
    ld d, 0
    ld hl, state_table
    add hl, de
    ld e, (hl)
    inc hl
    ld d, (hl)
    ex de, hl              ; HL = frame handler
    ld de, MainLoop
    push de                ; handler RET returns to MainLoop
    jp (hl)

state_table:
    DW title_frame          ; ST_TITLE = 0
    DW level_intro_frame    ; ST_LEVEL_INTRO
    DW interrogation_frame  ; ST_INTERROGATION
    DW verdict_frame        ; ST_VERDICT
    DW ml_noop              ; ST_RESULT (unused)
    DW gameover_frame       ; ST_GAMEOVER
    DW hiscore_frame        ; ST_HISCORE
    DW glitch_med_frame     ; ST_GLITCH_MED
    DW glitch_crash_frame   ; ST_GLITCH_CRASH
    DW mirror_end_frame     ; ST_MIRROR_END
    DW intro_frame          ; ST_INTRO

ml_noop:
    ret
