; Written by tools/next_ui.py
UI_END   EQU 0
UI_RECT  EQU 1
UI_RAMP  EQU 2
UI_COLOURS EQU 32
; Layer 2 colours 0-31: RRRGGGBB, low blue bit
ui_l2_pal:
    DB 0, 0
    DB 0, 1
    DB 0, 0
    DB 4, 1
    DB 0, 0
    DB 5, 0
    DB 0, 1
    DB 37, 0
    DB 0, 1
    DB 41, 0
    DB 4, 1
    DB 41, 1
    DB 5, 0
    DB 36, 1
    DB 37, 0
    DB 73, 0
    DB 73, 1
    DB 110, 0
    DB 183, 0
    DB 91, 1
    DB 14, 0
    DB 240, 0
    DB 192, 0
    DB 24, 1
    DB 32, 0
    DB 0, 0
    DB 0, 1
    DB 0, 1
    DB 4, 1
    DB 152, 0
    DB 248, 0
    DB 228, 0
; Ordinary screen colours over the console (see-through where 227)
ui_ula_pal:
    DB 227, 6, 164, 166, 53, 55, 212, 183, 227, 79, 233, 239, 126, 127, 249, 255, 227, 2, 128, 130, 227, 18, 176, 182, 227, 43, 228, 199, 57, 59, 244, 219
ui_interrogation:
    DB UI_RAMP, 0, 0, 0, 8, 25, 2, 0
    DB UI_RECT, 0, 7, 0, 1, 20
    DB UI_RECT, 0, 8, 0, 1, 18
    DB UI_RECT, 0, 9, 0, 1, 16
    DB UI_RAMP, 0, 10, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 14, 0, 1, 14
    DB UI_RECT, 0, 15, 0, 1, 13
    DB UI_RECT, 222, 11, 3, 2, 23
    DB UI_RECT, 228, 11, 3, 2, 21
    DB UI_RECT, 234, 11, 3, 2, 24
    DB UI_RECT, 240, 11, 3, 2, 24
    DB UI_RECT, 246, 11, 3, 2, 22
    DB UI_RECT, 64, 16, 1, 96, 18
    DB UI_RECT, 65, 16, 1, 96, 16
    DB UI_RECT, 66, 16, 4, 96, 15
    DB UI_RECT, 70, 16, 1, 96, 14
    DB UI_RECT, 71, 16, 1, 96, 13
    DB UI_RAMP, 72, 16, 184, 96, 1, 16, 1
    DB UI_RECT, 72, 16, 184, 1, 20
    DB UI_RECT, 72, 79, 184, 1, 20
    DB UI_RECT, 0, 112, 0, 1, 18
    DB UI_RECT, 0, 113, 0, 1, 16
    DB UI_RAMP, 0, 114, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 118, 0, 1, 14
    DB UI_RECT, 0, 119, 0, 1, 13
    DB UI_RAMP, 0, 120, 0, 40, 1, 8, 1
    DB UI_RECT, 0, 127, 0, 1, 20
    DB UI_RECT, 0, 160, 0, 1, 18
    DB UI_RECT, 0, 161, 0, 1, 16
    DB UI_RAMP, 0, 162, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 166, 0, 1, 14
    DB UI_RECT, 0, 167, 0, 1, 13
    DB UI_RAMP, 0, 168, 0, 24, 25, 6, 0
    DB UI_END
ui_dossier:
    DB UI_RAMP, 0, 0, 0, 192, 25, 48, 0
    DB UI_RECT, 0, 0, 0, 1, 18
    DB UI_RECT, 0, 1, 0, 1, 16
    DB UI_RAMP, 0, 2, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 6, 0, 1, 14
    DB UI_RECT, 0, 7, 0, 1, 13
    DB UI_RECT, 0, 8, 0, 8, 13
    DB UI_RECT, 0, 16, 0, 1, 19
    DB UI_RECT, 5, 21, 102, 150, 20
    DB UI_RECT, 6, 22, 100, 148, 19
    DB UI_RECT, 7, 23, 98, 146, 0
    DB UI_RAMP, 108, 32, 144, 112, 1, 20, 1
    DB UI_RECT, 108, 32, 144, 1, 20
    DB UI_RECT, 108, 143, 144, 1, 20
    DB UI_RECT, 108, 32, 1, 112, 20
    DB UI_RECT, 251, 32, 1, 112, 20
    DB UI_RECT, 108, 150, 3, 2, 23
    DB UI_RECT, 114, 150, 3, 2, 21
    DB UI_RECT, 120, 150, 3, 2, 24
    DB UI_RECT, 0, 176, 0, 1, 18
    DB UI_RECT, 0, 177, 0, 1, 16
    DB UI_RAMP, 0, 178, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 182, 0, 1, 14
    DB UI_RECT, 0, 183, 0, 1, 13
    DB UI_END
