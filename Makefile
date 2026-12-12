# ZX Spectrum Next — Nexus (sjasmplus → NEX)
OUTDIR := out
ASM := sjasmplus
RASM := /tmp/rasm/rasm
SRC := src/nexus.asm
ZESARUX := /Applications/zesarux.app/Contents/MacOS/zesarux

.PHONY: all clean run photofit photofit-preview

# The AKM player/song are only regenerable with RASM. Without .PRECIOUS, a
# failed RASM step makes make delete the checked-in binaries, which breaks
# every subsequent build until they're restored from git.
.PRECIOUS: src/akm_player.bin src/title_music_relocated.akm

all: $(OUTDIR)/nexus.nex

# Final build — depends on relocated song and compiled player
$(OUTDIR)/nexus.nex: $(SRC) $(wildcard src/*.asm) $(wildcard src/*.inc) src/akm_player.bin src/title_music_relocated.akm
	@mkdir -p $(OUTDIR)
	$(ASM) -I src --outprefix=$(OUTDIR)/ --sym=$(OUTDIR)/nexus.sym $(SRC)

# Determine addresses, compile player, relocate song in one step
# The player is pinned at #93F8 (asserted in ay_music.asm), so only the song
# and player sources trigger a rebuild, which needs RASM.
src/akm_player.bin src/title_music_relocated.akm: src/title_music.akm src/title_music_playerconfig.asm src/PlayerAkm_rasm.asm src/akm_build.asm tools/relocate_akm.py
	@mkdir -p $(OUTDIR)
	@echo "=== Pass 1: determining Arkos player address ==="
	@PLAYER_ORG=$$($(ASM) -I src --outprefix=$(OUTDIR) $(SRC) 2>&1 | grep 'AKM_PLAYER_ORG' | sed 's/.*0x//'); \
	echo "Player ORG: 0x$$PLAYER_ORG"; \
	echo "=== Compiling Arkos AKM player at 0x$$PLAYER_ORG ===" ; \
	cd src && $(RASM) akm_build.asm -ob akm_player.bin -DAKM_ORG=0x$$PLAYER_ORG 2>&1 && cd .. ; \
	PLAYER_SIZE=$$(wc -c < src/akm_player.bin | tr -d ' '); \
	SONG_ORG=$$(python3 -c "print(format(0x$$PLAYER_ORG + $$PLAYER_SIZE, 'X'))"); \
	echo "Song ORG: 0x$$SONG_ORG (player + $$PLAYER_SIZE bytes)"; \
	python3 tools/relocate_akm.py src/title_music.akm src/title_music_relocated.akm $$SONG_ORG

# Photofit face art (needs Pillow). The generated src/photofit_*.inc files
# are checked in, so the game builds without running these.
photofit:
	python3 tools/photofit/build_data.py

photofit-preview:
	python3 tools/photofit/preview.py ../photofit-previews

clean:
	rm -f $(OUTDIR)/nexus.nex $(OUTDIR)/nexus.sym src/akm_player.bin src/title_music_relocated.akm

run: all
	$(ZESARUX) --machine TBBlue --snap $(OUTDIR)/nexus.nex