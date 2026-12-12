; sound_ext.inc — the Next's sound: the heartbeat on AY 2, its echoes
; bouncing between the speakers. AY 1 stays the selected chip between
; calls, as the shared sound code expects. Included by core/ay_music.asm.

; Turns on TurboSound, keeping the user's other sound settings.
sound_ext_init:
    ld bc, PORT_NEXTREG
    ld a, NR_PERIPH3
    out (c), a
    inc b                            ; PORT_NEXTDATA
    in a, (c)
    or %10000010                     ; TurboSound on, #7FFD paging unlocked
    nextreg NR_PERIPH3, a
    ret

title_tune_start:
    ld hl, akm_song_data
    jp PLY_AKM_Init
title_tune_play  EQU PLY_AKM_Play
title_tune_stop  EQU PLY_AKM_Stop

; The heartbeat plays on AY 2's channel B, which is centred in ABC stereo,
; so the chip's speaker enables alone decide where it is heard.
heartbeat_setup:
    call hb_select
    ld d, 2
    ld a, #a0
    call ay_write
    ld d, 3
    ld a, #06
    call ay_write
    ld d, 7
    ld a, %00111101                  ; tone B only
    call ay_write
    ld d, 9
    xor a
    call ay_write
    jr hb_done

; A = volume for this step of amb_pattern. Beat in the middle, then the
; echoes left, right, left.
heartbeat_beat:
    push af
    ld a, (bass_step)
    ld e, AY_LEFT | AY_RIGHT
    or a
    jr z, .pan
    ld e, AY_LEFT
    cp 4
    jr nz, .pan
    ld e, AY_RIGHT
.pan:
    call hb_select
    ld a, AY_SEL_2
    or e
    call hb_chip
    pop af
    ld d, 9
    call ay_write
    jr hb_done

; Silences AY 2 and AY 3
ay_mute_extra:
    call hb_select
    call .quiet
    ld a, AY_SEL_3 | AY_LEFT | AY_RIGHT
    call hb_chip
    call .quiet
    jr hb_done
.quiet:
    ld d, 8
.q_vol:
    xor a
    call ay_write
    inc d
    ld a, d
    cp 11
    jr c, .q_vol
    ld d, 7
    ld a, #ff
    jp ay_write

; Selects AY 2 with both speakers, interrupts off until hb_done
hb_select:
    ld a, i                          ; P/V = IFF2
    di
    ld a, 0
    jp po, .was_off
    inc a
.was_off:
    ld (hb_ints), a
    ld a, AY_SEL_2 | AY_LEFT | AY_RIGHT
; A = chip select value; only between hb_select and hb_done
hb_chip:
    ld bc, PORT_AY_SEL
    out (c), a
    ret

hb_done:
    ld a, AY_SEL_1
    ld bc, PORT_AY_SEL
    out (c), a
    ld a, (hb_ints)
    or a
    ret z
    ei
    ret

hb_ints: DB 0
