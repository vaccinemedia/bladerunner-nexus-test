; Nexus — ZX Spectrum Next, photofit faces. Builds out/nexus.nex.
; Memory map (16K banks, paged at #C000 through #7FFD as on the 128K): bank 5
; #4000 screen, low vars, strings, stack; bank 2 #8000 all code; bank 0 #C000
; text and samples; bank 1 hard replies; banks 6, 4, 3 photofit faces; bank 7
; base replies; banks 8-10 the Layer 2 title picture; banks 11-12 the
; title tune.
    OPT --zxnext
    DEVICE ZXSPECTRUMNEXT
    ORG #7fff
    DB 1
    ORG #8000
    INCLUDE "const.inc"
    INCLUDE "title_tune.inc"
    INCLUDE "next.inc"
    INCLUDE "photofit.inc"

Entry:
    di
    ; Put the stack in bank 5 (#4000-#7FFF), which is always mapped
    ; regardless of the memory-paging state at #C000-#FFFF. It grows
    ; down towards the glitch strings (#6000 up, asserted below #7F80).
    ld sp, #7ff0
    nextreg NR_CPU_SPEED, 0          ; 3.5 MHz: wait_frame is a timed loop
    ld bc, PORT_PLUS3MEM
    ld a, PLUS3_ROM_HIGH             ; with #7FFD bit 4: the 48K ROM (font)
    out (c), a
    call video_home_128
    call layer2_init
    call sound_ext_init
    call ay_mute
    call music_isr_setup
    ; A valid face before any subject has been picked: glitch effects can
    ; repaint the portrait at any time.
    xor a
    call pf_select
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
    INCLUDE "layer2.asm"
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

GameCodeEnd:
    DISPLAY "Bank 2 code: ", /D, GameCodeEnd - Entry, " bytes (free ", /D, IM2_TABLE - GameCodeEnd, ")"
    ASSERT GameCodeEnd <= IM2_TABLE, "Bank 2 code overlaps the IM 2 vector table"

    ORG IM2_TABLE
    DS 257, IM2_VECTOR >> 8
    ORG IM2_VECTOR
    jp music_isr

; -----------------------------------------------------------------
; Bank 0, the home bank at #C000: text and beeper samples. Anything that
; pages another bank in must page it back.
; -----------------------------------------------------------------
    ORG #C000
    INCLUDE "home.asm"
HomeDataEnd:
    DISPLAY "Bank 0 text + samples: ", /D, HomeDataEnd - HomeDataStart, " bytes (free ", /D, #10000 - HomeDataEnd, ")"

; -----------------------------------------------------------------
; Glitch/mirror strings — in bank 5, which is always mapped whatever
; the paging state, from #6000 up to below the stack.
; -----------------------------------------------------------------
    MMU 2 3, 5 * 2               ; #4000-#7FFF = bank 5 (8K pages 10, 11)
    ORG #6000
    INCLUDE "strings5.asm"
str_vk_file: DB "VOIGHT-KAMPFF SUBJECT FILE",0
title_l2_pal: INCBIN "title_l2.pal"

GlitchStringsEnd:
GlitchStringsLen EQU GlitchStringsEnd - GlitchStringsStart
    ; Stack pointer starts at #7FF0. Deepest observed call depth
    ; (interrogation frame + drawing + music interrupt) is well under
    ; 100 bytes; #7F80 leaves 112 bytes of stack headroom.
    ASSERT GlitchStringsEnd <= #7F80, "Glitch strings pushed too close to stack top"
    DISPLAY "Bank 5 strings at #6000: ", /D, GlitchStringsLen, " bytes (free below stack ", /D, #7F80 - GlitchStringsEnd, ")"

; -----------------------------------------------------------------
; Paged banks at #C000: hard replies, then the photofit faces. The title
; picture is a Layer 2 screen in banks 8-10.
; -----------------------------------------------------------------
    MMU 6 7, 1 * 2
    ORG #C000
    INCLUDE "dialogue_hard.asm"
TitleBankEnd:
    ASSERT TitleBankEnd <= #10000, "Bank 1 overflow"
    DISPLAY "Bank 1 hard replies: ", /D, TitleBankEnd - #C000, " bytes (free ", /D, #10000 - TitleBankEnd, ")"
    MMU 6 7, 6 * 2
    INCLUDE "photofit6.asm"
    DISPLAY "Photofit bank 6: ", /D, pf6.End - #C000, " bytes + buffers (free ", /D, #10000 - (pf6.attrs + PF_SH / 8 * PF_SW), ")"
    MMU 6 7, 4 * 2
    INCLUDE "photofit4.asm"
    DISPLAY "Photofit bank 4: ", /D, pf4.End - #C000, " bytes (free ", /D, #10000 - pf4.End, ")"
    MMU 6 7, 3 * 2
    INCLUDE "photofit3.asm"
    DISPLAY "Photofit bank 3: ", /D, pf3.End - #C000, " bytes (free ", /D, #10000 - pf3.End, ")"
    MMU 6 7, 7 * 2
    ORG #C000
    INCLUDE "dialogue_base.asm"
DialogueBankEnd:
    ASSERT DialogueBankEnd <= #10000, "Bank 7 overflow"
    DISPLAY "Bank 7 replies: ", /D, DialogueBankEnd - #C000, " bytes (free ", /D, #10000 - DialogueBankEnd, ")"
    MMU 6 7, L2_BANK * 2
    ORG #C000
    INCBIN "title_l2.bin", 0, #4000
    MMU 6 7, (L2_BANK + 1) * 2
    ORG #C000
    INCBIN "title_l2.bin", #4000, #4000
    MMU 6 7, (L2_BANK + 2) * 2
    ORG #C000
    INCBIN "title_l2.bin", #8000, #4000
    MMU 7 n, TT_PAGE
    ORG #E000
    INCBIN "title_tune.bin"
    MMU 6 7, 0 * 2

; The NEX loader puts every bank in place, maps bank 0 at #C000 and starts
; at Entry; nothing is loaded at run time.
    SAVENEX OPEN "nexus.nex", Entry, #7FF0, 0
    SAVENEX CORE 3, 0, 0
    SAVENEX CFG 0
    SAVENEX AUTO
    SAVENEX CLOSE
    END Entry
