; li_extra.inc — helpers for this version's level intro layout.
; Included inline by core/game.asm.

; Prints string HL at row A of the dossier's text column.
li_text_at:
    ld (pr_row), a
    ld a, LI_TEXT_COL
    ld (pr_col), a
    jp print_str

