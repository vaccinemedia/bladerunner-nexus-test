; home.asm — the home bank's contents (bank 0 at #C000): text and samples.

HomeDataStart:
    INCLUDE "data_text.asm"
hellyeah_data:
    INCBIN "hellyeah.bin"
HELLYEAH_BYTES EQU $ - hellyeah_data
ohno_data:
    INCBIN "ohno.bin"
OHNO_BYTES EQU $ - ohno_data
