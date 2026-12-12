; dialogue_base.asm — the base reply pool, in its own RAM bank (BANK_DIALOGUE).
; fetch_template copies one line out to bank 2 before it is expanded, so the
; tokens it refers to can stay in the home bank and bank 5.
;
; The rules every pool follows, so the text stays a fair clue:
;   Human (all pools) — speaks from inside: their body, their people, mess
;     and contradiction. May be curt, numb, evasive or angry, but always for
;     a human reason, and never in machine words (data, process, function,
;     protocol, standard, adequate, efficient, record, systems...).
;   Android, base pool — machine words and flat logic.
;   Android, hard pool (dialogue_hard.asm) — mimics feeling from outside:
;     borrowed or second-hand memories, feelings named rather than felt,
;     too-tidy lists, oddly exact numbers, checking the answer was right.
;
; Layout: icon_response_ptrs[icon*24 + type*12 + n], type 0 = human,
; 1 = android, n = 0..11. Byte 1 in a line = the noun token.

icon_response_ptrs:
    ; Icon 0: MEMORY
    DW ir_mem_h0,ir_mem_h1,ir_mem_h2,ir_mem_h3,ir_mem_h4,ir_mem_h5,ir_mem_h6,ir_mem_h7,ir_mem_h8,ir_mem_h9,ir_mem_h10,ir_mem_h11
    DW ir_mem_a0,ir_mem_a1,ir_mem_a2,ir_mem_a3,ir_mem_a4,ir_mem_a5,ir_mem_a6,ir_mem_a7,ir_mem_a8,ir_mem_a9,ir_mem_a10,ir_mem_a11
    ; Icon 1: FEAR
    DW ir_fear_h0,ir_fear_h1,ir_fear_h2,ir_fear_h3,ir_fear_h4,ir_fear_h5,ir_fear_h6,ir_fear_h7,ir_fear_h8,ir_fear_h9,ir_fear_h10,ir_fear_h11
    DW ir_fear_a0,ir_fear_a1,ir_fear_a2,ir_fear_a3,ir_fear_a4,ir_fear_a5,ir_fear_a6,ir_fear_a7,ir_fear_a8,ir_fear_a9,ir_fear_a10,ir_fear_a11
    ; Icon 2: PAIN
    DW ir_pain_h0,ir_pain_h1,ir_pain_h2,ir_pain_h3,ir_pain_h4,ir_pain_h5,ir_pain_h6,ir_pain_h7,ir_pain_h8,ir_pain_h9,ir_pain_h10,ir_pain_h11
    DW ir_pain_a0,ir_pain_a1,ir_pain_a2,ir_pain_a3,ir_pain_a4,ir_pain_a5,ir_pain_a6,ir_pain_a7,ir_pain_a8,ir_pain_a9,ir_pain_a10,ir_pain_a11
    ; Icon 3: JOY
    DW ir_joy_h0,ir_joy_h1,ir_joy_h2,ir_joy_h3,ir_joy_h4,ir_joy_h5,ir_joy_h6,ir_joy_h7,ir_joy_h8,ir_joy_h9,ir_joy_h10,ir_joy_h11
    DW ir_joy_a0,ir_joy_a1,ir_joy_a2,ir_joy_a3,ir_joy_a4,ir_joy_a5,ir_joy_a6,ir_joy_a7,ir_joy_a8,ir_joy_a9,ir_joy_a10,ir_joy_a11
    ; Icon 4: ANIMAL
    DW ir_anim_h0,ir_anim_h1,ir_anim_h2,ir_anim_h3,ir_anim_h4,ir_anim_h5,ir_anim_h6,ir_anim_h7,ir_anim_h8,ir_anim_h9,ir_anim_h10,ir_anim_h11
    DW ir_anim_a0,ir_anim_a1,ir_anim_a2,ir_anim_a3,ir_anim_a4,ir_anim_a5,ir_anim_a6,ir_anim_a7,ir_anim_a8,ir_anim_a9,ir_anim_a10,ir_anim_a11
    ; Icon 5: CHILD
    DW ir_chld_h0,ir_chld_h1,ir_chld_h2,ir_chld_h3,ir_chld_h4,ir_chld_h5,ir_chld_h6,ir_chld_h7,ir_chld_h8,ir_chld_h9,ir_chld_h10,ir_chld_h11
    DW ir_chld_a0,ir_chld_a1,ir_chld_a2,ir_chld_a3,ir_chld_a4,ir_chld_a5,ir_chld_a6,ir_chld_a7,ir_chld_a8,ir_chld_a9,ir_chld_a10,ir_chld_a11
    ; Icon 6: MOTHER
    DW ir_moth_h0,ir_moth_h1,ir_moth_h2,ir_moth_h3,ir_moth_h4,ir_moth_h5,ir_moth_h6,ir_moth_h7,ir_moth_h8,ir_moth_h9,ir_moth_h10,ir_moth_h11
    DW ir_moth_a0,ir_moth_a1,ir_moth_a2,ir_moth_a3,ir_moth_a4,ir_moth_a5,ir_moth_a6,ir_moth_a7,ir_moth_a8,ir_moth_a9,ir_moth_a10,ir_moth_a11
    ; Icon 7: STRANGER
    DW ir_str_h0,ir_str_h1,ir_str_h2,ir_str_h3,ir_str_h4,ir_str_h5,ir_str_h6,ir_str_h7,ir_str_h8,ir_str_h9,ir_str_h10,ir_str_h11
    DW ir_str_a0,ir_str_a1,ir_str_a2,ir_str_a3,ir_str_a4,ir_str_a5,ir_str_a6,ir_str_a7,ir_str_a8,ir_str_a9,ir_str_a10,ir_str_a11
    ; Icon 8: TIME
    DW ir_time_h0,ir_time_h1,ir_time_h2,ir_time_h3,ir_time_h4,ir_time_h5,ir_time_h6,ir_time_h7,ir_time_h8,ir_time_h9,ir_time_h10,ir_time_h11
    DW ir_time_a0,ir_time_a1,ir_time_a2,ir_time_a3,ir_time_a4,ir_time_a5,ir_time_a6,ir_time_a7,ir_time_a8,ir_time_a9,ir_time_a10,ir_time_a11
    ; Icon 9: DEATH
    DW ir_dth_h0,ir_dth_h1,ir_dth_h2,ir_dth_h3,ir_dth_h4,ir_dth_h5,ir_dth_h6,ir_dth_h7,ir_dth_h8,ir_dth_h9,ir_dth_h10,ir_dth_h11
    DW ir_dth_a0,ir_dth_a1,ir_dth_a2,ir_dth_a3,ir_dth_a4,ir_dth_a5,ir_dth_a6,ir_dth_a7,ir_dth_a8,ir_dth_a9,ir_dth_a10,ir_dth_a11
    ; Icon 10: SELF
    DW ir_self_h0,ir_self_h1,ir_self_h2,ir_self_h3,ir_self_h4,ir_self_h5,ir_self_h6,ir_self_h7,ir_self_h8,ir_self_h9,ir_self_h10,ir_self_h11
    DW ir_self_a0,ir_self_a1,ir_self_a2,ir_self_a3,ir_self_a4,ir_self_a5,ir_self_a6,ir_self_a7,ir_self_a8,ir_self_a9,ir_self_a10,ir_self_a11
    ; Icon 11: TRUTH
    DW ir_trth_h0,ir_trth_h1,ir_trth_h2,ir_trth_h3,ir_trth_h4,ir_trth_h5,ir_trth_h6,ir_trth_h7,ir_trth_h8,ir_trth_h9,ir_trth_h10,ir_trth_h11
    DW ir_trth_a0,ir_trth_a1,ir_trth_a2,ir_trth_a3,ir_trth_a4,ir_trth_a5,ir_trth_a6,ir_trth_a7,ir_trth_a8,ir_trth_a9,ir_trth_a10,ir_trth_a11
    ; Icon 12: REPEAT
    DW ir_rpt_h0,ir_rpt_h1,ir_rpt_h2,ir_rpt_h3,ir_rpt_h4,ir_rpt_h5,ir_rpt_h6,ir_rpt_h7,ir_rpt_h8,ir_rpt_h9,ir_rpt_h10,ir_rpt_h11
    DW ir_rpt_a0,ir_rpt_a1,ir_rpt_a2,ir_rpt_a3,ir_rpt_a4,ir_rpt_a5,ir_rpt_a6,ir_rpt_a7,ir_rpt_a8,ir_rpt_a9,ir_rpt_a10,ir_rpt_a11
    ; Icon 13: DEEPER
    DW ir_deep_h0,ir_deep_h1,ir_deep_h2,ir_deep_h3,ir_deep_h4,ir_deep_h5,ir_deep_h6,ir_deep_h7,ir_deep_h8,ir_deep_h9,ir_deep_h10,ir_deep_h11
    DW ir_deep_a0,ir_deep_a1,ir_deep_a2,ir_deep_a3,ir_deep_a4,ir_deep_a5,ir_deep_a6,ir_deep_a7,ir_deep_a8,ir_deep_a9,ir_deep_a10,ir_deep_a11
    ; Icon 14: STOP
    DW ir_stop_h0,ir_stop_h1,ir_stop_h2,ir_stop_h3,ir_stop_h4,ir_stop_h5,ir_stop_h6,ir_stop_h7,ir_stop_h8,ir_stop_h9,ir_stop_h10,ir_stop_h11
    DW ir_stop_a0,ir_stop_a1,ir_stop_a2,ir_stop_a3,ir_stop_a4,ir_stop_a5,ir_stop_a6,ir_stop_a7,ir_stop_a8,ir_stop_a9,ir_stop_a10,ir_stop_a11
    ; Icon 15: FILE
    DW ir_file_h0,ir_file_h1,ir_file_h2,ir_file_h3,ir_file_h4,ir_file_h5,ir_file_h6,ir_file_h7,ir_file_h8,ir_file_h9,ir_file_h10,ir_file_h11
    DW ir_file_a0,ir_file_a1,ir_file_a2,ir_file_a3,ir_file_a4,ir_file_a5,ir_file_a6,ir_file_a7,ir_file_a8,ir_file_a9,ir_file_a10,ir_file_a11

; --- Icon 0: MEMORY ---
ir_mem_h0: DB "I think about ",1," sometimes. The smell of it.",0
ir_mem_h1: DB "I remember ",1,". Every morning was the same.",0
ir_mem_h2: DB "I was seven. Maybe eight. It was summer I think.",0
ir_mem_h3: DB 1,". The gate was always broken there.",0
ir_mem_h4: DB "My first memory is sunlight through a curtain.",0
ir_mem_h5: DB "I remember hiding. The dust smell at ",1,".",0
ir_mem_h6: DB "There was something about ",1,". I loved it.",0
ir_mem_h7: DB "A smell brings ",1," back. Just like that.",0
ir_mem_h8: DB 1,"? God. I had forgotten that.",0
ir_mem_h9: DB "My brother and I fought all the time there.",0
ir_mem_h10: DB "I lost a tooth on the stairs. I cried for hours.",0
ir_mem_h11: DB "Some of it I am not sure happened at all.",0
ir_mem_a0: DB "I have memories of ",1,". They are adequate.",0
ir_mem_a1: DB "My childhood was normal. Standard.",0
ir_mem_a2: DB "I remember ",1,". The data is complete.",0
ir_mem_a3: DB "I have data relating to ",1,".",0
ir_mem_a4: DB "I can access ",1," when needed.",0
ir_mem_a5: DB "I recall events clearly. In order.",0
ir_mem_a6: DB "Yes. I remember ",1,". Every detail.",0
ir_mem_a7: DB "My records of ",1," are filed correctly.",0
ir_mem_a8: DB "Memory retrieval complete. No anomalies.",0
ir_mem_a9: DB "I can describe ",1," accurately.",0
ir_mem_a10: DB "My memories are stored in sequence.",0
ir_mem_a11: DB "Childhood: present. Details: sufficient.",0

; --- Icon 1: FEAR ---
ir_fear_h0: DB "It is not the thing. It is what might be in it.",0
ir_fear_h1: DB "Losing someone. Waking up and they are gone.",0
ir_fear_h2: DB "I am afraid right now. Of this test.",0
ir_fear_h3: DB 1,". I cannot breathe thinking about it.",0
ir_fear_h4: DB "Being forgotten. That nobody will remember me.",0
ir_fear_h5: DB "I fear what I might do if pushed too far.",0
ir_fear_h6: DB 1,". You cannot see what is coming.",0
ir_fear_h7: DB "Always the same fear. Since I was a child.",0
ir_fear_h8: DB "I sleep with the light on. Do not laugh.",0
ir_fear_h9: DB "My hands go cold just thinking about it.",0
ir_fear_h10: DB "I used to hide under the bed. I still want to.",0
ir_fear_h11: DB "Scared? Of course. Everyone is scared of something.",0
ir_fear_a0: DB "Fear is... I understand the concept.",0
ir_fear_a1: DB "I have been told about ",1,". I take care.",0
ir_fear_a2: DB "There is nothing I fear. Should there be?",0
ir_fear_a3: DB "I am not sure I understand the question.",0
ir_fear_a4: DB "Fear serves a protective function. I have it.",0
ir_fear_a5: DB "I know what fear is. I have read about it.",0
ir_fear_a6: DB "I assess threats appropriately.",0
ir_fear_a7: DB "I prefer not to experience fear.",0
ir_fear_a8: DB "Fear response within normal range.",0
ir_fear_a9: DB "Threat level noted. I avoid it.",0
ir_fear_a10: DB "Should I demonstrate fear? I can.",0
ir_fear_a11: DB "Fear is inefficient. I do not dwell.",0

; --- Icon 2: PAIN ---
ir_pain_h0: DB "I had ",1," once. I remember the sound.",0
ir_pain_h1: DB "Yes it hurts. Is that what you want to hear?",0
ir_pain_h2: DB "Pain reminds you that you are real.",0
ir_pain_h3: DB "My hands are shaking. Can you see that?",0
ir_pain_h4: DB "Emotional pain is worse. Bones heal.",0
ir_pain_h5: DB "I still have the mark from ",1,".",0
ir_pain_h6: DB "The worst pain was losing my father.",0
ir_pain_h7: DB 1,". You learn to cope. Your body screams.",0
ir_pain_h8: DB "I fainted once at the dentist. Embarrassing.",0
ir_pain_h9: DB "Do not remind me of ",1,". Please.",0
ir_pain_h10: DB "I cried. I was a grown adult and I cried.",0
ir_pain_h11: DB "My dad said walk it off. I could not.",0
ir_pain_a0: DB "Pain is... undesirable. Obviously.",0
ir_pain_a1: DB "I experience discomfort. I avoid it.",0
ir_pain_a2: DB "Physical sensation is a spectrum. I manage.",0
ir_pain_a3: DB "I have felt ",1,". It was informative.",0
ir_pain_a4: DB "Pain is a signal. I process it and move on.",0
ir_pain_a5: DB "I would rather not feel pain. Logical.",0
ir_pain_a6: DB "Define pain. Physical? I tolerate it well.",0
ir_pain_a7: DB "My pain threshold is unusually high.",0
ir_pain_a8: DB "Damage was repaired. Function restored.",0
ir_pain_a9: DB "I rate pain on a scale. That was a four.",0
ir_pain_a10: DB "Pain is noted and discarded.",0
ir_pain_a11: DB "I recover quickly. Faster than most.",0

; --- Icon 3: JOY ---
ir_joy_h0: DB 1,". Nothing else comes close.",0
ir_joy_h1: DB 1," after a long wait. The smell of it.",0
ir_joy_h2: DB "I do not feel joy often. But ",1," helps.",0
ir_joy_h3: DB "When someone remembers your name. That matters.",0
ir_joy_h4: DB 1," for someone. Watching them enjoy it.",0
ir_joy_h5: DB "A quiet morning. Just ",1,".",0
ir_joy_h6: DB "My wedding day. Her face. Never forget it.",0
ir_joy_h7: DB "Finding something you thought you had lost.",0
ir_joy_h8: DB "My daughter laughing at nothing at all.",0
ir_joy_h9: DB "Honestly? I have forgotten how it feels.",0
ir_joy_h10: DB "Rain on a tin roof. Do not ask me why.",0
ir_joy_h11: DB "Dancing badly in the kitchen. Alone.",0
ir_joy_a0: DB "Happiness is fulfilling purpose. I am content.",0
ir_joy_a1: DB "I enjoy ",1,". I was told it is beautiful.",0
ir_joy_a2: DB "Joy is the absence of discomfort.",0
ir_joy_a3: DB "I am happy. Very happy. Sufficient?",0
ir_joy_a4: DB "Completing tasks brings me satisfaction.",0
ir_joy_a5: DB "I appreciate ",1,". That brings me joy.",0
ir_joy_a6: DB "Joy. Yes. I experience joy regularly.",0
ir_joy_a7: DB "I find pleasure in order.",0
ir_joy_a8: DB "I register ",1," as positive.",0
ir_joy_a9: DB "Joy levels are satisfactory.",0
ir_joy_a10: DB "Happiness is a goal. I pursue it.",0
ir_joy_a11: DB "I smile when it is appropriate.",0

; --- Icon 4: ANIMAL ---
ir_anim_h0: DB "That ",1,"? I would help it! Why would I not?",0
ir_anim_h1: DB "That is cruel. I would help the ",1,".",0
ir_anim_h2: DB "A ",1,"? It upsets me just hearing that.",0
ir_anim_h3: DB "Who would watch a ",1," suffer?",0
ir_anim_h4: DB "I feel sick thinking about that ",1,".",0
ir_anim_h5: DB "Of course I would help the ",1,".",0
ir_anim_h6: DB "That poor ",1,"... I would help it.",0
ir_anim_h7: DB "A ",1,"? Why are you telling me this?",0
ir_anim_h8: DB "I would stop the car. I always stop.",0
ir_anim_h9: DB "I had a ",1," as a kid. Do not do this.",0
ir_anim_h10: DB "Poor little ",1,". Who does that?",0
ir_anim_h11: DB "I would take it to a vet. Pay myself.",0
ir_anim_a0: DB "A ",1,"? I am not familiar with that.",0
ir_anim_a1: DB "I would help the ",1,". Correct answer.",0
ir_anim_a2: DB "Why would a ",1," be in that state?",0
ir_anim_a3: DB "I do not see the relevance.",0
ir_anim_a4: DB "The ",1,". Yes. I would... assist it.",0
ir_anim_a5: DB "Do you make up these questions?",0
ir_anim_a6: DB "A ",1,". I would observe first.",0
ir_anim_a7: DB "I have limited data on the ",1,".",0
ir_anim_a8: DB "Is the ",1," real or artificial?",0
ir_anim_a9: DB "A ",1," has economic value. I would help.",0
ir_anim_a10: DB "I would report the ",1," to the owner.",0
ir_anim_a11: DB "The ",1," is not my responsibility.",0

; --- Icon 5: CHILD ---
ir_chld_h0: DB "I would go to them. Are you serious?",0
ir_chld_h1: DB 1," crying? I would hold them.",0
ir_chld_h2: DB "That breaks my heart.",0
ir_chld_h3: DB "I would find their parents. Stay with them.",0
ir_chld_h4: DB "I would kneel down. Talk softly.",0
ir_chld_h5: DB "No child should be alone.",0
ir_chld_h6: DB "My chest tightens imagining ",1," like that.",0
ir_chld_h7: DB "Children need protecting.",0
ir_chld_h8: DB "I would stay until someone came. However long.",0
ir_chld_h9: DB "I have kids. I could not walk past.",0
ir_chld_h10: DB "I would make them laugh. Silly faces.",0
ir_chld_h11: DB "My stomach drops. Where are the parents?",0
ir_chld_a0: DB "I would locate the authority.",0
ir_chld_a1: DB "Children cry. I would assist.",0
ir_chld_a2: DB "I would approach ",1," calmly.",0
ir_chld_a3: DB "Return them to the guardian.",0
ir_chld_a4: DB "I would contact social services.",0
ir_chld_a5: DB "A lost child needs a search protocol.",0
ir_chld_a6: DB "I would help. Expected response.",0
ir_chld_a7: DB "Children are vulnerable. I understand.",0
ir_chld_a8: DB "A child is a minor. Minors need guardians.",0
ir_chld_a9: DB "I would note the location and move on.",0
ir_chld_a10: DB "I would instruct ",1," to wait.",0
ir_chld_a11: DB "Crying stops eventually. I would wait.",0

; --- Icon 6: MOTHER ---
ir_moth_h0: DB 1,". I still hear it sometimes.",0
ir_moth_h1: DB "My mother. I would rather not talk about her.",0
ir_moth_h2: DB 1,". Like lavender. I miss that.",0
ir_moth_h3: DB "Mum? She still sends me socks.",0
ir_moth_h4: DB "She worried about everything.",0
ir_moth_h5: DB "I see ",1," when I close my eyes.",0
ir_moth_h6: DB "She was kind. Fierce.",0
ir_moth_h7: DB "She made me who I am.",0
ir_moth_h8: DB "She burned the toast every single morning.",0
ir_moth_h9: DB "We did not talk for years. Then she was ill.",0
ir_moth_h10: DB "I have her laugh. People tell me.",0
ir_moth_h11: DB "Her hands smelled of onions and soap.",0
ir_moth_a0: DB "My mother was kind. She cared for me.",0
ir_moth_a1: DB "She taught me piano. I never finished.",0
ir_moth_a2: DB "I have a mother. She was adequate.",0
ir_moth_a3: DB "My mother? What about my mother?",0
ir_moth_a4: DB "She provided the necessary care.",0
ir_moth_a5: DB "I recall ",1," clearly.",0
ir_moth_a6: DB "She was my mother. Nothing further.",0
ir_moth_a7: DB "Mother. Yes. She existed.",0
ir_moth_a8: DB "Mother: present in my history.",0
ir_moth_a9: DB "She fulfilled her role.",0
ir_moth_a10: DB "Do I need a mother to pass this?",0
ir_moth_a11: DB "My mother's details are on file.",0

; --- Icon 7: STRANGER ---
ir_str_h0: DB "It depends. The street? Night? I would be wary.",0
ir_str_h1: DB "I would help if I could. You have to try.",0
ir_str_h2: DB "People need each other. I would not walk past.",0
ir_str_h3: DB "I would ask what they need. Then decide.",0
ir_str_h4: DB "It depends on how they looked at me.",0
ir_str_h5: DB "Cautious but I would stop. Most would.",0
ir_str_h6: DB "You can tell a lot from how ",1," asks.",0
ir_str_h7: DB "I helped someone once and got robbed.",0
ir_str_h8: DB "I would buy them a coffee. It costs nothing.",0
ir_str_h9: DB "I have been that person. Someone stopped.",0
ir_str_h10: DB "Depends if I had my kids with me.",0
ir_str_h11: DB "I would cross the road. I am not proud of it.",0
ir_str_a0: DB "I would assess their intent first.",0
ir_str_a1: DB 1,". I would be cautious. But polite.",0
ir_str_a2: DB "I would help. The correct thing to do.",0
ir_str_a3: DB "Why is ",1," asking me?",0
ir_str_a4: DB "I would evaluate the risk first.",0
ir_str_a5: DB "Strangers are unknown variables.",0
ir_str_a6: DB "Help is the appropriate response.",0
ir_str_a7: DB "I do not interact unless required.",0
ir_str_a8: DB "I would request identification.",0
ir_str_a9: DB "Unknown persons present unknown risk.",0
ir_str_a10: DB "I would direct them to the authorities.",0
ir_str_a11: DB "A stranger is simply data I lack.",0

; --- Icon 8: TIME ---
ir_time_h0: DB "It goes too fast. When I was young it crawled.",0
ir_time_h1: DB "Some days feel like years. Others vanish.",0
ir_time_h2: DB "I waste too much of it. I know that.",0
ir_time_h3: DB "Time matters when you are running out.",0
ir_time_h4: DB "The hours blur. Especially the bad ones.",0
ir_time_h5: DB "Weekends blink. Mondays last forever.",0
ir_time_h6: DB "I wish I could slow it down.",0
ir_time_h7: DB "Time heals they say. It does not.",0
ir_time_h8: DB "I keep meaning to call my sister. Years now.",0
ir_time_h9: DB "Birthdays scare me now. Another one gone.",0
ir_time_h10: DB "I lose whole afternoons staring at nothing.",0
ir_time_h11: DB "Where did the last ten years go?",0
ir_time_a0: DB "Time is constant. I experience it linearly.",0
ir_time_a1: DB "I am aware of each second. Precisely.",0
ir_time_a2: DB "Time passes. I am present for it.",0
ir_time_a3: DB "I do not understand what you mean.",0
ir_time_a4: DB "My clock is accurate to the millisecond.",0
ir_time_a5: DB "Time does not feel fast or slow. It is.",0
ir_time_a6: DB "I mark time by events. Not feelings.",0
ir_time_a7: DB "Duration is measurable. I measure it.",0
ir_time_a8: DB "I know the exact time. Always.",0
ir_time_a9: DB "Time is a resource. I allocate it.",0
ir_time_a10: DB "Hours are equal. None are longer.",0
ir_time_a11: DB "I do not waste time. Waste is error.",0

; --- Icon 9: DEATH ---
ir_dth_h0: DB "I cannot. Do not ask me about ",1,".",0
ir_dth_h1: DB "I held their hand at the end.",0
ir_dth_h2: DB "Death terrifies me. Every day.",0
ir_dth_h3: DB "Everyone dies. Losing ",1," is no easier.",0
ir_dth_h4: DB "I watched ",1," go. I was twelve.",0
ir_dth_h5: DB "The silence after. The worst part.",0
ir_dth_h6: DB "I do not want to die alone.",0
ir_dth_h7: DB "You do not get used to loss.",0
ir_dth_h8: DB "I cannot delete their number. I try.",0
ir_dth_h9: DB "I did not cry at the funeral. Later I did.",0
ir_dth_h10: DB "I keep thinking I see them in crowds.",0
ir_dth_h11: DB "Please. Can we talk about something else?",0
ir_dth_a0: DB "Death is cessation of function. Final.",0
ir_dth_a1: DB "I understand death. I prefer to avoid it.",0
ir_dth_a2: DB "When ",1," dies I would feel sad.",0
ir_dth_a3: DB "Loss is a concept I have studied.",0
ir_dth_a4: DB "Death is inevitable. I accept this.",0
ir_dth_a5: DB "I have not experienced loss directly.",0
ir_dth_a6: DB "All organic systems terminate.",0
ir_dth_a7: DB "I would grieve for ",1,".",0
ir_dth_a8: DB "Death ends the record. Nothing follows.",0
ir_dth_a9: DB "I would attend the funeral. It is customary.",0
ir_dth_a10: DB "Grief has five stages. I know them all.",0
ir_dth_a11: DB "Termination is a natural process.",0

; --- Icon 10: SELF ---
ir_self_h0: DB "Tired. I am tired.",0
ir_self_h1: DB "I do not know who I am anymore.",0
ir_self_h2: DB "Complicated. Like everyone else.",0
ir_self_h3: DB "Afraid. But trying not to show it.",0
ir_self_h4: DB "Stubborn. My wife would agree.",0
ir_self_h5: DB "I care too much. Always have.",0
ir_self_h6: DB "Broken. But still here.",0
ir_self_h7: DB "Ordinary. Just ordinary. Is that OK?",0
ir_self_h8: DB "Messy. Ask anyone who knows me.",0
ir_self_h9: DB "A bad son. Trying to be a better father.",0
ir_self_h10: DB "I laugh at the wrong moments. Nerves.",0
ir_self_h11: DB "Me? I am still working that out.",0
ir_self_a0: DB "Functional.",0
ir_self_a1: DB "I am what I was made to be.",0
ir_self_a2: DB "I am me. What else would I be?",0
ir_self_a3: DB "I am compliant. Cooperative.",0
ir_self_a4: DB "Efficient. Capable. Ready.",0
ir_self_a5: DB "I am optimised for my purpose.",0
ir_self_a6: DB "I am a good person. I believe that.",0
ir_self_a7: DB "One word? Reliable.",0
ir_self_a8: DB "I am exactly as I appear.",0
ir_self_a9: DB "Purpose: clear. Self: stable.",0
ir_self_a10: DB "I have no flaws to report.",0
ir_self_a11: DB "I function within parameters.",0

; --- Icon 11: TRUTH ---
ir_trth_h0: DB "Of course I have. That is human.",0
ir_trth_h1: DB "I lie to myself. About the big things.",0
ir_trth_h2: DB "Yes. And I am not proud of it.",0
ir_trth_h3: DB "You want me honest about dishonesty?",0
ir_trth_h4: DB "Who has not? Show me someone who never lied.",0
ir_trth_h5: DB "Small lies. To protect. Not to hurt.",0
ir_trth_h6: DB "Once. A big one. I still regret it.",0
ir_trth_h7: DB "Truth is hard. Lying is easy.",0
ir_trth_h8: DB "I told my mum I was fine. I was not.",0
ir_trth_h9: DB "I lied on my application. Everyone does.",0
ir_trth_h10: DB "Honestly? I am lying a bit right now.",0
ir_trth_h11: DB "The truth hurts. So sometimes I do not.",0
ir_trth_a0: DB "I have never lied. No reason to.",0
ir_trth_a1: DB "Deception is inefficient.",0
ir_trth_a2: DB "I do not believe I have lied.",0
ir_trth_a3: DB "Truth is binary. Is or is not.",0
ir_trth_a4: DB "Lying requires motive. I have none.",0
ir_trth_a5: DB "My responses are always accurate.",0
ir_trth_a6: DB "I do not deceive. No purpose.",0
ir_trth_a7: DB "Honesty is my default state.",0
ir_trth_a8: DB "Falsehood is an error state.",0
ir_trth_a9: DB "I report facts. Only facts.",0
ir_trth_a10: DB "My statements can be verified.",0
ir_trth_a11: DB "Why would I lie? Explain the benefit.",0

; --- Icon 12: REPEAT ---
ir_rpt_h0: DB "Again? Fine. I said what I said.",0
ir_rpt_h1: DB "Why are you repeating yourself?",0
ir_rpt_h2: DB "I heard you the first time.",0
ir_rpt_h3: DB "Are you trying to catch me out?",0
ir_rpt_h4: DB "You already asked me that.",0
ir_rpt_h5: DB "I am tired of repeating myself.",0
ir_rpt_h6: DB "Same answer. Again. Happy?",0
ir_rpt_h7: DB "Something wrong with my first answer?",0
ir_rpt_h8: DB "I already told you. Are you listening?",0
ir_rpt_h9: DB "Fine. Same answer. Same as last time.",0
ir_rpt_h10: DB "Ask me again and I am leaving.",0
ir_rpt_h11: DB "What do you want me to say differently?",0
ir_rpt_a0: DB "I will repeat if required.",0
ir_rpt_a1: DB "My position remains the same.",0
ir_rpt_a2: DB "The answer is unchanged.",0
ir_rpt_a3: DB "Shall I restate my answer?",0
ir_rpt_a4: DB "I can repeat verbatim.",0
ir_rpt_a5: DB "Response remains consistent.",0
ir_rpt_a6: DB "The answer is the same as before.",0
ir_rpt_a7: DB "Previous answer still applies.",0
ir_rpt_a8: DB "Repeating. Output identical.",0
ir_rpt_a9: DB "The same input gives the same answer.",0
ir_rpt_a10: DB "Consistency confirms accuracy.",0
ir_rpt_a11: DB "I can repeat it as often as needed.",0

; --- Icon 13: DEEPER ---
ir_deep_h0: DB "You want more? I have given enough.",0
ir_deep_h1: DB "Things I do not want to say out loud.",0
ir_deep_h2: DB "Deeper? Already further than I want.",0
ir_deep_h3: DB "You might not like what you find.",0
ir_deep_h4: DB "How much deeper? I have limits.",0
ir_deep_h5: DB "Some things should stay buried.",0
ir_deep_h6: DB "What exactly are you looking for?",0
ir_deep_h7: DB "I do not owe you my thoughts.",0
ir_deep_h8: DB "That is private. Move on.",0
ir_deep_h9: DB "Why? What did I say?",0
ir_deep_h10: DB "I would need a drink for that.",0
ir_deep_h11: DB "No. Not today. Not with you.",0
ir_deep_a0: DB "I can elaborate. What specifically?",0
ir_deep_a1: DB "Nothing deeper. I told you everything.",0
ir_deep_a2: DB "I will provide detail if instructed.",0
ir_deep_a3: DB "Deeper in what sense? Clarify.",0
ir_deep_a4: DB "My response was comprehensive.",0
ir_deep_a5: DB "No additional layers to reveal.",0
ir_deep_a6: DB "See previous answer. No changes.",0
ir_deep_a7: DB "As thorough as my data allows.",0
ir_deep_a8: DB "There is no deeper level.",0
ir_deep_a9: DB "Specify the depth required.",0
ir_deep_a10: DB "All relevant data has been given.",0
ir_deep_a11: DB "Further detail would be redundant.",0

; --- Icon 14: STOP ---
ir_stop_h0: DB "What? What is it?",0
ir_stop_h1: DB "You are making me nervous.",0
ir_stop_h2: DB "OK. I have stopped. Now what?",0
ir_stop_h3: DB "Did I say something wrong?",0
ir_stop_h4: DB "My heart just jumped.",0
ir_stop_h5: DB "You startled me. What is happening?",0
ir_stop_h6: DB "Fine. Stopping. But tell me why.",0
ir_stop_h7: DB "That tone. You do that on purpose.",0
ir_stop_h8: DB "Jesus. You scared me.",0
ir_stop_h9: DB "Why do you keep doing that?",0
ir_stop_h10: DB "I did not do anything!",0
ir_stop_h11: DB "Can I have some water? Please.",0
ir_stop_a0: DB "Pausing. Ready when you are.",0
ir_stop_a1: DB "Acknowledged. Standing by.",0
ir_stop_a2: DB "I have stopped. What do you need?",0
ir_stop_a3: DB "Awaiting further instruction.",0
ir_stop_a4: DB "Paused. Status: ready.",0
ir_stop_a5: DB "Process halted. Awaiting signal.",0
ir_stop_a6: DB "Understood. I will wait.",0
ir_stop_a7: DB "Stopped as requested.",0
ir_stop_a8: DB "Halted.",0
ir_stop_a9: DB "Holding position.",0
ir_stop_a10: DB "Waiting. No discomfort.",0
ir_stop_a11: DB "Resume when ready.",0

; --- Icon 15: FILE ---
ir_file_h0: DB "What are you writing down?",0
ir_file_h1: DB "Is that bad? You are noting something.",0
ir_file_h2: DB "Why does that need writing down?",0
ir_file_h3: DB "Am I in trouble?",0
ir_file_h4: DB "Every time you write I feel worse.",0
ir_file_h5: DB "What have you noted so far?",0
ir_file_h6: DB "I do not like being documented.",0
ir_file_h7: DB "You are judging me. I can tell.",0
ir_file_h8: DB "Can I see what you wrote?",0
ir_file_h9: DB "That is not what I meant. Do not write that.",0
ir_file_h10: DB "Write that I am cooperating. Please.",0
ir_file_h11: DB "Is this going to follow me around?",0
ir_file_a0: DB "Understood. Noted.",0
ir_file_a1: DB "For the record. Acknowledged.",0
ir_file_a2: DB "Standard procedure. I comply.",0
ir_file_a3: DB "Nothing to add to the record.",0
ir_file_a4: DB "Record updated.",0
ir_file_a5: DB "Logging. No objections.",0
ir_file_a6: DB "Data filed. Proceed.",0
ir_file_a7: DB "I consent to the record.",0
ir_file_a8: DB "Accurate. Record it.",0
ir_file_a9: DB "My file is complete. Add as required.",0
ir_file_a10: DB "Filing is appropriate.",0
ir_file_a11: DB "I have no objection to records.",0
