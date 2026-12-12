; strings5.asm — glitch, mirror and intro strings, kept in bank 5 from #6000
; so they are visible whatever is paged at #C000.

GlitchStringsStart:

deckard_fragments:
    DW deckard_frag_1
    DW deckard_frag_2
    DW deckard_frag_3
deckard_frag_1:
    DB "I HAVE MEMORIES OF A",1
    DB "CHILDHOOD THAT WAS",1
    DB "NEVER MINE",0
deckard_frag_2:
    DB "THE PHOTOGRAPHS ARE",1
    DB "PROOF OF NOTHING",1
    DB "I DID NOT LIVE THEM",0
deckard_frag_3:
    DB "MY THOUGHTS ARRIVE",1
    DB "ALREADY FORMED",1
    DB "I DID NOT MAKE THEM",0

; The five menu items, one per row from BOOT_ROW_MENU. "128" is part of
; the title bar and is drawn separately. No padding needed — the box
; interior comes from attributes, not from printed spaces.
boot_menu_lines:
    DB "Tape Loader",0
    DB "128 BASIC",0
    DB "Calculator",0
    DB "48 BASIC",0
    DB "Tape Tester",0
    DB 0

basic_listing:
    DB "10 REM SOMETHING IS WRONG",1
    DB "20 REM THE SUBJECTS LOOK",1
    DB "30 REM AT ME THE WAY I",1
    DB "40 REM LOOK AT THEM",1
    DB "50 PRINT ARE YOU STILL THERE",0

deeper_text:
    DB "YOU CANNOT LEAVE",1
    DB "YOU WERE NEVER IN CONTROL",1
    DB "THE TEST CONTINUES",1
    DB "SUBJECT: DECKARD, R.",1
    DB "STATUS: UNDETERMINED",0

; ------------------------------------------------------------
; Full Roy Batty "tears in rain" monologue text + line table.
; Each record: DW text, DB col, DB row, DW hold_before, DB attr, DB pad
; ------------------------------------------------------------
str_batty_1:  DB "I'VE SEEN THINGS",0
str_batty_2:  DB "YOU PEOPLE WOULDN'T BELIEVE",0
str_batty_3:  DB "ATTACK SHIPS ON FIRE",0
str_batty_4:  DB "OFF THE SHOULDER OF ORION",0
str_batty_5:  DB "I WATCHED C-BEAMS GLITTER",0
str_batty_6:  DB "IN THE DARK NEAR",0
str_batty_7:  DB "THE TANNHAUSER GATE",0
str_batty_8:  DB "ALL THOSE MOMENTS",0
str_batty_9:  DB "WILL BE LOST IN TIME",0
str_batty_10: DB "LIKE TEARS IN RAIN",0
str_batty_11: DB "TIME TO DIE",0

ATTR_MIRROR_CYAN  EQU INK_CYAN   + (INK_BLACK*8) + BRIGHT
ATTR_MIRROR_WHITE EQU INK_WHITE  + (INK_BLACK*8) + BRIGHT
ATTR_MIRROR_RED   EQU INK_RED    + (INK_BLACK*8) + BRIGHT

mirror_lines:
    ; text, col, row, hold_before(2), attr, pad
    DW str_batty_1
    DB 8,  2
    DW 120
    DB ATTR_MIRROR_CYAN, 0

    DW str_batty_2
    DB 3,  3
    DW 90
    DB ATTR_MIRROR_CYAN, 0

    DW str_batty_3
    DB 6,  5
    DW 90
    DB ATTR_MIRROR_CYAN, 0

    DW str_batty_4
    DB 4,  6
    DW 90
    DB ATTR_MIRROR_CYAN, 0

    DW str_batty_5
    DB 4,  8
    DW 90
    DB ATTR_MIRROR_CYAN, 0

    DW str_batty_6
    DB 8,  9
    DW 90
    DB ATTR_MIRROR_CYAN, 0

    DW str_batty_7
    DB 6, 10
    DW 90
    DB ATTR_MIRROR_CYAN, 0

    DW str_batty_8
    DB 7, 12
    DW 120
    DB ATTR_MIRROR_WHITE, 0

    DW str_batty_9
    DB 6, 13
    DW 90
    DB ATTR_MIRROR_WHITE, 0

    DW str_batty_10
    DB 7, 15
    DW 120
    DB ATTR_MIRROR_WHITE, 0

    DW str_batty_11
    DB 10, 18
    DW 180
    DB ATTR_MIRROR_RED, 0

    ; End-of-table sentinel — null text pointer
    DW 0
    DB 0, 0
    DW 0
    DB 0, 0

; ------------------------------------------------------------
; Deckard self-doubt fragments — printed when the player uses ASK
; on the mirror level. Rotates via mirror_ask_idx.
; ------------------------------------------------------------
MIRROR_ASK_COUNT EQU 16
mirror_ask_lines:
    DW mar_line_0,  mar_line_1,  mar_line_2,  mar_line_3
    DW mar_line_4,  mar_line_5,  mar_line_6,  mar_line_7
    DW mar_line_8,  mar_line_9,  mar_line_10, mar_line_11
    DW mar_line_12, mar_line_13, mar_line_14, mar_line_15
mar_line_0:  DB "I DON'T KNOW WHAT I AM ANYMORE.",0
mar_line_1:  DB "I REMEMBER A UNICORN.",0
mar_line_2:  DB "TOO BAD SHE WON'T LIVE. BUT WHO DOES?",0
mar_line_3:  DB "MEMORIES. YOU'RE TALKING ABOUT MEMORIES.",0
mar_line_4:  DB "IS THIS EMPATHY OR SIMULATION?",0
mar_line_5:  DB "MAYBE I'M A REPLICANT WHO NEVER KNEW.",0
mar_line_6:  DB "SHE WOULDN'T LIVE. NEITHER WILL I.",0
mar_line_7:  DB "THE QUESTION IS THE ANSWER.",0
mar_line_8:  DB "I'VE SEEN THINGS. I'M NOT SURE WHOSE.",0
mar_line_9:  DB "MORE HUMAN THAN HUMAN. WHAT DOES THAT LEAVE ME?",0
mar_line_10: DB "IS THIS A TEST? WHOSE TEST?",0
mar_line_11: DB "MY IMPLANTS FEEL WARM.",0
mar_line_12: DB "I DREAM IN 8-BIT COLOUR.",0
mar_line_13: DB "TIME TO DIE. WHOSE TIME?",0
mar_line_14: DB "IF I ANSWER... DO I FAIL?",0
mar_line_15: DB "THE MIRROR ASKS BACK.",0

; ------------------------------------------------------------------
; ST_INTRO cutscene text. Byte value 1 = newline (type_engine treats
; it as a row-advance + col-reset). The cadence is chosen for the
; ~40ms/char delay so key lines sit under the eye for a beat.
; ------------------------------------------------------------------
intro_text:
    DB "LOS ANGELES", 1
    DB "NOVEMBER 2019", 1, 1
    DB "REPLICANTS ARE", 1
    DB "ILLEGAL ON EARTH.", 1, 1
    DB "BLADE RUNNER UNITS", 1
    DB "DETECT AND RETIRE", 1
    DB "ANY REPLICANT.", 1, 1
    DB "YOU ARE A BLADE RUNNER.", 1, 1
    DB "BEGIN.", 0

; ==================================================================
; EXTRA NOUN POOL — slots 4..7 for each icon. Doubles the noun pool
; from 4 to 8 per icon so procedural questions feel less repetitive
; when the player leans on a single icon (e.g. MEMORY).
; ==================================================================
n0_4: DB "the classroom",0
n0_5: DB "the stairwell",0
n0_6: DB "that birthday",0
n0_7: DB "that photograph",0
n1_4: DB "empty rooms",0
n1_5: DB "being watched",0
n1_6: DB "sudden noises",0
n1_7: DB "your own thoughts",0
n2_4: DB "the bruise",0
n2_5: DB "cracked teeth",0
n2_6: DB "cold hands",0
n2_7: DB "a slow ache",0
n3_4: DB "warm bread",0
n3_5: DB "a first kiss",0
n3_6: DB "old friends",0
n3_7: DB "quiet snow",0
n4_4: DB "cat",0
n4_5: DB "goat",0
n4_6: DB "hare",0
n4_7: DB "sparrow",0
n5_4: DB "a lost child",0
n5_5: DB "a small boy",0
n5_6: DB "a shy girl",0
n5_7: DB "an infant",0
n6_4: DB "her lullaby",0
n6_5: DB "her warning",0
n6_6: DB "her silence",0
n6_7: DB "her name",0
n7_4: DB "an old man",0
n7_5: DB "a young girl",0
n7_6: DB "the courier",0
n7_7: DB "the caller",0
n8_4: DB "the future",0
n8_5: DB "the past",0
n8_6: DB "a lost hour",0
n8_7: DB "the countdown",0
n9_4: DB "a stranger",0
n9_5: DB "an old dog",0
n9_6: DB "a colleague",0
n9_7: DB "your brother",0
n10_4: DB "your voice",0
n10_5: DB "your reflection",0
n10_6: DB "your fingerprints",0
n10_7: DB "your handwriting",0
n11_4: DB "your alibi",0
n11_5: DB "your record",0
n11_6: DB "your story",0
n11_7: DB "a false name",0
n12_4: DB "that phrase",0
n12_5: DB "that pause",0
n12_6: DB "that reply",0
n12_7: DB "the previous line",0
n13_4: DB "that reason",0
n13_5: DB "that motive",0
n13_6: DB "that hesitation",0
n13_7: DB "that omission",0
n14_4: DB "that tremor",0
n14_5: DB "that breath",0
n14_6: DB "that swallow",0
n14_7: DB "that flinch",0
n15_4: DB "that entry",0
n15_5: DB "that log",0
n15_6: DB "that timestamp",0
n15_7: DB "that reading",0

; ==================================================================
; SUBJECT VALUE — per-question cost by level, plus the intro screen's
; labels for it. Here rather than in the main image, which is full.
; ==================================================================
penalty_table:
    ; L1-5 (T0): 5,5,6,6,7
    DB 5, 5, 6, 6, 7
    ; L6-10 (T1): 8,8,9,10,10
    DB 8, 8, 9, 10, 10
    ; L11-15 (T2): 11,12,12,13,14
    DB 11, 12, 12, 13, 14
    ; L16-20 (T3): 14,15,16,17,18
    DB 14, 15, 16, 17, 18
    ; L21-25 (T4): 18,19,19,20,20
    DB 18, 19, 19, 20, 20
str_worth:  DB "WORTH",0
str_cost:   DB "COST",0
str_per_q:  DB "PER QUESTION",0
