; title_pic.inc — the 128K's title picture, copied from the title bank.
; Included inline by core/title.asm.
    ld a, BANK_TITLE
    call page_in
    ld hl, title_scr_data
    call copy_scr_to_screen
    call page_home
