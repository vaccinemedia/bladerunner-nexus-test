# Nexus

**Android detection** interrogation game: pick probe topics on a grid, read the subject’s scenario and reply, watch Voight-style gauges, then call **HUMAN** or **ANDROID**. One hundred subjects, limited lives, scoring by speed (fewer questions = more points), high score table with initials.

One source tree, three games:

| Build | Output | Machine | Faces |
|---|---|---|---|
| **v1** | `out/nexus-v1.tap` | ZX Spectrum 128K / +2 / +2A / +3 | Block portraits |
| **v2** | `out/nexus-v2.tap` | ZX Spectrum 128K / +2 / +2A / +3 | Line-drawn photofits |
| **next** | `out/nexus.nex` | ZX Spectrum Next | Painted full-colour portraits in a full-colour console |

The game itself (rules, questions, subjects, scoring, glitches, music) is written once and shared by all three, so a bug fix there reaches every version. Anything that is specific to one version lives in that version's own folder (see [Where code goes](#where-code-goes)).

This repository replaces the separate [Nexus-Test](https://github.com/vaccinemedia/Nexus-Test), [nexus-test-2](https://github.com/vaccinemedia/nexus-test-2) and [nexus-next](https://github.com/vaccinemedia/nexus-next) repositories, which are kept as they were with their releases. When it was set up, all three builds here were byte-for-byte identical to those repositories' builds.

Homage tone (e.g. *Blade Runner*); not affiliated with any rights holders.

## Requirements

- **[sjasmplus](https://github.com/z00m128/sjasmplus)** on `PATH`
- **Python 3** (for `tools/relocate_akm.py`, and Pillow for the photofit tools and screenshots)
- **[RASM](https://github.com/EdouardBERGE/rasm)** — only needed after changing the title music or the code below the AKM player; the Makefile expects it at **`/tmp/rasm/rasm`**. Without it, `make` still builds from the checked-in `src/core/akm_player.bin` and `src/core/title_music_relocated.akm`.
- To play: real hardware or **[ZEsarUX](https://github.com/chernandezba/zesarux)** (the `make run*` targets and tests use it).

## Build

```bash
make            # all three, into out/
make v1         # out/nexus-v1.tap
make v2         # out/nexus-v2.tap
make next       # out/nexus.nex
make run-v1     # load a build in ZEsarUX (128K for v1/v2, TBBlue for the Next)
make run-v2
make run
make check      # check the interrogation text (fits the screen, follows the rules)
make test       # check, then play every build in the emulator (about six minutes)
```

The tape builds load a BASIC loader, the code, the bank-5 strings and then each RAM bank's data, so they need a 128K machine. On the Next, copy `nexus.nex` to the SD card and open it from the browser; the game sets the CPU to 3.5 MHz (its frame timing is a delay loop) and pages in the 48K ROM, whose character set it uses.

## Where code goes

Each build assembles its own `nexus.asm` with an include path, searched in order, so the first folder listed wins:

| Build | Include path |
|---|---|
| v1 | `src/v1` → `src/zx128` → `src/core` |
| v2 | `src/v2` → `src/photofit` → `src/zx128` → `src/core` |
| next | `src/next` → `src/photofit` → `src/core` |

| Folder | What belongs there |
|---|---|
| [`src/core/`](src/core/) | The game: main loop, game states, questions and responses, subjects, scoring, glitches, mirror ending, high scores, text, music, title. **Gameplay fixes go here** and reach all three builds. |
| [`src/zx128/`](src/zx128/) | 128K Spectrum system code shared by v1 and v2: paging, tape loading of the RAM banks, the BASIC loader. |
| [`src/photofit/`](src/photofit/) | Photofit faces, used by v2 and the Next. |
| [`src/v1/`](src/v1/) | v1 only: the block portraits and its level-intro layout. |
| [`src/v2/`](src/v2/) | v2 only: its `nexus.asm` (memory layout and tape output). |
| [`src/next/`](src/next/) | Next only: `.nex` packaging, Next start-up and system code. **Next-only enhancements** (extra graphics modes, sprites, extra sound, faster CPU, more memory) go here. |

Where a shared file needs something that differs between versions, it includes a small file by name and each version supplies its own copy. For example, `core/game.asm` includes `li_page.inc` (the level-intro layout), `li_extra.inc` and `face_eyes.inc` (how stress turns the eyes red), which come from `src/v1/` for v1, from `src/photofit/` for v2 and from `src/next/` for the Next (which replaces `photofit.asm` and `face_eyes.inc` with its painted faces). sjasmplus actually tries the last `-I` folder first for a file included from another folder, so the Makefile passes the folders in reverse to get this order. To give the Next its own version of something shared, use the same pattern: move that piece into an include file, keep the current code in `src/zx128/` (or `src/photofit/`), and put the Next's copy under the same name in `src/next/`. Not in `src/core/`: sjasmplus looks in the including file's own folder before any `-I` folder, so a copy there would always win. `gauge_bar.inc` (the gauge bars), `glitch_kinds.inc` (the glitch mix) and `frame_hook.inc` (work done every frame, which only the Next has) are done this way.

Constants: [`src/core/const.inc`](src/core/const.inc) holds the shared ones; [`src/zx128/zx128.inc`](src/zx128/zx128.inc), [`src/photofit/photofit.inc`](src/photofit/photofit.inc) and [`src/next/next.inc`](src/next/next.inc) add their own.

## Memory map

All three builds use the same 16K banks, paged at `#C000` through `#7FFD` (the Next's extra banks are reached through its 8K memory slots instead):

| Bank | Address | Contents |
|---|---|---|
| 5 | `#4000` | Screen, low-RAM variables (`#5B00`), glitch strings (`#6000`), stack (`#7FF0`) |
| 2 | `#8000` | All code, AKM player and song, variables, IM 2 vector table (`#BE00`) |
| 0 | `#C000` | Home bank: text, questions, beeper samples |
| 1 | `#C000` | Title picture (v1, v2), hard reply pool |
| 6, 4, 3 | `#C000` | Photofit faces (v2) |
| 7 | `#C000` | Base reply pool |
| 8, 9, 10 | Layer 2 | Full-colour title picture (Next only; its palette is in bank 5) |
| 11, 12 | `#E000` | Title tune (Next only) |
| 13, 14, 15 | Layer 2 | The game's Layer 2 screen: console and the current subject's face (Next only) |
| 16-44 | `#C000` | Painted faces and their palettes (Next only) |

Each `nexus.asm` asserts the limits: code must end below `#BE00`, the low-RAM variables must stay in the printer buffer, and each bank's data must fit in 16K.

## Testing in the emulator

[`tools/emu/`](tools/emu/) drives ZEsarUX over its remote-control port. Each script takes the build (`v1`, `v2` or `next`); the tape builds run on a 128K by default (set `MACHINE=P2A41` or `P340` to try a +2A or +3).

- `python3 tools/emu/test_all.py` — what `make test` runs: for every build, a full game with correct verdicts (all 25 levels) and one with wrong verdicts (game over, high score entry), all in parallel.
- `python3 tools/emu/smoke.py v2` — boots a build and reports CPU, game state and music mode.
- `python3 tools/emu/shots.py v1 [dir]` — saves the title, level intro and interrogation screens as PNGs.
- `python3 tools/emu/play.py 330 --build next [--wrong]` — plays one build.

## Troubleshooting

- **Garbled title music after changing code** — run **`make music`** (needs RASM), so the AKM player and relocated song match the new layout. The player is pinned at `#93F8`; the build stops with an error if the code before it grows past that.

## How to play

1. **Title** — Full-screen bitmap title; **Arkos Tracker 3** music on the AY. Subtitle and **PRESS ANY KEY**. After a timeout, the **high score** attract screen appears; any key starts a **new game** (score resets; **high score table stays in RAM** until you use a fresh snapshot or clear memory).
2. **Level intro** — The subject's file: their face beside their number, name, worth and per-question cost; a key skips the delay.
3. **Interrogation** — Move on the **QAOP** grid; **SPACE** selects an icon (up to **three** probes per question). **ENTER** asks. **0** clears the query. Icons map to topics (memory, fear, pain, animal, child, etc.).
4. **Readout** — A **scenario** line and a **subject response** appear in the text panel. Text is built from **templates + token pools** (noun/detail) so the answer refers to the same thing as the prompt, with variety and compact data.
5. **Gauges** — **PUPIL** and **FLUSH** bars, **PATTERN** and **Q-WEIGHT** labels reflect the probe and subject model.
6. **Verdict** — **H** = human, **R** = android (see on-screen legend). Correct guess: **HELL YEAH** beeper sample and **round score** (see below). Wrong: **oh no** sample and lose a **life**; at **0 lives** you go straight to **game over** with final score.
7. **Between levels** — Verdict screen shows points for the round, **running total**, lives; key continues.
8. **Game over / high score** — If your total qualifies, enter **three initials**; then the table is shown.

### Scoring

- **Base** round score: **100** points for a correct verdict.
- **Penalty** per question already asked that level: increases with **level number** (see `get_penalty` in [`src/core/subjects.asm`](src/core/subjects.asm)).
- Formula: **max(0, 100 − questions_asked × penalty)** added to **total** on a correct verdict; wrong verdict adds **0**.

### Audio

- **Title / hiscore attract**: on the 128K, Arkos **AKM** player (custom `title_music.akm`), played 50 times a second by the IM 2 interrupt (`music_isr`). On the Next, an arrangement of Vangelis's *Blade Runner (End Titles)* for its three AY chips: lead, bass sequence and drums in the middle, pads either side, and echoes of the lead bouncing left then right.
- **In-game**: simple **AY** ambient heartbeat, the beat in the middle and its echoes bouncing left, right, left. On the Next it plays on the second AY chip; on a 128K it spreads across the AY's three channels, which needs a stereo (ABC or ACB) AY, as on many clones, mods and emulators, and sounds as before in mono. It stays on channel A while a sound effect is playing. Under the interrogation, the Next adds a low hum on the third AY chip: two slightly detuned notes around 55Hz ([`src/next/hum.asm`](src/next/hum.asm)). It holds steady until the glitches start, then wavers and drops out more as they build, goes quiet while a glitch is on screen, and is gone by the BASIC crash. `HUM_VOL_A` and `HUM_VOL_B` set its volume; short **AY** clicks/chirps for UI; **beeper** PCM for win/lose stingers.

## Interrogation text

Each question is built from a template plus a noun and a detail for the chosen topic (8 templates, 8 nouns and 4 details per topic, in [`src/core/data_text.asm`](src/core/data_text.asm) and [`src/core/strings5.asm`](src/core/strings5.asm)). The reply comes from one of two pools:

- **Base pool** — [`src/core/dialogue_base.asm`](src/core/dialogue_base.asm), 12 human and 12 android lines per topic. Humans sound like people; androids use machine words.
- **Hard pool** — [`src/core/dialogue_hard.asm`](src/core/dialogue_hard.asm), 8 of each per topic. Humans are guarded, tired or curt; androids fake feeling and give themselves away by how they do it (borrowed memories, feelings named rather than felt, too-tidy lists, exact numbers, checking the answer was right).

From level 8, each subject also **guards** some topics: asked about one, they deflect with a line either type could say ("Next question.", "That is private."), but a refusal is still a clue: humans refuse like people under pressure ("Leave it. Please."), androids like a polite system ("That topic is outside the scope of this test."; from level 18 only the subtler ones, "Thank you for asking. I will pass on that one."). The gauges give it away too: a human's PUPIL and FLUSH jump as if a nerve was hit, an android's stay exactly where they were. MEMORY is guarded by one android in two and one human in four at first, then from level 13 by three androids in four (implanted memories hold up, as with Rachael) and one human in two; levels 13–21 add one more guarded topic and levels 22–24 two. See `roll_guarded_topics` in [`src/core/question.asm`](src/core/question.asm).

The hard pool is used for none of the replies in levels 1–7, then a quarter in levels 8–12, half in 13–17, and three quarters from level 18, so a clearer reply still turns up now and then (`level_tier` in [`src/core/subjects.asm`](src/core/subjects.asm)): a long easy start to learn the gauges, then steps that come closer together.

The glitches grow on the same curve: none before level 5; then ghost words and glitches in the portrait, the gauge and the border; from level 10 brief whole-screen colour effects that leave the text readable; from level 17 they come faster; and only from level 21 the font swap, which makes the replies unreadable while it lasts (asking a question ends it at once). The Deckard fragment comes in one of levels 10–14 and the BASIC crash in one of 17–20. The levels are in [`src/core/const.inc`](src/core/const.inc).

## Photofit faces

Every subject gets a face assembled from interchangeable features (6 heads, 12 hairstyles, 8 each of eyes, brows, noses, mouths and marks, 7 facial-hair styles, 3 collars), picked from the subject's portrait seed with separate male and female feature lists keyed to the subject's name. The mirror level always shows the same face.

The art is drawn in code in [`tools/photofit/features.py`](tools/photofit/features.py) and rasterised at both sizes. After changing it:

1. `make photofit-preview` writes Spectrum-accurate sheets to `../photofit-previews` (outside the repo).
2. `make photofit` regenerates `src/photofit/photofit_*.inc` (needs Pillow).
3. Rebuild as usual; v2 and the Next both pick up the new faces.

## Next faces

On the Next, every subject has a painted portrait in full colour instead of a photofit: [`assets/next/faces/`](assets/next/faces/) holds one per name in `subj_names` (named after the first name, in lower case) plus `mirror.jpg` for the mirror level. **`make faces`** (needs Pillow) converts them for the Next and writes a preview sheet to `out/faces_preview.png`.

Each face is stored once at the dossier size, 96×144 with its own 224 colours. Each screen draws it into the game's Layer 2 screen with the console: full size on the level intro and, dropping every third row and column, 64×96 in the interrogation, behind the ordinary screen's see-through black. The pixels across the eyes have palette entries 224-255 to themselves, so the red eye flash just swaps those 32 colours: the darkest of them (pupils, irises, lashes) glow red. Glitches still draw over the portrait, and the portrait repair clears them away.

Where each face's eyes are is listed in `EYES` in [`tools/next_faces.py`](tools/next_faces.py) (found with OpenCV's eye detector, then checked by hand); a new or replaced face needs an entry there. The flash band is centred on that point, and so is the eye close-up: after each question the interrogation portrait gives way for about two and a half seconds to the subject's eyes at twice the dossier size, under an ENHANCE label, revealed line by line by a scanning beam ([`src/next/eye_zoom.asm`](src/next/eye_zoom.asm)). It is drawn straight from the face already in memory, so it costs no picture space, and the red flash shows in it too.

## Next console

On the Next, the level intro and interrogation screens sit on a full-colour console drawn on Layer 2 behind the ordinary screen: bevelled metal bars where the 128K has green divider bars, dark glass panels with scanlines behind the text, status lights, and a lit frame round the dossier photo. The ordinary screen's colours are softened to match, and its plain green paper (used only for the dividers) is see-through so the metal shows. The Deckard-fragment and BASIC-crash glitches switch back to the Spectrum's own colours, so the crash still looks like a real 128K.

The closing screens (verdict, game over, new high score and the high score table) get consoles of their own ([`src/next/closing.asm`](src/next/closing.asm)): `clear_screen_attrs` makes their paper see-through and draws the console behind, with a lit banner behind the headline (green for a right verdict, red for a wrong one or game over, amber for a new high score) and glass panels behind the text. The text is the shared code's, where it always was. The verdict also shows the subject's face in a lit frame; if the player retired them, right or wrong, it drains to grey over about a second once the sample has played.

Going from the title into the game, from the level intro into the interrogation, and from the interrogation to the verdict, the old screen fades to black over about a third of a second, and the interrogation fades in ([`src/next/fade.asm`](src/next/fade.asm)). `clear_screen_attrs` starts the fade-out, and the routines that load colours dim them while a fade is under way, so a screen drawn mid-fade comes up dimmed too. The verdict cuts in, as its sample plays straight away; glitch screens and the BASIC crash still cut.

The gauges are drawn on the console too ([`src/next/gauges.asm`](src/next/gauges.asm)): the ordinary screen's gauge cells are see-through, and each bar behind them runs green to red along its length, red starting where the 128K's bar turns red, with a bright needle at its tip. A new reading eases in over about half a second, and the red flickers while a bar reaches it. The readings themselves are the shared ones.

The Next also has tape-style glitches of its own ([`src/next/vhs.asm`](src/next/vhs.asm)): a tracking bar rolling down the picture, a head-switch tear across the foot of the face, a wobble as if the tape stretched, pause jitter and a colour wash. They only move or recolour Layer 2 (the Copper shifts it line by line), so the text stays readable, and they join the glitch mix in [`src/next/glitch_kinds.inc`](src/next/glitch_kinds.inc): tracking and tear with the gentle effects from level 5, the rest from level 10. The 128K's mix is in [`src/zx128/glitch_kinds.inc`](src/zx128/glitch_kinds.inc).

The layout and colours are in [`tools/next_ui.py`](tools/next_ui.py) as short lists of rectangles and shaded bands, which the Next draws itself (`src/next/ui.asm`). The console has Layer 2 colours 0-31; the faces use the rest. After changing it, run **`make ui`**; with two captured screens it also renders previews: `python3 tools/next_ui.py intro.scr interrogation.scr` writes `out/ui_*.png`.

## Next title picture

The Next shows [`assets/next/title.png`](assets/next/title.png) in full colour on Layer 2, under the ordinary screen so the title text still draws on top (the text sits two rows lower than on the 128K, below the picture). After changing the image, run `python3 tools/img_to_l2.py assets/next/title.png src/next/title_l2` (needs Pillow) and rebuild; it scales to 256×192 and picks the best 256 colours.

## Replacing title music

1. Export from **Arkos Tracker 3** as **AKM** + `*_playerconfig.asm` for this song.
2. Replace [`src/core/title_music.akm`](src/core/title_music.akm) and [`src/core/title_music_playerconfig.asm`](src/core/title_music_playerconfig.asm).
3. **`make music && make`**.

The Next's tune is written as Python in [`tools/music/end_titles.py`](tools/music/end_titles.py): the melody, chords, bass figure and instrument shapes are at the top. **`make title-tune`** regenerates `src/next/title_tune.bin` (the AY register values for every frame, which the Next streams from banks 11-12) and renders a stereo preview to `out/title_preview.wav` from the same data. The Next mixes each AY to mono at start-up so it can place each chip left, right or centre.

## Legal

Homage only. Replace names, art, and any third-party music if you ship publicly.
