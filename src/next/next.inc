; next.inc — Spectrum Next hardware constants.

PORT_PLUS3MEM   EQU #1ffd
PLUS3_ROM_HIGH  EQU #04             ; #1FFD bit 2: ROM 2/3 pair, so bit 4 of #7FFD gives ROM 3
NR_CPU_SPEED    EQU #07             ; Next register: 0 = 3.5 MHz
NR_PERIPH3      EQU #08             ; bit 1: TurboSound (three AY chips)
NR_L2_BANK      EQU #12             ; Layer 2 screen's first 16K bank
NR_L2_SCROLLX   EQU #16
NR_L2_SCROLLY   EQU #17
NR_CLIP_L2      EQU #18             ; write x1, x2, y1, y2 in turn
NR_CLIP_CTRL    EQU #1c
CLIP_RESET_L2   EQU %00000001
NR_MMU6         EQU #56
NR_COPPER_DATA  EQU #60
NR_COPPER_ADDR  EQU #61
NR_COPPER_CTRL  EQU #62             ; bits 7-6: mode, bits 2-0: address high bits
COPPER_STOP     EQU %00000000
COPPER_VBLANK   EQU %11000000       ; run, restarting every frame
COPPER_WAIT     EQU #80             ; first byte of WAIT for a line 0-255, left edge
; The Next's tape-style glitch kinds (vhs.asm), after the 128K's ten
GK_VHS_TRACK    EQU 10
GK_VHS_TEAR     EQU 11
GK_VHS_WOBBLE   EQU 12
GK_VHS_JITTER   EQU 13
GK_VHS_WASH     EQU 14
NR_LAYERS       EQU #15             ; bits 4-2: layer order
NR_PAL_INDEX    EQU #40
NR_PAL_VALUE8   EQU #41
NR_PAL_CTRL     EQU #43
NR_PAL_VALUE9   EQU #44
PORT_NEXTREG    EQU #243b
PORT_NEXTDATA   EQU #253b
PORT_LAYER2     EQU #123b           ; bit 1: Layer 2 visible
PORT_AY_SEL     EQU #fffd           ; also selects the AY chip, with bit 7 set
L2_BANK         EQU 8               ; banks 8-10 hold the 256x192 Layer 2 picture
L2_GAME_BANK    EQU 13              ; banks 13-15: the game's Layer 2 screen (faces)
FACES_PAGE      EQU 16 * 2          ; 8K pages of face pixels (tools/next_faces.py)
PAL_PAGE        EQU FACES_PAGE + FACE_PAGES ; then their palettes
LAYERS_SUL      EQU %00001000       ; sprites, then ULA, then Layer 2 at the back
PAL_ULA         EQU %00000000       ; NR_PAL_CTRL: write the first ULA palette
PAL_L2          EQU %00010000       ; NR_PAL_CTRL: write the first Layer 2 palette
SEE_THROUGH     EQU #e3             ; the global transparency colour
AY_SEL_1        EQU %11111111       ; AY 1 (the 128K's), both speakers
AY_SEL_2        EQU %10011110       ; AY 2, speakers OR'd in from AY_LEFT/AY_RIGHT
AY_SEL_3        EQU %10011101
AY_LEFT         EQU %01000000
AY_RIGHT        EQU %00100000

; Title text rows under the picture, which ends at pixel row 166
TITLE_SUB_ROW   EQU 21
TITLE_KEY_ROW   EQU 23

; Title tune (tools/music/end_titles.py): a register stream in 8K pages
; from bank 11, read through #E000 by the music interrupt
NR_PERIPH4      EQU #09
NR_MMU7         EQU #57
AY_MONO_ALL     EQU %11100000           ; NR #09: each AY's channels mixed to mono
TT_PAGE         EQU 11 * 2
TT_LOOP_PAGE    EQU TT_PAGE + (TT_LOOP_OFFSET >> 13)
TT_LOOP_ADDR    EQU #E000 + (TT_LOOP_OFFSET & #1FFF)
