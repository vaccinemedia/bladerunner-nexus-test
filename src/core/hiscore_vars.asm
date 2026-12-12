; High score table (10 entries: 3 chars initials + 2 bytes score = 5 bytes each)
hiscore_table:
    DB "AAA"
    DW 50
    DB "BBB"
    DW 45
    DB "CCC"
    DW 40
    DB "DDD"
    DW 35
    DB "EEE"
    DW 30
    DB "FFF"
    DW 25
    DB "GGG"
    DW 20
    DB "HHH"
    DW 15
    DB "III"
    DW 10
    DB "JJJ"
    DW 5

; Temp for hiscore entry
hiscore_new_pos: DB #FF
hiscore_initials: DB "AAA"
hiscore_cursor:  DB 0
