; li_page.inc — level intro layout: subject details centred on the screen.
; Included inline by core/game.asm.

    ; "SUBJECT N OF 25"
    ld a, 8
    ld (pr_col), a
    ld a, 8
    ld (pr_row), a
    ld hl, str_subject
    call print_str
    ld a, (pr_col)
    inc a
    ld (pr_col), a
    ld a, (level_num)
    ld l, a
    ld h, 0
    call print_num16
    ld a, (pr_col)
    inc a
    ld (pr_col), a
    ld hl, str_of
    call print_str

    ; Subject name on next line
    call get_subject_ptr
    ld de, SUBJ_NAME
    add hl, de
    ld a, (hl)
    inc hl
    ld h, (hl)
    ld l, a             ; HL = name string pointer
    ld a, 10
    ld (pr_col), a
    ld a, 11
    ld (pr_row), a
    call print_str

    ; What this subject is worth, and what each question costs. The mirror
    ; level ends in Batty's monologue rather than a verdict, so it shows none.
    ld a, (is_mirror_level)
    or a
    jr nz, .li_no_value
    ld a, 8
    ld (pr_col), a
    ld a, 14
    ld (pr_row), a
    ld hl, str_worth
    call print_str
    ld a, (subj_worth)
    call li_spaced_num
    ld hl, str_awarded
    call print_str
    ld a, 6
    ld (pr_col), a
    ld a, 16
    ld (pr_row), a
    ld hl, str_cost
    call print_str
    ld a, (subj_penalty)
    call li_spaced_num
    ld hl, str_per_q
    call print_str
.li_no_value:
