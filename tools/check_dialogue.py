#!/usr/bin/env python3
"""Check the interrogation text: every scenario and reply, expanded with
every noun and detail it can be given, must fit the text panel (23 columns;
4 rows for the question, 3 for the reply), every reply line must fit
TMPL_MAX, and no human line (replies or refusals) may use the android
vocabulary.
Usage: python3 tools/check_dialogue.py"""
import os, re, sys

CORE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "src", "core")
WIDTH, SCENARIO_ROWS, REPLY_ROWS, TMPL_MAX = 23, 4, 3, 64
MACHINE = re.compile(r"\b(data|process\w*|function\w*|protocol|standard|adequate|efficien\w*|"
                     r"optimi\w*|parameters?|systems?|records?|logged|acknowledged|required)\b", re.I)

strings = {}
for name in ("data_text.asm", "strings5.asm", "dialogue_base.asm", "dialogue_hard.asm"):
    for m in re.finditer(r"^(\w+):\s*DB (.*)$", open(os.path.join(CORE, name)).read(), re.M):
        s = ""
        for tok in re.findall(r'"[^"]*"|\b\d+\b', m.group(2)):
            s += tok[1:-1] if tok.startswith('"') else {"1": "\x01", "2": "\x02", "0": ""}[tok]
        strings[m.group(1)] = s


def rows(text):
    n, col = 1, 0
    for word in text.split():
        if col and col + 1 + len(word) > WIDTH:
            n, col = n + 1, 0
        col += (1 if col else 0) + len(word)
    return n


def expansions(t, icon):
    for noun in (strings[f"n{icon}_{k}"] for k in range(8)):
        for det in (strings[f"d{icon}_{k}"] for k in range(4)):
            yield t.replace("\x01", noun).replace("\x02", det)


errors = []
for icon in range(16):
    for k in range(8):
        t = strings[f"st{icon}_{k}"]
        worst = max(expansions(t, icon), key=rows)
        if rows(worst) > SCENARIO_ROWS:
            errors.append(f"st{icon}_{k}: question too long: {worst!r}")
for label, t in strings.items():
    m = re.match(r"gd([ha])_\d+$", label)
    if m:
        if len(t) + 1 > TMPL_MAX or rows(t) > REPLY_ROWS:
            errors.append(f"{label}: deflection too long: {t!r}")
        if m.group(1) == "h" and MACHINE.search(t):
            errors.append(f"{label}: human deflection uses machine words: {t!r}")
        continue
    m = re.match(r"(ir|hr)_([a-z]+)_([ha])\d+$", label)
    if not m:
        continue
    icon = ["mem", "fear", "pain", "joy", "anim", "chld", "moth", "str", "time", "dth",
            "self", "trth", "rpt", "deep", "stop", "file"].index(m.group(2))
    if len(t) + 1 > TMPL_MAX:
        errors.append(f"{label}: {len(t) + 1} bytes, over TMPL_MAX")
    worst = max(expansions(t, icon), key=rows)
    if rows(worst) > REPLY_ROWS:
        errors.append(f"{label}: reply too long: {worst!r}")
    if m.group(3) == "h" and MACHINE.search(t):
        errors.append(f"{label}: human line uses machine words: {t!r}")

print("\n".join(errors) if errors else "dialogue OK")
sys.exit(1 if errors else 0)
