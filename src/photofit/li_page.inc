; li_page.inc — level intro layout: dossier photo beside the subject's details.
; Included inline by core/game.asm.

    ; The subject's file photo. The mirror level always shows the same man.
    ld a, (is_mirror_level)
    or a
    ld a, #FF
    jr nz, .li_face
    ld a, (level_num)
    dec a
    ld e, a
    ld d, 0
    ld hl, name_order
    add hl, de
    ld a, (hl)
.li_face:
    call pf_select
    call pf_dossier

    ld a, 3
    ld (pr_col), a
    ld a, 1
    ld (pr_row), a
    ld hl, str_vk_file
    call print_str
    ld d, 1
    ld b, 3
    ld e, 26
    ld a, INK_WHITE + (INK_BLACK*8) + BRIGHT
    call set_row_attrs

    ; "SUBJECT N OF 25"
    ld a, LI_TEXT_COL
    ld (pr_col), a
    ld a, 5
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
    ld a, LI_TEXT_COL
    ld (pr_col), a
    ld a, 8
    ld (pr_row), a
    call print_str

    ; What this subject is worth, and what each question costs. The mirror
    ; level ends in Batty's monologue rather than a verdict, so it shows none.
    ld a, (is_mirror_level)
    or a
    jr nz, .li_no_value
    ld a, 12
    ld hl, str_worth
    call li_text_at
    ld a, (subj_worth)
    call li_spaced_num
    ld a, 13
    ld hl, str_awarded
    call li_text_at
    ld a, 15
    ld hl, str_cost
    call li_text_at
    ld a, (subj_penalty)
    call li_spaced_num
    ld a, 16
    ld hl, str_per_q
    call li_text_at
.li_no_value:
