#!/usr/bin/env python3
"""The Next's title tune: Vangelis's Blade Runner (End Titles), arranged for
the Next's three AY chips (TurboSound).

Works out every AY register for every 50 Hz frame, then writes:
  - src/next/title_tune.bin  the register stream the Next plays back
  - src/next/title_tune.inc  its loop point
  - a WAV preview, rendered from the same registers (default out/title_preview.wav)

Chip 1 (centre): lead, bass sequence, drums
Chip 2 (left):   pad, lead echo
Chip 3 (right):  pad (detuned), longer lead echo

Stream format, one frame after another, chips 1, 2, 3 in turn: a mask byte
for registers 0-7, a mask byte for registers 8-10, then the new value of
each register whose bit is set. A frame whose first two bytes are 0, #80
ends the song; playback carries on from TT_LOOP_OFFSET, whose frame sets
every register.
"""
import argparse
import math
import os
import struct
import wave

import numpy as np

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".."))
CLOCK = 1750000                          # Next AY clock
FRAME_HZ = 50
# Frames per semiquaver: 107 bpm against the original's 112. 50 Hz has no
# even split nearer; mixing 7s and 6s puts a lilt in threes on the bass.
TICKS = (7,)
INTRO_BARS = 4
THEME_BARS = 16
THEME_BARS_PLUS = 1                      # room for the push into the next theme

# Chords, one per bar of the theme, as (bass root, left pad, right pad)
CHORDS = {
    "Cm":  (36, (48, 55), (51, 60)),
    "Ab":  (36, (48, 56), (51, 60)),
    "Gm":  (31, (50, 55), (58, 62)),
    "Dm":  (38, (50, 57), (53, 62)),
    "Fm":  (41, (48, 53), (56, 60)),
}
THEME_CHORDS = ["Cm", "Ab", "Cm", "Cm", "Gm", "Gm", "Dm", "Dm",
                "Fm", "Fm", "Fm", "Fm", "Cm", "Cm", "Cm", "Cm"]

# Bass sequence: semitones above the root for each semiquaver of a bar
BASS = [0, 0, 12, 0, 0, 0, 3, 0, 0, 0, 3, 0, 0, 12, 2, 3]

# Lead: three phrases of four notes lasting 4, 2, 2 and 8 beats, starting
# with the bass drum on theme bars 1, 5 and 9
PHRASES = [(72, 70, 68, 67), (70, 69, 67, 65), (68, 67, 65, 60)]
RHYTHM = (8, 4, 4, 16)                   # quavers
PUSH = 0                                 # quavers the lead comes in before the bar
# Then a C an octave lower, in the bass's register, struck with the next
# bar's bass drum and fading out over FADE quavers
FADE_NOTE = 48
FADE = 16


def period(midi, cents=0.0):
    f = 440.0 * 2 ** ((midi - 69 + cents / 100.0) / 12)
    return max(1, min(4095, round(CLOCK / (16 * f))))


def semi_frames(n_semis):
    """Frame on which each semiquaver starts, plus the end frame."""
    out, f = [], 0
    for s in range(n_semis + 1):
        out.append(f)
        f += TICKS[s % len(TICKS)]
    return out


def lead_notes():
    """List of (start semi, length semis, midi)."""
    notes = []
    for n, phrase in enumerate(PHRASES):
        s = (INTRO_BARS + n * 4) * 16 - PUSH * 2
        for midi, q in zip(phrase, RHYTHM):
            notes.append([s, q * 2, midi])
            s += q * 2
    notes.append([s + PUSH * 2, FADE * 2, FADE_NOTE])
    return notes


def arrange():
    bars = INTRO_BARS + THEME_BARS + THEME_BARS_PLUS
    n_semis = bars * 16
    sf = semi_frames(n_semis)
    n_frames = sf[-1]
    regs = np.zeros((n_frames, 3, 11), dtype=int)
    chord_of_bar = ["Cm"] * INTRO_BARS + THEME_CHORDS + THEME_CHORDS[:THEME_BARS_PLUS]

    # Lead, chip 1 channel A
    lead_p = np.zeros(n_frames, dtype=int)
    lead_v = np.zeros(n_frames, dtype=int)
    notes = lead_notes()
    for i, (s, ln, midi) in enumerate(notes):
        f0, f1 = sf[s], sf[s + ln]
        fade = i + 1 == len(notes)
        legato = not fade and i > 0 and notes[i - 1][0] + notes[i - 1][1] == s
        prev = notes[i - 1][2] if legato else midi
        last = i + 1 == len(notes) or notes[i + 1][0] != s + ln
        for f in range(f0, f1 + (0 if fade else 8 if last else 0)):
            if f >= n_frames:
                break
            k = f - f0
            if legato and k < 3:
                cents = (prev - midi) * 100 * (1 - (k + 1) / 4)
            else:
                cents = 0 if legato else [-30, -15, -5][k] if k < 3 else 0
            if k >= 16:
                depth = min(1.0, (k - 16) / 20) * 12
                cents += depth * math.sin(2 * math.pi * (k - 16) / 9)
            if fade:
                v = [8, 11, 13][k] if k < 3 else round(13 * (1 - (k + 1) / (f1 - f0)))
            elif f >= f1:
                v = max(0, 12 - 2 * (f - f1 + 1))
            elif legato:
                v = [11, 12, 13][k] if k < 3 else (13 if k < 14 else 12)
            else:
                v = [8, 11, 13][k] if k < 3 else (13 if k < 14 else 12)
            lead_p[f] = period(midi, cents)
            lead_v[f] = v
    regs[:, 0, 0] = lead_p & 255
    regs[:, 0, 1] = lead_p >> 8
    regs[:, 0, 8] = lead_v

    # Echoes: the lead again, later and quieter, left then right
    for chip, delay, drop in ((1, 20, 4), (2, 40, 6)):
        p = np.roll(lead_p, delay); p[:delay] = 0
        v = np.maximum(0, np.roll(lead_v, delay) - drop); v[:delay] = 0
        regs[:, chip, 4] = p & 255
        regs[:, chip, 5] = p >> 8
        regs[:, chip, 10] = v

    # Bass sequence, chip 1 channel B; drums, chip 1 channel C
    bass_env = [13, 12, 11, 10, 9, 9, 8]
    kick = [(150, 15), (110, 14), (85, 13), (70, 11), (60, 9), (52, 6), (46, 3)]
    for s in range(n_semis):
        bar, step = divmod(s, 16)
        root = CHORDS[chord_of_bar[bar]][0]
        midi = root + BASS[step]
        accent = 1 if BASS[step] == 12 else 0
        for k, f in enumerate(range(sf[s], sf[s + 1])):
            p = period(midi)
            regs[f, 0, 2] = p & 255
            regs[f, 0, 3] = p >> 8
            regs[f, 0, 9] = min(15, bass_env[min(k, 6)] + accent)
        drums = bar >= 2
        hats = bar >= INTRO_BARS - 1
        if drums and step in (0, 8):
            for k, (hz, v) in enumerate(kick):
                f = sf[s] + k
                p = min(4095, round(CLOCK / (16 * hz)))
                regs[f, 0, 4] = p & 255
                regs[f, 0, 5] = p >> 8
                regs[f, 0, 10] = v
                regs[f, 0, 7] = 0b00111000       # tone A, B, C
        elif hats and step % 4 == 2:
            for k, v in enumerate([6, 4, 2]):
                f = sf[s] + k
                regs[f, 0, 6] = 1
                regs[f, 0, 10] = v
                regs[f, 0, 7] = 0b00011100       # tone A, B; noise C
    mix = regs[:, 0, 7]
    mix[mix == 0] = 0b00111100                   # tone A, B only
    # Keep the drum channel's period and noise steady between hits
    for r in (4, 5, 6):
        col = regs[:, 0, r]
        for f in range(1, n_frames):
            if col[f] == 0:
                col[f] = col[f - 1]

    # Pads: swell in, dip and swell again on each change of chord
    for chip, side, detune, lfo_phase in ((1, 1, 0.0, 0.0), (2, 2, 6.0, math.pi)):
        vol, cur = 0, None
        for bar in range(bars):
            chord = chord_of_bar[bar]
            if chord != cur:
                vol = 0 if cur is None else 4
                cur = chord
            pads = CHORDS[chord][side]
            for f in range(sf[bar * 16], sf[bar * 16 + 16]):
                rate = 5 if bar == 0 else 3
                if f % rate == 0 and vol < 8:
                    vol += 1
                lfo = 4 * math.sin(2 * math.pi * f / 50 + lfo_phase)
                for ch, midi in enumerate(pads):
                    p = period(midi, detune + lfo)
                    regs[f, chip, ch * 2] = p & 255
                    regs[f, chip, ch * 2 + 1] = p >> 8
                    regs[f, chip, 8 + ch] = vol
        regs[:, chip, 7] = 0b00111000

    # The loop starts on the first phrase's push into the theme, and the song
    # ends at the same point a theme later
    loop, end = sf[INTRO_BARS * 16 - PUSH * 2], sf[(INTRO_BARS + THEME_BARS) * 16 - PUSH * 2]
    return regs[:end], loop


def encode(regs, loop_frame):
    out = bytearray()
    loop_offset = 0
    prev = np.full((3, 11), -1)
    for f, frame in enumerate(regs):
        if f == loop_frame:
            loop_offset = len(out)
            prev[:] = -1
        for chip in range(3):
            changed = [r for r in range(11) if frame[chip, r] != prev[chip, r]]
            lo = sum(1 << r for r in changed if r < 8)
            hi = sum(1 << (r - 8) for r in changed if r >= 8)
            out += bytes((lo, hi))
            out += bytes(int(frame[chip, r]) for r in changed)
            prev[chip] = frame[chip]
    out += bytes((0, 0x80))
    return out, loop_offset


VOL = np.array([0, .0106, .0150, .0222, .0320, .0466, .0665, .1039,
                .1237, .2049, .2928, .3728, .4925, .6353, .8170, 1.0])


def render(regs, loop_frame, repeats, path, rate=44100):
    frames = list(range(len(regs))) + list(range(loop_frame, len(regs))) * (repeats - 1)
    spf = rate / FRAME_HZ
    phase = np.zeros((3, 3))
    noise_state, noise_bit, noise_pos = 1, 0, 0.0
    left, right = [], []
    for n, f in enumerate(frames):
        a = int(round((n + 1) * spf)) - int(round(n * spf))
        t = np.arange(a)
        chips = []
        for chip in range(3):
            r = regs[f, chip]
            mix = r[7]
            out = np.zeros(a)
            for ch in range(3):
                p = r[ch * 2] | (r[ch * 2 + 1] << 8)
                tone_on = not (mix >> ch) & 1
                noise_on = not (mix >> (ch + 3)) & 1
                if not (tone_on or noise_on):
                    continue
                sig = np.ones(a)
                if tone_on and p:
                    hz = CLOCK / (16 * p)
                    ph = phase[chip, ch] + t * hz / rate
                    sig = (ph % 1.0 < 0.5).astype(float)
                    phase[chip, ch] = (phase[chip, ch] + a * hz / rate) % 1.0
                if noise_on:
                    np_ = max(1, r[6])
                    step = CLOCK / (16 * np_) / rate
                    nz = np.empty(a)
                    for i in range(a):
                        noise_pos += step
                        while noise_pos >= 1:
                            noise_pos -= 1
                            noise_bit = (noise_state ^ (noise_state >> 3)) & 1
                            noise_state = (noise_state >> 1) | (noise_bit << 16)
                        nz[i] = noise_state & 1
                    sig = sig * nz
                out += sig * VOL[r[8 + ch]]
            chips.append(out)
        left.append(chips[0] + chips[1])
        right.append(chips[0] + chips[2])
    lr = np.stack([np.concatenate(left), np.concatenate(right)])
    lr -= np.convolve(lr.mean(0), np.ones(2205) / 2205, mode="same")    # drop DC
    lr = lr / np.abs(lr).max() * 0.9
    pcm = (lr.T * 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(pcm.tobytes())


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--wav", default=os.path.join(ROOT, "out", "title_preview.wav"))
    ap.add_argument("--repeats", type=int, default=2, help="times the theme plays in the preview")
    ap.add_argument("--no-wav", action="store_true")
    args = ap.parse_args()

    regs, loop_frame = arrange()
    data, loop_offset = encode(regs, loop_frame)
    with open(os.path.join(ROOT, "src", "next", "title_tune.bin"), "wb") as fh:
        fh.write(data)
    with open(os.path.join(ROOT, "src", "next", "title_tune.inc"), "w") as fh:
        fh.write("; Written by tools/music/end_titles.py\n")
        fh.write(f"TT_SIZE         EQU {len(data)}\n")
        fh.write(f"TT_LOOP_OFFSET  EQU {loop_offset}\n")
    print(f"{len(regs)} frames ({len(regs) / FRAME_HZ:.1f} s), loop at frame {loop_frame}, stream {len(data)} bytes")
    if not args.no_wav:
        os.makedirs(os.path.dirname(args.wav), exist_ok=True)
        render(regs, loop_frame, args.repeats, args.wav)
        print("preview:", args.wav)


if __name__ == "__main__":
    main()
