' ===========================================================
' OPTICVOICE 128 for OpticOS: SAY. Needs OpticOS in ROM slot 0
' and the OpticOS 128 extension in slot 1
' (Fuse: --machine 128 --rom-128-0 opticos.rom
'        --rom-128-1 opticos128ext.rom).
' SAY LOAD loads the engine into RAM bank 4 and the AY speech
' data into banks 6, 1 and 3. Then:
'   SAY "text"  SAY a$  SAY PITCH n  SAY VOICE AY  SAY TUNE 0|1
' Optica Technology Design · (c) 2026 - Made in England
' ===========================================================
PRINT "Loading the speech engine..."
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
END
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
