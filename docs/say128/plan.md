# OpticVoice remodel — two engines, productisation, UK spelling (RC-3)

Design only. No engine, tape or manual work in this phase. British English.

This is the **OpticVoice** plan, matching the OpticOS document on branch `say128-remodel` (`docs/say128/plan.md` in [brixham99/OpticOS](https://github.com/brixham99/OpticOS)). Nathan, 2 December 2026: SAY leaves the OpticOS extension ROM and becomes tape-only, with a higher-quality AY voice; all SAY material lives in this repository; OpticVoice is productised in the same spirit as OpticOS, and gains utilities, starting with a UK-spelling program for children.

Ask before opening any new repository or publishing a release. This repo, [brixham99/OpticVoice](https://github.com/brixham99/OpticVoice), is the one.

## 1. What this repo owns

After the split, OpticVoice maintains **two SAY versions** and everything needed to build and ship them:

- Engine source, letter-to-sound rules, allophone data and the formant synthesiser.
- Build tools, Fuse tests and listening evaluations.
- Tapes: 48K `opticvoice` (OpticOS and the standard-ROM build), 128K `say128`, and later utility tapes.
- Docs, the user manual, box/inlay art, and README screen grabs.

OpticOS keeps only a minimal ROM stub (`SAY` parsing, `Speech not loaded`, `SAY LOAD`) and a documented interface. It will **link** to OpticVoice releases rather than attach these tapes. The stub-to-engine contract (headers, entry points, settings, 48K vs 128K detection) is in the OpticOS plan §5; both sides honour it, and the header is versioned.

The OpticOS extension must stop including this tree's `src/ext128.asm` in the ROM image. Engine code ships on tape only.

## 2. Two engines

### 128K (flagship)

Tape-only, as in the OpticOS plan. The ROM stub calls `SAY LOAD`, which pages **bank 4** at `$C000` and loads the engine (converter, players, directories, `aytab`, settings at `$FFF0`), then banks **6, 1 and 3** for AY allophones. No `CLEAR`, nothing resident in BASIC's memory. Default voice is the AY.

**Quality recommendation (Q1):** keep the present 13.5 kHz, three-channel volume DAC (128 samples per period, 259 T-states). Rebuild `aytab` and re-synthesise the allophones from the existing clean-room formant synthesiser; turn the AY **noise** generator on for fricatives; use bank 3's 5,142 spare bytes and the ~9K left in bank 4 after the engine for better transitions. Do not double the sample rate or period length — the banks will not hold it.

Tape and RAM cost (from the OpticOS measurements): today's `say128.tap` is 57,822 bytes and took about 267 seconds (4 minutes 27 seconds) to load in Fuse 128 at real tape speed. Q1, with the engine in bank 4 and no full beeper bank, is about **62–70K** and **4 minutes 45 seconds to 5 minutes 30 seconds**. Bank 7 stays free for OpticOS `SCREEN FLIP`.

### 48K (beeper)

A plain 48K has **no paged banks and no AY**, so this engine cannot use Q1. It stays a single CODE block above RAMTOP, 1-bit beeper output (port 254, bit 4), same period structure as today (37 bytes / 296 bits per period).

Measured on OpticOS v1.0.4: `CLEAR 45055`, 18,231 bytes of code and data (45056–63286), 1,032 bytes of buffers, **13,541** bytes `FREE` at `Say?`. The standard-ROM build is the same code at 46080 after `CLEAR 46079`. That RAM budget is tight: a heavier beeper set comes straight out of `FREE` and must leave room for utilities (the spelling program will want several kilobytes of word lists). A modest re-synthesis of the 1-bit allophones is allowed; a second, much larger 48K voice is not. Fricatives and quiet consonants will remain weaker than on the AY — that is a machine limit, not a lazy port.

**Detection.** The 48K image carries the `"SP"` signature and version at the documented base. The 128K image carries `SPKD` (or the agreed engine header) in bank 4. A 48K tape must be rejected by 128K `SAY LOAD`, and a 128K tape must not be loaded as 48K CODE. On 48K, OpticOS has no slot-1 stub, so `SAY` as a keyword needs a tiny RAM-vector check in the main-ROM hook (102 bytes free there). The default for the first cut is to **leave 48K as `USR` / a PROC**, as today; the OpticOS plan asks Nathan before changing that.

### Licence and sources

Unchanged: NRL / Elovitz 1976 rules are public domain; SP0256-AL2 numbers are for familiarity only; all sounds are newly synthesised. No GI, Sinclair or Amstrad dumps. Code MIT; documents and demo audio CC BY 4.0.

## 3. Productisation

Treat OpticVoice as a product in the same way as OpticOS, not only as a developer tape.

**User manual (PDF).** A5, British English, built like the OpticOS manual (Markdown source, HTML template, Optica logo on the title page and in the header, Nathan's cover artwork if he supplies a new one). Short: what it is, how to load the 48K and 128K tapes, `SAY` / `SAY LOAD` / `USR`, pitch and tune, the spelling program, and a one-page troubleshooting note (`Speech not loaded`, wrong machine, BREAK/SPACE to stop). Fuse screenshots, not mocked-up screens. Edition and date on the title page.

**Branding.** On the title screen, box/inlay, manual cover and README footer, use the same lines as Happy Bat and the other family titles:

- Anderson Family - Gaming Creations
- © 2026 - Made in England

The formal licence / colophon can still name Optica Technology Design, as the OpticOS manual does, unless Nathan wants that dropped. 64-column OpticOS banners already use `(c)` rather than © because that font has no copyright glyph; 32-column title screens may use `(C)` or the Spectrum © as they do today.

**Box and inlay.** A cassette inlay and a simple box sleeve in that style: title, a still from a Fuse grab, the two branding lines, a short feature list (48K beeper / 128K AY, OpticOS, the spelling program), and "Made in England". Print-ready PDF (trim + bleed), alongside a screen-resolution preview. No need for a boxed run until Nathan asks; the art should be ready to print.

**README screen grabs.** Keep the README lean: one 48K grab (loaded, spoken line) and one 128K grab (`SAY LOAD` done, then a spoken `SAY`), plus a spelling-program title or play screen once that exists. Captured in Fuse, not cropped of their border. Retake them when the higher-quality AY lands.

## 4. Utilities — UK spelling for children

The first utility that *uses* OpticVoice, rather than demonstrating it.

A short OpticBASIC program (no line numbers) for children learning **British** spellings. It speaks a word with OpticVoice; the child types the spelling; the program marks it and keeps a score. Word lists are grouped by level.

**Sketch of features**

- Title screen with the branding lines in §3; a simple menu: level, start, quit.
- The program speaks the word once (AY on 128K if the engine is loaded, beeper on 48K). A key repeats the word; it does not print the spelling until the attempts are used up.
- The child types the word at a prompt and presses ENTER. Capitalisation is ignored; spaces are not part of the answer.
- British spellings only (`colour`, `favourite`, `recognise`, `centre`, `aluminium`, `programme`, `travelling`, and so on). American forms are not accepted; after a miss, the spoken correction is the British word.
- Two or three tries, then the correct spelling is shown and spoken letter by letter if that helps.
- A round of ten words, then a score (`8 out of 10`) and a short spoken remark. Optional best score in a session; no need for tape-saved scores in the first cut.
- Levels, for example: 1 — short everyday words; 2 — longer familiar words; 3 — British endings and doubled letters (`-our`, `-ise`, `-re`, `-lling`). A few dozen words per level (about 150–300 in total) is enough to start.
- If speech is not loaded, a clear message tells the user to load OpticVoice / `SAY LOAD` first, rather than hanging or printing every word.

**Size (first cut, rough):** the program itself about 2–4K; word lists about 2–4K; comfortably inside 48K `FREE` once OpticVoice is resident, and trivial on 128K. It can ship as a second program on the OpticVoice tape (`LOAD "spell"` after the engine) or as its own short tape that expects speech already loaded. Unnumbered OpticBASIC is the default. A Sinclair-BASIC (numbered) edition, to match `opticvoice48rom`, is a later option — ask first.

Later utilities can follow the same pattern (a spoken times-table, a dictation line); they are not in this cut.

## 5. Release packaging

OpticVoice GitHub releases carry:

- `opticvoice.tap` / `.tzx` (48K, OpticOS)
- `opticvoice48rom.tap` / `.tzx` if that build is still offered
- `say128.tap` / `.tzx` (128K engine + AY data)
- the spelling program tape, or the same files if it shares a tape
- the user-manual PDF and inlay/box PDFs, once they exist

Never attach a ROM (not OpticOS, not Sinclair, not an IF1 image).

OpticOS release notes and the README 128K section **link** to the matching OpticVoice release. The `say128` files already on OpticOS v1.1 stay as a historical snapshot; new tapes are published here.

## 6. Phases

1. Agree the interface with OpticOS (headers, entry points, detection). Freeze a version number.
2. Move the current 128K engine onto tape as-is (bank 4 = engine; existing AY banks) and prove it against the OpticOS stub. Keep 48K as it is.
3. Q1: rebuild the AY table and allophones; add noise for fricatives; retake audio and README grabs.
4. Manual, branding, inlay/box art, README cleanup.
5. UK spelling program (48K and 128K), with Fuse tests and a manual chapter.
6. An OpticVoice release, **when Nathan asks**, and a link from the next OpticOS notes.

Fuse tests for the engines follow the OpticOS plan §7, plus: 48K load, speak, `FREE` still enough for the spelling program; spelling rounds at each level, repeat-word key, British-only marking; title-screen branding visible on both machines.

## 7. Open questions for Nathan

1. Beeper on the default 128K tape: drop it (recommended), keep a reduced set in the rest of bank 4, or also ship a legacy tape?
2. Confirm **Q1** for 128K, and only a modest beeper refresh on 48K?
3. 48K `SAY` as a keyword later, or `USR` / PROC for the first cut?
4. Branding: Anderson Family - Gaming Creations and © 2026 - Made in England on the box, title screens and README, with Optica Technology Design on the licence line?
5. Spelling program: OpticBASIC only at first, or a numbered Sinclair-BASIC edition in the same cut?
6. Spelling tape: bundled with OpticVoice, or a separate download?
7. Please confirm: no new repository, and no release until you ask.

