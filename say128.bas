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
SAY VOICE AY
SAY "Speech is ready."
ENDIF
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
'
DEF PROC start
  RUN
ENDPROC
