; next.inc — Spectrum Next hardware constants.

PORT_PLUS3MEM   EQU #1ffd
PLUS3_ROM_HIGH  EQU #04             ; #1FFD bit 2: ROM 2/3 pair, so bit 4 of #7FFD gives ROM 3
NR_CPU_SPEED    EQU #07             ; Next register: 0 = 3.5 MHz
