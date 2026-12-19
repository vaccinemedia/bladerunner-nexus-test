; glitch_kinds.inc — the Next's glitch mix: the 128K's, plus its tape-style
; glitches (vhs.asm), which only touch the face and console. Included by
; core/glitch_effects.asm straight after subtle_dispatch.

    DW vhs_tracking                   ; 10
    DW vhs_tear                       ; 11
    DW vhs_wobble                     ; 12
    DW vhs_jitter                     ; 13
    DW vhs_wash                       ; 14

; 32-entry weighted kind selector, in three blocks by how much the
; effect gets in the player's way.
;   0-15  gentle: ghost text 4, border ripple 2, portrait colours 2,
;         gauge spike 2, tape stripes in the border 1, tracking bar 3,
;         head-switch tear 2
;   16-27 whole-screen, text still readable: dimming 2, portrait static 2,
;         FLASH strobe 2, ink/paper swap 2, tape wobble 2, pause jitter 1,
;         colour wash 1
;   28-31 font swap 4
glitch_kind_weights:
    DB GK_GHOST, GK_GHOST, GK_GHOST, GK_GHOST
    DB GK_BORDER, GK_BORDER
    DB GK_ATTR, GK_ATTR
    DB GK_GAUGE, GK_GAUGE
    DB GK_TAPE
    DB GK_VHS_TRACK, GK_VHS_TRACK, GK_VHS_TRACK
    DB GK_VHS_TEAR, GK_VHS_TEAR
    DB GK_BRIGHT, GK_BRIGHT
    DB GK_STATIC, GK_STATIC
    DB GK_FLASH, GK_FLASH
    DB GK_INVERT, GK_INVERT
    DB GK_VHS_WOBBLE, GK_VHS_WOBBLE
    DB GK_VHS_JITTER
    DB GK_VHS_WASH
    DB GK_FONT, GK_FONT, GK_FONT, GK_FONT
    ASSERT $ - glitch_kind_weights == 32
