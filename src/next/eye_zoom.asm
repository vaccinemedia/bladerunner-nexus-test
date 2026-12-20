; eye_zoom.asm — the Next's eye close-up. After each question the small
; portrait gives way to the subject's eyes at twice the dossier face's size,
; revealed line by line under a scanning beam; then the face comes back.
; The pixels keep the eyes' own palette entries, so the red flash shows here
; too. Started by the question count going up, so the shared code is unaware.

ZOOM_ROWS       EQU ZOOM_H             ; face pixels shown: ZOOM_W x ZOOM_H,
ZOOM_Y          EQU 48                 ; each 2x2, from this line down
ZOOM_FRAMES     EQU 125                ; ~2.5s on show
ZOOM_LABEL_ROW  EQU 4
    ASSERT PORTRAIT_W * 8 == ZOOM_W * 2

zoom_tick:
    ld a, (game_state)
    cp ST_INTERROGATION
    jr z, .live
    xor a
    ld (zoom_t), a
    ld (zoom_q), a
    ret
.live:
    ld a, (is_mirror_level)
    or a
    ret nz
    ld a, (questions_asked)
    ld hl, zoom_q
    cp (hl)
    ld (hl), a
    jr nz, zoom_open
    ld a, (zoom_t)
    or a
    ret z
    inc a
    ld (zoom_t), a
    cp ZOOM_FRAMES
    jr nc, zoom_close
    sub 2
    cp ZOOM_ROWS
    ret nc
    jr zoom_row

zoom_close:
    xor a
    ld (zoom_t), a
    ld hl, (current_subj)
    jp draw_portrait

; Blacks out the portrait, frames the strip the eyes will fill, and labels it
zoom_open:
    ld a, 1
    ld (zoom_t), a
    ld a, (pf_face)
    ld l, a
    ld h, 0
    add hl, hl
    ld de, face_zoom
    add hl, de
    ld de, zoom_x
    ldi
    ldi
    nextreg NR_CPU_SPEED, 3
    ld a, PF_SMALL_Y
    ld bc, (PORTRAIT_H * 8) << 8
    call zoom_fill
    ld a, ZOOM_Y - 2
    ld bc, 1 << 8 | UI_FRAME
    call zoom_fill
    ld a, ZOOM_Y + ZOOM_ROWS * 2 + 1
    ld bc, 1 << 8 | UI_FRAME
    call zoom_fill
    nextreg NR_CPU_SPEED, 0
    call page_home
    ld d, ZOOM_LABEL_ROW
    ld b, PORTRAIT_COL
    ld e, PORTRAIT_W
    ld a, INK_CYAN + BRIGHT
    call set_row_attrs
    ld a, PORTRAIT_COL
    ld (pr_col), a
    ld a, ZOOM_LABEL_ROW
    ld (pr_row), a
    ld hl, str_enhance
    jp print_str

; A = first line, B = lines, C = colour: fills them across the portrait
zoom_fill:
    push af
    push bc
    ld e, PF_SMALL_X
    call l2_row
    pop bc
    push bc
    ld a, c
    ld b, PORTRAIT_W * 8
.px:
    ld (de), a
    inc e
    djnz .px
    pop bc
    pop af
    inc a
    djnz zoom_fill
    ret

; A = row of the eyes (0..ZOOM_ROWS-1): draws it two lines tall, with the
; beam on the line below
zoom_row:
    ld (.k), a
    nextreg NR_CPU_SPEED, 3
    ld c, a
    ld a, (zoom_y)
    add a, c
    ld c, a
    ld a, (pf_src_row)
    add a, c
    ld c, a
    ld a, (pf_src_page)
    ld b, a
.page:
    ld a, c
    sub FACE_ROWS_PAGE
    jr c, .in_page
    ld c, a
    inc b
    jr .page
.in_page:
    ld a, b
    nextreg NR_MMU6, a
    ld a, (zoom_x)
    ld l, a
    ld h, #C0
    ld de, FACE_W
    inc c
.mul:
    dec c
    jr z, .src
    add hl, de
    jr .mul
.src:
    ld a, (.k)
    add a, a
    add a, ZOOM_Y
    ld (.y), a
    call .line
    ld a, (.y)
    inc a
    ld (.y), a
    call .line
    ld a, (.k)
    cp ZOOM_ROWS - 1
    jr z, .done
    ld a, (.y)
    inc a
    ld bc, 1 << 8 | UI_NEEDLE
    call zoom_fill
.done:
    nextreg NR_CPU_SPEED, 0
    jp page_home
; HL = source pixels, kept: each one twice across the portrait at line .y
.line:
    push hl
    ld a, (.y)
    ld e, PF_SMALL_X
    call l2_row
    ld b, ZOOM_W
.px:
    ld a, (hl)
    inc hl
    ld (de), a
    inc e
    ld (de), a
    inc e
    djnz .px
    pop hl
    ret
.k:     DB 0
.y:     DB 0

zoom_t:     DB 0                       ; frames since it opened, 0 = closed
zoom_q:     DB 0                       ; questions asked when last looked
zoom_x:     DB 0                       ; the face's close-up, from face_zoom
zoom_y:     DB 0
str_enhance: DB "ENHANCE", 0

    INCLUDE "face_zoom.inc"
