; sound_ext.inc — the Next's sound: the title tune on all three AYs, and
; the heartbeat on AY 2 with its echoes bouncing between the speakers. AY 1 stays the selected chip between
; calls, as the shared sound code expects. Included by core/ay_music.asm.

; Turns on TurboSound and mixes each AY to mono (see title_tune_play),
; keeping the user's other settings.
sound_ext_init:
    ld bc, PORT_NEXTREG
    ld a, NR_PERIPH3
    out (c), a
    inc b                            ; PORT_NEXTDATA
    in a, (c)
    or %10000010                     ; TurboSound on, #7FFD paging unlocked
    nextreg NR_PERIPH3, a
    dec b                            ; PORT_NEXTREG
    ld a, NR_PERIPH4
    out (c), a
    inc b
    in a, (c)
    or AY_MONO_ALL
    nextreg NR_PERIPH4, a
    ret

; ---- Title tune: a register stream for all three AYs ----
; Each AY's channels are mixed to mono, so each chip's left/right enables
; alone place it: AY 1 in the middle, AY 2 left, AY 3 right.

; Interrupts off
title_tune_start:
    ld a, TT_PAGE
    ld (tt_page), a
    ld hl, #e000
    ld (tt_ptr), hl
    ret

; Run by the music interrupt every frame. Borrows #E000-#FFFF for the
; stream and puts back whatever was there.
title_tune_play:
    ld bc, PORT_NEXTREG
    ld a, NR_MMU7
    out (c), a
    inc b                            ; PORT_NEXTDATA
    in a, (c)
    ld (tt_mmu), a
    ld a, (tt_page)
    nextreg NR_MMU7, a
    ld hl, (tt_ptr)
.frame:
    ld de, tt_chips
.chip:
    ld a, (de)
    or a
    jr z, .done
    ld bc, PORT_AY_SEL
    out (c), a
    push de
    call tt_byte
    ld e, a                          ; registers 0-7 that change
    call tt_byte
    ld d, a                          ; registers 8-10, or bit 7: end of song
    bit 7, d
    jr nz, .loop
    xor a
.lo:
    srl e
    call c, tt_reg
    inc a
    cp 8
    jr c, .lo
.hi:
    srl d
    call c, tt_reg
    inc a
    cp 11
    jr c, .hi
    pop de
    inc de
    jr .chip
.loop:
    pop de
    ld a, TT_LOOP_PAGE
    ld (tt_page), a
    nextreg NR_MMU7, a
    ld hl, TT_LOOP_ADDR
    jr .frame
.done:
    ld (tt_ptr), hl
    ld a, AY_SEL_1
    ld bc, PORT_AY_SEL
    out (c), a
    ld a, (tt_mmu)
    nextreg NR_MMU7, a
    ret

; A = register: sets it from the next stream byte. Keeps A, D and E.
tt_reg:
    push af
    ld bc, PORT_AY_SEL
    out (c), a
    call tt_byte
    ld b, #bf                        ; #BFFD, AY data
    out (c), a
    pop af
    ret

; A = next stream byte; HL moves on, into the next page at the end of one
tt_byte:
    ld a, (hl)
    inc l
    ret nz
    inc h
    ret nz
    push af
    ld a, (tt_page)
    inc a
    ld (tt_page), a
    nextreg NR_MMU7, a
    ld h, #e0
    pop af
    ret

; Silences all three AYs. Interrupts off.
title_tune_stop:
    ld a, AY_SEL_1
    ld bc, PORT_AY_SEL
    out (c), a
    ld d, 8
.quiet:
    xor a
    call ay_write
    inc d
    ld a, d
    cp 11
    jr c, .quiet
    jp ay_mute_extra

tt_chips:
    DB AY_SEL_1, AY_SEL_2 | AY_LEFT, AY_SEL_3 | AY_RIGHT, 0
tt_page: DB 0
tt_ptr:  DW 0
tt_mmu:  DB 0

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
