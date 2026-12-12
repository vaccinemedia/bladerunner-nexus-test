; sound_ext.inc — the 128K's title tune and heartbeat, on its one AY.
; Included by core/ay_music.asm, after the AKM player.

title_tune_start:
    ld hl, akm_song_data
    jp PLY_AKM_Init
title_tune_play  EQU PLY_AKM_Play
title_tune_stop  EQU PLY_AKM_Stop

; In-game heartbeat: A = channel A volume for this step of amb_pattern
heartbeat_beat:
    ld d, 8
    jp ay_out

heartbeat_setup:
ay_mute_extra:
    ret
