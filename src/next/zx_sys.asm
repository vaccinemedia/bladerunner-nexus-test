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

; A = attribute byte — fill 32x24, clear bitmap
; Rewritten: LDIR cascade replaces nested loop — saves ~5,269T per call, 4 bytes
clear_screen_attrs:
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
