; photofit.asm — the Next's painted faces (tools/next_faces.py). Each face is
; stored once, 96x144 in 256 colours, and copied into the game's Layer 2
; screen twice: full size for the dossier and, dropping every third row and
; column, 64x96 for the interrogation portrait. Each screen shows its copy
; through Layer 2 scroll and clip; ULA black in front is see-through.

PF_DOSSIER_X    EQU PF_PANEL_COL * 8
PF_DOSSIER_Y    EQU PF_PANEL_ROW * 8
PF_SMALL_X      EQU 160                ; buffer column of the small face
PF_SMALL_Y      EQU PORTRAIT_ROW * 8
FACE_FLASH_OFS  EQU FACE_COUNT * 512   ; face_pal.bin: palettes, then eye flash colours

; A = subject name index (0..SUBJ_NAME_COUNT-1), or #FF for the mirror
; level's fixed face. Loads its palette and draws both copies.
pf_select:
    cp #FF
    jr nz, .face
    ld a, FACE_COUNT - 1
.face:
    ld (pf_face), a
    call pf_palette
    ld a, (pf_face)
    ld l, a
    ld h, 0
    add hl, hl
    add hl, hl
    ld de, face_tab
    add hl, de
    ld a, (hl)
    add a, FACES_PAGE
    ld (.src_page), a
    nextreg NR_MMU6, a
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl)
    ld (.src_row), a
    ld hl, #C000
    add hl, de                         ; HL = first source row
    ld a, PF_DOSSIER_Y
    ld (.big_y), a
    ld a, PF_SMALL_Y
    ld (.small_y), a
    xor a
    ld (.third), a
.row:
    push hl
    ld a, (.big_y)
    ld e, PF_DOSSIER_X
    call .dest
    ld bc, FACE_W
    ldir
    pop hl
    ld a, (.third)
    inc a
    cp 3
    jr nz, .small
    xor a                              ; every third row: big copy only
    ld (.third), a
    jr .next
.small:
    ld (.third), a
    push hl
    ld a, (.small_y)
    inc a
    ld (.small_y), a
    dec a
    ld e, PF_SMALL_X
    call .dest
    ld b, FACE_W / 3
.cols:
    ldi
    ldi
    inc hl
    djnz .cols
    pop hl
.next:
    ld de, FACE_W
    add hl, de
    ld a, (.src_row)
    inc a
    cp FACE_ROWS_PAGE
    jr nz, .same_page
    ld a, (.src_page)
    inc a
    ld (.src_page), a
    nextreg NR_MMU6, a
    ld hl, #C000
    xor a
.same_page:
    ld (.src_row), a
    ld a, (.big_y)
    inc a
    ld (.big_y), a
    cp PF_DOSSIER_Y + FACE_H
    jr nz, .row
    jp page_home

; A = Layer 2 row, E = column: maps its 8K page at #E000, DE = its address
.dest:
    ld d, a
    rlca
    rlca
    rlca
    and 7
    add a, L2_GAME_BANK * 2
    nextreg NR_MMU7, a
    ld a, d
    and 31
    or #E0
    ld d, a
    ret

.src_page:  DB 0
.src_row:   DB 0
.big_y:     DB 0
.small_y:   DB 0
.third:     DB 0

; Uploads the selected face's palette and keeps its eye colours for the flash
pf_palette:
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
    ld l, 0
    nextreg NR_PAL_CTRL, PAL_L2
    nextreg NR_PAL_INDEX, 0
    ld b, 0
.pal:
    ld a, (hl)
    inc hl
    nextreg NR_PAL_VALUE9, a
    ld a, (hl)
    inc hl
    nextreg NR_PAL_VALUE9, a
    djnz .pal
    ld de, -(256 - FACE_EYE_BASE) * 2
    add hl, de
    ld de, eye_norm
    ld bc, (256 - FACE_EYE_BASE) * 2
    ldir
    nextreg NR_MMU6, PAL_PAGE + FACE_FLASH_OFS / #2000
    ld a, (pf_face)
    ld l, a
    ld h, 0
    add hl, hl
    add hl, hl
    add hl, hl
    add hl, hl
    add hl, hl
    add hl, hl
    ld de, #C000 + FACE_FLASH_OFS % #2000
    add hl, de
    ld de, eye_flash
    ld bc, (256 - FACE_EYE_BASE) * 2
    ldir
    jp page_home

; Shows the dossier face on the level intro screen, whose black paper lets
; Layer 2 through
pf_dossier:
    ld hl, l2_dossier
    jp layer2_game

; Shows the interrogation portrait. Glitch effects call this to repair it:
; their pixels and colours in the portrait cells are cleared away.
draw_portrait:
    ld hl, PF_PORTRAIT_SCR
    ld c, PORTRAIT_H * 8
.line:
    push hl
    ld b, PORTRAIT_W
.byte:
    ld (hl), 0
    inc l
    djnz .byte
    pop hl
    inc h                              ; next pixel line down the cell row
    ld a, h
    and 7
    jr nz, .line_done
    ld a, l
    add a, 32
    ld l, a
    jr c, .line_done
    ld a, h
    sub 8
    ld h, a
.line_done:
    dec c
    jr nz, .line
    ld d, PORTRAIT_ROW
.attrs:
    push de
    ld b, PORTRAIT_COL
    ld e, PORTRAIT_W
    ld a, INK_WHITE
    call set_row_attrs
    pop de
    inc d
    ld a, d
    cp PORTRAIT_ROW + PORTRAIT_H
    jr nz, .attrs
    ld hl, l2_portrait
    jp layer2_game

; Layer 2 scroll X and clip window (x1, x2, y1, y2) for each screen
l2_dossier:
    DB 0, PF_DOSSIER_X, PF_DOSSIER_X + FACE_W - 1, PF_DOSSIER_Y, PF_DOSSIER_Y + FACE_H - 1
l2_portrait:
    DB PF_SMALL_X, PORTRAIT_COL * 8, PORTRAIT_COL * 8 + 63, PF_SMALL_Y, PF_SMALL_Y + 95

eye_norm:   DS (256 - FACE_EYE_BASE) * 2
eye_flash:  DS (256 - FACE_EYE_BASE) * 2

    INCLUDE "faces.inc"

    ASSERT $ <= #C000, "face paging code must stay below #C000"
