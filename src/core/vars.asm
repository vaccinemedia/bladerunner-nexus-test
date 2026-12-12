; vars.asm — game variables shared by every version: initialised ones in
; the code image, the rest EQU'd into the printer buffer at #5B00. A version
; can add its own low-RAM variables from subj_penalty + 1.

game_state:      DB 0
screen_drawn:    DB 0
key_held:        DB 0

level_num:       DB 1
total_score:     DW 0
lives:           DB STARTING_LIVES
questions_asked: DB 0
cursor_x:        DB 0
cursor_y:        DB 0
query_count:     DB 0
current_subj:    DW 0
active_labels_ptr: DW icon_labels    ; overridden on the mirror level

; Voight-Kampff gauge state
pupil_gauge:     DB 0
flush_gauge:     DB 0
prev_pupil:      DB 0, 0, 0
prev_flush:      DB 0, 0, 0
q_weight:        DB 0
pattern_flag:    DB 0
blink_timer:     DB 0

; ---- Uninitialized RAM buffers, placed in low RAM below the code image ----
; The printer buffer (#5B00-#5BFF) is 256 bytes of RAM the Spectrum leaves
; free after boot. We use it for scratch buffers and fourth-wall variables
; that are always dynamically initialized before use — this keeps them out
; of the code image so we fit within the 32K load region.
current_subject   EQU #5B00                        ; SUBJ_SIZE (10)
response_buffer   EQU current_subject + SUBJ_SIZE  ; 128 bytes
rng_seed          EQU response_buffer + 128        ; DW; start_new_game seeds from R
query_icons       EQU rng_seed + 2                 ; 3 bytes; ICON_NONE set by start_new_game
token_noun        EQU query_icons + 3              ; DW
token_detail      EQU token_noun + 2               ; DW
attract_timer     EQU token_detail + 2             ; DW; zeroed on entry to title/hiscore
; Continuous subtle-glitch scheduler:
; glitch_wait_timer counts down each idle interrogation frame; when it
; hits zero we fire a random effect kind and re-arm. The re-arm range
; scales with level_num so glitches ramp from sparse (early) to almost
; every frame in the last block of interrogations.
glitch_wait_timer EQU attract_timer + 2            ; DW frames to next fire
wake_up_forced    EQU glitch_wait_timer + 2        ; bit0 set once the guaranteed WAKE UP has fired
glitch_level_2    EQU wake_up_forced + 1
glitch_level_3    EQU glitch_level_2 + 1
glitch_done_2     EQU glitch_level_3 + 1
glitch_done_3     EQU glitch_done_2 + 1
subtle_timer      EQU glitch_done_3 + 1
subtle_kind       EQU subtle_timer + 1
subtle_state      EQU subtle_kind + 1
ghost_force_idx   EQU subtle_state + 1             ; 0 = random ghost word, N = force ghost_words[N-1]
is_mirror_level   EQU ghost_force_idx + 1
crash_phase       EQU is_mirror_level + 1
crash_timer       EQU crash_phase + 1              ; DW
type_ptr          EQU crash_timer + 2              ; DW
type_timer        EQU type_ptr + 2
type_col          EQU type_timer + 1
type_row          EQU type_col + 1
crash_answer      EQU type_row + 1
mirror_phase      EQU crash_answer + 1
mirror_timer      EQU mirror_phase + 1             ; DW
mirror_gauge_t    EQU mirror_timer + 2
mirror_line_idx   EQU mirror_gauge_t + 1
mirror_line_ptr   EQU mirror_line_idx + 1          ; DW
mirror_ask_idx    EQU mirror_line_ptr + 2
type_start_col    EQU mirror_ask_idx + 1
glitch_saved_font EQU type_start_col + 1           ; DW; stashed by kind 8 font swap
intro_phase       EQU glitch_saved_font + 2        ; 0=init, 1=typing, 2=hold, 3=exit
intro_hold        EQU intro_phase + 1              ; DW; frames until intro auto-advances
name_order        EQU intro_hold + 2               ; 32 bytes; shuffled subject-name indices
subj_worth        EQU name_order + SUBJ_NAME_COUNT ; points for an instant correct verdict
subj_penalty      EQU subj_worth + 1               ; points lost per question asked
