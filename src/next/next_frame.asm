; next_frame.asm — the Next's animations, run at the top of every frame
; (frame_hook.inc) before the game state's own work.

next_frame:
    call fade_in_tick
    call gauge_tick
    call fade_tick
    call hum_tick
    jp zoom_tick
