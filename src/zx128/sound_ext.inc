; sound_ext.inc — the 128K's title tune and heartbeat, on its one AY.
; Included by core/ay_music.asm, after the AKM player.

title_tune_start:
    ld hl, akm_song_data
    jp PLY_AKM_Init
title_tune_play  EQU PLY_AKM_Play
title_tune_stop  EQU PLY_AKM_Stop

; In-game heartbeat: A = volume for this step of amb_pattern. On an AY
; wired for stereo (ABC or ACB), the beat is in the middle and its echoes
; go left, right, left: channel A is left either way, and B and C together
; lean right. Volumes are lowered where channels add up, so a mono AY
; sounds as before. While an effect owns B and C, it stays on A.
heartbeat_beat:
    ld e, a
    ld a, (sfx_timer)
    or a
    jr nz, .on_a
    ld d, 2
.period:
    ld a, #a0
    call ay_out
    inc d
    ld a, #06
    call ay_out
    inc d
    ld a, d
    cp 6
    jr c, .period
    ld d, 7
    ld a, %00111000                  ; tones A, B and C
    call ay_out
    ld a, (bass_step)
    or a
    jr z, .centre
    cp 4
    jr z, .right
    ld h, e                          ; left: A only
    ld l, 0
    jr .write
.right:
    ld h, 0
    ld a, e
    sub 2
    jr nc, .r_ok
    xor a
.r_ok:
    ld l, a
    jr .write
.centre:
    ld a, e
    sub 3
    jr nc, .c_ok
    xor a
.c_ok:
    ld h, a
    ld l, a
.write:
    ld d, 8
    ld a, h
    call ay_out
    inc d
    ld a, l
    call ay_out
    inc d
    ld a, l
    jp ay_out
.on_a:
    ld a, e
    ld d, 8
    jp ay_out

heartbeat_setup:
ay_mute_extra:
    ret
