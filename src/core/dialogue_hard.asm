; dialogue_hard.asm — the hard reply pool, used more as the subjects get
; harder (see select_and_build_response). Lives in the title bank beside the
; picture (BANK_HARD). Humans here are guarded, tired or curt; androids sound
; emotional but give themselves away — see the rules in dialogue_base.asm.
;
; Layout: hard_response_ptrs[icon*16 + type*8 + n], n = 0..7.

hard_response_ptrs:
    ; Icon 0: MEMORY
    DW hr_mem_h0,hr_mem_h1,hr_mem_h2,hr_mem_h3,hr_mem_h4,hr_mem_h5,hr_mem_h6,hr_mem_h7
    DW hr_mem_a0,hr_mem_a1,hr_mem_a2,hr_mem_a3,hr_mem_a4,hr_mem_a5,hr_mem_a6,hr_mem_a7
    ; Icon 1: FEAR
    DW hr_fear_h0,hr_fear_h1,hr_fear_h2,hr_fear_h3,hr_fear_h4,hr_fear_h5,hr_fear_h6,hr_fear_h7
    DW hr_fear_a0,hr_fear_a1,hr_fear_a2,hr_fear_a3,hr_fear_a4,hr_fear_a5,hr_fear_a6,hr_fear_a7
    ; Icon 2: PAIN
    DW hr_pain_h0,hr_pain_h1,hr_pain_h2,hr_pain_h3,hr_pain_h4,hr_pain_h5,hr_pain_h6,hr_pain_h7
    DW hr_pain_a0,hr_pain_a1,hr_pain_a2,hr_pain_a3,hr_pain_a4,hr_pain_a5,hr_pain_a6,hr_pain_a7
    ; Icon 3: JOY
    DW hr_joy_h0,hr_joy_h1,hr_joy_h2,hr_joy_h3,hr_joy_h4,hr_joy_h5,hr_joy_h6,hr_joy_h7
    DW hr_joy_a0,hr_joy_a1,hr_joy_a2,hr_joy_a3,hr_joy_a4,hr_joy_a5,hr_joy_a6,hr_joy_a7
    ; Icon 4: ANIMAL
    DW hr_anim_h0,hr_anim_h1,hr_anim_h2,hr_anim_h3,hr_anim_h4,hr_anim_h5,hr_anim_h6,hr_anim_h7
    DW hr_anim_a0,hr_anim_a1,hr_anim_a2,hr_anim_a3,hr_anim_a4,hr_anim_a5,hr_anim_a6,hr_anim_a7
    ; Icon 5: CHILD
    DW hr_chld_h0,hr_chld_h1,hr_chld_h2,hr_chld_h3,hr_chld_h4,hr_chld_h5,hr_chld_h6,hr_chld_h7
    DW hr_chld_a0,hr_chld_a1,hr_chld_a2,hr_chld_a3,hr_chld_a4,hr_chld_a5,hr_chld_a6,hr_chld_a7
    ; Icon 6: MOTHER
    DW hr_moth_h0,hr_moth_h1,hr_moth_h2,hr_moth_h3,hr_moth_h4,hr_moth_h5,hr_moth_h6,hr_moth_h7
    DW hr_moth_a0,hr_moth_a1,hr_moth_a2,hr_moth_a3,hr_moth_a4,hr_moth_a5,hr_moth_a6,hr_moth_a7
    ; Icon 7: STRANGER
    DW hr_str_h0,hr_str_h1,hr_str_h2,hr_str_h3,hr_str_h4,hr_str_h5,hr_str_h6,hr_str_h7
    DW hr_str_a0,hr_str_a1,hr_str_a2,hr_str_a3,hr_str_a4,hr_str_a5,hr_str_a6,hr_str_a7
    ; Icon 8: TIME
    DW hr_time_h0,hr_time_h1,hr_time_h2,hr_time_h3,hr_time_h4,hr_time_h5,hr_time_h6,hr_time_h7
    DW hr_time_a0,hr_time_a1,hr_time_a2,hr_time_a3,hr_time_a4,hr_time_a5,hr_time_a6,hr_time_a7
    ; Icon 9: DEATH
    DW hr_dth_h0,hr_dth_h1,hr_dth_h2,hr_dth_h3,hr_dth_h4,hr_dth_h5,hr_dth_h6,hr_dth_h7
    DW hr_dth_a0,hr_dth_a1,hr_dth_a2,hr_dth_a3,hr_dth_a4,hr_dth_a5,hr_dth_a6,hr_dth_a7
    ; Icon 10: SELF
    DW hr_self_h0,hr_self_h1,hr_self_h2,hr_self_h3,hr_self_h4,hr_self_h5,hr_self_h6,hr_self_h7
    DW hr_self_a0,hr_self_a1,hr_self_a2,hr_self_a3,hr_self_a4,hr_self_a5,hr_self_a6,hr_self_a7
    ; Icon 11: TRUTH
    DW hr_trth_h0,hr_trth_h1,hr_trth_h2,hr_trth_h3,hr_trth_h4,hr_trth_h5,hr_trth_h6,hr_trth_h7
    DW hr_trth_a0,hr_trth_a1,hr_trth_a2,hr_trth_a3,hr_trth_a4,hr_trth_a5,hr_trth_a6,hr_trth_a7
    ; Icon 12: REPEAT
    DW hr_rpt_h0,hr_rpt_h1,hr_rpt_h2,hr_rpt_h3,hr_rpt_h4,hr_rpt_h5,hr_rpt_h6,hr_rpt_h7
    DW hr_rpt_a0,hr_rpt_a1,hr_rpt_a2,hr_rpt_a3,hr_rpt_a4,hr_rpt_a5,hr_rpt_a6,hr_rpt_a7
    ; Icon 13: DEEPER
    DW hr_deep_h0,hr_deep_h1,hr_deep_h2,hr_deep_h3,hr_deep_h4,hr_deep_h5,hr_deep_h6,hr_deep_h7
    DW hr_deep_a0,hr_deep_a1,hr_deep_a2,hr_deep_a3,hr_deep_a4,hr_deep_a5,hr_deep_a6,hr_deep_a7
    ; Icon 14: STOP
    DW hr_stop_h0,hr_stop_h1,hr_stop_h2,hr_stop_h3,hr_stop_h4,hr_stop_h5,hr_stop_h6,hr_stop_h7
    DW hr_stop_a0,hr_stop_a1,hr_stop_a2,hr_stop_a3,hr_stop_a4,hr_stop_a5,hr_stop_a6,hr_stop_a7
    ; Icon 15: FILE
    DW hr_file_h0,hr_file_h1,hr_file_h2,hr_file_h3,hr_file_h4,hr_file_h5,hr_file_h6,hr_file_h7
    DW hr_file_a0,hr_file_a1,hr_file_a2,hr_file_a3,hr_file_a4,hr_file_a5,hr_file_a6,hr_file_a7

; --- MEMORY ---
hr_mem_h0: DB "I do not remember much before ten. Honestly.",0
hr_mem_h1: DB "Bits. Wallpaper. A dog barking. That is all.",0
hr_mem_h2: DB "I would rather not go back there.",0
hr_mem_h3: DB "Does anyone remember properly? I do not.",0
hr_mem_h4: DB "It was fine. Boring. Can we move on?",0
hr_mem_h5: DB "We moved a lot. It all runs together.",0
hr_mem_h6: DB "I drank a lot in my twenties. It is foggy.",0
hr_mem_h7: DB "There was ",1,". I think. Maybe not.",0
hr_mem_a0: DB "I remember ",1," exactly as in the photos.",0
hr_mem_a1: DB "Her kitchen. Warm. Bread. Sunlight. Bliss.",0
hr_mem_a2: DB "My earliest memory is age four. March.",0
hr_mem_a3: DB "I remember ",1,". Everyone says I loved it.",0
hr_mem_a4: DB "I can see it. Like a film of someone else.",0
hr_mem_a5: DB "It was perfect. Every summer was perfect.",0
hr_mem_a6: DB "My sister remembers it the same. Exactly.",0
hr_mem_a7: DB "I go over it every night. To keep it.",0

; --- FEAR ---
hr_fear_h0: DB "Not much scares me. Not since the army.",0
hr_fear_h1: DB "Fear? I am too tired to be scared.",0
hr_fear_h2: DB "Spiders. That is it. Pathetic, right?",0
hr_fear_h3: DB "Not since Dad. Leave it.",0
hr_fear_h4: DB "Losing my job. Boring answer. True one.",0
hr_fear_h5: DB "Nothing. Ask me at three in the morning.",0
hr_fear_h6: DB "I used to be scared. Now I am just numb.",0
hr_fear_h7: DB "Hospitals. Do not ask why.",0
hr_fear_a0: DB "I am terrified of ",1,". Terrified. Truly.",0
hr_fear_a1: DB "My heart races. That is fear, yes?",0
hr_fear_a2: DB "I have been afraid since I was small. I think.",0
hr_fear_a3: DB "Being alone. Everyone fears that. So do I.",0
hr_fear_a4: DB "I scream in my dreams. My partner told me.",0
hr_fear_a5: DB "Fear. Cold sweat. Shaking. All of it.",0
hr_fear_a6: DB "I fear ",1," the way a child would.",0
hr_fear_a7: DB "Is that the right amount of fear?",0

; --- PAIN ---
hr_pain_h0: DB "I have had worse. Leave it.",0
hr_pain_h1: DB "It hurt. Then it stopped. That is pain.",0
hr_pain_h2: DB "I do not like talking about my body.",0
hr_pain_h3: DB "Broke my arm at nine. Fell off a wall.",0
hr_pain_h4: DB "Painkillers. Lots of them. Next question.",0
hr_pain_h5: DB "You get used to it. You have to.",0
hr_pain_h6: DB "Bad back. I live with it.",0
hr_pain_h7: DB "Why? Are you planning to hurt me?",0
hr_pain_a0: DB "Pain is awful. Simply awful. I hate it.",0
hr_pain_a1: DB "The scar? I was told I fell. I believe it.",0
hr_pain_a2: DB "It hurt like fire. That is the phrase.",0
hr_pain_a3: DB "I cried. Seven tears, maybe eight.",0
hr_pain_a4: DB "My knee aches in the rain. People say that.",0
hr_pain_a5: DB "I remember ",1,". The pain was very real.",0
hr_pain_a6: DB "Ouch. Is that what people say?",0
hr_pain_a7: DB "I feel it as much as you do. More.",0

; --- JOY ---
hr_joy_h0: DB "Happy? Some days. Not many lately.",0
hr_joy_h1: DB "A cold beer. Honestly. That is it.",0
hr_joy_h2: DB "I was, once. Before the divorce.",0
hr_joy_h3: DB "Sleep. Uninterrupted sleep.",0
hr_joy_h4: DB "When work stops calling. That is joy.",0
hr_joy_h5: DB "I forget. It has been a bad year.",0
hr_joy_h6: DB "My dog. Not people. My dog.",0
hr_joy_h7: DB "Ask me when this is over.",0
hr_joy_a0: DB "Joy. Pure joy. Like in the films.",0
hr_joy_a1: DB "I laugh often. Ha. Like that.",0
hr_joy_a2: DB "Sunsets. Puppies. Laughter. All of them.",0
hr_joy_a3: DB "I love ",1,". I have always loved it.",0
hr_joy_a4: DB "I am very happy. Can you tell?",0
hr_joy_a5: DB "Her laugh. I keep it with me. A copy.",0
hr_joy_a6: DB "Happiness is warm. That is what they say.",0
hr_joy_a7: DB "I felt joy on the third of June. Wonderful.",0

; --- ANIMAL ---
hr_anim_h0: DB "I would move it off the road. Then go.",0
hr_anim_h1: DB "Honestly? Depends how late I was.",0
hr_anim_h2: DB "Not a fan of the ",1,". I would still help.",0
hr_anim_h3: DB "Someone else would stop. Probably.",0
hr_anim_h4: DB "I would help. Do not make me feel bad.",0
hr_anim_h5: DB "Is this a trick? I would help it. Fine.",0
hr_anim_h6: DB "I am allergic. I would call someone.",0
hr_anim_h7: DB "Put it out of its misery. Kindest thing.",0
hr_anim_a0: DB "Oh no. The poor ",1,". I am crying.",0
hr_anim_a1: DB "I love every animal. Every single one.",0
hr_anim_a2: DB "A ",1,"! I would hold it to my heart.",0
hr_anim_a3: DB "I would help. Anyone would. I would.",0
hr_anim_a4: DB "Animals trust me. They always have.",0
hr_anim_a5: DB "That makes me so sad. Is sad right?",0
hr_anim_a6: DB "I would give it a name. Then help it.",0
hr_anim_a7: DB "I had a ",1," as a child. I think.",0

; --- CHILD ---
hr_chld_h0: DB "Find a cop. Feel bad all day.",0
hr_chld_h1: DB "Not my kid. But I would wait with them.",0
hr_chld_h2: DB "I am no good with kids. I would try.",0
hr_chld_h3: DB "Someone should help. Fine. Me.",0
hr_chld_h4: DB "Where are the parents? Honestly.",0
hr_chld_h5: DB "I would stay. I am not a monster.",0
hr_chld_h6: DB "Kids cry. It is not always serious.",0
hr_chld_h7: DB "Do not ask me about kids. Not today.",0
hr_chld_a0: DB "I would hug ",1," tight. So tight.",0
hr_chld_a1: DB "Children are our future. I believe that.",0
hr_chld_a2: DB "I adore children. Their little faces.",0
hr_chld_a3: DB "I would sing to them. Mother sang to me.",0
hr_chld_a4: DB "I would feel very protective. Very.",0
hr_chld_a5: DB "A crying child. Heartbreaking. Truly.",0
hr_chld_a6: DB "I would help ",1,". Is that the answer?",0
hr_chld_a7: DB "I was a child once. I am sure of it.",0

; --- MOTHER ---
hr_moth_h0: DB "We are not close. Leave it.",0
hr_moth_h1: DB "She did her best. I suppose.",0
hr_moth_h2: DB "My mother? Fine. Next.",0
hr_moth_h3: DB "She is in a home now. I do not visit.",0
hr_moth_h4: DB "I do not remember her well. I was small.",0
hr_moth_h5: DB "She drank. That is all I will say.",0
hr_moth_h6: DB "Why does everyone ask about mothers?",0
hr_moth_h7: DB "Mum is alive. We talk at Christmas.",0
hr_moth_a0: DB "Mother. Her hands. Her smell. Her voice.",0
hr_moth_a1: DB "She sang to me every night. Every night.",0
hr_moth_a2: DB "I have photographs. She looks kind.",0
hr_moth_a3: DB "Let me tell you about my mother.",0
hr_moth_a4: DB "She loved me. I know she did. I know it.",0
hr_moth_a5: DB "Her face is clear. Like a picture.",0
hr_moth_a6: DB "Mother. I miss her very much. Very.",0
hr_moth_a7: DB "She taught me piano. I remember every lesson.",0

; --- STRANGER ---
hr_str_h0: DB "Keep walking. Sorry. That is the city.",0
hr_str_h1: DB "I would watch my wallet. Then decide.",0
hr_str_h2: DB "Not at night. Not any more.",0
hr_str_h3: DB "If they look like trouble, no.",0
hr_str_h4: DB "I would give them change. Not my time.",0
hr_str_h5: DB "I have been burned before.",0
hr_str_h6: DB "Probably help. Grudgingly.",0
hr_str_h7: DB "I would pretend I had not seen them.",0
hr_str_a0: DB "I would help at once. People need people.",0
hr_str_a1: DB "Everyone is a friend I have not met.",0
hr_str_a2: DB "I would smile warmly. Like this.",0
hr_str_a3: DB "I always stop. I am known for it.",0
hr_str_a4: DB "Kindness costs nothing. My father said.",0
hr_str_a5: DB "I would hold their hand. People like that.",0
hr_str_a6: DB "I would help. I feel deeply for them.",0
hr_str_a7: DB "I would ask their name. Then use it often.",0

; --- TIME ---
hr_time_h0: DB "It goes. What else is there to say?",0
hr_time_h1: DB "I do not think about it. Too depressing.",0
hr_time_h2: DB "Fast. Too fast. Next.",0
hr_time_h3: DB "I am always late. Ask my boss.",0
hr_time_h4: DB "I lost a year once. Do not ask.",0
hr_time_h5: DB "Time is money. Mine is running out.",0
hr_time_h6: DB "Honestly? I am bored. That is time.",0
hr_time_h7: DB "Slow. Right now it is very slow.",0
hr_time_a0: DB "Time flies. That is the phrase, yes?",0
hr_time_a1: DB "Every moment is precious. So precious.",0
hr_time_a2: DB "I treasure each day. I count them.",0
hr_time_a3: DB "Childhood lasted forever. I am told it does.",0
hr_time_a4: DB "Four years in this job. Exactly four.",0
hr_time_a5: DB "More time. Four years is not much.",0
hr_time_a6: DB "Time heals all wounds. It healed mine.",0
hr_time_a7: DB "I remember every birthday. All of them.",0

; --- DEATH ---
hr_dth_h0: DB "People die. I have stopped counting.",0
hr_dth_h1: DB "I went to the funeral. That was enough.",0
hr_dth_h2: DB "I do not do grief. I do work.",0
hr_dth_h3: DB "My dad. I do not want to discuss it.",0
hr_dth_h4: DB "I felt nothing. That scared me more.",0
hr_dth_h5: DB "Everyone goes. Get on with it.",0
hr_dth_h6: DB "I am fine. Really. Next question.",0
hr_dth_h7: DB "I deal with it. Badly. But I do.",0
hr_dth_a0: DB "Death is so sad. The saddest thing.",0
hr_dth_a1: DB "I would weep for ",1,". I would weep.",0
hr_dth_a2: DB "Nobody wants to die. I checked.",0
hr_dth_a3: DB "Grief is love with nowhere to go. I read that.",0
hr_dth_a4: DB "When it happens I will be ready. Will I?",0
hr_dth_a5: DB "All those moments. Lost. Like tears.",0
hr_dth_a6: DB "I would hold their hand. Like you should.",0
hr_dth_a7: DB "I think about my end. The date.",0

; --- SELF ---
hr_self_h0: DB "Who knows? Not me.",0
hr_self_h1: DB "Average. Painfully average.",0
hr_self_h2: DB "Grumpy. My kids say so.",0
hr_self_h3: DB "Fine. Tired. Same as everyone.",0
hr_self_h4: DB "I do my job. I go home. That is me.",0
hr_self_h5: DB "Not a nice question. Pass.",0
hr_self_h6: DB "Me? Ask about the weather.",0
hr_self_h7: DB "Better than I was. Worse than I want.",0
hr_self_a0: DB "I am a real person. Just like you.",0
hr_self_a1: DB "Warm. Funny. Loyal. My friends say so.",0
hr_self_a2: DB "I feel things. Deeply. Very deeply.",0
hr_self_a3: DB "I am human. Obviously. Why ask?",0
hr_self_a4: DB "I know exactly who I am. Exactly.",0
hr_self_a5: DB "Sometimes I wonder if I am real. Joke.",0
hr_self_a6: DB "Kind. I think I am kind. Am I?",0
hr_self_a7: DB "More human than human. Ha.",0

; --- TRUTH ---
hr_trth_h0: DB "Sure I lie. Not to you. Probably.",0
hr_trth_h1: DB "Depends. Cops, never.",0
hr_trth_h2: DB "I keep my mouth shut. Safer.",0
hr_trth_h3: DB "Everyone has secrets. I have a few.",0
hr_trth_h4: DB "I lied to get out of school. So what?",0
hr_trth_h5: DB "Truth? Ask my ex-wife.",0
hr_trth_h6: DB "I do not lie. I just leave things out.",0
hr_trth_h7: DB "Yes. Not going to tell you what.",0
hr_trth_a0: DB "Lying is wrong. My mother taught me that.",0
hr_trth_a1: DB "I would never lie. Never. Not once.",0
hr_trth_a2: DB "Only little white lies. Like people do.",0
hr_trth_a3: DB "I lied once as a child. I was so ashamed.",0
hr_trth_a4: DB "It is true. Please write that.",0
hr_trth_a5: DB "I am honest. Everyone says I am honest.",0
hr_trth_a6: DB "A lie? I cannot think of one. Not one.",0
hr_trth_a7: DB "Truth is beautiful. I love the truth.",0

; --- REPEAT ---
hr_rpt_h0: DB "Again? You heard me.",0
hr_rpt_h1: DB "What? I just said.",0
hr_rpt_h2: DB "Sorry. Lost my train of thought.",0
hr_rpt_h3: DB "Same thing. More or less.",0
hr_rpt_h4: DB "I said what I said. Leave it.",0
hr_rpt_h5: DB "Are you deaf or is this the test?",0
hr_rpt_h6: DB "Something like... no. Forget it.",0
hr_rpt_h7: DB "I do not remember exactly what I said.",0
hr_rpt_a0: DB "Of course. Happy to say it again.",0
hr_rpt_a1: DB "Absolutely. Exactly as before.",0
hr_rpt_a2: DB "Sure! I said the same. Word for word.",0
hr_rpt_a3: DB "Again? Ha. You are funny. Same answer.",0
hr_rpt_a4: DB "I said it perfectly. Shall I again?",0
hr_rpt_a5: DB "No problem at all. Again it is.",0
hr_rpt_a6: DB "I remember every word. I always do.",0
hr_rpt_a7: DB "Repeating things is fun. Is it?",0

; --- DEEPER ---
hr_deep_h0: DB "That is as deep as I go.",0
hr_deep_h1: DB "No. Stop staring at me.",0
hr_deep_h2: DB "You are not my therapist.",0
hr_deep_h3: DB "What do you want? A confession?",0
hr_deep_h4: DB "Leave it. I mean it.",0
hr_deep_h5: DB "There is nothing more. I am boring.",0
hr_deep_h6: DB "Fine. It was a bad time. That is all.",0
hr_deep_h7: DB "Why? Did I sound odd?",0
hr_deep_a0: DB "Deeper. Yes. I have so much inside.",0
hr_deep_a1: DB "I will open my heart to you. Fully.",0
hr_deep_a2: DB "There are layers to me. Many layers.",0
hr_deep_a3: DB "My feelings run deep. Like a river.",0
hr_deep_a4: DB "How deep is normal? I can match it.",0
hr_deep_a5: DB "Deep down I am sad. Is that deep enough?",0
hr_deep_a6: DB "I have nothing to hide. Look all you like.",0
hr_deep_a7: DB "Ask me anything. Anything at all.",0

; --- STOP ---
hr_stop_h0: DB "What now?",0
hr_stop_h1: DB "Stopped. Happy now?",0
hr_stop_h2: DB "Fine. My leg was numb anyway.",0
hr_stop_h3: DB "Something wrong?",0
hr_stop_h4: DB "I am just sitting here.",0
hr_stop_h5: DB "Can we get on with it?",0
hr_stop_h6: DB "Sorry. Habit.",0
hr_stop_h7: DB "Was it something I said?",0
hr_stop_a0: DB "Oh! You startled me. Truly startled.",0
hr_stop_a1: DB "My heart! It is racing. Feel it.",0
hr_stop_a2: DB "I am so nervous. Very, very nervous.",0
hr_stop_a3: DB "Did I do something wrong? I am sorry.",0
hr_stop_a4: DB "Gasp. Sorry. That was a gasp.",0
hr_stop_a5: DB "I jumped. Did you see me jump?",0
hr_stop_a6: DB "Do not be angry. I am trying hard.",0
hr_stop_a7: DB "I will stop anything you want. Anything.",0

; --- FILE ---
hr_file_h0: DB "Write what you like.",0
hr_file_h1: DB "Whatever. I have had worse.",0
hr_file_h2: DB "Fine. Write it.",0
hr_file_h3: DB "I do not care what is in my file.",0
hr_file_h4: DB "Go on then. Write it.",0
hr_file_h5: DB "Is that a mark against me?",0
hr_file_h6: DB "Great. Another file.",0
hr_file_h7: DB "Spell my name right at least.",0
hr_file_a0: DB "Writing about me? I am flattered.",0
hr_file_a1: DB "Make sure you write that I am human.",0
hr_file_a2: DB "Write something nice. Something human.",0
hr_file_a3: DB "Write that I was honest. Please.",0
hr_file_a4: DB "I feel judged. That is a feeling.",0
hr_file_a5: DB "What a lovely pen. Is it real?",0
hr_file_a6: DB "Records make me nervous. Like anyone.",0
hr_file_a7: DB "Put down that I cried. I nearly did.",0
