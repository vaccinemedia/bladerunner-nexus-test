; System init, paging, screen clear
; const.inc included by nexus.asm

; Visible display must use bank-5 attrs at #5800, not shadow at #C000 (#7FFD bit 3)
; bit 4 = 1 → 48K ROM (has font at #3D00); bit 3 = 0 → normal screen; bits 0-2 = bank 0
video_home_128:
    ld bc, PORT_128MEM
    ld a, #10
    out (c), a
    ret

; A = #7FFD value. Code that pages must sit below #C000, and must call
; page_home before touching text, which lives in the home bank.
page_home:
    ld a, BANK_HOME
page_in:
    ld bc, PORT_128MEM
    out (c), a
    ret

; A = attribute byte — fill 32x24, clear bitmap, hide Layer 2. The glitch
; screens get the Spectrum's own colours, everything else the console's;
; the closing screens get theirs drawn behind (closing.asm).
clear_screen_attrs:
    push af
    call fade_check
    call layer2_off
    ld a, (game_state)
    ld hl, ui_ula_pal
    cp ST_GLITCH_MED
    jr c, .colours
    cp ST_GLITCH_CRASH + 1
    jr nc, .colours
    ld hl, ula_classic
.colours:
    call ula_colours
    pop af
    push af                            ; returned, as on the 128K: the ending relies on it
    call closing_paper
    ld hl, ATTR_BASE
    ld (hl), a
    ld d, h
    ld e, l
    inc de
    ld bc, 767
    ldir
    ld hl, PIX_BASE
    ld de, PIX_BASE+1
    ld bc, 6143
    ld (hl), 0
    ldir
    call closing_console
    pop af
    ret

; ~69888 T @ 3.5MHz (~50 Hz) — inner loop ~16T per dec
wait_frame:
    ld e, 28
.wf_y:
    ld d, 157
.wf_x:
    dec d
    jr nz, .wf_x
    dec e
    jr nz, .wf_y
    ret
