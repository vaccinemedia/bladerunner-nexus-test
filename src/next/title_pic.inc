; title_pic.inc — the Next's title picture: the full-colour Layer 2 screen,
; with the ULA screen cleared to see-through black over it.
; Included inline by core/title.asm.
    xor a
    call clear_screen_attrs
    call layer2_title
