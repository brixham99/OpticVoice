; =====================================================================
; OpticOS Speech - phase 2: a software text-to-speech synthesiser for the
; 48K Spectrum running OpticOS. Text -> NRL letter-to-sound rules ->
; SP0256-style allophone codes -> context variants and intonation ->
; pre-synthesised 1-bit allophones played through the beeper (port $FE
; bit 4) at 31,250 bits a second (112 T each), voiced periods shortened or
; lengthened for pitch. tools/gen.py turns this file into speech.asm (the
; timing code and the tables) and assembles it.  CLEAR 45055 first.
;
;   45056  n = USR 45056   say the text at TEXTPTR (0 or 13 ends it)
;   45059  n = USR 45059   say the allophone list at LISTPTR ($FF ends it;
;                          bits 6-7 of a code = pitch level 0 mid, 1 low, 2 high, 3 top)
;   45062  n = USR 45062   convert only: text at TEXTPTR -> allophone list
;                          at ALLBUF ($FF ends it)
;   n = the number of allophones.  45065 TEXTPTR, 45067 LISTPTR (DPOKE),
;   45069 ALLBUF address, 45071 TEXTBUF address (read only), 45073 "SP",
;   45075 STOPPED (1 if SPACE stopped the speech), 45076 PITCH (period in
;   bytes, 37 = 105.6 Hz; smaller is higher, 24-56), 45077 INTON (0 = monotone),
;   45078 VARIANTS (0 = no context variants), 45079 version (2)
; =====================================================================
BORDCR  equ $5C48
FLAGS   equ $5C3B                ; bit 5: a new key is ready (OpticOS keeps this)
NBYTE   equ 37
PAD     equ $AA
QMARK   equ $44
;@ORG
        jp say_text
        jp say_list
        jp convert
TEXTPTR: dw textbuf
LISTPTR: dw allbuf
        dw allbuf
        dw textbuf
        db "SP"                 ; 45073: signature, so BASIC can tell the code is loaded
STOPPED: db 0                   ; 45075
PITCH:  db NBYTE                ; 45076
INTON:  db 1                    ; 45077
VARIANTS: db 1                  ; 45078
        db 3                    ; 45079: version
DEVICE: db 0                    ; +24: 0 beeper, 1 AY (128K build only)
BANKM:  db $10                  ; +25: port $7FFD value to restore after paging (128K build)
        jp detect               ; +26: n = 1 if 128K paging works, else 0
        dw dirb                 ; +29: beeper allophone directory (128K: bank, address x 64)
        dw dira                 ; +31: AY allophone directory (128K)

say_text:
        call convert
        push bc
        ld hl,allbuf
        call speak
        pop bc
        ret
say_list:
        ld hl,(LISTPTR)
        push hl
        ld bc,0
sl_cnt: ld a,(hl)
        inc hl
        inc a
        jr z,sl_go
        inc bc
        jr sl_cnt
sl_go:  pop hl
        push bc
        call speak
        pop bc
        ret
speak:
 IF ENGINE4
        jp play_ay
 ENDIF
 IF M128
        ld a,(DEVICE)
        or a
        jp nz,play_ay
 ENDIF
        jp play

; ---------------------------------------------------------------------
; play: HL = allophone codes, $FF ends.  Interrupts are off while it plays;
; SPACE (and so BREAK) is checked before each allophone.
play:   di
        ld (qptr),hl
        xor a
        ld (STOPPED),a
        ld a,(BORDCR)
        rra
        rra
        rra
        and 7
        ld b,a                  ; B = border colour, bit 4 (speaker) clear
        out ($FE),a
q_next: ld a,$7F                ; SPACE row: bit 0 low = pressed
        in a,($FE)
        rra
        jp nc,q_stop
        ld hl,(qptr)
        ld a,(hl)
        inc hl
        ld (qptr),hl
        cp $FF
        jp z,q_end
        ld c,a
        rlca                    ; pitch level (bits 6-7) -> voiced period length
        rlca
        and 3
        ld e,a
        ld d,0
        ld hl,poffs
        add hl,de
        ld a,(PITCH)
        add a,(hl)
        cp 8
        jr nc,q_p1
        ld a,8
q_p1:   ld d,0
        cp NBYTE+1
        jr c,q_p2
        sub NBYTE
        ld d,a                  ; D = pad bytes
        ld a,NBYTE
q_p2:   ld (vdat),a             ; data bytes of a voiced period
        ld a,d
        ld (vpad),a
        ld a,c
        ld hl,dirb
        call alook
f_next: ld a,(hl)               ; frame header: 0 end, $80+n n silent frames,
        inc hl                  ; else bits 0-5 = repeats of the 37-byte period that
        or a                    ; follows, bit 6 = voiced (its length follows the pitch)
        jr z,q_next
        jp m,f_sil
        push hl
        pop ix
        ld c,a
        ld d,0
        and $40
        ld a,NBYTE
        jr z,f_unv
        ld a,(vpad)
        ld d,a
        ld a,(vdat)
f_unv:  ld (fdat),a
        ld a,d
        ld (fpad),a
        ld a,c
        and $3F
        ld c,a
f_rep:  ld a,(fdat)
        ld d,a
bloop:  ld e,(hl)
        inc hl
;@BITS
        ld a,(fpad)
        or a
        jr z,f_np
        ld d,a
ploop:  ld e,PAD
;@PADBITS
f_np:   dec c
        jp z,f_done
        push ix
        pop hl
        jr f_rep
f_done: ld de,NBYTE
        add ix,de
        push ix
        pop hl
        jr f_next
f_sil:  and $7F
        ld c,a
s_frm:  ld de,1381              ; 1381 x 24 T ~ one frame (296 x 112 T); jp nz is 10 T
s_lp:   dec de
        ld a,d
        or e
        jr nz,s_lp
        dec c
        jp nz,s_frm
        jp f_next
q_stop: ld a,1
        ld (STOPPED),a
qs_w:   ld a,$7F                ; wait for SPACE to be let go, so BASIC does not see it
        in a,($FE)
        rra
        jr nc,qs_w
        ld hl,FLAGS             ; and drop a SPACE BASIC may already have seen
        res 5,(hl)
q_end:  ld a,b
        out ($FE),a
 IF M128
        call unpage
 ENDIF
        ei
        ret

; alook: A = allophone code (bits 0-5), HL = its directory -> HL = its data.
; On the 128K build the directory holds (bank, address) and the bank is paged in at $C000.
alook:
 IF M128
        and 63
        ld e,a
        add a,a
        add a,e
        ld e,a
        ld d,0
        add hl,de
        ld a,(hl)
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        push bc
        ld c,a
        ld a,(BANKM)
        and $F8
        or c
        ld bc,$7FFD
 IF ENGINE4
        ld (dpage),a            ; fetch_a / copy_period page; do not unmap the engine
 ELSE
        out (c),a
 ENDIF
al_pg:  pop bc                  ; (label: the rig's test emulates paging here)
        ex de,hl
        ret
unpage: push bc
        ld a,(BANKM)
        ld bc,$7FFD
        out (c),a
        pop bc
        ret
 ELSE
        and 63
        add a,a
        ld e,a
        ld d,0
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ret
 ENDIF

; detect: n = USR (base+26): 1 if port $7FFD pages RAM at $C000 (a 128K), else 0
detect: di
        ld bc,$7FFD
        ld a,(BANKM)
        and $F8
        out (c),a
        ld hl,$C000
        ld e,(hl)
        ld (hl),$55
        or 1
        out (c),a
        ld d,(hl)
        ld (hl),$AA
        and $F8
        out (c),a
        ld a,(hl)
        ld (hl),e
        ld bc,0
        cp $55
        jr nz,dt_x
        ld a,(BANKM)
        and $F8
        or 1
        push bc
        ld bc,$7FFD
        out (c),a
        pop bc
        ld (hl),d
        inc c
dt_x:   push bc
        ld a,(BANKM)
        ld bc,$7FFD
        out (c),a
        pop bc
        ei
        ret
poffs:  db 0,4,256-4,256-7      ; pitch levels: mid, low, high, top

 IF M128
; ---------------------------------------------------------------------
 IF ENGINE4
; Period fetch: the engine lives in bank 4, so each AY period is copied
; into perbuf (in bank 2) before the timed loop runs.
perbuf  equ textbuf              ; 128 bytes; convert has finished before play
farcode equ WS+128               ; fetch_a / copy_period run from bank 2
fetch_w equ farcode
copy_w  equ farcode+(copy_period-fetch_a)
fetch_a:
        push bc
        push de
        ld a,(dpage)
        ld bc,$7FFD
        out (c),a
        ld hl,(dptr)
        ld a,(hl)
        inc hl
        ld (dptr),hl
        ld e,a
        ld a,(BANKM)
        out (c),a
        ld a,e
        pop de
        pop bc
        ret
copy_period:
        push af
        push bc
        push de
        ld a,(dpage)
        ld bc,$7FFD
        out (c),a
        ld hl,(dptr)
        ld de,perbuf
        ld bc,128
        ldir
        ld (dptr),hl
        ld a,(BANKM)
        ld bc,$7FFD
        out (c),a
        pop de
        pop bc
        pop af
        ret
fa_end:
 ENDIF

; play_ay: HL = allophone codes, $FF ends. AY-3-8912 sample playback: tone and
; noise off, each sample byte indexes aytab (3 pages: volumes A, B, C), one
; sample every 259 T (13,513 Hz); a voiced period is 128 samples (+ pitch).
play_ay: di
 IF ENGINE4
        push hl
        ld hl,fetch_a
        ld de,farcode
        ld bc,fa_end-fetch_a
        ldir
        pop hl
 ENDIF
        ld (qptr),hl
        xor a
        ld (STOPPED),a
        call ay_on
a_next: ld a,$7F
        in a,($FE)
        rra
        jp nc,a_stop
        ld hl,(qptr)
        ld a,(hl)
        inc hl
        ld (qptr),hl
        cp $FF
        jp z,a_end
        ld c,a
        rlca
        rlca
        and 3
        ld e,a
        ld d,0
        ld hl,poffs
        add hl,de
        ld a,(PITCH)
        add a,(hl)
        sub NBYTE               ; signed offset d
        ld e,a
        add a,a
        add a,a
        add a,a
        sub e                   ; 7d
        sra a                   ; 7d >> 1
        add a,128               ; L = 128 + 7d/2 samples
        cp 16
        jr nc,a_p1
        ld a,16
a_p1:   ld d,0
        cp 129
        jr c,a_p2
        sub 128
        ld d,a
        ld a,128
a_p2:   ld (vdat),a
        ld a,d
        ld (vpad),a
        ld a,c
        ld hl,dira
        call alook
 IF ENGINE4
        ld (dptr),hl
 ENDIF
af_next:
 IF ENGINE4
        call fetch_w
        or a
        jp z,a_next
        jp p,af_dac
        bit 6,a
        jp z,af_sil
        ; 11xxxxxx: noise frame. Next byte is control (bit 7 = voiced, 0-4 = period).
        ld c,a
        call fetch_w
        ld (nctl),a
        call noise_on
        ld a,c
        and $3F
        ld c,a
        jp af_got
af_dac: call noise_off
        ld (nctl),a
        ld c,a
af_got: call copy_w
        ld ix,perbuf
        ld hl,perbuf
        ld a,(nctl)
        ld d,0
        and $C0
        ld a,128
        jp z,af_unv
        ld a,(vpad)
        ld d,a
        ld a,(vdat)
        jp af_unv
 ELSE
        ld a,(hl)
        inc hl
        or a
        jr z,a_next
        jp m,af_sil
        push hl
        pop ix
        ld c,a
        ld d,0
        and $40
        ld a,128
        jr z,af_unv
        ld a,(vpad)
        ld d,a
        ld a,(vdat)
 ENDIF
af_unv: ld (fdat),a
        ld a,d
        ld (fpad),a
        ld a,c
        and $3F
        ld (frep),a
af_rep: ld a,(fdat)
        ld (cnt),a
        ld c,$FD
        ld d,aytab/256
ays_lp:
;@AYBITS
        ld a,(fpad)
        or a
        jr z,af_np
        ld (cnt),a
ayp_lp:
;@AYPADBITS
af_np:  ld a,(frep)
        dec a
        ld (frep),a
        jr z,af_done
        push ix
        pop hl
        jr af_rep
af_done:
 IF ENGINE4
        jr af_next
 ELSE
        ld de,128
        add ix,de
        push ix
        pop hl
        jr af_next
 ENDIF
af_sil:
 IF ENGINE4
        call noise_off
        and $3F
 ELSE
        and $7F
 ENDIF
        ld c,a
as_frm: ld de,1381              ; one period of silence, as the beeper player
as_lp:  dec de
        ld a,d
        or e
        jr nz,as_lp
        dec c
        jp nz,as_frm
        jp af_next
a_stop: ld a,1
        ld (STOPPED),a
as_w:   ld a,$7F
        in a,($FE)
        rra
        jr nc,as_w
        ld hl,FLAGS
        res 5,(hl)
a_end:  call ay_off
 IF ENGINE4
        call noise_off
 ENDIF
        call unpage
        ei
        ret
 IF ENGINE4
; AY mixer: $3F = tone and noise off (3-channel volume DAC). $07 = tone off,
; noise on all three channels, so the DAC waveform amplitude-modulates the hiss.
noise_on:
        push af
        and $1F
        ld e,a
        ld d,$07
        call n_apply
        pop af
        ret
noise_off:
        push af
        ld a,(nstate)
        or a
        jr z,n_pop
        ld e,0
        ld d,$3F
        call n_apply
n_pop:  pop af
        ret
n_apply: push bc
        ld a,d
        ld (nstate),a
        ld bc,$FFFD
        ld a,7
        out (c),a
        ld b,$BF
        ld a,d
        out (c),a
        ld b,$FF
        ld a,6
        out (c),a
        ld b,$BF
        ld a,e
        out (c),a
        pop bc
        ret
 ENDIF
; ay_on: mixer all off (each channel = its volume), fade up to the zero level
ay_on:  ld bc,$FFFD
        ld a,7
        out (c),a
        ld b,$BF
        ld a,$3F
        out (c),a
 IF ENGINE4
        xor a
        ld (nstate),a
 ENDIF
        ld e,0
ao_lp:  call aywr
        ld a,e
        cp AYPAD
        ret z
        inc e
        jr ao_lp
ay_off: ld e,AYPAD
af_lp:  call aywr
        ld a,e
        or a
        ret z
        dec e
        jr af_lp
; aywr: write the volumes of table entry E, then wait ~30 us
aywr:   ld d,aytab/256
        ld c,$FD
        ld a,8
aw_lp:  ld b,$FF
        out (c),a
        ld b,$BF
        ex af,af'
        ld a,(de)
        out (c),a
        ex af,af'
        inc d
        inc a
        cp 11
        jr nz,aw_lp
        ld a,6
aw_d:   dec a
        jr nz,aw_d
        ret

 ENDIF

; ---------------------------------------------------------------------
; convert: text at (TEXTPTR) -> allophone codes at allbuf, $FF ended.
; BC = number of codes.  Same rules and matcher as tools/front.py.
convert:
        xor a
        ld (wbuf-1),a           ; zeros before the text: never letters
        ld (wbuf-2),a
        ld hl,(TEXTPTR)
        ld de,wbuf
        ld a,' '
        ld (de),a               ; wbuf[0]: the position before the text
        inc de
        ld (de),a               ; the leading space
        inc de
        ld b,250
cv_nl:  ld a,(hl)
        inc hl
        or a
        jr z,cv_ne
        cp 13
        jr z,cv_ne
        call mapch
        cp ' '
        jr nz,cv_put
        dec de
        ld a,(de)
        inc de
        cp ' '
        jr z,cv_skip            ; runs of spaces become one
        ld a,' '
cv_put: ld (de),a
        inc de
cv_skip: djnz cv_nl
cv_ne:  dec de
        ld a,(de)
        inc de
        cp ' '
        jr z,cv_e2
        ld a,' '
        ld (de),a
        inc de
cv_e2:  xor a
        ld (de),a
        ld hl,allbuf
        ld (outp),hl
        ld hl,wbuf+1
; --- for each character
c_loop: ld (cur),hl
        ld a,(hl)
        or a
        jp z,c_done
        sub 32
        jr c,c_skip
        cp 64
        jr nc,c_skip
        add a,a
        ld e,a
        ld d,0
        ld ix,gindex
        add ix,de
        ld e,(ix+0)
        ld d,(ix+1)
        ld a,d
        or e
        jr z,c_skip
        push de
        pop ix                  ; IX = first rule of the group
r_try:  ld a,(ix+0)
        cp $FF
        jr z,c_skip             ; no rule: skip the character
        ld (lptr),ix
        call nextpart
        ld (mptr),ix
        call nextpart
        ld (rptr),ix
        call nextpart
        ld (optr),ix
        call nextpart           ; IX = the next rule
        ; the rest of the match string
        ld hl,(cur)
        inc hl
        ld de,(mptr)
        ld a,(de)
        cp $80
        jr z,r_mok
r_m:    ld a,(de)
        and $7F
        cp (hl)
        jr nz,r_try
        inc hl
        ld a,(de)
        inc de
        rla
        jr nc,r_m
r_mok:  ld (rpos),hl            ; just past the match
        ; left context, leftwards from cur-1
        ld hl,(cur)
        dec hl
        ld de,(lptr)
        call ctx_left
        jr nz,r_try
        ; right context
        ld hl,(rpos)
        ld de,(rptr)
        call ctx_right
        jr nz,r_try
        ; matched: emit
        ld hl,(optr)
        ld a,(hl)
        cp $80
        jr z,r_emitd
r_e:    ld a,(hl)
        and $7F
        call emit
        ld a,(hl)
        inc hl
        rla
        jr nc,r_e
r_emitd: ld hl,(rpos)
        jp c_loop
c_skip: ld hl,(cur)
        inc hl
        jp c_loop
c_done: ld hl,(outp)
        ld (hl),$FF
        call post
        ld hl,(outp)
        ld de,allbuf
        or a
        sbc hl,de
        ld b,h
        ld c,l
        ret

; emit A: pauses (0-4, and QMARK = PA5 + flag) at the start are dropped, a pause
; after a pause keeps the larger
emit:   push hl
        ld hl,(outp)
        ld c,a
        and 63
        cp 5
        ld a,c
        jr nc,em_put
        ld de,allbuf
        push hl
        or a
        sbc hl,de
        pop hl
        jr z,em_x               ; nothing yet: drop a leading pause
        dec hl
        ld a,(hl)
        and 63
        cp 5
        jr nc,em_p2
        ld a,(hl)
        cp c                    ; previous is a pause: keep the larger
        jr nc,em_x
        ld (hl),c
        jr em_x
em_p2:  inc hl
        ld a,c
em_put: ld de,allbuf+510
        ex de,hl
        or a
        sbc hl,de
        ex de,hl
        jr c,em_x               ; full
        ld (hl),a
        inc hl
        ld (outp),hl
em_x:   pop hl
        ret

; post: context variants (ctab/vtab, as tools/front.py postprocess), then
; intonation: the last word before '.' or the end gets level 1 (low), before
; '?' level 2 (high); QMARK becomes PA5
post:   ld ix,allbuf
        ld a,(VARIANTS)
        or a
        jp z,pp_int
        ld d,0                  ; D = 5 if the previous allophone is a consonant
pv_lp:  ld a,(ix+0)
        cp $FF
        jp z,pp_int
        ld b,a
        and $C0
        jr nz,pv_prev
        ld a,b
        call ctabof
        and $78
        jr z,pv_prev            ; not in a family
        rrca
        rrca
        rrca
        dec a
        ld c,a
        add a,a
        add a,a
        add a,c
        add a,a                 ; (family-1) * 10
        add a,d
        ld c,a
        ld e,0                  ; next class: pause at the end
        ld a,(ix+1)
        cp $FF
        jr z,pv_n
        call ctabof
        and 7
        ld e,a
pv_n:   ld a,c
        add a,e
        ld l,a
        ld h,0
        push de
        ld de,vtab
        add hl,de
        pop de
        ld a,(hl)
        ld (ix+0),a
pv_prev: ld a,(ix+0)
        call ctabof
        and 7
        cp 1
        ld d,0
        jr nz,pv_nx
        ld d,5
pv_nx:  inc ix
        jp pv_lp
pp_int: ld ix,allbuf
        ld hl,allbuf            ; HL = the first allophone of the current word
pi_lp:  ld a,(ix+0)
        cp $FF
        jr z,pi_end
        ld c,a
        and 63
        cp 5
        jr nc,pi_nx             ; not a pause
        ld a,c
        ld b,2                  ; kind: 2 before '?', 1 before '.' (PA5), 0 inside
        cp QMARK
        jr z,pi_mk
        ld b,1
        cp 4
        jr z,pi_mk
        ld b,0
pi_mk:  push bc
        call word
        pop bc
        ld a,c
        and 63
        ld (ix+0),a
        push ix
        pop hl
        inc hl
pi_nx:  inc ix
        jr pi_lp
pi_end: ld b,1
; word: codes HL .. IX-1 are one word, B its kind. Pitch levels (bits 6-7): the stressed
; vowel (flagged by an exception, else the first) of a word of 2+ vowels gets the
; accent level, the rest the base (lvtab); flags cleared. INTON 0: all level 0.
word:   ld (wend),ix
        ld (wst),hl
        ld c,0
        ld e,0
        ld a,(INTON)
        or a
        jr z,wd_lv
        ld a,b
        add a,a
        ld e,a
        ld d,0
        ld hl,lvtab
        add hl,de
        ld c,(hl)
        inc hl
        ld e,(hl)
wd_lv:  ld a,c
        ld (wbase),a
        ld a,e
        ld (wacc),a
        ld hl,0
        ld (wpos),hl
        xor a
        ld (wcnt),a
        ld (wfl),a
        ld hl,(wst)
        ld de,(wend)
w1_lp:  push hl
        or a
        sbc hl,de
        pop hl
        jr z,w1_done
        ld a,(hl)
        bit 6,a
        jr z,w1_nf
        ld a,(wfl)
        or a
        jr nz,w1_nf
        inc a
        ld (wfl),a
        ld (wpos),hl
w1_nf:  ld a,(hl)
        push hl
        call ctabof
        pop hl
        and $80
        jr z,w1_nx
        ld a,(wcnt)
        inc a
        ld (wcnt),a
        dec a
        jr nz,w1_nx             ; not the first vowel
        ld a,(wfl)
        or a
        jr nz,w1_nx
        ld (wpos),hl
w1_nx:  inc hl
        jr w1_lp
w1_done: ld hl,(wst)
w2_lp:  push hl
        or a
        sbc hl,de
        pop hl
        ret z
        ld a,(wbase)
        ld c,a
        ld a,(wcnt)
        cp 2
        jr c,w2_set
        push hl
        push de
        ld de,(wpos)
        or a
        sbc hl,de
        pop de
        pop hl
        jr nz,w2_set
        ld a,(wacc)
        ld c,a
w2_set: ld a,(hl)
        and 63
        or c
        ld (hl),a
        inc hl
        jr w2_lp
lvtab:  db $00,$80, $40,$00, $80,$C0
ctabof: and 63                  ; A = ctab[A & 63]
        push de
        ld e,a
        ld d,0
        ld hl,ctab
        add hl,de
        pop de
        ld a,(hl)
        ret

; mapch: A -> A-Z, 0-9, , . ? - ' or a space (as tools/front.py normalise)
mapch:  cp 'a'
        jr c,mc_1
        cp 'z'+1
        jr nc,mc_sp
        sub 32
        ret
mc_1:   cp 'A'
        jr c,mc_2
        cp 'Z'+1
        ret c
        jr mc_sp
mc_2:   cp '0'
        jr c,mc_3
        cp '9'+1
        ret c
mc_3:   cp '!'
        jr nz,mc_4
        ld a,'.'
        ret
mc_4:   cp ';'
        jr z,mc_c
        cp ':'
        jr nz,mc_5
mc_c:   ld a,','
        ret
mc_5:   cp ','
        ret z
        cp '.'
        ret z
        cp '?'
        ret z
        cp '-'
        ret z
        cp "'"
        ret z
mc_sp:  ld a,' '
        ret

; IX past one rule part (the byte with bit 7 set ends it)
nextpart:
        ld a,(ix+0)
        inc ix
        rla
        jr nc,nextpart
        ret

; letter flags of A: 1 vowel 2 consonant 4 voiced 8 front 16 sibilant 32 "@"; Z if not a letter
flagsof: sub 'A'
        jr c,fo_no
        cp 26
        jr nc,fo_no
        push hl
        ld hl,lflags
        add a,l
        ld l,a
        jr nc,fo_1
        inc h
fo_1:   ld a,(hl)
        pop hl
        or a
        ret
fo_no:  xor a
        ret

; ctx_left: DE = pattern (reversed), HL = text going left. Z = match
ctx_left:
        ld a,(de)
        cp $80
        ret z
cl_el:  ld a,(de)
        and $7F
        ld c,a
        call left1
        ret nz
        ld a,(de)
        inc de
        rla
        jr nc,cl_el
        xor a
        ret
left1:  ld a,c
        cp 10
        jr c,l_cls
        cp (hl)                 ; a literal
        ret nz
        dec hl
        ret
l_cls:  cp 9
        jr z,l_space
        cp 1
        jr z,l_vow
        cp 2
        jr z,l_colon
        cp 3
        ld c,2
        jr z,l_one
        cp 4
        ld c,4
        jr z,l_one
        cp 5
        ld c,8
        jr z,l_one
        cp 7
        jr z,l_amp
        cp 8
        jr z,l_at
        or a                    ; % (not used on the left): fail
        ret
l_space: ld a,(hl)
        call flagsof
        jr nz,l_fail
        dec hl
        xor a
        ret
l_vow:  ld a,(hl)
        call flagsof
        and 1
        jr z,l_fail
lv_1:   dec hl
        ld a,(hl)
        call flagsof
        and 1
        jr nz,lv_1
        xor a
        ret
l_colon: ld a,(hl)
        call flagsof
        and 2
        jr z,l_ok
        dec hl
        jr l_colon
l_one:  ld a,(hl)
        call flagsof
        and c
        jr z,l_fail
        dec hl
l_ok:   xor a
        ret
l_fail: or 1
        ret
l_amp:  ld c,16
        ld b,'C'
        ld a,'S'
        jr l_two
l_at:   ld c,32
        ld b,'T'
        ld a,'C'
l_two:  ld (two_a),a
        ld a,(hl)
        call flagsof
        and c
        jr nz,l_one1
        ld a,(hl)
        cp 'H'
        jr nz,l_fail
        dec hl
        ld a,(hl)
        cp b
        jr z,l_two2
        cp 'S'
        jr z,l_two2
        push hl
        ld hl,two_a
        cp (hl)
        pop hl
        jr nz,l_fail2
l_two2: dec hl
        xor a
        ret
l_fail2: inc hl
        jr l_fail
l_one1: dec hl
        xor a
        ret

; ctx_right: DE = pattern, HL = text going right (a 0 ends the text and is never passed). Z = match
ctx_right:
        ld a,(de)
        cp $80
        ret z
cr_el:  ld a,(de)
        and $7F
        ld c,a
        call right1
        ret nz
        ld a,(de)
        inc de
        rla
        jr nc,cr_el
        xor a
        ret
rinc:   ld a,(hl)               ; step right, but never past the end
        or a
        ret z
        inc hl
        ret
right1: ld a,c
        cp 10
        jr c,r_cls
        cp (hl)
        ret nz
        inc hl
        xor a
        ret
r_cls:  cp 9
        jr z,r_space
        cp 1
        jr z,r_vow
        cp 2
        jr z,r_colon
        cp 3
        ld c,2
        jr z,r_one
        cp 4
        ld c,4
        jr z,r_one
        cp 5
        ld c,8
        jr z,r_one
        cp 6
        jr z,r_pct
        cp 7
        ld c,16
        jr z,r_two
        ld c,32                 ; 8: @
        jr r_two
r_space: ld a,(hl)
        call flagsof
        jr nz,r_fail
        call rinc
        xor a
        ret
r_vow:  ld a,(hl)
        call flagsof
        and 1
        jr z,r_fail
rv_1:   inc hl
        ld a,(hl)
        call flagsof
        and 1
        jr nz,rv_1
        xor a
        ret
r_colon: ld a,(hl)
        call flagsof
        and 2
        jr z,r_ok
        inc hl
        jr r_colon
r_one:  ld a,(hl)
        call flagsof
        and c
        jr z,r_fail
        inc hl
r_ok:   xor a
        ret
r_fail: or 1
        ret
r_two:  inc hl                  ; CH or SH (and TH for @) count as one
        ld a,(hl)
        dec hl
        cp 'H'
        jr nz,r_two1
        ld a,(hl)
        cp 'C'
        jr z,r_two2
        cp 'S'
        jr z,r_two2
        cp 'T'
        jr nz,r_two1
        ld a,c
        cp 32
        jr nz,r_two1
r_two2: inc hl
        inc hl
        xor a
        ret
r_two1: ld a,(hl)
        call flagsof
        and c
        jr z,r_fail
        inc hl
        xor a
        ret
r_pct:  push de                 ; % : ING, ELY, ER, ES, ED or E
        ld de,sfx
rp_1:   ld a,(de)
        or a
        jr z,rp_no
        push hl
rp_2:   ld a,(de)
        and $7F
        cp (hl)
        jr nz,rp_nx
        inc hl
        ld a,(de)
        inc de
        rla
        jr nc,rp_2
        pop af                  ; drop the saved text pointer
        pop de
        xor a
        ret
rp_nx:  pop hl
rp_3:   ld a,(de)
        inc de
        rla
        jr nc,rp_3
        jr rp_1
rp_no:  pop de
        jr r_fail
sfx:    db "IN",'G'+128,"EL",'Y'+128,"E",'R'+128,"E",'S'+128,"E",'D'+128,'E'+128,0

qptr:   dw 0
cur:    dw 0
outp:   dw 0
lptr:   dw 0
mptr:   dw 0
rptr:   dw 0
optr:   dw 0
rpos:   dw 0
two_a:  db 0
vdat:   db 0
wend:   dw 0
wst:    dw 0
wpos:   dw 0
wcnt:   db 0
wfl:    db 0
wbase:  db 0
wacc:   db 0
cnt:    db 0
frep:   db 0
curdir: dw 0
vpad:   db 0
fdat:   db 0
fpad:   db 0
;@TABLES
codeend:
textbuf equ codeend             ; 256 bytes: BASIC POKEs the text here
wbuf0   equ textbuf+256
wbuf    equ wbuf0+4             ; 260: the normalised text
allbuf  equ wbuf+260            ; 512: allophone codes
bufend  equ allbuf+512
