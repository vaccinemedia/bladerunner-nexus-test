; glitch_kinds.inc — the 128K's glitch mix (no extra kinds).
; Included by core/glitch_effects.asm straight after subtle_dispatch.

; 32-entry weighted kind selector, in three blocks by how much the
; effect gets in the player's way.
;   0-15  gentle: ghost text 5, border ripple 4, portrait colours 3,
;         gauge spike 2, tape stripes in the border 2
;   16-27 whole-screen colours, text still readable: dimming 3,
;         portrait static 3, FLASH strobe 3, ink/paper swap 3
;   28-31 font swap 4
glitch_kind_weights:
    DB GK_GHOST, GK_GHOST, GK_GHOST, GK_GHOST, GK_GHOST
    DB GK_BORDER, GK_BORDER, GK_BORDER, GK_BORDER
    DB GK_ATTR, GK_ATTR, GK_ATTR
    DB GK_GAUGE, GK_GAUGE
    DB GK_TAPE, GK_TAPE
    DB GK_BRIGHT, GK_BRIGHT, GK_BRIGHT
    DB GK_STATIC, GK_STATIC, GK_STATIC
    DB GK_FLASH, GK_FLASH, GK_FLASH
    DB GK_INVERT, GK_INVERT, GK_INVERT
    DB GK_FONT, GK_FONT, GK_FONT, GK_FONT
    ASSERT $ - glitch_kind_weights == 32
