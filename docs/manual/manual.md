# Introduction

OpticVoice makes the ZX Spectrum talk. Give it ordinary English text and it works out how the words sound, then says them, with no extra hardware. On a 48K Spectrum it speaks through the beeper. On a 128K it speaks through the AY sound chip, and OpticBASIC gains a new keyword, `SAY`.

OpticVoice is a clean-room design by Optica Technology Design. The letter-to-sound rules are the public-domain rules of Elovitz and colleagues (US Naval Research Laboratory, 1976), turned into Z80 machine code. Every sound was newly synthesised. There is no Sinclair, Amstrad or General Instrument code or data in it.

The tape also carries **Spelling Bee**, a spelling game for children of about 7 to 11 (chapter 6). It says a word, shows a sentence with the word missing, and the child types the spelling. All the words use British spellings, such as *colour*, *centre* and *theatre*.

## What you need

| Machine | ROMs | Tape | You get |
|---|---|---|---|
| 48K Spectrum | OpticOS | `say128.tzx` | the beeper voice, `say48` and `USR 45056`, Spelling Bee |
| 128K Spectrum | OpticOS in slot 0, the OpticOS 128 extension in slot 1 | `say128.tzx` | the AY voice, `SAY`, Spelling Bee |
| 48K Spectrum | the standard Sinclair ROM (ZX BASIC) | `opticvoice48rom.tzx` | the beeper voice at a `Say?` prompt, and `USR 46080` (chapter 4) |

The same `say128` tape works on both OpticOS machines: its first program finds out which machine it is on and loads the right half. The `.tap` and `.tzx` files hold the same blocks; use whichever your emulator or loader prefers.

In Fuse, a 48K with OpticOS is

```
fuse --machine 48 --rom-48 opticos.rom --tape say128.tzx
```

and a 128K is

```
fuse --machine 128 --rom-128-0 opticos.rom --rom-128-1 opticos128ext.rom --tape say128.tzx
```

## How this manual is laid out

Chapter 2 is loading the tape. Chapters 3 and 4 show how to make the 128K and the 48K speak, from the keyboard and from your own programs. Chapter 5 explains how to write words so that they come out right, which matters more than anything else for good speech. Chapter 6 is Spelling Bee, and chapter 7 is troubleshooting.

OpticBASIC has no line numbers. Program listings in this manual are typed in exactly as shown; see the OpticOS User Manual for the editor.

# Loading the tape

## On either machine

Type

```
LOAD ""
```

and start the tape. The first block is a short OpticBASIC program, `say128`, which runs by itself. It prints `Optica Technology Design - OpticVoice`, finds out whether this is a 48K or a 128K, and then loads the rest.

| Block | Size | Used by |
|---|---:|---|
| `say128`: the loader, `say48` and Spelling Bee | 8,257 | both |
| `ovcode`: the 48K beeper engine, `CODE 45056,18231` | 18,231 | 48K |
| `bank4`: the 128K engine | 16,384 | 128K |
| `bank6`, `bank1`, `bank3`: the AY voice | 43,700 | 128K |

## 48K

The loader prints `48K: loading the beeper engine...`, does `CLEAR 45055` and loads `ovcode` above it. At normal tape speed that takes a little under three minutes from the start of the tape. Then the screen clears, the banner below appears and OpticVoice says "Speech is ready". You can stop the tape: a 48K does not need the rest.

<figure><img src="../../shots/ov48_ready.png"><figcaption>A 48K with OpticOS after loading: the beeper engine is at 45056.</figcaption></figure>

## 128K

The loader prints `128K: loading the AY engine...`. It reads past the 48K block without keeping it (the screen border still shows the loading stripes, so leave the tape running), then `SAY LOAD` loads the engine into RAM bank 4 and the AY voice into banks 6, 1 and 3. At normal tape speed the whole tape takes about nine minutes; in an emulator with fast loading it takes a few seconds. Then OpticVoice says "Speech is ready".

<figure><img src="../../shots/ov128_ready.png"><figcaption>A 128K after loading: SAY is ready.</figcaption></figure>

Nothing is loaded into the 128K's main memory apart from the short program, and bank 7 is left free for `SCREEN FLIP`. Both banners end with `Spelling Bee: type spell`.

## Loading again

`RUN` (or `start`) runs the loader again: rewind the tape first, because it loads everything again. After `NEW` the program has gone, so rewind and `LOAD ""`.

# Speaking on the 128K: SAY

## The statements

| Statement | What it does |
|---|---|
| `SAY "text"`, `SAY a$` | Say a string (any string expression, up to 250 characters). SPACE stops it. |
| `SAY PITCH n` | The voice pitch, 24 to 56. 37 is normal; a smaller number is higher. |
| `SAY TUNE 1` / `SAY TUNE 0` | Intonation on (the default) or off (a flat, robot voice). |
| `SAY VOICE AY` / `SAY VOICE BUZZER` | The AY chip (the default after loading) or the beeper. `SAY VOICE 1` and `SAY VOICE 0` do the same. |
| `SAY LOAD` | Load the next four `bankN` blocks from tape. The loader does this for you. |

The settings stay until you change them or reload. `SAY` waits until it has finished speaking before the program goes on.

## Trying it

Type these at the prompt:

```
SAY "Hello Nathan, are you ready?"
SAY PITCH 30
SAY "I am a ZX Spectrum."
SAY PITCH 37
SAY TUNE 0
SAY "Monotone."
SAY TUNE 1
```

A question mark makes the voice rise at the end; full stops and commas give pauses.

## In a program

`SAY` is an ordinary statement, so it goes anywhere in a program:

```
DEF PROC greet(n$)
  LOCAL a$
  a$ = "Hello " + n$ + ", are you ready?"
  PRINT a$
  SAY a$
ENDPROC
```

The loader already contains this PROC, so `greet "Nathan"` works straight away. Digits are spoken one at a time, so "25" comes out as "two five"; write numbers in words ("twenty five") when that matters.

# Speaking on the 48K: say48 and USR 45056

## say48

The 48K has no `SAY` keyword, because there is no room for it in the 16K ROM. Instead the loader leaves a PROC, `say48`, in memory:

```
say48 "Hello Nathan"
say48 "Optica Technology Design."
```

This is the whole PROC. It POKEs the text into the engine's text buffer, ends it with a 0, and calls the engine:

```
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
```

It is called `say48`, not `say`, because on a 128K a PROC called `say` would hide the `SAY` keyword.

## USR 45056

`n = USR 45056` says whatever text is in the buffer at `DPEEK(45071)`, up to the 0 (or 250 characters). `n` is the number of sounds it said. So once some text is in the buffer, `n = USR 45056` says it again.

| Call | What it does |
|---|---|
| `n = USR 45056` | Convert the text at the text pointer and say it |
| `n = USR 45059` | Say a list of allophone codes at the list pointer, ended by 255 |
| `n = USR 45062` | Convert only; the codes go to the buffer at `DPEEK(45069)` |

## The POKEs

| Address | What it holds |
|---|---|
| 45065 / 45067 | The text pointer and the list pointer (`DPOKE` them to use your own buffers) |
| 45069 / 45071 | The address of the allophone buffer and of the text buffer (read them with `DPEEK`) |
| 45073, 45074 | The letters "S" and "P" (83, 80) when the engine is loaded |
| 45075 | 1 if SPACE stopped the last phrase |
| 45076 | **Pitch**: 37 is normal, 24 to 56 is sensible, smaller is higher |
| 45077 | Intonation: 1 on (the default), 0 for a monotone |
| 45078 | Context variants: 1 on (the default), 0 for the plain rule sounds |
| 45079 | The engine version, 3 |

For example, `POKE 45076, 30` gives a higher voice, `POKE 45076, 44` a deeper one, and `POKE 45076, 37` puts it back.

## In your own 48K program

The engine lives above RAMTOP, from 45056 to 63286, with its buffers after it. A program that loads it for itself needs

```
CLEAR 45055
LOAD "ovcode" CODE
```

and then a copy of `say48`. To check that the engine is there, test `PEEK(45073) = 83 AND PEEK(45074) = 80`. While a phrase plays, interrupts are off, so `FRAMES` stops; SPACE (and so BREAK) is checked between sounds.

## Sinclair BASIC (ZX BASIC)

On a 48K with the standard Sinclair ROM, load `opticvoice48rom.tzx` instead. It runs by itself, says "OpticVoice ready." and asks `Say?`. Type a line and press ENTER to hear it. It also understands `PITCH n`, `TUNE ON`, `TUNE OFF`, `1` to `5` (examples) and `HELP`; ENTER on its own stops it.

The same engine sits 1K higher there, at 46080:

```
10 CLEAR 46079: LOAD "ovcode48" CODE
20 LET s$="Hello from ZX BASIC."
30 LET a=PEEK 46095+256*PEEK 46096
40 FOR i=1 TO LEN s$: POKE a+i-1,CODE s$(i): NEXT i
50 POKE a+LEN s$,0: LET n=USR 46080
```

The pitch is at 46100, intonation at 46101, variants at 46102, and "stopped" at 46099. Spelling Bee needs OpticBASIC, so it is only on the `say128` tape.

# Writing words for OpticVoice

OpticVoice reads English the way the rules were written: for American English, letter by letter, with a list of about 120 common words that break the rules (*said*, *friend*, *people*, *one*, *colour*…). Most text comes out well, but some words, especially British spellings and words borrowed from French, come out wrong. The fix is to **spell the word the way it sounds**. The person reading the screen never sees this spelling; only the voice uses it.

## Try it, then respell it

Type the word, listen, change one thing, listen again:

```
SAY "metre"          (sounds like "met-r")
SAY "meeter"         (better)
say48 "nayber"       (neighbour, on a 48K)
```

## Tips

- **Write the sound, not the spelling.** *laugh* is `laff`, *neighbour* is `nayber`, *honour* is `onner`.
- **-re and -our endings.** The rules say *centre* as "sent-r" and *flavour* as "flav-or". Write `-er`: `senter`, `meeter`, `flayver`, `harber`.
- **-ise and -yse.** Write `-ize` for the "eyes" sound: `annalize`, `reeuhlize`, `rekkugnize`.
- **Long vowels.** `ee` for the sound in *see* (`beleev`), `ay` for *say* (`nayber`, `fayvrit`), `oo` for *too* (`yoomer`), `oh` for *go*.
- **The weak "uh" sound.** Write `uh` where a vowel is mumbled: `theeuhter` for *theatre*, `uhpollujize` for *apologise*.
- **Double a consonant to keep the vowel short:** `rekkugnize`, `kattalog`, `annalize`. Use `k` for a hard *c*.
- **Leave out silent letters:** `onner`, `rithum`, `nayber`.
- **American spellings often work as they are:** `program` for *programme*, `behavior` for *behaviour*, `gray` for *grey* (the rules read *grey* as "gree").
- **Don't break a word with a space.** A space is a pause, so `bee cozz` sounds like two words.
- **Punctuation shapes the voice.** A comma is a short pause, a full stop a longer one, and a question mark lifts the end. Upper and lower case make no difference.
- **Say it in a sentence.** A word on its own is hard to make out, even for a real voice on the radio. Listeners, and speech recognisers, understand a word far better when it comes in a sentence, which is why Spelling Bee says every word twice and in a sentence.
- **Change the pitch** if a word is still unclear. A slightly lower voice (`SAY PITCH 40`, or `POKE 45076, 40`) can be easier to follow on a small TV speaker.

## Respellings used in Spelling Bee

| Word | Spoken as | | Word | Spoken as |
|---|---|---|---|---|
| laugh | `laff` | | humour | `yoomer` |
| centre | `senter` | | honour | `onner` |
| metre | `meeter` | | theatre | `theeuhter` |
| neighbour | `nayber` | | behaviour | `behavior` |
| flavour | `flayver` | | programme | `program` |
| believe | `beleev` | | realise | `reeuhlize` |
| recognise | `rekkugnize` | | practise | `praktiss` |
| necessary | `nessusserry` | | analyse | `annalize` |

# Spelling Bee

Spelling Bee is a spelling game for children of about 7 to 11. It is part of the loader program, so it is ready as soon as the tape has loaded, on a 48K or a 128K. Type

```
spell
```

and choose a level with 1, 2 or 3.

<figure class="pair"><img src="../../shots/spell128_menu.png"><img src="../../shots/spell128_right.png"><figcaption>Spelling Bee on a 128K, in SCREEN 1: the levels, and a word spelt correctly.</figcaption></figure>

## Playing

1. Spelling Bee says the word, then a sentence with the word in it, then the word again.
2. The sentence is on the screen with a gap where the word goes.
3. Type the word and press ENTER. Capitals don't matter.
4. Press ENTER on its own to hear the word and the sentence again, as often as you like.
5. A right answer scores a point, with a cheer and two notes. A wrong first try gets "Nearly! Have another go." After a second wrong try the game shows the right spelling, so that the child sees it before the next word.
6. After eight words it gives the score out of 8, says it, and asks `Play again? (Y/N)`.

The words come in a different order each time. American spellings are marked wrong, so *color* gets "Nearly!" and the child tries again with *colour*.

On a 128K the game uses SCREEN 1, the 32-column screen. A 48K has no SCREEN 1, so the game uses the same layout in the middle of the 64-column screen.

<figure class="pair"><img src="../../shots/spell48_nearly.png"><img src="../../shots/spell48_right.png"><figcaption>On a 48K: "color" gets "Nearly!", then "colour" is right.</figcaption></figure>

## The words

| Level 1, about 7–8 | Level 2, about 8–9 | Level 3, about 10–11 |
|---|---|---|
| colour | centre | theatre |
| friend | metre | behaviour |
| said | neighbour | programme |
| people | flavour | realise |
| water | autumn | recognise |
| busy | believe | practise |
| laugh | humour | necessary |
| brother | honour | analyse |

Level 1 is common words that do not follow the rules, with *colour*. Level 2 is the British *-re* and *-our* endings, with *autumn* and *believe*. Level 3 is *-re*, *-our*, *-amme*, *-ise* and *-yse*, and *practise*, the verb, which British English spells with an *s*.

## How the words were checked

Every word was spoken by OpticVoice's own rules and sounds, in the 48K beeper voice and the 128K AY voice, and played to two speech recognisers, Whisper and Vosk. A word stayed in the game only if Whisper recognised it in both voices. All 24 do in their sentences (23 of 24 in the beeper voice, 24 of 24 in the AY voice); on their own, only 4 or 5 of the 24 are recognised, which is why the game always uses a sentence. In a live test in Fuse, Whisper heard all three "colour"s in the 48K prompt and all three "centre"s in the 128K prompt.

The first lists had 30 words. Twelve of them did not pass with any respelling tried and were swapped out: *because*, *grey*, *mum*, *school*, *favourite*, *harbour*, *travelled*, *organise*, *jewellery*, *catalogue*, *apologise* and *rhythm*. *Garden* and *little* passed but were left out to keep eight words a level. *Said*, *busy*, *laugh*, *brother*, *honour*, *recognise*, *practise* and *analyse* came in. Sixteen of the 24 words use a respelling (chapter 5).

## Changing the words

The words are in three PROCs, `sbw1`, `sbw2` and `sbw3`, one DATA line per word:

```
DEF PROC sbw1
DATA "colour", "colour", "What * is your coat?"
DATA "laugh", "laff", "The joke made me *."
...
ENDPROC
```

Each line is the spelling the child must type, the text the voice says (chapter 5), and the sentence, with `*` where the word goes. The `*` is shown as a gap and spoken as the second item. Each level must have exactly eight lines. Keep sentences short: up to about 56 characters fit the two lines on the screen. Try the voice text with `SAY` or `say48` first.

Changes last until the program is reloaded or the machine is switched off.

# Troubleshooting

| Problem | What to do |
|---|---|
| `No such PROC or FN` when you type `SAY` | `SAY` is only on a 128K with the OpticOS 128 extension ROM in slot 1. On a 48K use `say48 "..."`. |
| `No such PROC or FN` for `say48` or `spell` | The loader program is not in memory (after `NEW`, or another program was loaded). Load the tape again. |
| `Speech not loaded` | The speech data is missing: `SAY` before the tape has loaded, or `spell` on a 48K without the engine. `LOAD ""` again. |
| The 128K stops after "loading the AY engine..." | It is reading past the 48K block, which takes about two minutes at tape speed. Leave the tape running until the four banks have loaded. |
| The tape loads, but nothing happens on a Sinclair ROM | `say128` is an OpticBASIC tape and needs OpticOS. Use `opticvoice48rom.tzx` with ZX BASIC. |
| No sound on a 128K | Check the emulator's sound and the TV volume. On a stereo AY add-on, each channel carries only part of the voice; use mono, or `SAY VOICE BUZZER` for the beeper. |
| Speech stops early | SPACE (and so BREAK) stops it. If SPACE is held down when it starts, it stops at once. |
| A word sounds wrong | Respell it the way it sounds (chapter 5). |
| Long text is cut off | Up to 250 characters are spoken at a time. Split long text into sentences and say each one. |
| `No room` on a 128K | `SAY` borrows memory from 47616 to 49151 while it speaks. Make the program or its strings smaller, and don't `CLEAR` below 49152. |
| The game's colours are all white on a 128K | This happens if a PROC runs two `TRY` blocks in a row around 128K commands (as an early Spelling Bee did); use one `TRY`. |
| `FRAMES` misses time | Interrupts are off while a phrase plays, so `FRAMES` stops counting. |

## Getting the best sound

The 48K beeper voice is a one-bit voice and sounds best through a TV speaker or an amplifier; in an emulator choose the TV speaker setting. The 128K AY voice is clearer and louder. On either machine a short sentence comes out clearer than a single word, and a question mark gives a natural rise at the end.
