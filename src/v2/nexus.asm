; Nexus v2 — ZX Spectrum 128K, photofit faces. Builds out/nexus-v2.tap.
; Memory map: bank 5 #4000 screen, low vars, strings, stack; bank 2 #8000 all
; code; bank 0 #C000 text and samples; bank 1 #C000 title picture; banks 6,
; 4, 3 #C000 photofit faces.
    DEVICE ZXSPECTRUM128
    ORG #7fff
    DB 1
    ORG #8000
    INCLUDE "const.inc"
    INCLUDE "zx128.inc"
    INCLUDE "photofit.inc"

Entry:
    di
    ; Put the stack in bank 5 (#4000-#7FFF), which is always mapped
    ; regardless of the memory-paging state at #C000-#FFFF. It grows
    ; down towards the glitch strings (#6000 up, asserted below #7F80).
    ld sp, #7ff0
    call ay_mute
    call verify_paging
    call load_banks
    call music_isr_setup
    ; A valid face before any subject has been picked: glitch effects can
    ; repaint the portrait at any time.
    xor a
    call pf_select
    call video_home_128
    call init_custom_font
    call title_init
    xor a
    ld (game_state), a

    INCLUDE "main_loop.asm"

    ; ---- Source modules ----
    ; Modules included before ay_music.asm live in the pre-#93F8 region,
    ; which would otherwise be zero-padding leading up to the position-
    ; dependent AKM player binary. Putting glitch/mirror here reclaims
    ; the 2.3 KB the removed sample data would have wasted as padding.
    INCLUDE "zx_sys.asm"
    INCLUDE "draw.asm"
    INCLUDE "input.asm"
    INCLUDE "glitch.asm"
    INCLUDE "mirror.asm"
    INCLUDE "ay_music.asm"
    ; The two blocks below intentionally live AFTER the AKM song data so
    ; they don't push the pre-#93F8 code past the fixed player address.
    INCLUDE "glitch_effects.asm"
    INCLUDE "ay_outro.asm"
    INCLUDE "photofit.asm"
    INCLUDE "question.asm"
    INCLUDE "subjects.asm"
    INCLUDE "title.asm"
    INCLUDE "game.asm"
    INCLUDE "hiscore.asm"

    ; ---- Global variables ----
    ; Only variables that require a specific initial value at load time
    ; live in the code image. Everything else is EQU'd to low-RAM below.
paging_ok:       DB 0
    INCLUDE "vars.asm"
; Photofit face of the current subject, chosen by pf_select. Read by the
; photofit banks, so these must stay in always-mapped RAM.
pf_sel            EQU subj_penalty + 1             ; PF_SEL_LEN feature indices
pf_skin           EQU pf_sel + PF_SEL_LEN          ; must follow pf_sel (Deckard copy)
pf_hairc          EQU pf_skin + 1
pf_rng            EQU pf_hairc + 1                 ; DW
pf_built          EQU pf_rng + 2                   ; 0 = interrogation face needs building
pf_eye_attr       EQU pf_built + 1                 ; eye cells' resting attribute
LowRamVarsEnd     EQU pf_eye_attr + 1
    ; The printer buffer is only 256 bytes; #5C00 upwards is the system
    ; variable area and clobbering it will hang the machine.
    ASSERT LowRamVarsEnd <= #5C00, "Low-RAM variables overran the printer buffer"
    DISPLAY "Low-RAM vars: ", /D, LowRamVarsEnd - #5B00, " of 256 bytes used"

    INCLUDE "hiscore_vars.asm"

; Headerless blocks after the main program, loaded by load_banks: bank to
; page in, then length (each loads at #C000). 0 ends the list.
bank_blocks:
    DB BANK_TITLE
    DW TitleBankEnd - #C000
    DB PF_BANK_SMALL
    DW pf6.End - #C000
    DB PF_BANK_A
    DW pf4.End - #C000
    DB PF_BANK_B
    DW pf3.End - #C000
    DB BANK_DIALOGUE
    DW DialogueBankEnd - #C000
    DB 0

GameCodeEnd:
    DISPLAY "Bank 2 code: ", /D, GameCodeEnd - Entry, " bytes (free ", /D, IM2_TABLE - GameCodeEnd, ")"
    ASSERT GameCodeEnd <= IM2_TABLE, "Bank 2 code overlaps the IM 2 vector table"

    ORG IM2_TABLE
    DS 257, IM2_VECTOR >> 8
    ORG IM2_VECTOR
    jp music_isr

; -----------------------------------------------------------------
; Bank 0, the home bank at #C000: text and beeper samples. Loaded with
; the code as one block; anything that pages another bank in must page
; it back.
; -----------------------------------------------------------------
    ORG #C000
    INCLUDE "home.asm"
HomeDataEnd:
    DISPLAY "Bank 0 text + samples: ", /D, HomeDataEnd - HomeDataStart, " bytes (free ", /D, #10000 - HomeDataEnd, ")"

; -----------------------------------------------------------------
; Glitch/mirror strings — in bank 5, which is always mapped whatever
; the paging state, from #6000 up to below the stack.
; -----------------------------------------------------------------
    SLOT 1                       ; slot 1 = #4000-#7FFF (bank 5)
    PAGE 5
    ORG #6000
    INCLUDE "strings5.asm"
str_vk_file: DB "VOIGHT-KAMPFF SUBJECT FILE",0

GlitchStringsEnd:
GlitchStringsLen EQU GlitchStringsEnd - GlitchStringsStart
    ; Stack pointer starts at #7FF0. Deepest observed call depth
    ; (interrogation frame + drawing + music interrupt) is well under
    ; 100 bytes; #7F80 leaves 112 bytes of stack headroom.
    ASSERT GlitchStringsEnd <= #7F80, "Glitch strings pushed too close to stack top"
    DISPLAY "Bank 5 strings at #6000: ", /D, GlitchStringsLen, " bytes (free below stack ", /D, #7F80 - GlitchStringsEnd, ")"

    ; The BASIC loader is only ever written out by SAVETAP as a BASIC
    ; block — it is never loaded at this address — so it is assembled in
    ; the unused gap below the stack rather than after the main image,
    ; where it would take bytes the game code needs.
    ORG #7F90
    INCLUDE "loader_basic.inc"
LoaderBasicLen EQU LoaderBasicEnd - LoaderBasic
    ASSERT LoaderBasicEnd <= #7FF0, "BASIC loader scratch copy overlaps the stack top"

    ; The loader must be saved while bank 5 is still mapped at #4000-#7FFF:
    ; once PAGE 0 runs, #7F90 shows bank 0 and the BASIC block saves empty.
    EMPTYTAP "nexus-v2.tap"
    SAVETAP "nexus-v2.tap", BASIC, "nexus", LoaderBasic, LoaderBasicLen, 10

    ; Return to bank 0 for anything that follows
    PAGE 0

    SAVETAP "nexus-v2.tap", CODE, "nexus", Entry, HomeDataEnd - Entry, #8000
    ; Bank 5 glitch strings (#6000), always visible
    PAGE 5
    SAVETAP "nexus-v2.tap", CODE, "strings", GlitchStringsStart, GlitchStringsLen, #6000

; -----------------------------------------------------------------
; Paged banks, loaded at start-up by load_banks as headerless blocks in
; bank_blocks order: title picture, then the photofit faces.
; -----------------------------------------------------------------
    SLOT 3
    PAGE 1
    ORG #C000
title_scr_data:
    INCBIN "title.scr"
    INCLUDE "dialogue_hard.asm"
TitleBankEnd:
    ASSERT TitleBankEnd <= #10000, "Bank 1 overflow"
    SAVETAP "nexus-v2.tap", HEADLESS, #C000, TitleBankEnd - #C000, #FF
    DISPLAY "Bank 1 title + hard replies: ", /D, TitleBankEnd - #C000, " bytes (free ", /D, #10000 - TitleBankEnd, ")"
    PAGE 6
    INCLUDE "photofit6.asm"
    SAVETAP "nexus-v2.tap", HEADLESS, #C000, pf6.End - #C000, #FF
    DISPLAY "Photofit bank 6: ", /D, pf6.End - #C000, " bytes + buffers (free ", /D, #10000 - (pf6.attrs + PF_SH / 8 * PF_SW), ")"
    PAGE 4
    INCLUDE "photofit4.asm"
    SAVETAP "nexus-v2.tap", HEADLESS, #C000, pf4.End - #C000, #FF
    DISPLAY "Photofit bank 4: ", /D, pf4.End - #C000, " bytes (free ", /D, #10000 - pf4.End, ")"
    PAGE 3
    INCLUDE "photofit3.asm"
    SAVETAP "nexus-v2.tap", HEADLESS, #C000, pf3.End - #C000, #FF
    DISPLAY "Photofit bank 3: ", /D, pf3.End - #C000, " bytes (free ", /D, #10000 - pf3.End, ")"
    PAGE 7
    ORG #C000
    INCLUDE "dialogue_base.asm"
DialogueBankEnd:
    ASSERT DialogueBankEnd <= #10000, "Bank 7 overflow"
    SAVETAP "nexus-v2.tap", HEADLESS, #C000, DialogueBankEnd - #C000, #FF
    DISPLAY "Bank 7 replies: ", /D, DialogueBankEnd - #C000, " bytes (free ", /D, #10000 - DialogueBankEnd, ")"
    PAGE 0
    END Entry
