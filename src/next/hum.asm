; hum.asm — the Next's ambient hum: two low, slightly detuned notes on AY 3
; under the interrogation. As the glitches build it wavers more and drops
; out more often; it is silent while a glitch is on screen, and outside the
; interrogation, so the BASIC crash cuts it.

HUM_PERIOD  EQU 2015                 ; about 55Hz
HUM_DETUNE  EQU 12                   ; the two notes beat about every 3s
HUM_VOL_A   EQU 9                    ; about 18dB under the heartbeat
HUM_VOL_B   EQU 8

hum_tick:
    ld a, (game_state)
    cp ST_INTERROGATION
    jp nz, hum_off
    ld a, (music_mode)
    cp 2
    jp nz, hum_off
    ld a, 1
    ld (hum_on), a
    ld hl, hum_frame
    inc (hl)
    ld a, (level_num)                ; B = glitch tier 0-3
    ld b, 0
    cp GLITCH_FIRST_LEVEL
    jr c, .tier
    inc b
    cp GLITCH_MID_LEVEL
    jr c, .tier
    inc b
    cp GLITCH_LATE_LEVEL
    jr c, .tier
    inc b
.tier:
    ld c, 0                          ; C = volume scale: 0 silent, 1 on
    ld a, (subtle_state)
    or a
    jr nz, .vol
    ld hl, hum_drop
    ld a, (hl)
    or a
    jr z, .roll
    dec (hl)
    jr .vol
.roll:
    inc c
    ld a, b
    or a
    jr z, .vol
    push bc
    call hum_rand
    pop bc
    ld e, a
    ld hl, hum_odds - 1
    ld a, l
    add a, b
    ld l, a
    adc a, h
    sub l
    ld h, a
    ld a, e
    and (hl)
    cp 1
    jr nz, .vol
    ld a, e                          ; drop out for 6-21 frames
    rrca
    rrca
    rrca
    rrca
    and 15
    add a, 6
    ld (hum_drop), a
    dec c
.vol:
    ld a, (hum_frame)                ; triangle -16..15 over 64 frames
    and 63
    cp 32
    jr c, .up
    cpl
    add a, 64
.up:
    sub 16
    dec b
    jp m, .flat
    jr z, .shallow
    dec b
    jr z, .offset
    add a, a
    jr .offset
.flat:
    xor a
    jr .offset
.shallow:
    sra a
    sra a
.offset:
    ld l, a
    add a, a
    sbc a, a
    ld h, a
    ld de, HUM_PERIOD
    add hl, de
    push hl
    push bc
    call hb_select
    ld a, AY_SEL_3 | AY_LEFT | AY_RIGHT
    call hb_chip
    pop bc
    pop hl
    ld d, 0
    ld a, l
    call ay_write
    inc d
    ld a, h
    call ay_write
    ld de, HUM_DETUNE
    add hl, de
    ld d, 2
    ld a, l
    call ay_write
    inc d
    ld a, h
    call ay_write
    ld d, 7
    ld a, %00111100                  ; tones A and B
    call ay_write
    ld a, c
    or a
    jr z, .set
    ld a, HUM_VOL_A
.set:
    ld d, 8
    call ay_write
    or a
    jr z, .set_b
    ld a, HUM_VOL_B
.set_b:
    inc d
    call ay_write
    jp hb_done

; Silences AY 3 once when the hum stops. On the title the tune owns AY 3,
; and ay_mute has already silenced it.
hum_off:
    ld a, (hum_on)
    or a
    ret z
    xor a
    ld (hum_on), a
    ld (hum_drop), a
    ld a, (music_mode)
    cp 1
    ret z
    call hb_select
    ld a, AY_SEL_3 | AY_LEFT | AY_RIGHT
    call hb_chip
    ld d, 8
    xor a
    call ay_write
    inc d
    call ay_write
    jp hb_done

; A = a random byte; its own sequence, so the game's rng_tick is untouched
hum_rand:
    ld a, r
    ld b, a
    ld a, (hum_seed)
    srl a
    jr nc, .keep
    xor #b8
.keep:
    ld (hum_seed), a
    xor b
    ret

; Per glitch tier 1-3: drop out when (random AND mask) = 1
hum_odds:   DB #ff, #7f, #1f
hum_on:     DB 0
hum_frame:  DB 0
hum_drop:   DB 0
hum_seed:   DB #5a
