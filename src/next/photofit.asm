; photofit.asm — the Next's painted faces (tools/next_faces.py). Each face is
; stored once, 96x144 in 224 colours, and drawn into the game's Layer 2
; screen with its console (ui.asm): full size on the level intro and,
; dropping every third row and column, 64x96 in the interrogation. ULA
; black in front is see-through.

PF_DOSSIER_X    EQU PF_PANEL_COL * 8
PF_DOSSIER_Y    EQU PF_PANEL_ROW * 8
PF_SMALL_X      EQU PORTRAIT_COL * 8
PF_SMALL_Y      EQU PORTRAIT_ROW * 8
PF_ON_DOSSIER       EQU 1
PF_ON_INTERROGATION EQU 2
PF_ON_CLOSING       EQU 3              ; a closing screen's console (closing.asm)
FACE_FLASH_OFS  EQU FACE_COUNT * 512   ; face_pal.bin: palettes, then eye flash colours

; A = subject name index (0..SUBJ_NAME_COUNT-1), or #FF for the mirror
; level's fixed face. Loads its colours; the screens draw it.
pf_select:
    cp #FF
    jr nz, .face
    ld a, FACE_COUNT - 1
.face:
    ld (pf_face), a
    ld l, a
    ld h, 0
    add hl, hl
    add hl, hl
    ld de, face_tab
    add hl, de
    ld a, (hl)
    add a, FACES_PAGE
    ld (pf_src_page), a
    inc hl
    ld e, (hl)
    inc hl
    ld d, (hl)
    inc hl
    ld a, (hl)
    ld (pf_src_row), a
    ld hl, #C000
    add hl, de
    ld (pf_src), hl
    jp pf_palette

; A = 0 for the dossier size, else the interrogation size: draws the face
pf_draw:
    ld bc, PF_SMALL_X << 8 | PF_SMALL_Y
; The same, with the interrogation size's top left at B, C
pf_draw_at:
    ld (.small), a
    ld a, b
    ld (.x), a
    ld a, (.small)
    or a
    ld a, PF_DOSSIER_Y
    jr z, .top
    ld a, c
.top:
    ld (.y), a
    ld a, (pf_src_row)
    ld (.row), a
    ld a, (pf_src_page)
    ld (.page), a
    nextreg NR_MMU6, a
    ld hl, (pf_src)
    ld a, FACE_H
    ld (.left), a
    xor a
    ld (.third), a
.line:
    ld a, (.small)
    or a
    jr nz, .small_line
    push hl
    ld a, (.y)
    ld e, PF_DOSSIER_X
    call l2_row
    ld bc, FACE_W
    ldir
    pop hl
    jr .down
.small_line:
    ld a, (.third)                     ; every third row is dropped
    inc a
    cp 3
    jr nz, .keep
    xor a
    ld (.third), a
    jr .next_src
.keep:
    ld (.third), a
    push hl
    ld a, (.x)
    ld e, a
    ld a, (.y)
    call l2_row
    ; LDI counts BC down too: C starts high enough never to borrow from B
    ld bc, (FACE_W / 3) << 8 | #FF
.cols:
    ldi
    ldi
    inc hl                             ; and every third column
    djnz .cols
    pop hl
.down:
    ld a, (.y)
    inc a
    ld (.y), a
.next_src:
    ld de, FACE_W
    add hl, de
    ld a, (.row)
    inc a
    cp FACE_ROWS_PAGE
    jr nz, .same_page
    ld a, (.page)
    inc a
    ld (.page), a
    nextreg NR_MMU6, a
    ld hl, #C000
    xor a
.same_page:
    ld (.row), a
    ld a, (.left)
    dec a
    ld (.left), a
    jr nz, .line
    jp page_home

.small:     DB 0
.x:         DB 0
.y:         DB 0
.row:       DB 0
.page:      DB 0
.left:      DB 0
.third:     DB 0

pf_src:      DW 0                      ; the selected face's first row
pf_src_page: DB 0
pf_src_row:  DB 0                      ; its row within that 8K page
pf_screen:   DB 0                      ; console on Layer 2: PF_ON_*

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
    ld l, UI_COLOURS * 2
    nextreg NR_PAL_CTRL, PAL_L2
    nextreg NR_PAL_INDEX, UI_COLOURS
    ld b, 256 - UI_COLOURS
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

; Draws the level intro's console and dossier face. Its black paper lets
; Layer 2 through.
pf_dossier:
    ld a, PF_ON_DOSSIER
    ld (pf_screen), a
    call ui_colours
    ld hl, ui_dossier
    call ui_draw
    xor a
    call pf_draw
    jp layer2_game

; Shows the interrogation portrait, drawing the console first if the level
; intro's is still there. Glitch effects call this to repair the portrait:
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
    call ui_colours
    ld a, (pf_screen)
    cp PF_ON_INTERROGATION
    jr z, .face
    ld a, PF_ON_INTERROGATION
    ld (pf_screen), a
    ld hl, ui_interrogation
    call ui_draw
.face:
    ld a, 1
    call pf_draw
    jp layer2_game

eye_norm:   DS (256 - FACE_EYE_BASE) * 2
eye_flash:  DS (256 - FACE_EYE_BASE) * 2

    INCLUDE "faces.inc"

    ASSERT $ <= #C000, "face paging code must stay below #C000"
