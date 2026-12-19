# Nexus — one source tree, three builds:
#   out/nexus-v1.tap  ZX Spectrum 128K, block portraits
#   out/nexus-v2.tap  ZX Spectrum 128K, photofit faces
#   out/nexus.nex     ZX Spectrum Next
# Each build searches its own folders first, then the shared ones (see
# README: "Where code goes").
OUTDIR  := out
ASM     := sjasmplus
RASM    := /tmp/rasm/rasm
ZESARUX := /Applications/zesarux.app/Contents/MacOS/zesarux

DIRS_v1   := v1 zx128 core
DIRS_v2   := v2 photofit zx128 core
DIRS_next := next photofit core

OUT_v1   := $(OUTDIR)/nexus-v1.tap
OUT_v2   := $(OUTDIR)/nexus-v2.tap
OUT_next := $(OUTDIR)/nexus.nex

AKM := src/core/akm_player.bin src/core/title_music_relocated.akm

.PHONY: all v1 v2 next clean run run-v1 run-v2 check test music title-tune photofit photofit-preview faces ui

all: v1 v2 next
v1: $(OUT_v1)
v2: $(OUT_v2)
next: $(OUT_next)

# sjasmplus tries the last -I folder first for a file included from another
# folder, so the folders are passed in reverse.
reverse = $(if $(1),$(call reverse,$(wordlist 2,$(words $(1)),$(1))) $(firstword $(1)))

# $(1) = build name. Rebuilds when any file in that build's folders changes.
define BUILD
$$(OUT_$(1)): $$(foreach d,$$(DIRS_$(1)),$$(wildcard src/$$(d)/*)) $(AKM)
	@mkdir -p $(OUTDIR)
	$(ASM) $$(foreach d,$$(call reverse,$$(DIRS_$(1))),-I src/$$(d)) --outprefix=$(OUTDIR)/ --sym=$(OUTDIR)/$(1).sym src/$(1)/nexus.asm
endef
$(foreach b,v1 v2 next,$(eval $(call BUILD,$(b))))

# The AKM player and relocated song are checked in. Rebuilding them needs
# RASM, and only matters after changing the song or the player sources. The
# player is pinned at #93F8 in every build (asserted in ay_music.asm).
.PRECIOUS: $(AKM)
music:
	cd src/core && $(RASM) akm_build.asm -ob akm_player.bin -DAKM_ORG=0x93F8
	python3 tools/relocate_akm.py src/core/title_music.akm src/core/title_music_relocated.akm \
		$$(python3 -c "import os; print(format(0x93F8 + os.path.getsize('src/core/akm_player.bin'), 'X'))")

# The Next's title tune (needs numpy): writes src/next/title_tune.bin and
# .inc, which are checked in, and a preview to out/title_preview.wav.
title-tune:
	python3 tools/music/end_titles.py

# Photofit face art (needs Pillow). The generated src/photofit/photofit_*.inc
# files are checked in, so the game builds without running these.
photofit:
	python3 tools/photofit/build_data.py

# The Next's painted faces (needs Pillow): writes src/next/faces*.inc,
# faces.bin and face_pal.bin, which are checked in, and out/faces_preview.png.
faces:
	python3 tools/next_faces.py

# The Next's console layout and colours: writes src/next/ui_data.inc.
ui:
	python3 tools/next_ui.py

photofit-preview:
	python3 tools/photofit/preview.py ../photofit-previews

# Checks the interrogation text fits the screen and follows the rules in
# src/core/dialogue_base.asm.
check:
	python3 tools/check_dialogue.py

# Plays every build in ZEsarUX (see tools/emu).
test: check all
	python3 tools/emu/test_all.py

clean:
	rm -rf $(OUTDIR)

run: next
	$(ZESARUX) --machine TBBlue --snap $(OUT_next)

run-v1: v1
	$(ZESARUX) --machine 128k --tape $(OUT_v1)

run-v2: v2
	$(ZESARUX) --machine 128k --tape $(OUT_v2)
