; Written by tools/next_ui.py
VERDICT_FACE_X EQU 2
VERDICT_FACE_Y EQU 50
ui_verdict:
    DB UI_RAMP, 0, 0, 0, 192, 25, 48, 0
    DB UI_RECT, 0, 0, 0, 1, 18
    DB UI_RECT, 0, 1, 0, 1, 16
    DB UI_RAMP, 0, 2, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 6, 0, 1, 14
    DB UI_RECT, 0, 7, 0, 1, 13
    DB UI_RECT, 0, 176, 0, 1, 18
    DB UI_RECT, 0, 177, 0, 1, 16
    DB UI_RAMP, 0, 178, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 182, 0, 1, 14
    DB UI_RECT, 0, 183, 0, 1, 13
    DB UI_RECT, 222, 3, 3, 2, 23
    DB UI_RECT, 228, 3, 3, 2, 21
    DB UI_RECT, 234, 3, 3, 2, 24
    DB UI_RECT, 0, 48, 68, 100, 19
    DB UI_RECT, 1, 49, 66, 98, 0
    DB UI_RAMP, 68, 56, 184, 88, 1, 22, 1
    DB UI_RECT, 68, 56, 184, 1, 20
    DB UI_RECT, 68, 143, 184, 1, 20
    DB UI_RECT, 68, 56, 1, 88, 20
    DB UI_RECT, 251, 56, 1, 88, 20
    DB UI_END
ui_banner_right:
    DB UI_RECT, 0, 27, 0, 1, 20
    DB UI_RECT, 0, 28, 0, 16, 23
    DB UI_RECT, 0, 44, 0, 1, 20
    DB UI_END
ui_banner_wrong:
    DB UI_RECT, 0, 27, 0, 1, 20
    DB UI_RECT, 0, 28, 0, 16, 22
    DB UI_RECT, 0, 44, 0, 1, 20
    DB UI_END
ui_gameover:
    DB UI_RAMP, 0, 0, 0, 192, 25, 48, 0
    DB UI_RECT, 0, 0, 0, 1, 18
    DB UI_RECT, 0, 1, 0, 1, 16
    DB UI_RAMP, 0, 2, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 6, 0, 1, 14
    DB UI_RECT, 0, 7, 0, 1, 13
    DB UI_RECT, 0, 176, 0, 1, 18
    DB UI_RECT, 0, 177, 0, 1, 16
    DB UI_RAMP, 0, 178, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 182, 0, 1, 14
    DB UI_RECT, 0, 183, 0, 1, 13
    DB UI_RECT, 222, 3, 3, 2, 23
    DB UI_RECT, 228, 3, 3, 2, 21
    DB UI_RECT, 234, 3, 3, 2, 24
    DB UI_RECT, 0, 35, 0, 1, 20
    DB UI_RECT, 0, 36, 0, 16, 22
    DB UI_RECT, 0, 52, 0, 1, 20
    DB UI_RAMP, 64, 72, 128, 48, 1, 12, 1
    DB UI_RECT, 64, 72, 128, 1, 20
    DB UI_RECT, 64, 119, 128, 1, 20
    DB UI_RECT, 64, 72, 1, 48, 20
    DB UI_RECT, 191, 72, 1, 48, 20
    DB UI_END
ui_new_high:
    DB UI_RAMP, 0, 0, 0, 192, 25, 48, 0
    DB UI_RECT, 0, 0, 0, 1, 18
    DB UI_RECT, 0, 1, 0, 1, 16
    DB UI_RAMP, 0, 2, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 6, 0, 1, 14
    DB UI_RECT, 0, 7, 0, 1, 13
    DB UI_RECT, 0, 176, 0, 1, 18
    DB UI_RECT, 0, 177, 0, 1, 16
    DB UI_RAMP, 0, 178, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 182, 0, 1, 14
    DB UI_RECT, 0, 183, 0, 1, 13
    DB UI_RECT, 222, 3, 3, 2, 23
    DB UI_RECT, 228, 3, 3, 2, 21
    DB UI_RECT, 234, 3, 3, 2, 24
    DB UI_RECT, 0, 27, 0, 1, 20
    DB UI_RECT, 0, 28, 0, 16, 21
    DB UI_RECT, 0, 44, 0, 1, 20
    DB UI_RAMP, 40, 50, 176, 76, 1, 19, 1
    DB UI_RECT, 40, 50, 176, 1, 20
    DB UI_RECT, 40, 125, 176, 1, 20
    DB UI_RECT, 40, 50, 1, 76, 20
    DB UI_RECT, 215, 50, 1, 76, 20
    DB UI_END
ui_hiscores:
    DB UI_RAMP, 0, 0, 0, 192, 25, 48, 0
    DB UI_RECT, 0, 0, 0, 1, 18
    DB UI_RECT, 0, 1, 0, 1, 16
    DB UI_RAMP, 0, 2, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 6, 0, 1, 14
    DB UI_RECT, 0, 7, 0, 1, 13
    DB UI_RECT, 0, 176, 0, 1, 18
    DB UI_RECT, 0, 177, 0, 1, 16
    DB UI_RAMP, 0, 178, 0, 4, 15, 2, 0
    DB UI_RECT, 0, 182, 0, 1, 14
    DB UI_RECT, 0, 183, 0, 1, 13
    DB UI_RECT, 222, 3, 3, 2, 23
    DB UI_RECT, 228, 3, 3, 2, 21
    DB UI_RECT, 234, 3, 3, 2, 24
    DB UI_RECT, 72, 12, 112, 1, 20
    DB UI_RECT, 72, 27, 112, 1, 20
    DB UI_RAMP, 24, 28, 208, 104, 1, 26, 1
    DB UI_RECT, 24, 28, 208, 1, 20
    DB UI_RECT, 24, 131, 208, 1, 20
    DB UI_RECT, 24, 28, 1, 104, 20
    DB UI_RECT, 231, 28, 1, 104, 20
    DB UI_END
