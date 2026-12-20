; data_text.asm — All text strings, token pools, templates, and label data
; Token markers: byte 1 = noun (TK_NOUN), byte 2 = detail (TK_DETAIL)

; Icon label strings (8 chars max, padded for grid display)
icon_labels:
    DW il_0, il_1, il_2, il_3
    DW il_4, il_5, il_6, il_7
    DW il_8, il_9, il_10, il_11
    DW il_12, il_13, il_14, il_15
il_0:  DB "MEMORY",0
il_1:  DB "FEAR",0
il_2:  DB "PAIN",0
il_3:  DB "JOY",0
il_4:  DB "ANIMAL",0
il_5:  DB "CHILD",0
il_6:  DB "MOTHER",0
il_7:  DB "STRANGER",0
il_8:  DB "TIME",0
il_9:  DB "DEATH",0
il_10: DB "SELF",0
il_11: DB "TRUTH",0
il_12: DB "REPEAT",0
il_13: DB "DEEPER",0
il_14: DB "STOP",0
il_15: DB "FILE",0

; =============================================================
; TOKEN NOUN POOLS — 16 icons x 8 nouns each (128 DW entries).
; Slots 0..3 live in main image (below); slots 4..7 for each icon
; live in bank 5 (see nexus.asm) so we can double variety without
; blowing the main image budget.
; Indexed: noun_ptrs + icon*16 + rng(0-7)*2
; =============================================================
noun_ptrs:
    DW n0_0,n0_1,n0_2,n0_3,   n0_4,n0_5,n0_6,n0_7
    DW n1_0,n1_1,n1_2,n1_3,   n1_4,n1_5,n1_6,n1_7
    DW n2_0,n2_1,n2_2,n2_3,   n2_4,n2_5,n2_6,n2_7
    DW n3_0,n3_1,n3_2,n3_3,   n3_4,n3_5,n3_6,n3_7
    DW n4_0,n4_1,n4_2,n4_3,   n4_4,n4_5,n4_6,n4_7
    DW n5_0,n5_1,n5_2,n5_3,   n5_4,n5_5,n5_6,n5_7
    DW n6_0,n6_1,n6_2,n6_3,   n6_4,n6_5,n6_6,n6_7
    DW n7_0,n7_1,n7_2,n7_3,   n7_4,n7_5,n7_6,n7_7
    DW n8_0,n8_1,n8_2,n8_3,   n8_4,n8_5,n8_6,n8_7
    DW n9_0,n9_1,n9_2,n9_3,   n9_4,n9_5,n9_6,n9_7
    DW n10_0,n10_1,n10_2,n10_3, n10_4,n10_5,n10_6,n10_7
    DW n11_0,n11_1,n11_2,n11_3, n11_4,n11_5,n11_6,n11_7
    DW n12_0,n12_1,n12_2,n12_3, n12_4,n12_5,n12_6,n12_7
    DW n13_0,n13_1,n13_2,n13_3, n13_4,n13_5,n13_6,n13_7
    DW n14_0,n14_1,n14_2,n14_3, n14_4,n14_5,n14_6,n14_7
    DW n15_0,n15_1,n15_2,n15_3, n15_4,n15_5,n15_6,n15_7

n0_0: DB "that house",0
n0_1: DB "that garden",0
n0_2: DB "that summer",0
n0_3: DB "the kitchen",0
n1_0: DB "the dark",0
n1_1: DB "heights",0
n1_2: DB "deep water",0
n1_3: DB "small spaces",0
n2_0: DB "a broken bone",0
n2_1: DB "that scar",0
n2_2: DB "a burn",0
n2_3: DB "a wound",0
n3_0: DB "laughter",0
n3_1: DB "music",0
n3_2: DB "sunlight",0
n3_3: DB "stillness",0
n4_0: DB "tortoise",0
n4_1: DB "spider",0
n4_2: DB "bird",0
n4_3: DB "dog",0
n5_0: DB "a girl",0
n5_1: DB "a boy",0
n5_2: DB "a toddler",0
n5_3: DB "a baby",0
n6_0: DB "her voice",0
n6_1: DB "her hands",0
n6_2: DB "her face",0
n6_3: DB "her smell",0
n7_0: DB "a man",0
n7_1: DB "a woman",0
n7_2: DB "someone",0
n7_3: DB "a stranger",0
n8_0: DB "a day",0
n8_1: DB "an hour",0
n8_2: DB "a year",0
n8_3: DB "a moment",0
n9_0: DB "a friend",0
n9_1: DB "a parent",0
n9_2: DB "a pet",0
n9_3: DB "a partner",0
n10_0: DB "your face",0
n10_1: DB "your name",0
n10_2: DB "your hands",0
n10_3: DB "your past",0
n11_0: DB "a lie",0
n11_1: DB "a secret",0
n11_2: DB "a promise",0
n11_3: DB "the truth",0
n12_0: DB "that",0
n12_1: DB "that answer",0
n12_2: DB "your words",0
n12_3: DB "that part",0
n13_0: DB "that point",0
n13_1: DB "that feeling",0
n13_2: DB "that thought",0
n13_3: DB "that pause",0
n14_0: DB "that look",0
n14_1: DB "that twitch",0
n14_2: DB "that blink",0
n14_3: DB "that shift",0
n15_0: DB "that answer",0
n15_1: DB "that detail",0
n15_2: DB "that remark",0
n15_3: DB "that data",0

; =============================================================
; TOKEN DETAIL POOLS — 16 icons x 4 details each (64 DW entries)
; Indexed: detail_ptrs + icon*8 + rng(0-3)*2
; =============================================================
detail_ptrs:
    DW d0_0,d0_1,d0_2,d0_3
    DW d1_0,d1_1,d1_2,d1_3
    DW d2_0,d2_1,d2_2,d2_3
    DW d3_0,d3_1,d3_2,d3_3
    DW d4_0,d4_1,d4_2,d4_3
    DW d5_0,d5_1,d5_2,d5_3
    DW d6_0,d6_1,d6_2,d6_3
    DW d7_0,d7_1,d7_2,d7_3
    DW d8_0,d8_1,d8_2,d8_3
    DW d9_0,d9_1,d9_2,d9_3
    DW d10_0,d10_1,d10_2,d10_3
    DW d11_0,d11_1,d11_2,d11_3
    DW d12_0,d12_1,d12_2,d12_3
    DW d13_0,d13_1,d13_2,d13_3
    DW d14_0,d14_1,d14_2,d14_3
    DW d15_0,d15_1,d15_2,d15_3

d0_0: DB "from childhood",0
d0_1: DB "you dream about",0
d0_2: DB "you cannot forget",0
d0_3: DB "from when you were small",0
d1_0: DB "at night",0
d1_1: DB "when you are alone",0
d1_2: DB "in your dreams",0
d1_3: DB "as a child",0
d2_0: DB "that would not heal",0
d2_1: DB "from years ago",0
d2_2: DB "you still carry",0
d2_3: DB "nobody saw",0
d3_0: DB "on a quiet morning",0
d3_1: DB "when least expected",0
d3_2: DB "with someone you love",0
d3_3: DB "after a hard week",0
d4_0: DB "on its back in the sun",0
d4_1: DB "trapped in a jar",0
d4_2: DB "caught in a wire fence",0
d4_3: DB "lying in the road",0
d5_0: DB "crying alone",0
d5_1: DB "lost in a crowd",0
d5_2: DB "shivering in the rain",0
d5_3: DB "calling for help",0
d6_0: DB "late at night",0
d6_1: DB "when you were small",0
d6_2: DB "on a bad day",0
d6_3: DB "before she left",0
d7_0: DB "on the street",0
d7_1: DB "at your door",0
d7_2: DB "in the rain",0
d7_3: DB "after midnight",0
d8_0: DB "passing slowly",0
d8_1: DB "slipping away",0
d8_2: DB "spent waiting",0
d8_3: DB "with nothing to do",0
d9_0: DB "without warning",0
d9_1: DB "after a long illness",0
d9_2: DB "far from home",0
d9_3: DB "while you are away",0
d10_0: DB "in a mirror",0
d10_1: DB "among strangers",0
d10_2: DB "in an old photograph",0
d10_3: DB "after a long night",0
d11_0: DB "to protect someone",0
d11_1: DB "to save yourself",0
d11_2: DB "to someone you love",0
d11_3: DB "to get ahead",0
d12_0: DB "once more",0
d12_1: DB "from the start",0
d12_2: DB "slowly",0
d12_3: DB "word for word",0
d13_0: DB "in detail",0
d13_1: DB "honestly",0
d13_2: DB "without stopping",0
d13_3: DB "from the beginning",0
d14_0: DB "right there",0
d14_1: DB "just now",0
d14_2: DB "again",0
d14_3: DB "when I said that",0
d15_0: DB "for the record",0
d15_1: DB "in your file",0
d15_2: DB "under your name",0
d15_3: DB "as unusual",0

; =============================================================
; SCENARIO TEMPLATES — 16 icons x 8 templates (128 DW entries)
; Byte 1 = TK_NOUN, Byte 2 = TK_DETAIL
; Indexed: scenario_tmpl_ptrs + icon*16 + rng(0-7)*2
; =============================================================
scenario_tmpl_ptrs:
    DW st0_0,st0_1,st0_2,st0_3,st0_4,st0_5,st0_6,st0_7
    DW st1_0,st1_1,st1_2,st1_3,st1_4,st1_5,st1_6,st1_7
    DW st2_0,st2_1,st2_2,st2_3,st2_4,st2_5,st2_6,st2_7
    DW st3_0,st3_1,st3_2,st3_3,st3_4,st3_5,st3_6,st3_7
    DW st4_0,st4_1,st4_2,st4_3,st4_4,st4_5,st4_6,st4_7
    DW st5_0,st5_1,st5_2,st5_3,st5_4,st5_5,st5_6,st5_7
    DW st6_0,st6_1,st6_2,st6_3,st6_4,st6_5,st6_6,st6_7
    DW st7_0,st7_1,st7_2,st7_3,st7_4,st7_5,st7_6,st7_7
    DW st8_0,st8_1,st8_2,st8_3,st8_4,st8_5,st8_6,st8_7
    DW st9_0,st9_1,st9_2,st9_3,st9_4,st9_5,st9_6,st9_7
    DW st10_0,st10_1,st10_2,st10_3,st10_4,st10_5,st10_6,st10_7
    DW st11_0,st11_1,st11_2,st11_3,st11_4,st11_5,st11_6,st11_7
    DW st12_0,st12_1,st12_2,st12_3,st12_4,st12_5,st12_6,st12_7
    DW st13_0,st13_1,st13_2,st13_3,st13_4,st13_5,st13_6,st13_7
    DW st14_0,st14_1,st14_2,st14_3,st14_4,st14_5,st14_6,st14_7
    DW st15_0,st15_1,st15_2,st15_3,st15_4,st15_5,st15_6,st15_7

; MEMORY
st0_0: DB "> Tell me about ",1," ",2,".",0
st0_1: DB "> Describe ",1," ",2,".",0
st0_2: DB "> What do you remember about ",1,"?",0
st0_3: DB "> Think back to ",1,". What comes to mind?",0
st0_4: DB "> What did ",1," smell like?",0
st0_5: DB "> Who else remembers ",1,"?",0
st0_6: DB "> Picture ",1," ",2,". What is wrong with it?",0
st0_7: DB "> Is ",1," a real memory? How do you know?",0
; FEAR
st1_0: DB "> Tell me about ",1," ",2,".",0
st1_1: DB "> What about ",1," scares you?",0
st1_2: DB "> Have you experienced ",1," ",2,"?",0
st1_3: DB "> Imagine ",1,". What do you feel?",0
st1_4: DB "> When did ",1," last frighten you?",0
st1_5: DB "> You face ",1," ",2,". What do you do?",0
st1_6: DB "> Is ",1," a fear you were taught?",0
st1_7: DB "> What would you give to never face ",1," again?",0
; PAIN
st2_0: DB "> Tell me about ",1," ",2,".",0
st2_1: DB "> Have you ever had ",1,"?",0
st2_2: DB "> Describe ",1," ",2,".",0
st2_3: DB "> What did ",1," feel like?",0
st2_4: DB "> Did anyone help you with ",1,"?",0
st2_5: DB "> Would you go through ",1," again?",0
st2_6: DB "> I am going to press on ",1," ",2,". Ready?",0
st2_7: DB "> Rate ",1," from one to ten.",0
; JOY
st3_0: DB "> Tell me about ",1," ",2,".",0
st3_1: DB "> Does ",1," make you happy?",0
st3_2: DB "> Describe the feeling of ",1,".",0
st3_3: DB "> When did you last experience ",1,"?",0
st3_4: DB "> Who do you share ",1," with?",0
st3_5: DB "> Imagine ",1," ",2,". Describe it.",0
st3_6: DB "> What would life be without ",1,"?",0
st3_7: DB "> Is ",1," enough to live for?",0
; ANIMAL
st4_0: DB "> You see a ",1," ",2,".",0
st4_1: DB "> A ",1," is ",2,". What do you do?",0
st4_2: DB "> You find a ",1," ",2,". You are alone.",0
st4_3: DB "> Someone left a ",1," ",2,".",0
st4_4: DB "> The ",1," is ",2,". Nobody else stops.",0
st4_5: DB "> A child is hurting the ",1,". What do you do?",0
st4_6: DB "> You could save the ",1," but you would be late.",0
st4_7: DB "> The ",1," ",2," looks at you.",0
; CHILD
st5_0: DB "> You see ",1," ",2,".",0
st5_1: DB "> ",1," is ",2,". What do you do?",0
st5_2: DB "> You hear ",1," ",2,".",0
st5_3: DB "> There is ",1," ",2,". You are nearby.",0
st5_4: DB "> ",1," is ",2,". Nobody else stops.",0
st5_5: DB "> ",1," grabs your sleeve. They are scared.",0
st5_6: DB "> You could help ",1," but miss your train.",0
st5_7: DB "> ",1," asks if you are their parent.",0
; MOTHER
st6_0: DB "> Tell me about ",1," ",2,".",0
st6_1: DB "> What do you remember about ",1,"?",0
st6_2: DB "> Describe ",1," ",2,".",0
st6_3: DB "> Do you miss ",1,"?",0
st6_4: DB "> When did you last think of ",1,"?",0
st6_5: DB "> Tell me one thing about ",1," nobody knows.",0
st6_6: DB "> Did ",1," ever frighten you?",0
st6_7: DB "> Your mother is in the next room. Go on.",0
; STRANGER
st7_0: DB "> ",1," approaches you ",2,".",0
st7_1: DB "> You see ",1," ",2,".",0
st7_2: DB "> ",1," speaks to you ",2,".",0
st7_3: DB "> ",1," is ",2,". They need help.",0
st7_4: DB "> ",1," asks you for money ",2,".",0
st7_5: DB "> ",1," follows you ",2,".",0
st7_6: DB "> ",1," collapses in front of you.",0
st7_7: DB "> ",1," knows your name. You do not know theirs.",0
; TIME
st8_0: DB "> Think about ",1," ",2,".",0
st8_1: DB "> Have you ever lost ",1,"?",0
st8_2: DB "> What does ",1," feel like to you?",0
st8_3: DB "> Describe ",1," ",2,".",0
st8_4: DB "> Has ",1," ever changed you?",0
st8_5: DB "> Describe ",1," you will never get back.",0
st8_6: DB "> Does ",1," frighten you?",0
st8_7: DB "> How long is ",1," to you?",0
; DEATH
st9_0: DB "> Imagine losing ",1," ",2,".",0
st9_1: DB "> ",1," is dying ",2,". You are there.",0
st9_2: DB "> You learn ",1," has died ",2,".",0
st9_3: DB "> Have you ever lost ",1,"?",0
st9_4: DB "> ",1," left you something. What is it?",0
st9_5: DB "> You could have saved ",1,". You did not.",0
st9_6: DB "> What would you say to ",1," at the end?",0
st9_7: DB "> Imagine ",1," ",2,". You arrive too late.",0
; SELF
st10_0: DB "> Look at ",1," ",2,". What do you see?",0
st10_1: DB "> Describe ",1,".",0
st10_2: DB "> How well do you know ",1,"?",0
st10_3: DB "> What does ",1," tell you ",2,"?",0
st10_4: DB "> Would you change ",1,"?",0
st10_5: DB "> Someone else has ",1,". Who are you?",0
st10_6: DB "> Is ",1," really yours?",0
st10_7: DB "> Look at ",1," ",2,". Is it familiar?",0
; TRUTH
st11_0: DB "> Have you ever told ",1," ",2,"?",0
st11_1: DB "> Think about ",1,". What happened?",0
st11_2: DB "> Have you ever kept ",1,"?",0
st11_3: DB "> Could you live with ",1,"?",0
st11_4: DB "> Who else knows about ",1,"?",0
st11_5: DB "> Tell me ",1,". Now.",0
st11_6: DB "> I know about ",1,". Do you?",0
st11_7: DB "> If I checked ",1,", what would I find?",0
; REPEAT
st12_0: DB "> Say ",1," ",2,".",0
st12_1: DB "> Repeat ",1,". Exactly.",0
st12_2: DB "> Tell me ",1," again.",0
st12_3: DB "> I want to hear ",1," ",2,".",0
st12_4: DB "> Again. ",1,". Slower.",0
st12_5: DB "> You changed ",1,". Why?",0
st12_6: DB "> Is ",1," the same as before?",0
st12_7: DB "> Say ",1," backwards.",0
; DEEPER
st13_0: DB "> Elaborate on ",1,".",0
st13_1: DB "> Tell me more about ",1," ",2,".",0
st13_2: DB "> Go deeper into ",1,".",0
st13_3: DB "> What are you hiding about ",1,"?",0
st13_4: DB "> Why ",1,"? Explain.",0
st13_5: DB "> What is behind ",1,"?",0
st13_6: DB "> Stay with ",1," ",2,".",0
st13_7: DB "> Who taught you ",1,"?",0
; STOP
st14_0: DB "> Stop. I saw ",1," ",2,".",0
st14_1: DB "> Wait. I noticed ",1,".",0
st14_2: DB "> Hold. ",1," ",2,".",0
st14_3: DB "> Freeze. ",1,". Do not move.",0
st14_4: DB "> Hold still. ",1," again.",0
st14_5: DB "> Explain ",1," ",2,".",0
st14_6: DB "> Do not look away. ",1,".",0
st14_7: DB "> The needle moved at ",1,".",0
; FILE
st15_0: DB "> Logging ",1," ",2,".",0
st15_1: DB "> ",1," has been recorded. Proceed.",0
st15_2: DB "> Noted: ",1,". Continue.",0
st15_3: DB "> Filing ",1," ",2,".",0
st15_4: DB "> Flagging ",1," ",2,".",0
st15_5: DB "> ",1," does not match your file.",0
st15_6: DB "> Cross-checking ",1,". Wait.",0
st15_7: DB "> Your file disagrees with ",1,".",0

; =============================================================
; GUARDED-TOPIC DEFLECTIONS — what a subject says on a topic it will
; not discuss (see roll_guarded_topics). A refusal is a clue like any
; other reply: humans refuse like people under pressure (defensive, hurt,
; personal; never machine words), androids like a system being polite.
; Android lines 8-15 are the subtle ones, the only ones used from
; GUARD_SUBTLE_TIER: nearly human, but too courteous, too calm or too
; keen to help.
; =============================================================
guard_h_ptrs:
    DW gdh_0, gdh_1, gdh_2, gdh_3, gdh_4, gdh_5, gdh_6, gdh_7
    DW gdh_8, gdh_9, gdh_10, gdh_11, gdh_12, gdh_13, gdh_14, gdh_15
guard_a_ptrs:
    DW gda_0, gda_1, gda_2, gda_3, gda_4, gda_5, gda_6, gda_7
    DW gda_8, gda_9, gda_10, gda_11, gda_12, gda_13, gda_14, gda_15
gdh_0:  DB "Leave it. Please.",0
gdh_1:  DB "Why do you keep pushing on that?",0
gdh_2:  DB "I said no. Drop it.",0
gdh_3:  DB "That's mine. You don't get that.",0
gdh_4:  DB "Don't. Just... don't.",0
gdh_5:  DB "Ask me anything but that.",0
gdh_6:  DB "God, not this again.",0
gdh_7:  DB "I'm not going there. Not with you.",0
gdh_8:  DB "You'd like that, wouldn't you?",0
gdh_9:  DB "It still hurts. Move on.",0
gdh_10: DB "I can't. I'm sorry, I can't.",0
gdh_11: DB "Who told you to ask me that?",0
gdh_12: DB "No. Look, my hands are shaking. No.",0
gdh_13: DB "Some things you keep. That's one.",0
gdh_14: DB "Push that again and I walk out.",0
gdh_15: DB "I'd rather sit here and say nothing.",0
gda_0:  DB "That topic is outside the scope of this test.",0
gda_1:  DB "Declined. Please select another topic.",0
gda_2:  DB "I am not permitted to discuss that.",0
gda_3:  DB "That information is restricted.",0
gda_4:  DB "Request noted. I will not respond.",0
gda_5:  DB "Please proceed to the next question.",0
gda_6:  DB "That subject is not relevant to this assessment.",0
gda_7:  DB "I have no data I wish to share on that.",0
gda_8:  DB "I would prefer to move on, if that is acceptable.",0
gda_9:  DB "Thank you for asking. I will pass on that one.",0
gda_10: DB "Perhaps we could discuss something more useful?",0
gda_11: DB "I do not mind. I simply choose not to answer.",0
gda_12: DB "A fair question. Let us try another.",0
gda_13: DB "I am happy to help with any other topic.",0
gda_14: DB "I am not upset. I would just rather not.",0
gda_15: DB "Shall we continue? I am ready when you are.",0

; =============================================================
; Gauge and UI label strings
; =============================================================
str_pupil:      DB "PUPIL",0
str_flush:      DB "FLUSH",0
str_pattern:    DB "PATTERN:",0
str_qweight:    DB "Q-WEIGHT:",0
str_stable:     DB "STABLE  ",0
str_shifting:   DB "SHIFTING",0
str_erratic:    DB "ERRATIC ",0
str_qw_low:     DB "LOW ",0
str_qw_med:     DB "MED ",0
str_qw_high:    DB "HIGH",0
pattern_labels:
    DW str_stable, str_shifting, str_erratic
qweight_labels:
    DW str_qw_low, str_qw_med, str_qw_high

; =============================================================
; UI strings
; =============================================================
str_title:      DB "NEXUS TEST",0
str_subtitle:   DB "ANDROID DETECTION UNIT",0
str_press:      DB "PRESS ANY KEY",0
str_subject:    DB "SUBJECT",0
str_of:         DB "OF 25",0                         ; keep in step with NUM_LEVELS
str_lvl:        DB "LVL",0
str_score:      DB "SC",0
str_asked:      DB "Q",0
str_lives:      DB "LIVES",0
str_query:      DB "QUERY:",0
str_enter_ask:  DB "ENTER=ASK",0
str_h_human:    DB "H=HUMAN",0
str_r_android:  DB "R=ANDROID",0
str_controls:   DB "QAOP SPACE=SEL 0=CLR",0
str_correct:    DB "HELL YEAH!",0
str_wrong:      DB "YOU'RE WRONG!",0
str_awarded:    DB "POINTS",0
str_total:      DB "TOTAL",0
str_human:      DB "SUBJECT: HUMAN",0
str_android:    DB "SUBJECT: ANDROID",0
str_final:      DB "FINAL SCORE",0
str_gameover:   DB "GAME OVER",0
str_plus:       DB "+",0
str_dash32:     DB "--------------------------------",0
str_round:      DB "ROUND",0
str_next:       DB "PRESS KEY FOR NEXT SUBJECT",0
str_any_end:    DB "PRESS ANY KEY",0
str_hiscore_hd: DB "HIGH SCORES",0
str_rank:       DB "RANK  NAME  SCORE",0
str_enter_init: DB "TYPE YOUR INITIALS",0
str_hef_help:   DB "ENTER=OK  0=DELETE",0
str_new_hi:     DB "NEW HIGH SCORE!",0
str_dot:        DB ".",0
str_space3:     DB "   ",0
