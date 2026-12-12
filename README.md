# Nexus (ZX Spectrum Next)

**Android detection** interrogation game: pick probe topics on a grid, read the subject’s scenario and reply, watch Voight-style gauges, then call **HUMAN** or **ANDROID**. One hundred subjects, limited lives, scoring by speed (fewer questions = more points), high score table with initials.

This is the Spectrum Next version, started from [nexus-test-2](https://github.com/vaccinemedia/nexus-test-2) (the 128K photofit build). For now it is a straight port: the same game, packaged as a `.nex` and running at 3.5 MHz with the 128K memory map.

Homage tone (e.g. *Blade Runner*); not affiliated with any rights holders.

## Requirements

- **[sjasmplus](https://github.com/z00m128/sjasmplus)** on `PATH`
- **Python 3** (for `tools/relocate_akm.py`, and Pillow for the photofit tools and screenshots)
- **[RASM](https://github.com/EdouardBERGE/rasm)** — only needed after changing the title music or the code below the AKM player; the Makefile expects it at **`/tmp/rasm/rasm`**. Without it, `make` still builds from the checked-in `src/akm_player.bin` and `src/title_music_relocated.akm`.
- A **Spectrum Next** (copy `nexus.nex` to the SD card and open it from the browser) or an emulator: **[ZEsarUX](https://github.com/chernandezba/zesarux)** (machine *TBBlue*) or **CSpect**.

## Build

```bash
make        # out/nexus.nex
make run    # opens it in ZEsarUX as a Next
```

At start-up the game sets the CPU to 3.5 MHz (its frame timing is a delay loop) and pages in the 48K ROM, whose character set it uses.

Memory map (16K banks, paged at `#C000` through `#7FFD` as on the 128K; the NEX loader puts every bank in place):

| Bank | Address | Contents |
|---|---|---|
| 5 | `#4000` | Screen, low-RAM variables (`#5B00`), glitch strings (`#6000`), stack (`#7FF0`) |
| 2 | `#8000` | All code, AKM player and song, variables, IM 2 vector table (`#BE00`) |
| 0 | `#C000` | Home bank: text and beeper samples |
| 1 | `#C000` | Title picture |
| 6, 4, 3 | `#C000` | Photofit faces |

## Testing in the emulator

[`tools/emu/`](tools/emu/) drives ZEsarUX over its remote-control port:

- `python3 tools/emu/smoke.py` — boots the NEX and reports CPU, game state and music mode.
- `python3 tools/emu/shots.py [dir]` — saves the title, level intro and interrogation screens as PNGs.
- `python3 tools/emu/play.py 330` — plays through the levels with correct verdicts (`--wrong` to reach game over).

## Troubleshooting

- **Garbled title music after changing code** — run **`make clean && make`** with RASM installed, so the AKM player and relocated song match the new layout.

## How to play

1. **Title** — Full-screen bitmap title; **Arkos Tracker 3** music on the AY. Subtitle and **PRESS ANY KEY**. After a timeout, the **high score** attract screen appears; any key starts a **new game** (score resets; **high score table stays in RAM** until you use a fresh snapshot or clear memory).
2. **Level intro** — The subject's file: a large line-drawn photofit face beside their number, name, worth and per-question cost; a key skips the delay.
3. **Interrogation** — Move on the **QAOP** grid; **SPACE** selects an icon (up to **three** probes per question). **ENTER** asks. **0** clears the query. Icons map to topics (memory, fear, pain, animal, child, etc.).
4. **Readout** — A **scenario** line and a **subject response** appear in the text panel. Text is built from **templates + token pools** (noun/detail) so the answer refers to the same thing as the prompt, with variety and compact data.
5. **Gauges** — **PUPIL** and **FLUSH** bars, **PATTERN** and **Q-WEIGHT** labels reflect the probe and subject model.
6. **Verdict** — **H** = human, **R** = android (see on-screen legend). Correct guess: **HELL YEAH** beeper sample and **round score** (see below). Wrong: **oh no** sample and lose a **life**; at **0 lives** you go straight to **game over** with final score.
7. **Between levels** — Verdict screen shows points for the round, **running total**, lives; key continues.
8. **Game over / high score** — If your total qualifies, enter **three initials**; then the table is shown. Table entries are **sorted by insert position** (best at top); defaults fill unused slots until replaced.

### Scoring

- **Base** round score: **100** points for a correct verdict.
- **Penalty** per question already asked that level: increases with **level number** (see `get_penalty` in [`src/subjects.asm`](src/subjects.asm)).
- Formula: **max(0, 100 − questions_asked × penalty)** added to **total** on a correct verdict; wrong verdict adds **0**.
- All cumulative and table scores use **16-bit** values in logic and display.

### Audio

- **Title / hiscore attract**: Arkos **AKM** player (custom `title_music.akm`), played 50 times a second by the IM 2 interrupt (`music_isr`).
- **In-game**: simple **AY** ambient; short **AY** clicks/chirps for UI; **beeper** PCM for win/lose stingers.

## Source layout (overview)

| Area | Files |
|------|--------|
| Entry, loop, globals | [`src/nexus.asm`](src/nexus.asm) |
| Paging, clear, `wait_frame` | [`src/zx_sys.asm`](src/zx_sys.asm) |
| Text, fonts, `print_num16`, `print_str_box` | [`src/draw.asm`](src/draw.asm) |
| Keys | [`src/input.asm`](src/input.asm) |
| AY, beeper, AKM blob + song | [`src/ay_music.asm`](src/ay_music.asm) |
| RASM wrapper for player | [`src/akm_build.asm`](src/akm_build.asm) |
| AKM relocation | [`tools/relocate_akm.py`](tools/relocate_akm.py) |
| Photofit faces: paging glue | [`src/photofit.asm`](src/photofit.asm) |
| Photofit banks 6 / 4 / 3 | [`src/photofit6.asm`](src/photofit6.asm), [`src/photofit4.asm`](src/photofit4.asm), [`src/photofit3.asm`](src/photofit3.asm) |
| Photofit art and previews | [`tools/photofit/`](tools/photofit/) |
| Query class, gauges, **tokens**, templates | [`src/question.asm`](src/question.asm) |
| Subjects, penalties | [`src/subjects.asm`](src/subjects.asm) |
| Strings, token data | [`src/data_text.asm`](src/data_text.asm) |
| Title SCR | [`src/title.asm`](src/title.asm) |
| States: intro, interrogation, verdict, game over | [`src/game.asm`](src/game.asm) |
| High scores | [`src/hiscore.asm`](src/hiscore.asm) |
| Constants, layout | [`src/const.inc`](src/const.inc) |

## Photofit faces

Every subject gets a face assembled from interchangeable features (6 heads, 12 hairstyles, 8 each of eyes, brows, noses, mouths and marks, 7 facial-hair styles, 3 collars), picked from the subject's portrait seed with separate male and female feature lists keyed to the subject's name. The mirror level always shows the same face.

- **Interrogation** — 64×96 in the portrait area. Cells inside the face are black lines on skin- or hair-coloured paper; cells on its edge use coloured ink on black, which rounds the outline. Both eyes share four cells of one row, so stress still turns them red with a single attribute write.
- **Level intro** — the same face at 96×144, black lines on the subject's skin colour.

The art is drawn in code in [`tools/photofit/features.py`](tools/photofit/features.py), on the small face's grid, and rasterised at both sizes. After changing it:

1. `make photofit-preview` writes Spectrum-accurate sheets to `../photofit-previews` (outside the repo).
2. `make photofit` regenerates `src/photofit_*.inc` (needs Pillow).
3. Rebuild as usual.

The face data lives in RAM banks 6, 4 and 3.

## Replacing title music

1. Export from **Arkos Tracker 3** as **AKM** + `*_playerconfig.asm` for this song.
2. Replace [`src/title_music.akm`](src/title_music.akm) and [`src/title_music_playerconfig.asm`](src/title_music_playerconfig.asm).
3. **`make clean && make`** so the song is relocated to the new load address.

## Legal

Homage only. Replace names, art, and any third-party music if you ship publicly.
