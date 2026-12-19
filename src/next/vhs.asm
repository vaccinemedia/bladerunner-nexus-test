; vhs.asm — the Next's tape-style glitches. They only move or recolour
; Layer 2 (the face and console), so the text on the ordinary screen stays
; readable throughout. The Copper shifts Layer 2 sideways from vhs_offs,
; one byte per two lines, which an effect rebuilds every frame.
;
; Called through subtle_dispatch with subtle_state counting the frames;
; each re-arms subtle_timer for the next frame until it is done.

VHS_ROWS        EQU 96                 ; two lines each
VHS_TRACK_FRAMES EQU 36
VHS_TEAR_FRAMES EQU 40
VHS_WOBBLE_FRAMES EQU 40
VHS_JITTER_FRAMES EQU 30
VHS_WASH_FRAMES EQU 25
VHS_BAND        EQU 8                  ; tracking bar height, rows
VHS_TEAR_ROW    EQU 46                 ; the tear runs across the foot of the face
VHS_TEAR_ROWS   EQU 10

; A band of torn lines rolling down the picture
vhs_tracking:
    call vhs_clear
    ld a, (subtle_state)
    ld c, a
    add a, a
    add a, c
    sub VHS_BAND
    ld c, a                            ; band's first row, off the top at first
    ld b, VHS_BAND
.band:
    push bc
    call rng_tick
    pop bc
    and 31
    sub 16
    ld e, a
    ld a, c
    cp VHS_ROWS
    call c, vhs_set
    inc c
    djnz .band
    call vhs_upload
    ld b, VHS_TRACK_FRAMES
    jp vhs_step

; A strip of lines judders sideways, more towards its foot
vhs_tear:
    call vhs_clear
    ld bc, VHS_TEAR_ROWS << 8 | VHS_TEAR_ROW
.row:
    push bc
    call rng_tick
    pop bc
    and 7
    ld e, a
    ld a, VHS_TEAR_ROWS
    sub b
    ld d, a
    add a, a
    add a, d
    add a, e
    ld e, a
    ld a, c
    call vhs_set
    inc c
    djnz .row
    call vhs_upload
    ld b, VHS_TEAR_FRAMES
    jp vhs_step

; The whole picture wavers, as if the tape stretched
vhs_wobble:
    ld a, (subtle_state)
    add a, a
    ld c, a
    ld hl, vhs_offs
    ld b, VHS_ROWS
.row:
    push hl
    ld a, c
    and 31
    ld hl, vhs_sine
    add a, l
    ld l, a
    adc a, h
    sub l
    ld h, a
    ld a, (hl)
    pop hl
    ld (hl), a
    inc hl
    inc c
    djnz .row
    call vhs_upload
    ld b, VHS_WOBBLE_FRAMES
    jp vhs_step

; A paused tape: the picture hops up and down
vhs_jitter:
    ld a, (subtle_state)
    and 2
    nextreg NR_L2_SCROLLY, a
    ld b, VHS_JITTER_FRAMES
    jp vhs_step

; The colour drains to a bluish grey, then comes back
vhs_wash:
    ld a, (subtle_state)
    or a
    call z, vhs_grey
    ld a, (subtle_state)
    cp VHS_WASH_FRAMES - 1
    call z, vhs_colour
    ld b, VHS_WASH_FRAMES
    jp vhs_step

vhs_colour:
    call ui_colours
    jp pf_palette

; Loads grey versions of the console's and the face's colours
vhs_grey:
    nextreg NR_PAL_CTRL, PAL_L2
    nextreg NR_PAL_INDEX, 0
    ld hl, ui_l2_pal
    ld b, UI_COLOURS
    call .run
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
    ld b, 256 - UI_COLOURS
    call .run
    jp page_home
.run:
    ld a, (hl)
    inc hl
    ld e, (hl)
    inc hl
    call vhs_grey9
    nextreg NR_PAL_VALUE9, a
    ld a, e
    nextreg NR_PAL_VALUE9, a
    djnz .run
    ret

; A = RRRGGGBB, E bit 0 = low blue bit: returns the colour's grey, with a
; touch of blue, in the same form
vhs_grey9:
    push bc
    push hl
    ld d, a
    rlca
    rlca
    rlca
    and 7
    ld c, a                            ; red
    ld a, d
    rrca
    rrca
    and 7
    add a, c                           ; + green
    ld c, a
    ld a, e
    and 1
    ld e, a
    ld a, d
    and 3
    add a, a
    or e
    add a, c                           ; + blue, 0..21
    ld hl, vhs_third
    add a, l
    ld l, a
    adc a, h
    sub l
    ld h, a
    ld c, (hl)                         ; grey 0..7
    ld a, c
    inc a
    cp 8
    jr c, .blue
    ld a, 7
.blue:
    ld e, a                            ; blue
    ld a, c
    rrca
    rrca
    rrca
    ld d, a                            ; grey red
    ld a, c
    add a, a
    add a, a
    or d                               ; grey green
    ld d, a
    ld a, e
    srl a
    or d
    ld d, a
    ld a, e
    and 1
    ld e, a
    ld a, d
    pop hl
    pop bc
    ret

; A = row, E = its sideways shift
vhs_set:
    ld hl, vhs_offs
    add a, l
    ld l, a
    adc a, h
    sub l
    ld h, a
    ld (hl), e
    ret

vhs_clear:
    ld hl, vhs_offs
    ld b, VHS_ROWS
.zero:
    ld (hl), 0
    inc hl
    djnz .zero
    ret

; Copper program: at every other line, set the Layer 2 shift from vhs_offs
vhs_upload:
    nextreg NR_CPU_SPEED, 3
    nextreg NR_COPPER_ADDR, 0
    nextreg NR_COPPER_CTRL, COPPER_VBLANK
    ld hl, vhs_offs
    ld c, 0
.row:
    ld a, COPPER_WAIT
    nextreg NR_COPPER_DATA, a
    ld a, c
    nextreg NR_COPPER_DATA, a
    ld a, NR_L2_SCROLLX
    nextreg NR_COPPER_DATA, a
    ld a, (hl)
    inc hl
    nextreg NR_COPPER_DATA, a
    inc c
    inc c
    ld a, c
    cp VHS_ROWS * 2
    jr c, .row
    nextreg NR_COPPER_DATA, #FF        ; halt until the next frame
    nextreg NR_COPPER_DATA, #FF
    nextreg NR_CPU_SPEED, 0
    ret

; B = frames the effect lasts: on to the next frame, or stop after the last
vhs_step:
    ld hl, subtle_state
    inc (hl)
    ld a, (hl)
    cp b
    jr nc, .done
    ld a, 1
    ld (subtle_timer), a
    ret
.done:
    ld (hl), 0
; Ends any tape effect: Layer 2 back in place. Also called whenever Layer 2
; is hidden, so an effect cut short never carries over to another screen.
vhs_stop:
    nextreg NR_COPPER_CTRL, COPPER_STOP
    nextreg NR_L2_SCROLLX, 0
    nextreg NR_L2_SCROLLY, 0
    ret

vhs_sine:
    DB 0, 1, 2, 3, 4, 4, 5, 5, 6, 5, 5, 4, 4, 3, 2, 1
    DB 0, -1, -2, -3, -4, -4, -5, -5, -6, -5, -5, -4, -4, -3, -2, -1
vhs_third:
    DB 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4, 5, 5, 5, 6, 6, 6, 7
vhs_offs:
    DS VHS_ROWS
