' ===========================================================
' OPTICVOICE for OpticOS: one tape for 48K and 128K. LOAD "" and
' this program picks the machine.
' 128K: needs OpticOS in ROM slot 0 and the OpticOS 128 extension
' in slot 1
' (Fuse: --machine 128 --rom-128-0 opticos.rom
'        --rom-128-1 opticos128ext.rom).
' SAY LOAD loads the engine into RAM bank 4 and the AY speech
' data into banks 6, 1 and 3. Then:
'   SAY "text"  SAY a$  SAY PITCH n  SAY VOICE AY  SAY TUNE 0|1
' Optica Technology Design · (c) 2026 - Made in England
' ===========================================================
PRINT "Optica Technology Design - OpticVoice"
' Which machine? Only the 128K extension ROM knows SAY: on a 48K
' (or a 128K with no extension ROM) it is "No such PROC or FN" (14).
n = 128
TRY
SAY PITCH 37
CATCH
IF ERR = 14 THEN n = 48
ENDTRY
IF n = 48
CLEAR 45055
PRINT "48K: loading the beeper engine..."
LOAD "ovcode" CODE
CLS
PRINT INK 5; "OpticVoice 48K (beeper)"
PRINT "Optica Technology Design"
PRINT "(c) 2026 - Made in England"
PRINT
PRINT "Engine at 45056. Try typing:"
PRINT "  say48 ""Hello Nathan"""
PRINT "  n = USR 45056   (text POKEd at DPEEK(45071), then 0)"
PRINT "  POKE 45076, 30  (pitch; 37 normal)"
PRINT
PRINT "Spelling Bee: type spell"
PRINT
say48 "Speech is ready."
ELSE
PRINT "128K: loading the AY engine..."
' The 48K block comes first on the tape; SAY LOAD wants the banks.
TRY
VERIFY "ovcode" CODE
CATCH
ENDTRY
SAY LOAD
CLS
PRINT INK 5; "OpticVoice 128"
PRINT "Optica Technology Design"
PRINT "(c) 2026 - Made in England"
PRINT
PRINT "Engine in bank 4; AY data in 6,1,3."
PRINT "Try typing:"
PRINT "  SAY ""HELLO NATHAN"""
PRINT "  SAY PITCH 30       (37 normal)"
PRINT "  SAY TUNE 0         (monotone)"
PRINT "  greet ""Nathan""     (a PROC)"
PRINT
PRINT "Spelling Bee: type spell"
PRINT
SAY VOICE AY
SAY "Speech is ready."
ENDIF
' a new word order for Spelling Bee each time the tape is loaded
RANDOMIZE
END
'
DEF PROC say48(s$)
  LOCAL a, i, n
  IF LEN s$ > 250 THEN s$ = LEFT$(s$, 250)
  a = DPEEK(45071)
  FOR i = 1 TO LEN s$
    POKE a + i - 1, ASC MID$(s$, i, 1)
  NEXT
  POKE a + LEN s$, 0
  n = USR 45056
ENDPROC
'
DEF PROC greet(n$)
  LOCAL a$
  a$ = "Hello " + n$ + ", are you ready?"
  PRINT a$
  SAY a$
ENDPROC

' ===========================================================
' SPELLING BEE - a UK spelling game for ages about 7 to 11.
' Type spell. It says a word and an example sentence (SAY on
' 128K, say48 on 48K), shows the sentence with a gap, and the
' child types the word. Two goes per word, eight words a level.
' Each DATA line: the word, how to say it, the sentence (* is
' the word). The speech text is spelt to sound right: see the
' manual, "Writing words for OpticVoice".
' ===========================================================
DEF PROC spell
  LOCAL k$
  ' SCREEN 1 (32 columns) is in the 128K extension ROM; on a 48K it is
  ' error 14, and the game uses the left half of the 64-column screen
  ' with the same layout, moved 16 columns in. One TRY only: two in a
  ' row here upset the 128K colours (see the manual, Troubleshooting).
  m = 128
  c0 = 0
  TRY
  SCREEN 1
  CATCH
  m = 48
  c0 = 16
  ENDTRY
  IF m = 128
  SAY VOICE AY
  ELSEIF PEEK(45073) <> 83 OR PEEK(45074) <> 80
  ERROR 22, "Speech not loaded"
  ENDIF
  BORDER 0: PAPER 0: INK 7
  REPEAT
  sbmenu
  sbgame
  INK 6: PRINT AT 20, c0; "Play again? (Y/N)"
  k$ = sbkey$("YN")
  UNTIL k$ = "N"
  CLS
ENDPROC
'
DEF PROC talk(t$)
  IF m = 48
  say48 t$
  ELSE
  SAY t$
  ENDIF
ENDPROC
'
DEF FN sbkey$(ok$)
  LOCAL k$
  REPEAT
  k$ = UPPER$(INKEY$)
  UNTIL k$ <> "" AND INSTR(ok$, k$) > 0
  RETURN k$
ENDFN
'
DEF PROC sbtop
  CLS
  PAPER 2: INK 7: BRIGHT 1
  PRINT AT 0, c0; "  SPELLING BEE        OpticVoice"
  PAPER 6: INK 0: BRIGHT 0
  PRINT AT 1, c0; "  Optica Technology Design      "
  PAPER 0: INK 7
ENDPROC
'
DEF PROC sbmenu
  sbtop
  INK 6: PRINT AT 4, c0 + 2; "Choose a level:"
  INK 7: PRINT AT 6, c0 + 2; "1   Level 1  (age 7-8)"
  INK 7: PRINT AT 8, c0 + 2; "2   Level 2  (age 8-9)"
  INK 7: PRINT AT 10, c0 + 2; "3   Level 3  (age 10-11)"
  INK 5: PRINT AT 13, c0 + 2; "Press 1, 2 or 3"
  talk "Choose a level. Press 1, 2 or 3."
  lv = VAL sbkey$("123")
ENDPROC
'
DEF PROC sbgame
  LOCAL i, j, q, st, sp, sc, goes, done, w$, p$, s$, a$, g$, n$
  n$ = "zero one  two  threefour five six  seveneight"
  st = RND(8) - 1
  sp = 2 * RND(4) - 1
  sc = 0
  FOR i = 0 TO 7
    q = (st + i * sp) MOD 8
    IF lv = 1 THEN RESTORE sbw1
    IF lv = 2 THEN RESTORE sbw2
    IF lv = 3 THEN RESTORE sbw3
    IF q > 0
      FOR j = 1 TO q * 3
        READ a$
      NEXT
    ENDIF
    READ w$, p$, s$
    j = INSTR(s$, "*")
    g$ = LEFT$(s$, j - 1) + "_____" + RIGHT$(s$, LEN s$ - j)
    s$ = LEFT$(s$, j - 1) + p$ + RIGHT$(s$, LEN s$ - j)
    sbtop
    INK 5: PRINT AT 3, c0 + 1; "Level "; lv; "   Word "; i + 1; " of 8   Score "; sc
    INK 6: PRINT AT 6, c0 + 1; "Listen, then spell the word:"
    sbwrap 8, g$
    talk p$ + ". " + s$ + " " + p$ + "."
    goes = 0
    done = 0
    REPEAT
      INK 7: PRINT AT 12, c0 + 1; "Type it and press ENTER."
      INK 7: PRINT AT 13, c0 + 1; "Just ENTER to hear it again."
      INK 7: PRINT AT 15, c0; "                                "
      PRINT AT 15, c0 + 1;
      INPUT "> "; a$
      IF a$ = ""
        talk p$ + ". " + s$
      ELSEIF UPPER$(a$) = UPPER$(w$)
        sbpraise w$
        BEEP 0.08, 12: BEEP 0.12, 19
        sc = sc + 1
        INK 5: PRINT AT 3, c0 + 1; "Level "; lv; "   Word "; i + 1; " of 8   Score "; sc
        done = 1
      ELSEIF goes = 0
        INK 6: PRINT AT 17, c0 + 1; "Nearly! Have another go.       "
        talk "Nearly. Have another go."
        goes = 1
      ELSE
        INK 6: PRINT AT 17, c0 + 1; "Good try! It is spelt:         "
        INK 7: BRIGHT 1
        PRINT AT 18, c0 + 3; w$
        BRIGHT 0
        talk "Good try. Here is how to spell it."
        done = 1
      ENDIF
    UNTIL done
    INK 5: PRINT AT 21, c0 + 1; "Press a key for the next word"
    a$ = sbkey$(" ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789" + CHR$ 13)
  NEXT
  sbtop
  INK 6: PRINT AT 6, c0 + 2; "You scored "; sc; " out of 8!"
  IF sc = 8
    a$ = "Perfect! You are a spelling star!"
  ELSEIF sc >= 6
    a$ = "Great spelling! Well done!"
  ELSEIF sc >= 4
    a$ = "Good work! Keep practising."
  ELSE
    a$ = "Keep practising. You will get there!"
  ENDIF
  sbwrap 9, a$
  talk "You scored " + MID$(n$, sc * 5 + 1, 5) + " out of eight. " + a$
ENDPROC
'
DEF PROC sbpraise(w$)
  LOCAL r, a$
  r = RND(4)
  a$ = "Well done!"
  IF r = 2 THEN a$ = "Brilliant!"
  IF r = 3 THEN a$ = "Super spelling!"
  IF r = 4 THEN a$ = "Fantastic!"
  INK 7: PRINT AT 17, c0; "                                "
  INK 4: BRIGHT 1
  PRINT AT 17, c0 + 1; a$; " ";
  INK 7: BRIGHT 0
  PRINT w$
  talk a$
ENDPROC
'
DEF PROC sbwrap(r, t$)
  LOCAL i
  IF LEN t$ > 30
    i = 31
    REPEAT
      i = i - 1
    UNTIL MID$(t$, i, 1) = " "
    INK 7: PRINT AT r, c0 + 1; LEFT$(t$, i - 1)
    INK 7: PRINT AT r + 1, c0 + 1; RIGHT$(t$, LEN t$ - i)
  ELSE
    INK 7: PRINT AT r, c0 + 1; t$
  ENDIF
ENDPROC
'
' The word lists (checked with the vosk and Whisper recognisers:
' spell/asr_final.json). British spellings throughout.
DEF PROC sbw1
DATA "colour", "colour", "What * is your coat?"
DATA "friend", "friend", "My best * lives next door."
DATA "said", "said", "Mum * it was time for bed."
DATA "people", "people", "Lots of * came to the fair."
DATA "water", "water", "Please may I have some *?"
DATA "busy", "busy", "The shops are very * today."
DATA "laugh", "laff", "The joke made me *."
DATA "brother", "brother", "My * is older than me."
ENDPROC
'
DEF PROC sbw2
DATA "centre", "senter", "The ball landed in the * of the pitch."
DATA "metre", "meeter", "The table is one * long."
DATA "neighbour", "nayber", "Our * has a fluffy cat."
DATA "flavour", "flayver", "Which * of crisps do you like?"
DATA "autumn", "autumn", "Leaves fall from the trees in *."
DATA "believe", "beleev", "I * you can do it."
DATA "humour", "yoomer", "Grandad has a great sense of *."
DATA "honour", "onner", "It is an * to meet you."
ENDPROC
'
DEF PROC sbw3
DATA "theatre", "theeuhter", "We saw a play at the *."
DATA "behaviour", "behavior", "The class won a prize for good *."
DATA "programme", "program", "Did you watch that * on television?"
DATA "realise", "reeuhlize", "I did not * it was so late."
DATA "recognise", "rekkugnize", "I did not * you."
DATA "practise", "praktiss", "I * the piano every day."
DATA "necessary", "nessusserry", "It is * to wear a helmet."
DATA "analyse", "annalize", "Scientists * the results."
ENDPROC
'
DEF PROC start
  RUN
ENDPROC
